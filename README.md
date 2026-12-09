# GitOps Catalog

> **Audience:** DayTwo platform engineers and consumers of
> `github.com/daytwo-internal/gitops-catalog`.
> **Last reviewed:** 2026-12-09.

Curated Kustomize bases and overlays for the OpenShift operators that Argo CD
installs in DayTwo clusters. Most operators ship a base with a `PATCH-ME`
channel placeholder and one overlay per release channel. Consumers pick the
overlay that matches the channels and catalog sources available in their
cluster.

Overlays that target channels published by the OpenShift 5.0.3 indexes were
verified against `oc get packagemanifest` on that cluster (Kubernetes 1.36.6).
The catalog keeps the overlays for older OpenShift 4.x channels, which resolve
only against the catalog sources that still publish them.

## Usage and versioning

Apply an overlay directly:

```bash
oc apply -k openshift-gitops-operator/overlays/latest
```

Reference it from a GitOps repository and pin an immutable revision. No tags
have been published yet, so the `?ref=v1.0.0` examples from earlier drafts do
not resolve. Pin a commit SHA that you tested:

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization

resources:
  - github.com/daytwo-internal/gitops-catalog/openshift-gitops-operator/overlays/latest?ref=8616bff6d8d4f729fdc1f7af467d3ae222eb3f2c
```

The SHA above was verified on `main` when this document was reviewed. Replace
it with the revision you tested. Do not reference `main` from a live
Application: it sends every catalog change straight to the clusters. Once the
repository owner publishes the first semver tag, pin the tag instead.

- Tags use semver: `vMAJOR.MINOR.PATCH`.
- No tags exist today. The owner creates the first tag after the OpenShift 5
  catalog is merged to `main`, never from an unmerged branch.
- Until then, a full commit SHA is the only immutable pin.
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
│   ├── <channel>/           # Inherits the base catalog source
│   └── <channel>-daytwo/    # Explicit DayTwo catalog source
└── README.md                # Operator-specific notes
```

Not every base has all four files. Some operators only need the Subscription;
others add a namespace, an OperatorGroup or an operator CR. The base channel is
usually `PATCH-ME`. NFS Provisioner ships `alpha` and OpenShift Virtualization
ships `stable`. An overlay replaces the channel, plus any other field that is
specific to that channel, such as `startingCSV` or an operator CR. Do not apply
a base directly.

The plain `<channel>` path keeps the base source, usually
`redhat-operators`/`openshift-marketplace`. For the Keycloak community
operator it keeps `operatorhubio-catalog`/`olm`. The `<channel>-daytwo` path
patches the channel and the DayTwo catalog source explicitly, so it does not
depend on the base source.

## Operators

Channels checked on OpenShift 5.0.3. A channel marked `default` is the default
channel reported by the package manifest. A channel marked `+daytwo` also has a
`<channel>-daytwo` overlay for the DayTwo auxiliary catalog source.

| Operator | Directory | Channels and overlays |
|---|---|---|
| 3scale | `3scale` | `threescale-2.13`, `threescale-2.15` (legacy), `threescale-2.16` (+daytwo), `threescale-mas` |
| Advanced Cluster Management | `advanced-cluster-management` | `release-2.14` (+daytwo), `release-2.15` (legacy), `release-2.16` (+daytwo), `release-2.17`, `release-5.0` (default), `stable-5.0` |
| CloudNativePG | `cloudnative-pg` | `candidate`, `stable-v1` (default) |
| Cluster Observability | `cluster-observability-operator` | `stable` (default) |
| Keycloak (community) | `keycloak-operator` | `alpha`, `candidate`, `fast` (default); each has a `-daytwo` variant. Do not deploy. |
| Loki | `loki-operator` | `stable-6.3` (+daytwo), `stable-6.4` (legacy), `stable-6.5` (legacy), `stable-6.6` (+daytwo), `stable-6.7` (default) |
| LVM Storage | `lvm-storage-operator` | `stable-4.19` (legacy), `stable-4.20` (legacy), `stable-4.21` (legacy), `stable-4.22`, `stable-5.0` (default) |
| NFS Provisioner | `nfs-provisioner-operator` | `v0.0.8`, `v0.0.9` (`alpha` channel); `startingCSV` pins each build |
| NMState | `nmstate-operator` | `stable` (default) |
| cert-manager Operator for OpenShift | `openshift-cert-manager-operator` | `stable-v1` (default), `stable-v1.18` (+daytwo), `stable-v1.19` (+daytwo), `stable-v1.20`, `stable-v1.21` |
| OpenShift Data Foundation | `openshift-data-foundation` | `stable-4.19` (+daytwo), `stable-4.20` (legacy), `stable-4.22`, `stable-5.0` (default) |
| OpenShift Dev Spaces | `openshift-devspaces` | `stable` (default) |
| External Secrets Operator | `openshift-external-secrets-operator` | `tech-preview-v0.1` (legacy), `stable-v1.0` (+daytwo), `stable-v1.1` (+daytwo), `stable-v1.2`, `stable-v1.3`, `stable-v1` (default) |
| OpenShift GitOps | `openshift-gitops-operator` | `gitops-1.7`, `gitops-1.8`, `gitops-1.9`, `gitops-1.22`, `latest` (default) |
| OpenShift Logging | `openshift-logging` | `stable` (legacy), `stable-6.3` (+daytwo), `stable-6.4` (+daytwo), `stable-6.5` (+daytwo), `stable-6.6` (+daytwo), `stable-6.7` (default) |
| OpenShift Pipelines | `openshift-pipelines-operator` | `pipelines-1.21` (+daytwo), `pipelines-1.22` (+daytwo), `pipelines-1.23` (+daytwo), `pipelines-1.24`, `latest` (default) |
| OpenShift Virtualization | `openshift-virtualization` | `v4.19`, `v4.20`, `v4.21`, `v4.22` (`stable` channel in base); each overlay pins `startingCSV` |
| Red Hat Build of Keycloak | `redhat-keycloak-operator` | `stable-v26` (legacy alias), `stable-v26.0` (+daytwo), `stable-v26.2` (+daytwo), `stable-v26.4` (+daytwo), `stable-v26.6` (+daytwo, current) |

