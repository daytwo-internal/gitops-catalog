#!/bin/bash
set -euo pipefail

# The directory and files are private to the user: this key decrypts every SealedSecret.
umask 077
KEY_DIR=${KEY_DIR:-$HOME/.bitnami}
mkdir -p "$KEY_DIR"
chmod 700 "$KEY_DIR"

# Every run writes a dated backup, so an older key is never lost.
KEY_FILE=${KEY_FILE:-$KEY_DIR/sealed-secrets-secret-$(date -u +%Y%m%dT%H%M%SZ).yaml}
if [ -e "$KEY_FILE" ]; then
  echo "Refusing to overwrite the existing backup: $KEY_FILE. Set KEY_FILE to another path." >&2
  exit 1
fi

echo "Getting the active Sealed Secrets key from the cluster into $KEY_FILE"

COUNT=$(oc get secret -l sealedsecrets.bitnami.com/sealed-secrets-key=active -n sealed-secrets -o name | wc -l)
if [ "$COUNT" -ne 1 ]; then
  echo "Expected exactly one active key, found $COUNT. Exit"
  exit 1
fi

# Write to a temporary file so a failed oc call leaves no empty backup behind.
PART="$KEY_FILE.part"
trap 'rm -f "$PART"' EXIT
oc get secret -l sealedsecrets.bitnami.com/sealed-secrets-key=active -n sealed-secrets -o yaml > "$PART"
mv "$PART" "$KEY_FILE"
trap - EXIT
chmod 600 "$KEY_FILE"

oc -n sealed-secrets \
  get secret \
  -l sealedsecrets.bitnami.com/sealed-secrets-key=active \
  -o jsonpath='{.items[0].data.tls\.crt}' | base64 --decode > "$KEY_DIR/publickey.pem"
chmod 644 "$KEY_DIR/publickey.pem"

echo "Private key backup: $KEY_FILE (0600). Move it to encrypted storage and delete it from this host."
