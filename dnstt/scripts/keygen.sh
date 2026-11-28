#!/usr/bin/env bash
# Mint the Noise keypair dnstt-server needs and print the public key for the SlipNet profile.
# Re-running rotates the key: existing client profiles stop working until updated.
set -euo pipefail

export KUBECONFIG="${KUBECONFIG:-$HOME/.kube/hungary}"
NS="${NAMESPACE:-default}"
IMAGE="${IMAGE:-harbor.gladiators.dev/library/dnstt:0.1.0}"
NODE="${NODE:-apol}"
RELEASE="${RELEASE:-dnstt}"

keys=$(kubectl run "dnstt-keygen-$$" --rm -i --restart=Never --image="$IMAGE" \
  --overrides="{\"spec\":{\"nodeName\":\"${NODE}\",\"containers\":[{\"name\":\"dnstt-keygen\",\"image\":\"${IMAGE}\",\"command\":[\"/bin/sh\",\"-c\",\"dnstt-server -gen-key -privkey-file /tmp/k -pubkey-file /tmp/p && cat /tmp/k /tmp/p\"],\"stdin\":true}]}}")

mapfile -t hex < <(printf '%s\n' "$keys" | grep -oE '\b[0-9a-f]{64}\b')
priv=${hex[0]:-}; pub=${hex[1]:-}
[[ -n "$priv" && -n "$pub" ]] || { echo "keygen produced no keys" >&2; exit 1; }

kubectl -n "$NS" create secret generic dnstt-keys \
  --from-literal=privkey="$priv" --dry-run=client -o yaml | kubectl apply -f -
kubectl -n "$NS" rollout restart "deploy/$RELEASE"

echo
echo "SlipNet profile -> DNSTT -> Public Key:"
echo "  $pub"
