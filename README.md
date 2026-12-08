# GitOps Catalog

Curated Kustomize bases and overlays for the OpenShift operators that Argo CD
installs in DayTwo clusters. Each operator ships a base with a `PATCH-ME`
channel placeholder and one overlay per release channel. Consumers pick the
overlay that matches the channels available in their cluster.

All overlays were verified against `oc get packagemanifest` on
OpenShift 5.0.3 (Kubernetes 1.36.6). The catalog also keeps the overlays for
older OpenShift 4.x channels.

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

The base channel is always `PATCH-ME`. An overlay replaces it, plus any other
field that is specific to that channel, such as `startingCSV` or an operator
CR. Do not apply a base directly.

## Operators

Channels checked on OpenShift 5.0.3. A channel marked `default` is the default
channel reported by the package manifest. Some packages live only in the
`redhat-operators` (5.0 index) or `redhat-operators-420` (4.20 index) catalog
source, so the same package can expose different channels per source.

| Operator | Directory | Overlays (channel) | Verified on OCP 5.0.3 |
|---|---|---|---|
| 3scale | `3scale` | `threescale-2.13`, `threescale-2.15`, `threescale-2.16`, `threescale-mas` | `threescale-2.13` default in `redhat-operators`, `threescale-2.16` default in `redhat-operators-420`; `threescale-2.15` is a legacy channel |
| Advanced Cluster Management | `advanced-cluster-management` | `release-2.14`, `release-2.15`, `release-2.16`, `release-2.17`, `release-5.0` (default), `stable-5.0` | 2.14 to 2.17 in `redhat-operators-420`, 5.0 in `redhat-operators` |
| CloudNativePG | `cloudnative-pg` | `candidate`, `stable-v1` (default) | `certified-operators` |
| Cluster Observability | `cluster-observability-operator` | `stable` (default) | `redhat-operators` and `redhat-operators-420` |
| Keycloak (community) | `keycloak-operator` | `alpha`, `candidate`, `fast` (default) | `community-operators` |
| Loki | `loki-operator` | `stable-6.3`, `stable-6.4`, `stable-6.5`, `stable-6.6`, `stable-6.7` (default) | 6.3 to 6.6 in `redhat-operators-420`, 6.7 in `redhat-operators` |
| LVM Storage | `lvm-storage-operator` | `stable-4.19`, `stable-4.20`, `stable-4.21`, `stable-4.22`, `stable-5.0` (default) | 4.19 and 4.20 in `redhat-operators-420`, 4.22 and 5.0 in `redhat-operators`; `stable-4.21` is a legacy channel |
| NFS Provisioner | `nfs-provisioner-operator` | `v0.0.8`, `v0.0.9` (`alpha` channel) | `community-operators` |
| NMState | `nmstate-operator` | `stable` (default) | `redhat-operators` and `redhat-operators-420` |
| cert-manager Operator for OpenShift | `openshift-cert-manager-operator` | `stable-v1` (default), `stable-v1.18`, `stable-v1.19`, `stable-v1.20`, `stable-v1.21` | `redhat-operators` and `redhat-operators-420` |
| OpenShift Data Foundation | `openshift-data-foundation` | `stable-4.19`, `stable-4.20`, `stable-4.22`, `stable-5.0` (default) | 4.19 and 4.20 in `redhat-operators-420`, 4.22 and 5.0 in `redhat-operators` |
| OpenShift Dev Spaces | `openshift-devspaces` | `stable` (default) | `redhat-operators` and `redhat-operators-420` |
| External Secrets Operator | `openshift-external-secrets-operator` | `tech-preview-v0.1`, `stable-v1.0`, `stable-v1.1`, `stable-v1.2`, `stable-v1.3`, `stable-v1` (default) | `redhat-operators` and `redhat-operators-420`; `tech-preview-v0.1` is a legacy channel |
| OpenShift GitOps | `openshift-gitops-operator` | `gitops-1.7`, `gitops-1.8`, `gitops-1.9`, `gitops-1.22`, `latest` (default) | `redhat-operators` and `redhat-operators-420` |
| OpenShift Logging | `openshift-logging` | `stable`, `stable-6.3`, `stable-6.4`, `stable-6.5`, `stable-6.6`, `stable-6.7` (default) | 6.3 to 6.6 in `redhat-operators-420`, 6.7 in `redhat-operators`; `stable` is a legacy channel |
| OpenShift Pipelines | `openshift-pipelines-operator` | `pipelines-1.21`, `pipelines-1.22`, `pipelines-1.23`, `pipelines-1.24`, `latest` (default) | 1.21 to 1.24 in `redhat-operators-420`, 1.24 and `latest` in `redhat-operators` |
| OpenShift Virtualization | `openshift-virtualization` | `v4.19`, `v4.20`, `v4.21`, `v4.22` (`stable` channel in base) | `redhat-operators` and `redhat-operators-420` |
| Red Hat Build of Keycloak | `redhat-keycloak-operator` | `stable-v26`, `stable-v26.0`, `stable-v26.2`, `stable-v26.4`, `stable-v26.6` (default) | `redhat-operators-420` only; the package is not in the 5.0 index |

Overlays marked as legacy keep a channel that older catalogs published and
that older clusters still use. Do not remove them; pick the overlay that
matches the catalog sources available in the target cluster.

`keycloak-operator` is the community operator. DayTwo does not deploy it: use
`redhat-keycloak-operator` (RHBK, images from `registry.redhat.io/rhbk/`) on
every cluster. `stable-v26.6` is the current RHBK overlay; `stable-v26` is a
legacy alias for the same CSV.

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

Render every overlay before pushing:

```bash
for d in */*/overlays/*; do oc kustomize "$d" >/dev/null || echo "FAIL $d"; done
```

Server-side dry run against a cluster, for the overlays whose CRDs already
exist there:

```bash
oc apply --dry-run=server -k openshift-gitops-operator/overlays/gitops-1.22
```

Never apply a base. Never commit a rendered channel value into a base.

## Contributing

Follow the existing layout: one directory per channel, a patch that replaces
`/spec/channel` on the Subscription, and no local changes in the consumer.
Open a pull request and let the repository owner merge and tag.
