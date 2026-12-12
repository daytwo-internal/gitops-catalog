#!/bin/bash
set -euo pipefail

# Restores the key from a local backup. It deletes the live keys, so it requires typed confirmation.
if [ -z "${BACKUP:-}" ]; then
  shopt -s nullglob
  candidates=("$HOME"/.bitnami/sealed-secrets-secret*.yaml)
  shopt -u nullglob
  if [ "${#candidates[@]}" -eq 0 ]; then
    echo "No backup found under $HOME/.bitnami. Run get-sealed-secret-key.sh first."
    exit 1
  fi
  # Timestamped names sort by date, so the last one is always the newest backup.
  BACKUP=$(printf '%s\n' "${candidates[@]}" | sort | tail -n 1)
fi

if [ ! -f "$BACKUP" ]; then
  echo "Missing backup: $BACKUP. Run get-sealed-secret-key.sh first."
  exit 1
fi

echo "Validating the backup against the API server before touching the cluster"
# AlreadyExists only means the key is already live; any other error aborts before the delete.
if ! dry_run=$(oc create --dry-run=server -f "$BACKUP" -n sealed-secrets 2>&1); then
  case "$dry_run" in
    *AlreadyExists*)
      printf '%s\n' "$dry_run" >&2
      ;;
    *)
      printf '%s\n' "$dry_run" >&2
      echo "Invalid backup: $BACKUP. Nothing was deleted."
      exit 1
      ;;
  esac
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
