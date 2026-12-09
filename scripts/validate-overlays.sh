#!/usr/bin/env bash
# Render every overlay and check its Subscription against the cluster PackageManifests.
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
cd "$ROOT"

STRICT=0
case "${1:-}" in
  "") ;;
  --strict) STRICT=1 ;;
  -h|--help)
    echo "Usage: scripts/validate-overlays.sh [--strict]"
    echo "Renders every overlay and checks package, source and channel against PackageManifests."
    echo "Set KUBECONFIG and MARKETPLACE_NS (default openshift-marketplace)."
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

# Overlays kept for older 4.x catalogs. They do not resolve against the OCP 5.0 indexes.
LEGACY_OVERLAYS=(
  3scale/overlays/2.15
  advanced-cluster-management/overlays/release-2.15
  loki-operator/overlays/stable-6.4
  loki-operator/overlays/stable-6.5
  lvm-storage-operator/overlays/stable-4.19
  lvm-storage-operator/overlays/stable-4.20
  lvm-storage-operator/overlays/stable-4.21
  openshift-data-foundation/overlays/stable-4.20
  openshift-external-secrets-operator/overlays/tech-preview-v0.1
  openshift-logging/overlays/stable
  redhat-keycloak-operator/overlays/stable-v26
)

is_legacy() {
  local path=$1 candidate
  for candidate in "${LEGACY_OVERLAYS[@]}"; do
    [ "$path" = "$candidate" ] && return 0
  done
  return 1
}

oc get packagemanifest -n "$MARKETPLACE_NS" -o json > "$TMP/packagemanifests.json"
jq -r '
  .items[]
  | .metadata.labels.catalog as $source
  | .metadata.name as $package
  | .status.channels[]
  | [$source, $package, .name, .currentCSV]
  | @tsv
' "$TMP/packagemanifests.json" > "$TMP/index.tsv"
cut -f1 "$TMP/index.tsv" | sort -u > "$TMP/sources.txt"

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

  subscriptions=$(yq -o=json -I=0 'select(.kind == "Subscription")' "$TMP/render.yaml" 2>/dev/null || true)
  if [ -z "$subscriptions" ]; then
    printf 'OK   %s: no Subscription\n' "$dir"
    ok=$((ok + 1))
    continue
  fi

  while IFS= read -r subscription; do
    package=$(jq -r '.spec.name // ""' <<< "$subscription")
    source=$(jq -r '.spec.source // ""' <<< "$subscription")
    channel=$(jq -r '.spec.channel // ""' <<< "$subscription")
    pin=$(jq -r '.spec.startingCSV // ""' <<< "$subscription")

    csv=$(awk -F'\t' -v s="$source" -v p="$package" -v c="$channel" \
      '$1 == s && $2 == p && $3 == c { print $4; exit }' "$TMP/index.tsv")

    if [ -n "$csv" ]; then
      suffix=""
      [ -n "$pin" ] && [ "$pin" != "$csv" ] && suffix=" startingCSV=$pin"
      printf 'OK   %s: %s %s %s %s%s\n' "$dir" "$package" "$source" "$channel" "$csv" "$suffix"
      ok=$((ok + 1))
      continue
    fi

    if ! grep -qx "$source" "$TMP/sources.txt"; then
      reason="source $source is not in $MARKETPLACE_NS"
    else
      reason="channel $channel is not in $source"
    fi

    alternative=$(awk -F'\t' -v p="$package" -v c="$channel" \
      '$2 == p && $3 == c { print $1; exit }' "$TMP/index.tsv")

    if is_legacy "$dir"; then
      if [ -n "$alternative" ]; then
        reason="$reason; $channel is in $alternative"
      else
        reason="$reason; $channel is not published by any source"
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
