# Keycloak Operator (community)

Community Keycloak Operator from OperatorHub (`community-operators`). This is
not Red Hat Build of Keycloak and DayTwo does not deploy it.

Use [`redhat-keycloak-operator`](../redhat-keycloak-operator) instead. DayTwo
deploys RHBK only (`rhbk-operator`, images from `registry.redhat.io/rhbk/`).
Both operators use the `keycloak` namespace, so do not install them together.

The current *overlays* available are for the following channels:

* [alpha](overlays/alpha)
* [candidate](overlays/candidate)
* [fast](overlays/fast) (default)
