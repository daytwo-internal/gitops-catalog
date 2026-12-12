# OpenShift Data Foundation

Installs the ODF operator. The `StorageCluster` is not part of this component:
the consumer owns it because its topology and capacity are cluster specific.

Do not use `base` directly: patch the channel.

On a cluster where ODF is already installed, applying an overlay that carries a
different `OperatorGroup` name creates a second `OperatorGroup` in
`openshift-storage` and OLM stops resolving the package. The base uses
`openshift-storage-operatorgroup`, the name the OpenShift console creates. If
your cluster has another name, patch `/metadata/name` in your own overlay.

The current *overlays* available are for the following channels:

* [stable-5.0](overlays/stable-5.0) (default channel on OCP 5.0.3)
* [stable-4.22](overlays/stable-4.22)
* [stable-4.20](overlays/stable-4.20) (legacy)
* [stable-4.19](overlays/stable-4.19) (legacy)
