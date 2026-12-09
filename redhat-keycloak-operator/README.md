# Red Hat Build of Keycloak Operator

Installs the Red Hat Build of Keycloak (RHBK) Operator, package
`rhbk-operator`, images from `registry.redhat.io/rhbk/`.

Do not use the `base` directory directly, as you will need to patch the
`channel` based on the version of OpenShift you are using, or the version of
the operator you want to use.

The current *overlays* available are for the following channels:

* [stable-v26.6-daytwo](overlays/stable-v26.6-daytwo) (current on OCP 5.0.3, RHBK 26.6)
* [stable-v26.6](overlays/stable-v26.6) (compatibility path, inherits `redhat-operators`)
* [stable-v26.4-daytwo](overlays/stable-v26.4-daytwo) · [stable-v26.4](overlays/stable-v26.4)
* [stable-v26.2-daytwo](overlays/stable-v26.2-daytwo) · [stable-v26.2](overlays/stable-v26.2)
* [stable-v26.0-daytwo](overlays/stable-v26.0-daytwo) · [stable-v26.0](overlays/stable-v26.0)
* [stable-v26](overlays/stable-v26) (legacy alias, same CSV as stable-v26.6; inherits `redhat-operators`)

On OCP 5.0.3 the package is published in the `redhat-operators-420` catalog,
not in `redhat-operators`. Use the `-daytwo` overlays on clusters that have
that auxiliary source; they set `spec.source` and `spec.sourceNamespace`
explicitly. The plain `stable-v26.0` to `stable-v26.6` paths inherit
`redhat-operators` for compatibility with older catalogs and report `LEGACY`
on OCP 5.0.3. `stable-v26` is the alias DayTwo currently consumes through a
consumer patch that sets `redhat-operators-420`.

The `stable-v26.6-daytwo` channel resolves to
`rhbk-operator.v26.6.9-opr.2`.

Use this operator, not [`keycloak-operator`](../keycloak-operator), which is
the community operator.
