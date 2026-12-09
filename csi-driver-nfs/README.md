# NFS CSI Driver

This deploys the [NFS CSI driver](https://github.com/kubernetes-csi/csi-driver-nfs) for Kubernetes, which allows Kubernetes to access NFS servers on Linux nodes. This driver supports dynamic provisioning of Persistent Volumes via Persistent Volume Claims by creating new subdirectories under an NFS server.

The component is a plain manifest set, not an operator Subscription. Apply the
overlay directly, or pin a catalog commit SHA (or a tag once one is published)
from a GitOps repository:

```bash
oc apply -k csi-driver-nfs/overlays/4.12.0
```

The `examples/` directory has a StorageClass, PVC and Pod to verify the driver.
