# Keycloak Operator (community)

Community Keycloak Operator from OperatorHub. This is not Red Hat Build of
Keycloak and DayTwo does not deploy it.

The base keeps the original `operatorhubio-catalog` source in the `olm`
namespace. The plain overlays inherit that source. The `-daytwo` overlays are
autonomous variants that pin `community-operators` in `openshift-marketplace`,
the source available on DayTwo clusters.

Use [`redhat-keycloak-operator`](../redhat-keycloak-operator) instead. DayTwo
deploys RHBK only (`rhbk-operator`, images from `registry.redhat.io/rhbk/`).
Both operators use the `keycloak` namespace, so do not install them together.

The current *overlays* available are for the following channels:

* [alpha](overlays/alpha) · [alpha-daytwo](overlays/alpha-daytwo)
* [candidate](overlays/candidate) · [candidate-daytwo](overlays/candidate-daytwo)
* [fast](overlays/fast) (default) · [fast-daytwo](overlays/fast-daytwo)
