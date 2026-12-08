# cert-manager Operator for OpenShift

Install cert-manager Operator for OpenShift.

Do not use the base directory directly: patch the channel based on the version
of OpenShift you use, or the version of the operator you want.

The current *overlays* available are for the following channels:

* [stable-v1](overlays/stable-v1) (default channel on OCP 5.0.3)
* [stable-v1.18](overlays/stable-v1.18)
* [stable-v1.19](overlays/stable-v1.19)
* [stable-v1.20](overlays/stable-v1.20)
* [stable-v1.21](overlays/stable-v1.21)
