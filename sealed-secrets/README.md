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
shares that key. The scripts under `scripts/` write a dated backup under
`~/.bitnami` with `0600` permissions, never overwrite an earlier backup, and
validate the file against the API server before deleting keys. They ask for
explicit confirmation before the delete. Read them before running them.

To rotate the key, move the `sealedsecrets.bitnami.com/sealed-secrets-key=active`
label to `=compromised` on the old Secret, restart the controller so it creates
a new active key, re-seal every `SealedSecret` with the new public key, and
delete the old Secret only after they all decrypt. Deleting the only active key
before re-sealing makes every `SealedSecret` unrecoverable.

The current *overlays* available are for the following channel:

* [0.40.0](overlays/0.40.0)
