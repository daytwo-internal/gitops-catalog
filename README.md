# GitOps Catalog

> **Audience:** platform engineers who consume this catalog from Argo CD.
> **Last reviewed:** 2026-12-09.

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
channel reported by the package manifest.

| Operator | Directory | Channels and overlays |
|---|---|---|
| 3scale | `3scale` | `threescale-2.13`, `threescale-2.15` (legacy), `threescale-2.16`, `threescale-mas` |
| Advanced Cluster Management | `advanced-cluster-management` | `release-2.14`, `release-2.15` (legacy), `release-2.16`, `release-2.17`, `release-5.0` (default), `stable-5.0` |
| CloudNativePG | `cloudnative-pg` | `candidate`, `stable-v1` (default) |
| Cluster Observability | `cluster-observability-operator` | `stable` (default) |
| Compliance Operator | `openshift-compliance-operator` | `stable` (default) |
| Keycloak (community) | `keycloak-operator` | `alpha`, `candidate`, `fast` (default). Do not deploy with RHBK. |
| Loki | `loki-operator` | `stable-6.3`, `stable-6.4` (legacy), `stable-6.5` (legacy), `stable-6.6`, `stable-6.7` (default) |
| LVM Storage | `lvm-storage-operator` | `stable-4.19` (legacy), `stable-4.20` (legacy), `stable-4.21` (legacy), `stable-4.22`, `stable-5.0` (default) |
| NFS Provisioner | `nfs-provisioner-operator` | `v0.0.8`, `v0.0.9` (`alpha` channel); `startingCSV` pins each build |
| NMState | `nmstate-operator` | `stable` (default) |
| cert-manager Operator for OpenShift | `openshift-cert-manager-operator` | `stable-v1` (default), `stable-v1.18`, `stable-v1.19`, `stable-v1.20`, `stable-v1.21` |
| OpenShift Data Foundation | `openshift-data-foundation` | `stable-4.19`, `stable-4.20` (legacy), `stable-4.22`, `stable-5.0` (default) |
| OpenShift Dev Spaces | `openshift-devspaces` | `stable` (default) |
| External Secrets Operator | `openshift-external-secrets-operator` | `tech-preview-v0.1` (legacy), `stable-v1.0`, `stable-v1.1`, `stable-v1.2`, `stable-v1.3`, `stable-v1` (default) |
| OpenShift GitOps | `openshift-gitops-operator` | `gitops-1.7`, `gitops-1.8`, `gitops-1.9`, `gitops-1.22`, `latest` (default) |
| OpenShift Logging | `openshift-logging` | `stable` (legacy), `stable-6.3`, `stable-6.4`, `stable-6.5`, `stable-6.6`, `stable-6.7` (default) |
| OpenShift Pipelines | `openshift-pipelines-operator` | `pipelines-1.21`, `pipelines-1.22`, `pipelines-1.23`, `pipelines-1.24`, `latest` (default) |
| OpenShift Virtualization | `openshift-virtualization` | `v4.19`, `v4.20`, `v4.21`, `v4.22` (`stable` channel in base); each overlay pins `startingCSV` |
| Red Hat Build of Keycloak | `redhat-keycloak-operator` | `stable-v26` (legacy channel), `stable-v26.0`, `stable-v26.2`, `stable-v26.4`, `stable-v26.6` |

## Legacy and OKD only

Legacy overlays keep channels for older clusters. Do not remove them. The
legacy set is 3scale `2.15`, ACM `release-2.15`, Loki `stable-6.4` and
`stable-6.5`, LVM `stable-4.19`, `stable-4.20` and `stable-4.21`, ODF
`stable-4.20`, ESO `tech-preview-v0.1`, Logging `stable` and RHBK
`stable-v26`. The validator reports `LEGACY` when the package, source and
channel combination is absent from the catalog; a plain path is not legacy by
itself.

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
| MailHog | `mailhog` | `default` |
| OSToy | `ostoy` | `default` |
| PostgreSQL | `postgresql` | `15`, `16` |
| Sealed Secrets | `sealed-secrets` | `0.40.0` |

## Validation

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
