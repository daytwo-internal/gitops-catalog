# OSToy

A simple Node.js application that deploys to OpenShift. It is used to help explore the functionality of Kubernetes.

Based on [OSToy](https://github.com/openshift-cs/ostoy).

The `default` overlay pulls the workload manifest from the `main` branch of
`daytwolabs/ostoy`. Pinning the catalog tag does not pin that upstream
manifest.
