#!/bin/sh

set -eux

# Push to the INTERNAL harbor-core name only — same Harbor backend the pods use.
# harbor.gladiators.dev is Cloudflare-proxied and Cloudflare 413s large layer
# PUTs, so a public push is both impossible and unnecessary; apol pulls the same
# image as harbor.gladiators.dev/library/dnstt. arm64 only: buildkitd reports
# only its own node's platforms and the builder is pinned to arm64. estargz +
# force-compression are required (stargz lazy pull).
TAG=${TAG:-0.1.0}
time docker buildx build --platform linux/arm64 --push \
  --progress=plain \
  --builder k8s-buildkit \
  --output type=image,push=true,oci-mediatypes=true,compression=estargz,force-compression=true \
  --cache-to type=registry,ref=harbor-core.db.svc.cluster.local/library/dnstt:buildcache,mode=min \
  --cache-from type=registry,ref=harbor-core.db.svc.cluster.local/library/dnstt:buildcache \
  -t harbor-core.db.svc.cluster.local/library/dnstt:"$TAG" "$(dirname "$0")"
