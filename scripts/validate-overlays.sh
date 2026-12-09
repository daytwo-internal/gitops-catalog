#!/usr/bin/env bash
# Render every overlay and validate its Subscription tuples against the
# PackageManifests visible from one concrete cluster.
#
# A tuple is (sourceNamespace, source, package, channel). When a Subscription
# pins spec.startingCSV, the script also checks that the CSV is published in
# that channel. This does not run the OLM resolver and does not install
# anything: it only proves that the selected catalog exposes the tuple on the
# cluster in KUBECONFIG. Run it once per environment (for example, one run per
# cluster where the overlays are deployed).
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
cd "$ROOT"

STRICT=0
case "${1:-}" in
  "") ;;
  --strict) STRICT=1 ;;
  -h|--help)
    cat <<'EOF'
Usage: scripts/validate-overlays.sh [--strict]

Renders every overlay with `oc kustomize` and validates each Subscription
against the PackageManifests of the cluster in KUBECONFIG. It checks the
(sourceNamespace, source, package, channel) tuple and every startingCSV pin.
The result is specific to that cluster and its catalog sources; it is not an
OLM resolution or install test.

Set KUBECONFIG and MARKETPLACE_NS (default openshift-marketplace). Overlays in
COMPATIBILITY_OVERLAYS report LEGACY when they do not resolve here; pass
--strict to fail on them too, for example in an environment where every
selected path is expected to resolve.
EOF
    exit 0
    ;;
  *) echo "Unknown argument: $1" >&2; exit 2 ;;
esac

for cmd in oc yq jq; do
  command -v "$cmd" >/dev/null 2>&1 || { echo "Missing required command: $cmd" >&2; exit 2; }
done

MARKETPLACE_NS=${MARKETPLACE_NS:-openshift-marketplace}
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

# Paths kept for consumers that still use an older catalog source. They are
# not expected to resolve in every cluster. The list includes the 4.x overlays
# that predate the OCP 5 channels and the compatibility half of each split path
# (`<channel>` inherits the base source; `<channel>-daytwo` pins the DayTwo
# source explicitly).
COMPATIBILITY_OVERLAYS=(
  3scale/overlays/2.15
  advanced-cluster-management/overlays/release-2.15
  loki-operator/overlays/stable-6.4
  loki-operator/overlays/stable-6.5
  lvm-storage-operator/overlays/stable-4.19
  lvm-storage-operator/overlays/stable-4.20
  lvm-storage-operator/overlays/stable-4.21
  openshift-data-foundation/overlays/stable-4.20
  openshift-virtualization/overlays/v4.19
  openshift-virtualization/overlays/v4.20
  openshift-virtualization/overlays/v4.21
  openshift-external-secrets-operator/overlays/tech-preview-v0.1
  openshift-logging/overlays/stable
  redhat-keycloak-operator/overlays/stable-v26

  3scale/overlays/threescale-2.16
  advanced-cluster-management/overlays/release-2.14
  advanced-cluster-management/overlays/release-2.16
  loki-operator/overlays/stable-6.3
  loki-operator/overlays/stable-6.6
  openshift-cert-manager-operator/overlays/stable-v1.18
  openshift-cert-manager-operator/overlays/stable-v1.19
  openshift-data-foundation/overlays/stable-4.19
  openshift-external-secrets-operator/overlays/stable-v1.0
  openshift-external-secrets-operator/overlays/stable-v1.1
  openshift-logging/overlays/stable-6.3
  openshift-logging/overlays/stable-6.4
  openshift-logging/overlays/stable-6.5
  openshift-logging/overlays/stable-6.6
  openshift-pipelines-operator/overlays/pipelines-1.21
  openshift-pipelines-operator/overlays/pipelines-1.22
  openshift-pipelines-operator/overlays/pipelines-1.23
  redhat-keycloak-operator/overlays/stable-v26.0
  redhat-keycloak-operator/overlays/stable-v26.2
  redhat-keycloak-operator/overlays/stable-v26.4
  redhat-keycloak-operator/overlays/stable-v26.6

  keycloak-operator/overlays/alpha
  keycloak-operator/overlays/candidate
  keycloak-operator/overlays/fast
)

is_compatibility() {
  local path=$1 candidate
  for candidate in "${COMPATIBILITY_OVERLAYS[@]}"; do
    [ "$path" = "$candidate" ] && return 0
  done
  return 1
}

oc get packagemanifest -n "$MARKETPLACE_NS" -o json > "$TMP/packagemanifests.json"

