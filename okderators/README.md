# OKDerators

OKD only. This is the [OKDerators](https://github.com/okd-project/okderators-catalog-index)
catalog, a curated selection of operators for OKD. It does not apply to
OpenShift.

The base pulls `hack/catalog-source.yaml` from the `release-4.19` branch of the
upstream repository, pinned by commit. Pinning this catalog does not pin that
repository: bump the hash in the base to take another catalog source. Each
overlay then replaces the catalog image for its OKD release.

The current *overlays* select the catalog image for the OKD release:

* [4.15](overlays/4.15)
* [4.18](overlays/4.18)
* [4.19](overlays/4.19)
