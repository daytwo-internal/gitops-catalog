#!/bin/bash
set -euo pipefail

# Restores the key from a local backup. It deletes the live keys, so it requires typed confirmation.
BACKUP=${BACKUP:-$HOME/.bitnami/sealed-secrets-secret.yaml}

if [ ! -f "$BACKUP" ]; then
  echo "Missing backup: $BACKUP. Run get-sealed-secret-key.sh first."
  exit 1
fi

echo "Keys that will be deleted in namespace sealed-secrets:"
oc get secret -n sealed-secrets -l sealedsecrets.bitnami.com/sealed-secrets-key

echo
echo "Every SealedSecret that was sealed with another key stops decrypting after this."
read -r -p "Type REPLACE to continue: " answer
if [ "$answer" != "REPLACE" ]; then
  echo "Aborted"
  exit 1
fi

oc delete secret -n sealed-secrets -l sealedsecrets.bitnami.com/sealed-secrets-key
echo "Creating keys from $BACKUP"
oc create -f "$BACKUP" -n sealed-secrets
echo "Restarting the Sealed Secrets controller"
oc delete pod -l name=sealed-secrets-controller -n sealed-secrets
