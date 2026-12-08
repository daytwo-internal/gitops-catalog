# Red Hat Build of Keycloak Operator

Installs the Red Hat Build of Keycloak (RHBK) Operator, package
`rhbk-operator`, images from `registry.redhat.io/rhbk/`.

Do not use the `base` directory directly, as you will need to patch the `channel` based on the version of OpenShift you are using, or the version of the operator you want to use.

The current *overlays* available are for the following channels:

* [stable-v26.6](overlays/stable-v26.6) (current on OCP 5.0.3, RHBK 26.6)
* [stable-v26.4](overlays/stable-v26.4)
* [stable-v26.2](overlays/stable-v26.2)
* [stable-v26.0](overlays/stable-v26.0)
* [stable-v26](overlays/stable-v26) (legacy alias, same CSV as stable-v26.6)

On OCP 5.0.3 the package is published in the `redhat-operators-420` catalog,
not in `redhat-operators`. Consumers that use that compatibility catalog must
override `spec.source`. The live DayTwo subscription runs
`rhbk-operator.v26.6.9-opr.2` on `stable-v26.6`.

Use this operator, not [`keycloak-operator`](../keycloak-operator), which is
the community operator.
