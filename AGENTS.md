# AGENTS.md

Kustomize catalog of OpenShift operators consumed by Argo CD.

## Rules

- Validate every overlay with `oc kustomize <operator>/overlays/<channel>` and
  run `scripts/validate-overlays.sh` against a cluster before pushing. For
  CRDs that already exist in a cluster, add `oc apply --dry-run=server`.
- Never apply a base directly and never commit a real channel into a base.
- Keep one directory per channel under `overlays/`. Do not remove old OpenShift
  4.x overlays: consumers on 4.x still use them.
- Do not retarget an existing overlay path to another CatalogSource. A consumer
  that needs a different source patches `spec.source` and
  `spec.sourceNamespace` in its own overlay.
- Consumers pin an immutable revision. Pin a full commit SHA until the
  repository owner publishes the first tag. Do not reference `main` from a live
  Application.
- Tags are created by the repository owner after the merge.

## Non-obvious facts

- Most bases carry `channel: PATCH-ME` on purpose and each overlay replaces
  `/spec/channel`. NFS Provisioner and OpenShift Virtualization ship a real
  default channel.
- Channel availability depends on the catalog source, not only on the OpenShift
  version. The same package can expose different channels in two sources.
- The plain `<channel>` overlay inherits the base source, usually
  `redhat-operators`/`openshift-marketplace`. A consumer with a different
  source does not retarget the shared path; it adds its own patch.
- `scripts/validate-overlays.sh` validates the
  `(sourceNamespace, source, package, channel)` tuple and every `startingCSV`
  against the PackageManifests of one concrete cluster. It does not run the OLM
  resolver or install anything. Run it once per environment; `--strict` also
  fails compatibility paths that do not resolve there.
- `okd-cert-manager` and `okderators` are OKD only. They have no OpenShift
  subscription target.
- `keycloak-operator` is the community operator. Its base keeps
  `operatorhubio-catalog`/`olm`. It shares the `keycloak` namespace with RHBK,
  so do not install both.
- RHBK (`redhat-keycloak-operator`, `rhbk-operator`, images from
  `registry.redhat.io/rhbk/`) uses `stable-v26` as a legacy channel. The
  versioned channels `stable-v26.0` to `stable-v26.6` inherit
  `redhat-operators`.
- `openshift-devspaces` leaves `spec.devEnvironments.allowedSources.urls` as
  `PATCH-ME`; the consumer sets the allowed git source.
