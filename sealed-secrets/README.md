# Sealed Secrets

Installs the [Sealed Secrets](https://github.com/bitnami-labs/sealed-secrets)
controller. The `SealedSecret` objects stay in the consumer repository and are
decrypted by this controller with the private key it keeps in the cluster.

Do not use `base` directly: it only creates the namespace. The `0.40.0` overlay
adds the upstream `controller.yaml` and removes the UID and `fsGroup` that
OpenShift assigns from the namespace range. `runAsNonRoot` and the
`RuntimeDefault` seccomp profile from upstream are kept.

The default key is created by the controller on first start. Back it up only if
you need to restore it after a lost cluster, and treat the backup as the most
sensitive secret you own: it decrypts every `SealedSecret` of every cluster that
shares that key. The scripts under `scripts/` dump the key to `~/.bitnami` with
`0600` permissions and ask for explicit confirmation before deleting keys.
Read them before running them.

The current *overlays* available are for the following channel:

* [0.40.0](overlays/0.40.0)
