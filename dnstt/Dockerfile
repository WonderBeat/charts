# dnstt-server (pinned upstream binary) + Dante SOCKS5, for linux/arm64.
FROM debian:bookworm-slim

# Pin the exact release binary from dnstt.network; checksum makes a bad fetch fail the build.
ARG DNSTT_SHA256=72a71d83356bab8388b25bb80b5fe3c1eb3c70115e77f9050cead0aaa1daccc2
ARG DNSTT_URL=https://dnstt.network/dnstt-server-linux-arm64

RUN apt-get update \
 && apt-get install -y --no-install-recommends dante-server ca-certificates \
 && rm -rf /var/lib/apt/lists/*

ADD --checksum=sha256:${DNSTT_SHA256} ${DNSTT_URL} /usr/local/bin/dnstt-server
RUN chmod 755 /usr/local/bin/dnstt-server \
 && /usr/local/bin/dnstt-server -h >/dev/null 2>&1 || true \
 && /usr/sbin/danted -v

ENTRYPOINT ["/bin/sh", "-c"]
