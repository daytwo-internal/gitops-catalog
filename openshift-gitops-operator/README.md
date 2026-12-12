# OpenShift GitOps Operator

Installs the OpenShift GitOps Operator.

Do not use the `base` directory directly: patch the `channel` based on the
OpenShift version and the operator version you want.

All overlays resolve from `redhat-operators`. On OCP 5.0.3, `latest` and
`gitops-1.22` currently point to `openshift-gitops-operator.v1.22.6`.

Neither the base nor the overlays grant `cluster-admin` to the Argo CD
application controller. If you need it, for a demo or a lab only, add
[`components/application-controller-cluster-admin`](components/application-controller-cluster-admin)
to your own overlay.

The current *overlays* available are for the following channels:

* [latest](overlays/latest) (default channel on OCP 5.0.3)
* [gitops-1.22](overlays/gitops-1.22)
* [gitops-1.9](overlays/gitops-1.9)
* [gitops-1.8](overlays/gitops-1.8)
* [gitops-1.7](overlays/gitops-1.7)
