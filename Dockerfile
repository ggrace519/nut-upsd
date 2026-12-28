# Network UPS Tools (driver + upsd) from Alpine's package.
# Generic: no configuration or secrets are baked in. Mount a NUT config directory at /config
# (read-only); the entrypoint copies it to /etc/nut with ownership NUT can read.
FROM alpine:3.25@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e

# Alpine 3.25 ships NUT 2.8.5. NUT 2.8.3 was the first release with EcoFlow River 3 Plus /
# Delta 3 Plus support (usbhid-ups, USB ID 3746:ffff).
# Packages are deliberately unpinned: the base image is digest-pinned, and within the 3.25
# branch an unpinned add is what picks up Alpine's security fixes on rebuild. The add leaves
# packages already in the base (busybox, apk-tools, openssl) as they are, so upgrade them first.
# hadolint ignore=DL3018
RUN apk upgrade --no-cache \
 && apk add --no-cache nut tini \
 && rm -f /etc/nut/*

COPY --chmod=0755 entrypoint.sh /usr/local/bin/nut-entrypoint
COPY --chmod=0755 healthcheck.sh /usr/local/bin/nut-healthcheck

ARG VERSION=dev
LABEL org.opencontainers.image.title="nut-upsd" \
      org.opencontainers.image.description="Network UPS Tools driver + upsd on Alpine" \
      org.opencontainers.image.source="https://github.com/ggrace519/nut-upsd" \
      org.opencontainers.image.version="${VERSION}" \
      org.opencontainers.image.base.name="docker.io/library/alpine:3.25"

EXPOSE 3493
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
  CMD ["/usr/local/bin/nut-healthcheck"]

# tini -g forwards signals to the whole process group, so docker stop reaches the drivers
# and upsd directly.
ENTRYPOINT ["/sbin/tini", "-g", "--", "/usr/local/bin/nut-entrypoint"]
