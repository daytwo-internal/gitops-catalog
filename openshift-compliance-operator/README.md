# OpenShift Compliance Operator

Installs the [OpenShift Compliance Operator](https://docs.redhat.com/en/documentation/openshift_container_platform/latest/html/security_and_compliance/compliance-operator),
which scans cluster and node configuration against security benchmarks such as
CIS and DISA STIG, reports the findings and can generate or apply remediations.

The `stable` channel tracks the latest operator release. Check the current CSV
with `oc get packagemanifest compliance-operator -n openshift-marketplace`.

Do not use the `base` directory directly: it keeps `channel: PATCH-ME`. Apply an
overlay instead.

The current *overlays* available are for the following channels:

* [stable](overlays/stable) (latest release, default channel of the package)

## Prerequisites

- `cluster-admin` privileges.
- A default `StorageClass` for the raw scan results. The operator creates a PVC
  per scan by default.
- All cluster nodes on the same OpenShift release. Mixed node versions are not
  supported.
- If the scheduler uses a global `defaultNodeSelector`, annotate the namespace
  with `openshift.io/node-selector: ""` so the operator pods can schedule.

## Install

```bash
oc apply -k openshift-compliance-operator/overlays/stable
```

The overlay creates the `openshift-compliance` namespace, the OperatorGroup and
the Subscription to the `compliance-operator` package from
`redhat-operators`/`openshift-marketplace`.

Verify that the CSV succeeded and the operator pods are running:

```bash
oc get csv -n openshift-compliance
oc get deploy -n openshift-compliance
```

## Configure

The operator ships two `ScanSetting` objects in `openshift-compliance`:
`default` and `default-auto-apply`. A `ScanSettingBinding` links one of them to
one or more profiles and creates the `ComplianceSuite` that runs the scans.

List the available profiles and their descriptions:

```bash
oc get profiles -n openshift-compliance
oc get profile ocp4-cis -n openshift-compliance -o yaml
```

### Run the CIS benchmark

Apply the example that scans the platform and the nodes with `ocp4-cis` and
`ocp4-cis-node`:

```bash
oc apply -f openshift-compliance-operator/examples/cis-scansettingbinding.yaml
```

The binding creates the `cis-compliance` suite. Follow its progress:

```bash
oc get compliancesuites -n openshift-compliance -w
oc get compliancescans -n openshift-compliance
oc get compliancecheckresults -n openshift-compliance
```

### Schedule a nightly scan

`examples/nightly-scan.yaml` defines a `nightly` ScanSetting with a cron
schedule and a binding that uses it:

```bash
oc apply -f openshift-compliance-operator/examples/nightly-scan.yaml
```

Adjust `schedule`, `rawResultStorage.size` and `rawResultStorage.rotation` to
match your retention requirements. `ScanSetting` keeps these fields at the top
level, not under `spec`. Leave `autoApplyRemediations` as `false` until the
remediations have been reviewed.

### Tailor a profile

`examples/tailored-profile.yaml` extends `ocp4-cis` and disables one rule with a
documented rationale. Apply it together with the binding that references it:

```bash
oc apply -f openshift-compliance-operator/examples/tailored-profile.yaml
oc apply -f openshift-compliance-operator/examples/tailored-scansettingbinding.yaml
```

Use `spec.disableRules`, `spec.enableRules`, `spec.manualRules` and
`spec.setValues` to change the profile. `spec.extends` must reference an
existing `Profile`; list the profile names with
`oc get profiles -n openshift-compliance` and inspect the rules and variables of
one profile with `oc get rules` and `oc get variables` in the same namespace
before using them. The TailoredProfile is `READY` when its status reports a
generated profile ID.

### Review and apply remediations

```bash
oc get complianceremediations -n openshift-compliance
```

Remediations are applied automatically when the ScanSetting sets
`autoApplyRemediations: true`. Otherwise, review and apply them one by one:

```bash
oc patch complianceremediation/<name> -n openshift-compliance \
  --type merge -p '{"spec":{"apply":true}}'
```

## Results

The operator stores raw results in PVCs and exposes the parsed findings as
`ComplianceCheckResult` objects in `openshift-compliance`:

```bash
oc get compliancecheckresults -n openshift-compliance \
  -l compliance.openshift.io/suite=cis-compliance
oc get compliancecheckresults -n openshift-compliance \
  -l 'compliance.openshift.io/check-status=FAIL'
```

Use the `compliance.openshift.io/scan-name` and
`compliance.openshift.io/suite` labels to select the results of one scan. The
`openshift-compliance` namespace is labeled for cluster monitoring, so the
operator metrics are scraped by the in-cluster Prometheus.

## Use from Argo CD

Pin an immutable revision, for example a commit SHA or a released tag:

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization

resources:
  - github.com/your-org/gitops-catalog/openshift-compliance-operator/overlays/stable?ref=<commit-sha>
```

Do not reference `main` from a live Application. The raw scan results and the
scan objects are cluster state, not catalog content: keep the overlays in Git
and create the `ScanSettingBinding`/`TailoredProfile` resources from the
consumer repository.

## Layout

```
openshift-compliance-operator/
├── base/
│   ├── kustomization.yaml
│   ├── namespace.yaml
│   ├── operatorgroup.yaml
│   └── subscription.yaml
├── overlays/
│   └── stable/
│       └── kustomization.yaml
├── examples/
│   ├── cis-scansettingbinding.yaml
│   ├── nightly-scan.yaml
│   ├── tailored-profile.yaml
│   └── tailored-scansettingbinding.yaml
└── README.md
```