## Catalog source compatibility

`redhat-operators-420` is the DayTwo auxiliary CatalogSource built from the
4.20 index. A cluster needs that source before it can use a `-daytwo` overlay
that pins it. Consumers without the auxiliary source use the plain path, which
inherits `redhat-operators` or, for the Keycloak community operator,
`operatorhubio-catalog` in the `olm` namespace.

This split keeps the old paths compatible: the catalog does not retarget an
existing path to a new source. When a channel is not in the standard 5.0
index, the plain path reports `LEGACY` on OCP 5.0.3 and the `-daytwo` variant is
the one that resolves there.

| Compatibility path (base source) | DayTwo path (explicit source) | Package | Channel | CSV on DayTwo |
|---|---|---|---|---|
| `3scale/overlays/threescale-2.16` | `3scale/overlays/threescale-2.16-daytwo` | `3scale-operator` | `threescale-2.16` | `3scale-operator.v0.13.4` |
| `advanced-cluster-management/overlays/release-2.14` | `advanced-cluster-management/overlays/release-2.14-daytwo` | `advanced-cluster-management` | `release-2.14` | `advanced-cluster-management.v2.14.7` |
| `advanced-cluster-management/overlays/release-2.16` | `advanced-cluster-management/overlays/release-2.16-daytwo` | `advanced-cluster-management` | `release-2.16` | `advanced-cluster-management.v2.16.7` |
| `loki-operator/overlays/stable-6.3` | `loki-operator/overlays/stable-6.3-daytwo` | `loki-operator` | `stable-6.3` | `loki-operator.v6.3.4` |
| `loki-operator/overlays/stable-6.6` | `loki-operator/overlays/stable-6.6-daytwo` | `loki-operator` | `stable-6.6` | `loki-operator.v6.6.3` |
| `openshift-cert-manager-operator/overlays/stable-v1.18` | `openshift-cert-manager-operator/overlays/stable-v1.18-daytwo` | `openshift-cert-manager-operator` | `stable-v1.18` | `cert-manager-operator.v1.18.2` |
| `openshift-cert-manager-operator/overlays/stable-v1.19` | `openshift-cert-manager-operator/overlays/stable-v1.19-daytwo` | `openshift-cert-manager-operator` | `stable-v1.19` | `cert-manager-operator.v1.19.2` |
| `openshift-data-foundation/overlays/stable-4.19` | `openshift-data-foundation/overlays/stable-4.19-daytwo` | `odf-operator` | `stable-4.19` | `odf-operator.v4.19.28-rhodf` |
| `openshift-external-secrets-operator/overlays/stable-v1.0` | `openshift-external-secrets-operator/overlays/stable-v1.0-daytwo` | `openshift-external-secrets-operator` | `stable-v1.0` | `external-secrets-operator.v1.0.1` |
| `openshift-external-secrets-operator/overlays/stable-v1.1` | `openshift-external-secrets-operator/overlays/stable-v1.1-daytwo` | `openshift-external-secrets-operator` | `stable-v1.1` | `openshift-external-secrets-operator.v1.1.1` |
| `openshift-logging/overlays/stable-6.3` | `openshift-logging/overlays/stable-6.3-daytwo` | `cluster-logging` | `stable-6.3` | `cluster-logging.v6.3.4` |
| `openshift-logging/overlays/stable-6.4` | `openshift-logging/overlays/stable-6.4-daytwo` | `cluster-logging` | `stable-6.4` | `cluster-logging.v6.4.7` |
| `openshift-logging/overlays/stable-6.5` | `openshift-logging/overlays/stable-6.5-daytwo` | `cluster-logging` | `stable-6.5` | `cluster-logging.v6.5.4` |
| `openshift-logging/overlays/stable-6.6` | `openshift-logging/overlays/stable-6.6-daytwo` | `cluster-logging` | `stable-6.6` | `cluster-logging.v6.6.3` |
| `openshift-pipelines-operator/overlays/pipelines-1.21` | `openshift-pipelines-operator/overlays/pipelines-1.21-daytwo` | `openshift-pipelines-operator-rh` | `pipelines-1.21` | `openshift-pipelines-operator-rh.v1.21.3` |
| `openshift-pipelines-operator/overlays/pipelines-1.22` | `openshift-pipelines-operator/overlays/pipelines-1.22-daytwo` | `openshift-pipelines-operator-rh` | `pipelines-1.22` | `openshift-pipelines-operator-rh.v1.22.7` |
| `openshift-pipelines-operator/overlays/pipelines-1.23` | `openshift-pipelines-operator/overlays/pipelines-1.23-daytwo` | `openshift-pipelines-operator-rh` | `pipelines-1.23` | `openshift-pipelines-operator-rh.v1.23.5` |
| `redhat-keycloak-operator/overlays/stable-v26.0` | `redhat-keycloak-operator/overlays/stable-v26.0-daytwo` | `rhbk-operator` | `stable-v26.0` | `rhbk-operator.v26.0.17-opr.1` |
| `redhat-keycloak-operator/overlays/stable-v26.2` | `redhat-keycloak-operator/overlays/stable-v26.2-daytwo` | `rhbk-operator` | `stable-v26.2` | `rhbk-operator.v26.2.16-opr.1` |
| `redhat-keycloak-operator/overlays/stable-v26.4` | `redhat-keycloak-operator/overlays/stable-v26.4-daytwo` | `rhbk-operator` | `stable-v26.4` | `rhbk-operator.v26.4.18-opr.2` |
| `redhat-keycloak-operator/overlays/stable-v26.6` | `redhat-keycloak-operator/overlays/stable-v26.6-daytwo` | `rhbk-operator` | `stable-v26.6` | `rhbk-operator.v26.6.9-opr.2` |
| `keycloak-operator/overlays/alpha` | `keycloak-operator/overlays/alpha-daytwo` | `keycloak-operator` | `alpha` | `keycloak-operator.v19.0.3` |
| `keycloak-operator/overlays/candidate` | `keycloak-operator/overlays/candidate-daytwo` | `keycloak-operator` | `candidate` | `keycloak-operator.v20.0.0-alpha.7` |
| `keycloak-operator/overlays/fast` | `keycloak-operator/overlays/fast-daytwo` | `keycloak-operator` | `fast` | `keycloak-operator.v26.8.2` |