# One row per published channel:
#   catalogNamespace, source, package, channel, currentCSV, entry CSV list
jq -r '
  .items[]
  | .metadata.labels as $labels
  | .metadata.name as $package
  | .status.channels[] as $channel
  | [
      ($labels["catalog-namespace"] // ""),
      ($labels.catalog // ""),
      $package,
      $channel.name,
      ($channel.currentCSV // ""),
      (($channel.entries // []) | map(.name) | join(","))
    ]
  | @tsv
' "$TMP/packagemanifests.json" > "$TMP/index.tsv"

cut -f1,2 "$TMP/index.tsv" | sort -u > "$TMP/sources.tsv"

ok=0
legacy=0
skipped=0
failed=0

report_fail() {
  printf 'FAIL %s: %s\n' "$1" "$2"
  failed=$((failed + 1))
}

for dir in */overlays/*/; do
  dir=${dir%/}

  case "$dir" in
    okd-cert-manager/*|okderators/*)
      printf 'SKIP %s: OKD only\n' "$dir"
      skipped=$((skipped + 1))
      continue
      ;;
  esac

  if ! oc kustomize "$dir" > "$TMP/render.yaml" 2> "$TMP/render.err"; then
    report_fail "$dir" "oc kustomize: $(tr '\n' ' ' < "$TMP/render.err")"
    continue
  fi

  if ! subscriptions=$(yq -o=json -I=0 'select(.kind == "Subscription")' \
      "$TMP/render.yaml" 2> "$TMP/yq.err"); then
    report_fail "$dir" "yq: $(tr '\n' ' ' < "$TMP/yq.err")"
    continue
  fi
  if [ -z "$subscriptions" ]; then
    printf 'OK   %s: no Subscription\n' "$dir"
    ok=$((ok + 1))
    continue
  fi

  while IFS= read -r subscription; do
    [ -n "$subscription" ] || continue
    if ! jq -e . >/dev/null 2>&1 <<< "$subscription"; then
      report_fail "$dir" "yq produced invalid JSON for a Subscription"
      continue
    fi

    package=$(jq -r '.spec.name // ""' <<< "$subscription")
    source=$(jq -r '.spec.source // ""' <<< "$subscription")
    source_ns=$(jq -r '.spec.sourceNamespace // ""' <<< "$subscription")
    channel=$(jq -r '.spec.channel // ""' <<< "$subscription")
    pin=$(jq -r '.spec.startingCSV // ""' <<< "$subscription")

    if [ -z "$package" ] || [ -z "$source" ] || [ -z "$source_ns" ] || [ -z "$channel" ]; then
      report_fail "$dir" "Subscription is missing package, source, sourceNamespace or channel"
      continue
    fi

    csv=$(awk -F'\t' -v ns="$source_ns" -v s="$source" -v p="$package" -v c="$channel" \
      '$1 == ns && $2 == s && $3 == p && $4 == c { print $5; exit }' "$TMP/index.tsv")

    if [ -n "$csv" ]; then
      suffix=""
      if [ -n "$pin" ]; then
        entries=$(awk -F'\t' -v ns="$source_ns" -v s="$source" -v p="$package" -v c="$channel" \
          '$1 == ns && $2 == s && $3 == p && $4 == c { print $6; exit }' "$TMP/index.tsv")
        if [ "$pin" = "$csv" ]; then
          suffix=" startingCSV=$pin (head)"
        elif awk -F',' -v pin="$pin" '{ for (i = 1; i <= NF; i++) if ($i == pin) found=1 } END { exit !found }' <<< "$entries"; then
          suffix=" startingCSV=$pin (published, not head)"
        else
          reason="startingCSV $pin is not published in $source_ns/$source $package $channel (head $csv)"
          if is_compatibility "$dir"; then
            if [ "$STRICT" -eq 1 ]; then
              report_fail "$dir" "$reason"
            else
              printf 'LEGACY %s: %s\n' "$dir" "$reason"
              legacy=$((legacy + 1))
            fi
          else
            report_fail "$dir" "$reason"
          fi
          continue
        fi
      fi
      printf 'OK   %s: %s %s/%s %s %s%s\n' \
        "$dir" "$package" "$source_ns" "$source" "$channel" "$csv" "$suffix"
      ok=$((ok + 1))
      continue
    fi

    if ! awk -F'\t' -v ns="$source_ns" -v s="$source" '$1 == ns && $2 == s { found=1 } END { exit !found }' "$TMP/sources.tsv"; then
      reason="source $source is not in namespace $source_ns"
    elif ! awk -F'\t' -v ns="$source_ns" -v s="$source" -v p="$package" '$1 == ns && $2 == s && $3 == p { found=1 } END { exit !found }' "$TMP/index.tsv"; then
      reason="package $package is not in $source_ns/$source"
    else
      reason="channel $channel is not in $source_ns/$source"
    fi

    alternative=$(awk -F'\t' -v ns="$source_ns" -v p="$package" -v c="$channel" \
      '$1 == ns && $3 == p && $4 == c { print $2; exit }' "$TMP/index.tsv")

    if is_compatibility "$dir"; then
      if [ -n "$alternative" ]; then
        reason="$reason; $channel is in $alternative"
      else
        reason="$reason; $channel is not published by any source in $source_ns"
      fi
      if [ "$STRICT" -eq 1 ]; then
        report_fail "$dir" "$reason"
      else
        printf 'LEGACY %s: %s\n' "$dir" "$reason"
        legacy=$((legacy + 1))
      fi
      continue
    fi

    report_fail "$dir" "$reason"
  done <<< "$subscriptions"
done

printf '\nSummary: %d ok, %d legacy, %d skipped, %d failed\n' "$ok" "$legacy" "$skipped" "$failed"
[ "$failed" -eq 0 ]
