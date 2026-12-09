# GitOps Catalog

Curated Kustomize bases and overlays for the OpenShift operators that Argo CD
installs in DayTwo clusters. Most operators ship a base with a `PATCH-ME`
channel placeholder and one overlay per release channel. Consumers pick the
overlay that matches the channels available in their cluster.

Overlays that target channels published by the OpenShift 5.0.3 indexes were
verified against `oc get packagemanifest` on that cluster (Kubernetes 1.36.6).
The catalog keeps the overlays for older OpenShift 4.x channels, which resolve
only against the catalog sources that still publish them.

## Usage

Apply an overlay directly:

```bash
oc apply -k openshift-gitops-operator/overlays/latest
```

Reference it from a GitOps repository and pin a release tag:

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization

resources:
  - github.com/daytwo-internal/gitops-catalog/openshift-gitops-operator/overlays/latest?ref=v1.0.0
```

Consumers pin a tag. Referencing `main` sends every catalog change straight to
the clusters, so live Applications never point at a branch. To pick up a new
catalog revision, bump the tag in the consumer repository.

## Versioning

- Tags use semver: `vMAJOR.MINOR.PATCH`.
- The repository owner creates the tag after the change is merged to `main`,
  never from an unmerged branch.
- `v1.0.0` is the first tag of the OpenShift 5 catalog.
- A tag is immutable. Any later change gets a new tag.

## Structure

```
operator-name/
├── base/              # Base Kustomize configuration
│   ├── kustomization.yaml
│   ├── namespace.yaml
│   ├── operatorgroup.yaml
│   └── subscription.yaml
├── overlays/          # One directory per release channel
│   └── <channel>/
│       └── kustomization.yaml
└── README.md          # Operator-specific notes
```

Not every base has all four files. Some operators only need the Subscription;
others add a namespace, an OperatorGroup or an operator CR. The base channel is
usually `PATCH-ME`. NFS Provisioner ships `alpha` and OpenShift Virtualization
ships `stable`. An overlay replaces the channel, plus any other field that is
specific to that channel, such as `startingCSV` or an operator CR. Do not apply
a base directly.

## Operators

Channels checked on OpenShift 5.0.3. A channel marked `default` is the default
channel reported by the package manifest. The source column names the
CatalogSource that the overlay renders. Some packages live only in the
`redhat-operators` (5.0 index) or `redhat-operators-420` (4.20 index) catalog
source, so the same package can expose different channels per source.
`redhat-operators-420` is the DayTwo auxiliary CatalogSource; a consumer
cluster needs that source before it uses an overlay that pins it.

| Operator | Directory | Overlays (channel) | Source on OCP 5.0.3 |
|---|---|---|---|
| 3scale | `3scale` | `threescale-2.13`, `threescale-2.15`, `threescale-2.16`, `threescale-mas` | `2.13` and `mas` in `redhat-operators`; `2.16` in `redhat-operators-420`; `2.15` not published |
| Advanced Cluster Management | `advanced-cluster-management` | `release-2.14`, `release-2.15`, `release-2.16`, `release-2.17`, `release-5.0` (default), `stable-5.0` | `2.14` and `2.16` in `redhat-operators-420`; `2.17`, `5.0` and `stable-5.0` in `redhat-operators`; `2.15` not in the 5.0 index |
| CloudNativePG | `cloudnative-pg` | `candidate`, `stable-v1` (default) | `certified-operators` |
| Cluster Observability | `cluster-observability-operator` | `stable` (default) | `redhat-operators` |
| Keycloak (community) | `keycloak-operator` | `alpha`, `candidate`, `fast` (default) | `community-operators`; do not deploy |
| Loki | `loki-operator` | `stable-6.3`, `stable-6.4`, `stable-6.5`, `stable-6.6`, `stable-6.7` (default) | `6.3` and `6.6` in `redhat-operators-420`; `6.7` in `redhat-operators`; `6.4` and `6.5` not in the 5.0 index |
| LVM Storage | `lvm-storage-operator` | `stable-4.19`, `stable-4.20`, `stable-4.21`, `stable-4.22`, `stable-5.0` (default) | `4.19` and `4.20` only in `redhat-operators-420`; `4.21` not published; `4.22` and `5.0` in `redhat-operators` |
| NFS Provisioner | `nfs-provisioner-operator` | `v0.0.8`, `v0.0.9` (`alpha` channel) | `community-operators`; `startingCSV` pins each build |
| NMState | `nmstate-operator` | `stable` (default) | `redhat-operators` |
| cert-manager Operator for OpenShift | `openshift-cert-manager-operator` | `stable-v1` (default), `stable-v1.18`, `stable-v1.19`, `stable-v1.20`, `stable-v1.21` | `1.18` and `1.19` in `redhat-operators-420`; `1.20`, `1.21` and `stable-v1` in `redhat-operators` |
| OpenShift Data Foundation | `openshift-data-foundation` | `stable-4.19`, `stable-4.20`, `stable-4.22`, `stable-5.0` (default) | `4.19` in `redhat-operators-420`; `4.20` not in the 5.0 index; `4.22` and `5.0` in `redhat-operators` |
| OpenShift Dev Spaces | `openshift-devspaces` | `stable` (default) | `redhat-operators` |
| External Secrets Operator | `openshift-external-secrets-operator` | `tech-preview-v0.1`, `stable-v1.0`, `stable-v1.1`, `stable-v1.2`, `stable-v1.3`, `stable-v1` (default) | `1.0` and `1.1` in `redhat-operators-420`; `1.2`, `1.3` and `stable-v1` in `redhat-operators`; `tech-preview-v0.1` not published |
| OpenShift GitOps | `openshift-gitops-operator` | `gitops-1.7`, `gitops-1.8`, `gitops-1.9`, `gitops-1.22`, `latest` (default) | `redhat-operators` |
| OpenShift Logging | `openshift-logging` | `stable`, `stable-6.3`, `stable-6.4`, `stable-6.5`, `stable-6.6`, `stable-6.7` (default) | `6.3` to `6.6` in `redhat-operators-420`; `6.7` in `redhat-operators`; `stable` not published |
| OpenShift Pipelines | `openshift-pipelines-operator` | `pipelines-1.21`, `pipelines-1.22`, `pipelines-1.23`, `pipelines-1.24`, `latest` (default) | `1.21` to `1.23` in `redhat-operators-420`; `1.24` and `latest` in `redhat-operators` |
| OpenShift Virtualization | `openshift-virtualization` | `v4.19`, `v4.20`, `v4.21`, `v4.22` (`stable` channel in base) | `redhat-operators`; each overlay pins `startingCSV` |
| Red Hat Build of Keycloak | `redhat-keycloak-operator` | `stable-v26`, `stable-v26.0`, `stable-v26.2`, `stable-v26.4`, `stable-v26.6` (default) | `redhat-operators-420` only; `stable-v26` is a legacy alias in that source |

Overlays marked as legacy keep a channel that older catalogs published and
that older clusters still use. Do not remove them; pick the overlay that
matches the catalog sources available in the target cluster.

The following overlays are legacy and do not resolve against the OCP 5.0
indexes: `3scale/2.15`, ACM `release-2.15`, Loki `stable-6.4` and
`stable-6.5`, LVM `stable-4.19`, `stable-4.20` and `stable-4.21`, ODF
`stable-4.20`, ESO `tech-preview-v0.1`, Logging `stable` and RHBK
`stable-v26`. Keep them for 4.x consumers.

`keycloak-operator` is the community operator. DayTwo does not deploy it: use
`redhat-keycloak-operator` (RHBK, images from `registry.redhat.io/rhbk/`) on
every cluster. `stable-v26.6` is the current RHBK overlay; `stable-v26` is a
legacy alias for the same CSV.

## Source matrix

These overlays declare `spec.source` explicitly. The 21 Red Hat overlays need
the 4.20 index; the 2 Keycloak community overlays use the community catalog.
CSV is the channel head reported by the PackageManifest on OCP 5.0.3.

| Overlay | Package | Source | Channel | CSV |
|---|---|---|---|---|
| `3scale/overlays/threescale-2.16` | `3scale-operator` | `redhat-operators-420` | `threescale-2.16` | `3scale-operator.v0.13.4` |
| `advanced-cluster-management/overlays/release-2.14` | `advanced-cluster-management` | `redhat-operators-420` | `release-2.14` | `advanced-cluster-management.v2.14.7` |
| `advanced-cluster-management/overlays/release-2.16` | `advanced-cluster-management` | `redhat-operators-420` | `release-2.16` | `advanced-cluster-management.v2.16.7` |
| `loki-operator/overlays/stable-6.3` | `loki-operator` | `redhat-operators-420` | `stable-6.3` | `loki-operator.v6.3.4` |
| `loki-operator/overlays/stable-6.6` | `loki-operator` | `redhat-operators-420` | `stable-6.6` | `loki-operator.v6.6.2` |
| `openshift-cert-manager-operator/overlays/stable-v1.18` | `openshift-cert-manager-operator` | `redhat-operators-420` | `stable-v1.18` | `cert-manager-operator.v1.18.2` |
| `openshift-cert-manager-operator/overlays/stable-v1.19` | `openshift-cert-manager-operator` | `redhat-operators-420` | `stable-v1.19` | `cert-manager-operator.v1.19.2` |
| `openshift-data-foundation/overlays/stable-4.19` | `odf-operator` | `redhat-operators-420` | `stable-4.19` | `odf-operator.v4.19.28-rhodf` |
| `openshift-external-secrets-operator/overlays/stable-v1.0` | `openshift-external-secrets-operator` | `redhat-operators-420` | `stable-v1.0` | `external-secrets-operator.v1.0.1` |
| `openshift-external-secrets-operator/overlays/stable-v1.1` | `openshift-external-secrets-operator` | `redhat-operators-420` | `stable-v1.1` | `openshift-external-secrets-operator.v1.1.1` |
| `openshift-logging/overlays/stable-6.3` | `cluster-logging` | `redhat-operators-420` | `stable-6.3` | `cluster-logging.v6.3.4` |
| `openshift-logging/overlays/stable-6.4` | `cluster-logging` | `redhat-operators-420` | `stable-6.4` | `cluster-logging.v6.4.7` |
| `openshift-logging/overlays/stable-6.5` | `cluster-logging` | `redhat-operators-420` | `stable-6.5` | `cluster-logging.v6.5.4` |
| `openshift-logging/overlays/stable-6.6` | `cluster-logging` | `redhat-operators-420` | `stable-6.6` | `cluster-logging.v6.6.2` |
| `openshift-pipelines-operator/overlays/pipelines-1.21` | `openshift-pipelines-operator-rh` | `redhat-operators-420` | `pipelines-1.21` | `openshift-pipelines-operator-rh.v1.21.3` |
| `openshift-pipelines-operator/overlays/pipelines-1.22` | `openshift-pipelines-operator-rh` | `redhat-operators-420` | `pipelines-1.22` | `openshift-pipelines-operator-rh.v1.22.7` |
| `openshift-pipelines-operator/overlays/pipelines-1.23` | `openshift-pipelines-operator-rh` | `redhat-operators-420` | `pipelines-1.23` | `openshift-pipelines-operator-rh.v1.23.5` |
| `redhat-keycloak-operator/overlays/stable-v26.0` | `rhbk-operator` | `redhat-operators-420` | `stable-v26.0` | `rhbk-operator.v26.0.17-opr.1` |
| `redhat-keycloak-operator/overlays/stable-v26.2` | `rhbk-operator` | `redhat-operators-420` | `stable-v26.2` | `rhbk-operator.v26.2.16-opr.1` |
| `redhat-keycloak-operator/overlays/stable-v26.4` | `rhbk-operator` | `redhat-operators-420` | `stable-v26.4` | `rhbk-operator.v26.4.18-opr.2` |
| `redhat-keycloak-operator/overlays/stable-v26.6` | `rhbk-operator` | `redhat-operators-420` | `stable-v26.6` | `rhbk-operator.v26.6.9-opr.2` |
| `keycloak-operator/overlays/alpha` | `keycloak-operator` | `community-operators` | `alpha` | `keycloak-operator.v19.0.3` |
| `keycloak-operator/overlays/candidate` | `keycloak-operator` | `community-operators` | `candidate` | `keycloak-operator.v20.0.0-alpha.7` |

## OKD only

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

Run the local validator. It renders every overlay with `oc kustomize` and
checks each Subscription package, source and channel against the
PackageManifests of the cluster in `KUBECONFIG`:

```bash
scripts/validate-overlays.sh
```

It requires `oc`, `yq` and `jq`. Overlays kept for 4.x report `LEGACY` and do
not fail the run; pass `--strict` to fail on them too. The script reads
`openshift-marketplace` by default; set `MARKETPLACE_NS` for another namespace.

Server-side dry run against a cluster, for the overlays whose CRDs already
exist there:

```bash
oc apply --dry-run=server -k openshift-gitops-operator/overlays/gitops-1.22
```

Never apply a base. Never commit a rendered channel value into a base.

## Contributing

Follow the existing layout: one directory per channel, a patch that replaces
`/spec/channel` on the Subscription, and no local changes in the consumer.
When a channel lives in a different catalog source, patch `/spec/source` in
the overlay and add the row to the source matrix. Open a pull request and let
the repository owner merge and tag.
