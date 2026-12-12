# PostgreSQL

A single `StatefulSet` with one `Service`, ready to point at a PostgreSQL image
from Red Hat. It is a plain workload, not an operator.

Do not apply `base` directly: the image is `PATCH-ME`. Each overlay replaces it
with the `rhel9/postgresql-<major>` image:

```bash
oc apply -k postgresql/overlays/16
```

The `9.9` tag is the current build of that image stream. It moves when Red Hat
rebuilds the image; if you need a fixed build, replace it with the digest of the
image you tested.

## Required Secret

The workload reads four keys from a `Secret` named `postgresql` in the same
namespace. Nothing in this component creates it. Create it out of band, or
reconcile it with an `ExternalSecret`:

| Key | Meaning |
|---|---|
| `POSTGRESQL_DATABASE` | database created on first start |
| `POSTGRESQL_USER` | application user |
| `POSTGRESQL_PASSWORD` | password of the application user |
| `POSTGRESQL_ADMIN_PASSWORD` | password of the `postgres` superuser |

Until the Secret exists the pod stays in `CreateContainerConfigError`.

The `StatefulSet` requests 1Gi of storage and leaves `storageClassName` unset, so
it takes the default class of the cluster. It sets resource requests and limits
and drops all capabilities; the Red Hat image runs with the UID that OpenShift
assigns to the namespace.
