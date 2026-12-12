# GitOps Catalog

> **Audience:** platform engineers who consume this catalog from Argo CD.
> **Last reviewed:** 2026-12-12.

Curated Kustomize bases and overlays for OpenShift operators that Argo CD
installs. Most operators ship a base with a `PATCH-ME` channel placeholder and
one overlay per release channel. Consumers pick the overlay that matches the
channels and catalog sources available in their cluster.

Overlays for channels published by the OpenShift 5 indexes were checked with
`oc get packagemanifest` on a 5.0.3 cluster. The catalog keeps overlays for
older OpenShift 4.x channels, which resolve only against catalog sources that
still publish them.

## Usage and versioning

Apply an overlay directly:

```bash
oc apply -k openshift-gitops-operator/overlays/latest
```

Reference it from a GitOps repository and pin an immutable revision. Pin a
commit SHA that you tested:

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization

resources:
  - github.com/your-org/gitops-catalog/openshift-gitops-operator/overlays/latest?ref=8616bff6d8d4f729fdc1f7af467d3ae222eb3f2c
```

The SHA above is an example. Replace it with the revision you tested. Do not
reference `main` from a live Application: it sends every catalog change
straight to the clusters. Pin a semver tag when one exists; until then, a full
commit SHA is the only immutable pin.

- Tags use semver: `vMAJOR.MINOR.PATCH`.
- The owner creates the first tag from `main`, never from an unmerged branch.
- A tag is immutable. Any later change gets a new tag.

## Layout

```
operator-name/
├── base/                    # Base Kustomize configuration
│   ├── kustomization.yaml
│   ├── namespace.yaml
│   ├── operatorgroup.yaml
│   └── subscription.yaml
├── overlays/
│   └── <channel>/           # Inherits the base catalog source
└── README.md                # Operator-specific notes
```

Not every base has all four files. Some operators only need the Subscription;
others add a namespace, an OperatorGroup or an operator CR. The base channel is
usually `PATCH-ME`. NFS Provisioner ships `alpha` and OpenShift Virtualization
ships `stable`. An overlay replaces the channel, plus any other field that is
specific to that channel, such as `startingCSV` or an operator CR. Do not apply
a base directly.

`startingCSV` only selects the version OLM installs first. Every Subscription in
this catalog keeps `installPlanApproval: Automatic` (the OLM default when the
field is absent), so OLM upgrades the operator to the head of the channel on its
own. To hold a version you must set `installPlanApproval: Manual` in your own
overlay and approve each InstallPlan; a `startingCSV` alone does not pin it.

The plain `<channel>` path keeps the base source, usually
`redhat-operators`/`openshift-marketplace`. For the Keycloak community operator
it keeps `operatorhubio-catalog`/`olm`.

If a package is published in another CatalogSource in your cluster, patch
`spec.source` and `spec.sourceNamespace` in your own overlay. Do not retarget a
shared path that other consumers may already use:

```yaml
patches:
  - target:
      kind: Subscription
      name: example-operator
    patch: |-
      - op: replace
        path: /spec/source
        value: your-catalog-source
      - op: replace
        path: /spec/sourceNamespace
        value: your-catalog-namespace