## Legacy and OKD only

Legacy overlays keep channels that older catalogs published and that older
clusters still use. Do not remove them. The pre-existing legacy set is 3scale
`2.15`, ACM `release-2.15`, Loki `stable-6.4` and `stable-6.5`, LVM
`stable-4.19`, `stable-4.20` and `stable-4.21`, ODF `stable-4.20`, ESO
`tech-preview-v0.1`, Logging `stable` and RHBK `stable-v26`. On OCP 5.0.3 the
validator also reports the plain half of every split path as `LEGACY`; that is
the compatibility half, not a broken DayTwo path.

`keycloak-operator` is the community operator and DayTwo does not deploy it.
Use `redhat-keycloak-operator` (RHBK, images from
`registry.redhat.io/rhbk/`) on every cluster. In this catalog `stable-v26`
inherits `redhat-operators`; DayTwo currently consumes it through a consumer
patch that sets `redhat-operators-420`, and this catalog provides
`stable-v26.6-daytwo` for the current RHBK build.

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
checks each Subscription against the PackageManifests of the cluster in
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
`LEGACY` when they do not resolve in this cluster and do not fail the run;
pass `--strict` to fail on them too. The script reads `openshift-marketplace`
by default; set `MARKETPLACE_NS` for another namespace. On
`openshift.daytwo.cloud` on 2026-12-09 the run reports `62 ok, 38 legacy,
4 skipped, 0 failed`; the four skips are the OKD-only overlays.

Server-side dry run against a cluster, for the overlays whose CRDs already
exist there:

```bash
oc apply --dry-run=server -k openshift-gitops-operator/overlays/gitops-1.22
```

Never apply a base. Never commit a rendered channel value into a base.

## Contributing

Follow the existing layout: one directory per channel, a patch that replaces
`/spec/channel` on the Subscription, and no local changes in the consumer.
When a channel lives in a different catalog source, add a new `-daytwo` path
that patches `/spec/source` and `/spec/sourceNamespace`; keep the plain path on
the base source. Do not retarget an existing overlay path that consumers may
already use. Add the row to the compatibility table and to the validator's
compatibility list. Open a pull request and let the repository owner merge and
tag.
