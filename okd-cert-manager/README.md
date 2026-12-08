# OKD cert-manager

OKD only. This component installs the `cert-manager-operator` package from the
`okderators` catalog source, which does not exist on OpenShift. For OpenShift,
use `openshift-cert-manager-operator` instead.

The current *overlay* is:

* [alpha](overlays/alpha)
