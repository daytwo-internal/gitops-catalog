# Keycloak Operator (community)

Community Keycloak Operator from OperatorHub (`operatorhubio-catalog`). This is
not Red Hat Build of Keycloak and it is not used by DayTwo.

Use [`redhat-keycloak-operator`](../redhat-keycloak-operator) instead. DayTwo
deploys RHBK only (`rhbk-operator`, images from `registry.redhat.io/rhbk/`).
Both operators use the `keycloak` namespace, so do not install them together.

The current *overlays* available are for the following channels:

* [fast](overlays/fast)
