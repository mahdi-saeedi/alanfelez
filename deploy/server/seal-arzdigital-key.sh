#!/usr/bin/env bash
# Seal the ArzDigital API key (secret alanfelez-arzdigital) for the PRODUCTION cluster without the key ever appearing
# in a chat, a file or the shell history. The owner runs it on their own machine:
#
#   bash deploy/server/seal-arzdigital-key.sh
#
# It asks for the key (typing is hidden), sends it over SSH to the production server's kubeseal (which only encrypts; it
# changes nothing there) and writes the encrypted result to
# deploy/environments/production/secrets/alanfelez-arzdigital.sealed.yaml. It must be sealed on production: each cluster
# makes its own new sealing key every 30 days, so since 2026-11-11 production can't decrypt what staging seals. Only production gets it: the key is tied to
# the production server's IPs, and without the secret the dollar-rate job simply stays off (staging).
set -euo pipefail

SERVER="${SERVER:-root@185.226.116.217}"
SSH_KEY="${SSH_KEY:-$HOME/.ssh/alanfelez_arvan_ed25519}"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"

read -rsp "ArzDigital API key: " key; echo
[ -n "$key" ] || { echo "The key is needed." >&2; exit 1; }

sealed="$(printf 'apiVersion: v1\nkind: Secret\nmetadata:\n  name: alanfelez-arzdigital\n  namespace: alanfelez\ntype: Opaque\ndata:\n  API_KEY: %s\n' \
    "$(printf %s "$key" | base64 | tr -d '\n')" \
  | ssh -i "$SSH_KEY" -o IdentitiesOnly=yes "$SERVER" \
      'KUBECONFIG=/etc/rancher/k3s/k3s.yaml kubeseal --controller-namespace kube-system -o yaml')"
unset key

grep -q 'kind: SealedSecret' <<< "$sealed" || { echo "Sealing failed." >&2; exit 1; }
ssh -i "$SSH_KEY" -o IdentitiesOnly=yes "$SERVER" \
  'KUBECONFIG=/etc/rancher/k3s/k3s.yaml kubeseal --controller-namespace kube-system --validate' <<< "$sealed" \
  || { echo "The server can't decrypt the result; nothing written." >&2; exit 1; }
printf '%s\n' "$sealed" > "$ROOT/deploy/environments/production/secrets/alanfelez-arzdigital.sealed.yaml"
echo "Done: alanfelez-arzdigital.sealed.yaml written for production (encrypted, safe to commit)."
