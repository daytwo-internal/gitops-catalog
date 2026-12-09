# AGENTS.md

Kustomize catalog of OpenShift operators consumed by Argo CD from
`github.com/daytwo-internal/gitops-catalog`.

## Rules

- Validate every overlay with `oc kustomize <operator>/overlays/<channel>`.
  For CRDs that already exist in a cluster, add `oc apply --dry-run=server`.
- Run `scripts/validate-overlays.sh` against a cluster before pushing. It
  checks package, source and channel against the PackageManifests.
- Never apply a base directly and never commit a real channel into a base.
- Keep one directory per channel under `overlays/`. Do not remove old OpenShift
  4.x overlays: consumers on 4.x still use them.
- Consumers pin a release tag. Do not reference `main` from a live Application.
- Tags are created by the repository owner after the merge.

## Non-obvious facts

- Most bases carry `channel: PATCH-ME` on purpose and each overlay replaces
  `/spec/channel`. NFS Provisioner and OpenShift Virtualization ship a real
  default channel.
- Channel availability depends on the catalog source, not only on the OpenShift
  version. The same package can expose different channels in
  `redhat-operators` and `redhat-operators-420`. Overlays that need the 4.20
  index set `spec.source: redhat-operators-420` explicitly; the README has the
  package, source, channel and CSV matrix.
- Legacy overlays for 4.x keep `redhat-operators` and do not resolve against
  the OCP 5.0 indexes. `scripts/validate-overlays.sh` reports them as
  `LEGACY`; `--strict` makes them fail.
- `okd-cert-manager` and `okderators` are OKD only. They have no OpenShift
  subscription target.
- `keycloak-operator` is the community operator and no DayTwo component uses
  it. RHBK (`redhat-keycloak-operator`, `rhbk-operator`, images from
  `registry.redhat.io/rhbk/`) is the only Keycloak operator DayTwo deploys.
- `redhat-keycloak-operator/overlays/stable-v26.6` is the current RHBK overlay.
  `stable-v26` is a legacy alias for the same CSV.
- `openshift-devspaces` leaves `spec.devEnvironments.allowedSources.urls` as
  `PATCH-ME`; the consumer sets the allowed git source.

Hub: https://github.com/daytwo-internal/daytwo-infrastructure
