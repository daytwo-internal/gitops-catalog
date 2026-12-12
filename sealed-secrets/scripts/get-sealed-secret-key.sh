#!/bin/bash
set -euo pipefail

# The directory and files are private to the user: this key decrypts every SealedSecret.
KEY_DIR=${KEY_DIR:-$HOME/.bitnami}
mkdir -p "$KEY_DIR"
chmod 700 "$KEY_DIR"

echo "Getting the active Sealed Secrets key from the cluster into $KEY_DIR"

COUNT=$(oc get secret -l sealedsecrets.bitnami.com/sealed-secrets-key=active -n sealed-secrets -o name | wc -l)
if [ "$COUNT" -ne 1 ]; then
  echo "Expected exactly one active key, found $COUNT. Exit"
  exit 1
fi

umask 077
oc get secret -l sealedsecrets.bitnami.com/sealed-secrets-key=active -n sealed-secrets -o yaml > "$KEY_DIR/sealed-secrets-secret.yaml"
chmod 600 "$KEY_DIR/sealed-secrets-secret.yaml"

oc -n sealed-secrets \
  get secret \
  -l sealedsecrets.bitnami.com/sealed-secrets-key=active \
  -o jsonpath='{.items[0].data.tls\.crt}' | base64 --decode > "$KEY_DIR/publickey.pem"
chmod 644 "$KEY_DIR/publickey.pem"

echo "Private key backup: $KEY_DIR/sealed-secrets-secret.yaml (0600). Move it to encrypted storage and delete it from this host."
