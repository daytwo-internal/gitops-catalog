# AGENTS.md

Kustomize catalog of OpenShift operators consumed by Argo CD from
`github.com/daytwo-internal/gitops-catalog`.

## Rules

- Validate every overlay with `oc kustomize <operator>/overlays/<channel>` and
  run `scripts/validate-overlays.sh` against a cluster before pushing. For
  CRDs that already exist in a cluster, add `oc apply --dry-run=server`.
- Never apply a base directly and never commit a real channel into a base.
- Keep one directory per channel under `overlays/`. Do not remove old OpenShift
  4.x overlays: consumers on 4.x still use them.
- Do not retarget an existing overlay path to another CatalogSource. Add a new
  `<channel>-daytwo` path for the DayTwo source and keep the plain path on the
  base source.
- Consumers pin an immutable revision. No tags exist yet, so pin a full commit
  SHA until the repository owner publishes the first tag. Do not reference
  `main` from a live Application.
- Tags are created by the repository owner after the merge.

## Non-obvious facts

- Most bases carry `channel: PATCH-ME` on purpose and each overlay replaces
  `/spec/channel`. NFS Provisioner and OpenShift Virtualization ship a real
  default channel.
- Channel availability depends on the catalog source, not only on the OpenShift
  version. The same package can expose different channels in
  `redhat-operators` and `redhat-operators-420`.
- Split paths: the plain `<channel>` overlay inherits the base source (usually
  `redhat-operators`/`openshift-marketplace`). The `<channel>-daytwo` overlay
  patches `spec.source` and `spec.sourceNamespace` explicitly, so it works on
  DayTwo clusters with the auxiliary source. Plain paths whose channel is not
  in the OCP 5 index report `LEGACY` on OCP 5.0.3.
- `scripts/validate-overlays.sh` validates the
  `(sourceNamespace, source, package, channel)` tuple and every `startingCSV`
  against the PackageManifests of one concrete cluster. It does not run the OLM
  resolver or install anything. Run it once per environment; `--strict` also
  fails compatibility paths that do not resolve there.
- `okd-cert-manager` and `okderators` are OKD only. They have no OpenShift
  subscription target.
- `keycloak-operator` is the community operator and no DayTwo component uses
  it. Its base keeps `operatorhubio-catalog`/`olm`; the `-daytwo` variants pin
  `community-operators`/`openshift-marketplace`.
- RHBK (`redhat-keycloak-operator`, `rhbk-operator`, images from
  `registry.redhat.io/rhbk/`) is the only Keycloak operator DayTwo deploys.
  `redhat-keycloak-operator/overlays/stable-v26.6-daytwo` is the current
  overlay. `stable-v26` inherits `redhat-operators` and is a legacy alias for
  the same CSV; DayTwo consumes it through a consumer patch that sets
  `redhat-operators-420`.
- `openshift-devspaces` leaves `spec.devEnvironments.allowedSources.urls` as
  `PATCH-ME`; the consumer sets the allowed git source.

Hub: https://github.com/daytwo-internal/daytwo-infrastructure