```

## Operators

Channels checked on OpenShift 5.0.3. A channel marked `default` is the default
channel reported by the package manifest. Channels that only resolve on an older
cluster are listed under [Legacy and OKD only](#legacy-and-okd-only).

The overlay directory is the channel name, with one exception: the channel
`threescale-2.15` lives in `3scale/overlays/2.15`, so a path built from the
channel name returns 404.

| Operator | Directory | Channels and overlays |
|---|---|---|
| 3scale | `3scale` | `threescale-2.13`, `threescale-2.15`, `threescale-2.16`, `threescale-mas` |
| Advanced Cluster Management | `advanced-cluster-management` | `release-2.14`, `release-2.15`, `release-2.16`, `release-2.17`, `release-5.0` (default), `stable-5.0` |
| CloudNativePG | `cloudnative-pg` | `candidate`, `stable-v1` (default) |
| Cluster Observability | `cluster-observability-operator` | `stable` (default) |
| Compliance Operator | `openshift-compliance-operator` | `stable` (default) |
| Keycloak (community) | `keycloak-operator` | `alpha`, `candidate`, `fast` (default). Do not deploy with RHBK. |
| Loki | `loki-operator` | `stable-6.3`, `stable-6.4`, `stable-6.5`, `stable-6.6`, `stable-6.7` (default) |
| LVM Storage | `lvm-storage-operator` | `stable-4.19`, `stable-4.20`, `stable-4.21`, `stable-4.22`, `stable-5.0` (default) |
| NFS Provisioner | `nfs-provisioner-operator` | `v0.0.8`, `v0.0.9` (`alpha` channel); `startingCSV` selects the first install only |
| NMState | `nmstate-operator` | `stable` (default) |
| cert-manager Operator for OpenShift | `openshift-cert-manager-operator` | `stable-v1` (default), `stable-v1.18`, `stable-v1.19`, `stable-v1.20`, `stable-v1.21` |
| OpenShift Data Foundation | `openshift-data-foundation` | `stable-4.19`, `stable-4.20`, `stable-4.22`, `stable-5.0` (default) |
| OpenShift Dev Spaces | `openshift-devspaces` | `stable` (default) |
| External Secrets Operator | `openshift-external-secrets-operator` | `tech-preview-v0.1`, `stable-v1.0`, `stable-v1.1`, `stable-v1.2`, `stable-v1.3`, `stable-v1` (default) |
| OpenShift GitOps | `openshift-gitops-operator` | `gitops-1.7`, `gitops-1.8`, `gitops-1.9`, `gitops-1.22`, `latest` (default) |
| OpenShift Logging | `openshift-logging` | `stable`, `stable-6.3`, `stable-6.4`, `stable-6.5`, `stable-6.6`, `stable-6.7` (default) |
| OpenShift Pipelines | `openshift-pipelines-operator` | `pipelines-1.21`, `pipelines-1.22`, `pipelines-1.23`, `pipelines-1.24`, `latest` (default) |
| OpenShift Virtualization | `openshift-virtualization` | `v4.19`, `v4.20`, `v4.21`, `v4.22` (`stable` channel in base); each overlay sets the first-install `startingCSV` |
| Red Hat Build of Keycloak | `redhat-keycloak-operator` | `stable-v26` (legacy channel), `stable-v26.0`, `stable-v26.2`, `stable-v26.4`, `stable-v26.6` |

## Legacy and OKD only

Legacy overlays keep channels for older clusters. Do not remove them. The
authoritative list is `COMPATIBILITY_OVERLAYS` in
`scripts/validate-overlays.sh`; the validator reports `LEGACY` for a path in
that list when its `(sourceNamespace, source, package, channel)` tuple does not
resolve in the cluster under test. A plain path is not legacy by itself. The
list is:

- 3scale: `overlays/2.15`, `overlays/threescale-2.16`
- Advanced Cluster Management: `overlays/release-2.14`,
  `overlays/release-2.15`, `overlays/release-2.16`
- Keycloak (community): `overlays/alpha`, `overlays/candidate`,
  `overlays/fast`
- Loki: `overlays/stable-6.3`, `overlays/stable-6.4`, `overlays/stable-6.5`,
  `overlays/stable-6.6`
- LVM Storage: `overlays/stable-4.19`, `overlays/stable-4.20`,
  `overlays/stable-4.21`
- OpenShift Data Foundation: `overlays/stable-4.19`, `overlays/stable-4.20`
- OpenShift Virtualization: `overlays/v4.19`, `overlays/v4.20`,
  `overlays/v4.21`
- External Secrets Operator: `overlays/tech-preview-v0.1`,
  `overlays/stable-v1.0`, `overlays/stable-v1.1`
- OpenShift Logging: `overlays/stable`, `overlays/stable-6.3`,
  `overlays/stable-6.4`, `overlays/stable-6.5`, `overlays/stable-6.6`
- OpenShift Pipelines: `overlays/pipelines-1.21`, `overlays/pipelines-1.22`,
  `overlays/pipelines-1.23`
- cert-manager Operator for OpenShift: `overlays/stable-v1.18`,
  `overlays/stable-v1.19`
- Red Hat Build of Keycloak: `overlays/stable-v26`,
  `overlays/stable-v26.0`, `overlays/stable-v26.2`, `overlays/stable-v26.4`,
  `overlays/stable-v26.6`

Most of them are channels that a 5.0 cluster only publishes from the 4.x catalog
source, or channels that no catalog source publishes anymore. The community
`keycloak-operator` paths point at `operatorhubio-catalog` in the `olm`
namespace, which this catalog does not install. Keeping them here means a
regression in a current overlay still fails the run, because a path outside the
list never reports `LEGACY`.

`keycloak-operator` is the community operator. Use `redhat-keycloak-operator`
(RHBK, images from `registry.redhat.io/rhbk/`) when you need Red Hat support.
Both operators use the `keycloak` namespace, so do not install them together.

These components target OKD and are not part of an OpenShift operator
subscription. Do not use them on OpenShift.

| Component | Directory | Notes |
|---|---|---|
| OKD cert-manager | `okd-cert-manager` | `alpha` channel from the `okderators` catalog source |
| OKDerators | `okderators` | CatalogSource for OKD operators, overlays `4.15`, `4.18`, `4.19` |

## Other components

| Component | Directory | Overlays |
|---|---|---|
| NFS CSI driver | `csi-driver-nfs` | `4.12.0` |
| HTPasswd identity provider | `htpasswd-identity-provider` | None; patch the two `PATCH-ME` fields in a consumer overlay |
| MailHog | `mailhog` | `default`, `route` |
| OSToy | `ostoy` | `default` |
| PostgreSQL | `postgresql` | `15`, `16` |
| Sealed Secrets | `sealed-secrets` | `0.40.0` |

## Validation

CI runs on every push to `main` and on every pull request:
`.github/workflows/render-overlays.yaml` installs kustomize and runs
`kustomize build` on every overlay in `*/overlays/*/`. It also fails when a
`kustomization.yaml` references a `refs/heads` URL. It needs no cluster.

Run the local validator. It renders every OpenShift overlay with `oc kustomize`
and checks each Subscription against the PackageManifests of the cluster in
`KUBECONFIG`:

```bash
scripts/validate-overlays.sh
```

The scope is tuple validation in one concrete cluster, not an OLM resolution
or install test. For each Subscription the script matches
`spec.sourceNamespace`, `spec.source`, `spec.name` and `spec.channel` against
the published PackageManifests, and checks `spec.startingCSV` against the CSV
entries of that channel. It fails on a `yq` parse error instead of treating the
render as having no Subscription. Run it once per environment, because catalog
sources and pinned CSVs differ between clusters.

It requires `oc`, `yq` and `jq`. Overlays in the compatibility list report
`LEGACY` when they do not resolve in this cluster, including when the pinned CSV
is not published, and do not fail the run; pass `--strict` to fail on them too. The same failure outside that explicit list is `FAIL`. The script
reads `openshift-marketplace` by default; set `MARKETPLACE_NS` for another
namespace.

Server-side dry run against a cluster, for the overlays whose CRDs already
exist there:

```bash
oc apply --dry-run=server -k openshift-gitops-operator/overlays/gitops-1.22
```

Never apply a base. Never commit a rendered channel value into a base.

## Contributing

Follow the existing layout: one directory per channel, a patch that replaces
`/spec/channel` on the Subscription, and no local changes in the consumer.
Keep the plain path on the base source and do not retarget an existing overlay
path that consumers may already use. When a package needs another CatalogSource,
document the consumer patch from the Usage section and add the channel to the
validator's compatibility list. Open a pull request and let the repository
owner merge and tag.
