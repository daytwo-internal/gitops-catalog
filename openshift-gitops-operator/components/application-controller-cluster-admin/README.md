# application-controller-cluster-admin

Grants `cluster-admin` to the `openshift-gitops` application controller.

The operator already ships a role for the controller with wide permissions over
namespaces, RBAC, `config.openshift.io`, `operator.openshift.io` and
`machineconfiguration.openshift.io`. This component closes the remaining gap
for demos, labs and sandboxes. Do not use it on production clusters: anyone who
can push to a repository that Argo CD reconciles gets the same power as an
administrator.

Use it deliberately, in your own overlay:

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization

resources:
  - github.com/your-org/gitops-catalog/openshift-gitops-operator/overlays/latest?ref=<sha>

components:
  - github.com/your-org/gitops-catalog/openshift-gitops-operator/components/application-controller-cluster-admin?ref=<sha>
```

The binding only covers the default `openshift-gitops` instance. A cluster-scoped
`ArgoCD` in another namespace needs its own subject.
