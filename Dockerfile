# Caddy with the dynv6 DNS provider (ACME DNS-01 for *.dynv6.net names).
#
# Both FROM lines are pinned by tag and digest and updated together by Dependabot.
# The builder compiles the Caddy version it ships (its CADDY_VERSION), cross-compiled
# for the target platform, so no emulation is needed. The build checks that the
# binary and the runtime image are the same Caddy version.
FROM --platform=$BUILDPLATFORM caddy:2.11.9-builder@sha256:cda07fe9d82728c7ac44d844306d435e98131423dc7b114f05a8a8ecfff94707 AS builder

ARG TARGETOS TARGETARCH TARGETVARIANT
# caddy-dns/dynv6 has no releases, so it's pinned to a commit. Update it by hand (see README).
ARG DYNV6_MODULE=github.com/caddy-dns/dynv6@71fad600afb29911aa04cbfd99f7d5d878c3bc48

RUN GOOS="$TARGETOS" GOARCH="$TARGETARCH" GOARM="${TARGETVARIANT#v}" \
    xcaddy build --with "$DYNV6_MODULE" --output /usr/bin/caddy

FROM caddy:2.11.9@sha256:ba5419d52b77fc3e52d78418342ed27f009d9d36dbae790d12a5dfbbde1b4ab7

COPY --from=builder /usr/bin/caddy /usr/bin/caddy
