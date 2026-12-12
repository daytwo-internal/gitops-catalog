# OSToy

A simple Node.js application that deploys to OpenShift. It is used to help explore the functionality of Kubernetes.

Based on [OSToy](https://github.com/openshift-cs/ostoy).

The `default` overlay pulls the workload manifest from `daytwolabs/ostoy` at a
fixed commit. Pinning this catalog does not pin that repository: bump the hash in
the overlay to take another build. The overlay sets `namespace: ostoy` so the
remote objects land next to the `Namespace` the base creates, including when the
consumer applies it with `oc apply -k`.
