# cert-manager Operator for OpenShift

Install cert-manager Operator for OpenShift.

Do not use the base directory directly: patch the channel based on the version
of OpenShift you use, or the version of the operator you want.

On OCP 5.0.3, `stable-v1.20`, `stable-v1.21` and `stable-v1` resolve from
`redhat-operators`. `stable-v1.18` and `stable-v1.19` resolve only from the
DayTwo auxiliary `redhat-operators-420` source, so use their `-daytwo`
overlays on clusters that have that source. The plain paths keep the base
`redhat-operators` source for compatibility and report `LEGACY` on OCP 5.0.3.

The current *overlays* available are for the following channels:

* [stable-v1](overlays/stable-v1) (default channel on OCP 5.0.3)
* [stable-v1.18-daytwo](overlays/stable-v1.18-daytwo) · [stable-v1.18](overlays/stable-v1.18)
* [stable-v1.19-daytwo](overlays/stable-v1.19-daytwo) · [stable-v1.19](overlays/stable-v1.19)
* [stable-v1.20](overlays/stable-v1.20)
* [stable-v1.21](overlays/stable-v1.21)
