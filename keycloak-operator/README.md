# Keycloak Operator (community)

Community Keycloak Operator from OperatorHub. This is not Red Hat Build of
Keycloak.

The base keeps the original `operatorhubio-catalog` source in the `olm`
namespace. The overlays inherit that source. If your cluster publishes the
operator in another source, patch `spec.source` and `spec.sourceNamespace` in
your own overlay.

Use [`redhat-keycloak-operator`](../redhat-keycloak-operator) when you need Red
Hat Build of Keycloak. Both operators use the `keycloak` namespace, so do not
install them together.

The current *overlays* available are for the following channels:

* [alpha](overlays/alpha)
* [candidate](overlays/candidate)
* [fast](overlays/fast) (default)
