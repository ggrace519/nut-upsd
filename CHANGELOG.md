# Changelog

## [Unreleased]

## [1.3.5] - 2026-12-28

NUT 2.8.5 (Alpine package `nut-2.8.5-r1`), Alpine 3.25.

### Fixed
- The image build now upgrades the packages that come with the Alpine base image, not only the
  ones it adds. They stayed at the base image's versions until Alpine republished it, so the
  weekly outdated-packages check kept failing after a new release. This brings in BusyBox
  1.38.0-r13, which fixes CVE-2026-124747 and CVE-2026-38755, and apk-tools 3.0.15.

## [1.3.4] - 2026-12-22

### Dependencies
- Bump alpine from `6944791` to `deacde4` (b07e3ef)

## [1.3.3] - 2026-12-13

NUT 2.8.5 (Alpine package `nut-2.8.5-r1`), Alpine 3.25.

### Changed
- Base image Alpine 3.24 → 3.25 (#32), which moves NUT from 2.8.3 to 2.8.5. EcoFlow River 3
  Plus / Delta 3 Plus support is unchanged. Upstream fixes that matter here: USB drivers no
  longer truncate strings read from the device (a 2.8.3 regression), `usbhid-ups` skips a
  report that fails with a transient `LIBUSB_ERROR_IO` instead of reconnecting, and drivers
  now report `CHRG`/`DISCHRG` from `battery.charge` when the device doesn't say. The
  `base.name` label, README and Dockerfile comments follow the new base.

### Dependencies
- Bump alpine from 3.24 to 3.25 (e481e66)

## [1.3.2] - 2026-11-16

NUT 2.8.3 (Alpine package `nut-2.8.3-r5`), Alpine 3.24. Patch release: the changelog roll-up
now arrives as a pull request; the image sources are unchanged.

### Changed
- The changelog roll-up is a pull request now, not a commit pushed straight to `develop` (the shared `ggrace519/.github` workflows, v2.0.0). After CI passes on `develop`, a `chore(release): roll changelog into X.Y.Z` pull request opens; merging it is the decision to release, and the promotion pull request opens once it is merged. Both pull requests are opened by a GitHub App, so their checks run without an "Approve and run" click. The image and its contents are unchanged.

## [1.3.1] - 2026-11-14

NUT 2.8.3 (Alpine package `nut-2.8.3-r5`), Alpine 3.24. Patch release: the changelog now rolls
itself before each promotion; the image sources are unchanged.

### Changed
- Releases no longer need a hand-written version heading. After CI passes on `develop`, the promotion workflow rolls `[Unreleased]` into the next version and commits it to `develop` (the shared `ggrace519/.github` `version` workflow, v1.2.0), so the promotion pull request is ready to release when it opens. The image and its contents are unchanged.

## [1.3.0] - 2026-11-12
NUT 2.8.3 (Alpine package `nut-2.8.3-r5`), Alpine 3.24. Minor release: the image is published
for linux/arm64 as well as linux/amd64; the image contents are unchanged.

### Added
- **arm64 images.** Each release is now one multi-platform image for `linux/amd64` and
  `linux/arm64`, so the same tag and digest run on 64-bit Raspberry Pi OS and other arm64
  hosts; Docker pulls the matching platform. Until now only amd64 was published, so an arm64
  host couldn't run the image at all. CI builds and runs the smoke test on a native arm64
  runner as well as amd64, and the release builds arm64 under QEMU from the same sources.
  Nothing changes for amd64 hosts except the digest, which now names the multi-platform index.

## [1.2.1] - 2026-11-08
NUT 2.8.3 (Alpine package `nut-2.8.3-r5`), Alpine 3.24. Same image sources as 1.2.0. **Never
released:** it reached `main` in the same promotion as 1.3.0, which the release workflow tagged
and published instead, so there is no `v1.2.1` tag, GitHub release or image.

### Changed
- **Releases are automated.** Merging the promotion PR into `main` tags `vX.Y.Z` and publishes
  the GitHub release from the top dated section of this changelog (the shared `ggrace519/.github`
  release workflow), then builds, smoke-tests and pushes the image to GHCR. Tags are no longer
  pushed by hand. On the promotion PR the same workflow runs as a dry run, so a promotion whose
  `[Unreleased]` entries are not rolled into a new version fails before it can merge.
- The promotion workflow is pinned to `ggrace519/.github` v1.1.0.

## [1.2.0] - 2026-11-03
NUT 2.8.3 (Alpine package `nut-2.8.3-r5`), Alpine 3.24. Minor release: a driver exiting no longer
exits the container (see Changed).

### Changed
- **A driver exiting no longer exits the container** (it used to, by design). If you relied on
  the container stopping or restarting as your signal that a UPS failed, watch the healthcheck
  (unhealthy while any UPS reports no status) or the UPS's status from `upsd` instead. Only
  `upsd` exiting still exits the container (exit 1).

### Fixed
- One UPS driver that can't start no longer takes every UPS offline (#11). All drivers ran
  under a single `upsdrvctl -F`, and the container exited when any one of them did. So with
  two or more UPSes, a UPS whose device was missing at start (unplugged, or USB passthrough
  not back after a host reboot) put the container in a restart loop that served none of
  them. A monitor-only UPS could black out the one a shutdown depends on. Each driver now
  runs in its own loop and is restarted with backoff (5 s doubling to 60 s, reset after a
  minute of running). The container exits only when `upsd` does. A down UPS is still visible:
  `upsd` reports it as not connected or stale, and the healthcheck stays unhealthy until it
  recovers. A `ups.conf` with no UPS now exits 64 at start, like missing config. The smoke
  test covers a restarted driver, a driver that can't start (and recovers when its device
  appears), and `upsd` exiting.
