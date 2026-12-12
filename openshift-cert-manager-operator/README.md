# cert-manager Operator for OpenShift

Install cert-manager Operator for OpenShift.

Do not use the base directory directly: patch the channel based on the version
of OpenShift you use, or the version of the operator you want.

On OCP 5.0.3, `stable-v1.20`, `stable-v1.21` and `stable-v1` resolve from
`redhat-operators`. `stable-v1.18` and `stable-v1.19` may resolve only from an
older or auxiliary catalog. The plain paths keep the base source for
compatibility; a consumer that has another source patches `spec.source` and
`spec.sourceNamespace` in its own overlay.

On a cluster where cert-manager is already installed, applying an overlay that
carries a different `OperatorGroup` name creates a second `OperatorGroup` in
`cert-manager-operator` and OLM stops resolving the package. The base uses
`cert-manager-operator-og` with `spec.targetNamespaces: [cert-manager-operator]`,
the name the OpenShift console creates. If your cluster has another name, patch
`/metadata/name` in your own overlay.

The current *overlays* available are for the following channels:

* [stable-v1](overlays/stable-v1) (default channel on OCP 5.0.3)
* [stable-v1.18](overlays/stable-v1.18)
* [stable-v1.19](overlays/stable-v1.19)
* [stable-v1.20](overlays/stable-v1.20)
* [stable-v1.21](overlays/stable-v1.21)
