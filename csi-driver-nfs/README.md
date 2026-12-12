# NFS CSI Driver

This deploys the [NFS CSI driver](https://github.com/kubernetes-csi/csi-driver-nfs) for Kubernetes, which allows Kubernetes to access NFS servers on Linux nodes. This driver supports dynamic provisioning of Persistent Volumes via Persistent Volume Claims by creating new subdirectories under an NFS server.

The component is a plain manifest set, not an operator Subscription. Apply the
overlay directly, or pin a catalog commit SHA (or a tag once one is published)
from a GitOps repository:

```bash
oc apply -k csi-driver-nfs/overlays/4.12.0
```

The `examples/` directory has a StorageClass, PVC and Pod to verify the driver.

The overlay pulls four manifests from `kubernetes-csi/csi-driver-nfs`, pinned by
the commit of the `v4.12.0` tag. Pinning this catalog does not pin that
repository: bump the four hashes here to move to another build.

The base ships a dedicated `SecurityContextConstraints` (`csi-nfs-driver`) with
only the volumes, capabilities and `hostNetwork` the driver needs, instead of
granting the built-in `privileged` SCC. The upstream node plugin still requests
`privileged: true` because it uses bidirectional mount propagation, which
Kubernetes only allows for privileged containers. Anyone who can create a pod in
the `csi-driver-nfs` namespace with `csi-nfs-node-sa` or `csi-nfs-controller-sa`
inherits those permissions.