- The image's `org.opencontainers.image.base.name` label said `alpine:3.23`, and so did the
  README, Dockerfile comments and CI messages, but since 1.1.1 the image is built on Alpine
  3.24 (Dependabot moved only the `FROM` line, #4). Anything reading the label, such as an
  SBOM or provenance tool, was told the wrong base. CI now fails when the `FROM` tag and the
  label disagree.

## [1.1.1] - 2026-11-01
NUT 2.8.3 (Alpine package `nut-2.8.3-r5`), Alpine 3.24. The release that 1.1.0 should have been.

### Added
- `NUT_DEVICE_GID`: the numeric ID of the host group that owns the UPS's USB device node. The
  drivers run as `nut`, and a default host node (`root:root 0664`) can't be opened read-write,
  so a real USB UPS failed with `libusb1: Could not open any HID devices: insufficient
  permissions on everything` and the container restarted in a loop. With a host udev rule
  giving the device to a group, and that group's ID in `NUT_DEVICE_GID`, the entrypoint adds
  `nut` to a matching group before the drivers drop privileges (NUT keeps supplementary groups
  via `initgroups()`). An ID that already exists in the image is reused; a non-numeric value
  exits 64. The smoke test checks the running driver's groups in `/proc`, including after a
  restart.

### Changed
- Base image Alpine 3.23 → 3.24 (#4). NUT stays at 2.8.3 (package `-r4` → `-r5`), so driver
  support is unchanged; the smoke test passes on it.

### Fixed
- Releases: the release workflow now refuses a tag whose commit has no `## [X.Y.Z] - <date>`
  heading in `CHANGELOG.md`. `v1.1.0` was tagged on `main` before the promotion PR merged; the
  "tag is on main" check passed for that old commit, and `:1.1.0` published 1.0.0's code. The
  new check fails for exactly that case and passes for every real release.

## [1.1.0] - 2026-11-01
**Don't use.** Tagged on `main` before the promotion PR merged, so the image is 1.0.0's code
rebuilt (NUT 2.8.3, Alpine 3.23) **without `NUT_DEVICE_GID`**. Use 1.1.1.

## [1.0.0] - 2026-11-01
NUT 2.8.3, Alpine 3.23.

### Added
- The image: NUT 2.8.3 (UPS drivers + `upsd`) on Alpine 3.23, digest-pinned. It's the first
  NUT with EcoFlow River 3 Plus / Delta 3 Plus USB support.
  - Runs every driver in `ups.conf` and `upsd` in the foreground as `nut` under `tini`. If one
    exits, the container exits, so the restart policy recovers all of them together.
  - Config is mounted read-only at `/config` and copied to `/etc/nut` as `root:nut 0640`, so
    host files can stay root-only. `upsd` re-reads `upsd.users` as `nut`.
  - The healthcheck requires a status from every UPS in `ups.conf`.
- CI: shellcheck, hadolint, and an end-to-end smoke test with `dummy-ups` (two UPSes, values,
  permissions, login, driver death, clean stop, missing config).
- Release workflow: a `vX.Y.Z` tag on `main` publishes `ghcr.io/ggrace519/nut-upsd:X.Y.Z`
  and `:latest` with provenance and SBOM attestations.
- Updates: Dependabot covers the Alpine base and GitHub Actions. A weekly job fails when the
  published image is behind Alpine's security fixes. Promotion PRs come from the shared
  `promote` workflow.
