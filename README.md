# RMX2020 LineageOS 17.1 — GitHub Actions build

Public build repo for a clean, vanilla LineageOS 17.1 (Android 10)
ROM for Realme C3 / Narzo 10A (RMX2020/RMX2027), prebuilt Realme
UI 1.0 vendor (base A.59). No GApps baked in.

**Public repo, public artifacts.** Everything here — workflow,
logs, artifacts, prereleases — is world-readable. No secrets,
signing keys, or personal data belong in this repo, ever.
Release-keys signing is done locally on a machine the maintainer
controls; CI builds are dev/test-key signed bring-up builds.

## Run it
Actions tab → "Build LineageOS 17.1 RMX2020" → Run workflow.
- `apply_q_asb`: default **false**. Q_asb security backports are
  Gerrit topics applied with `repopick`, which needs commit
  history; this workflow syncs `--depth=1` to fit the runner disk,
  so repopick will likely fail or conflict. Turn it on only after
  the plain build works, and expect iteration.
- `build_type`: default `userdebug` (bring-up). `user` only after
  enforcing/boot are proven.

Output: workflow artifact (zip + boot/recovery/dtbo/vbmeta +
logs, 14 days) and a public prerelease with the zip.

## Sources (local_manifests/rmx2020.xml)
- device/realme/RMX2020 — fikrii-rmx2020/device_realme_RMX2020,
  branch lineage-17.1 (backported from Realme-G70-Series
  lineage-18.1-rmui1)
- kernel/realme/RMX2020 — sarthakroy2002, branch Q
- vendor/realme/RMX2020 — Realme-G70-Series, branch 11-rmui1
- vendor/mediatek/ims — Realme-G70-Series, branch eleven
  (fallback; primary IMS is phh ImsService.apk via vendor blobs)
- vendor/mediatek/interfaces — Realme-G70-Series,
  branch dumaloo-release

## Risks / honest limits (read before running)
- **Account risk:** building a full ROM on GitHub Actions is
  heavy use of free runners. GitHub may restrict Actions or
  suspend accounts for excessive usage, especially new accounts.
  This risk was accepted by the maintainer; do not run builds in
  a loop.
- **Disk/time:** public runner is 4 vCPU / 16 GB RAM / small SSD.
  The workflow reclaims space, shallow-syncs, and prunes, but a
  full build is borderline and may hit the 350-minute job cap or
  run out of disk. Fail-fast checks abort early with a clear
  message instead of dying mid-compile.
- **Untested:** first goal is sync + lunch + compile attempt with
  logs. Boot, enforcing SELinux, VoLTE, and ET512 fingerprint
  all need on-device iteration. Do not flash on a phone you
  cannot recover (keep PBRP + stock firmware handy, back up).
- **Firmware:** stay on RMUI 1.0 (A.59). Do not upgrade to
  RMUI 2.0/C.xx for this Android 10 build.
- **GApps:** none included. Flash NikGapps Core (arm64, A10)
  yourself after the ROM, before first boot, if wanted.
- **Play Integrity:** in-ROM GMS spoofing is a later phase, not
  in this build. No root/Magisk route.

## Layout
- `.github/workflows/build.yml` — the build
- `local_manifests/rmx2020.xml` — extra source projects
- `scripts/02-apply-q-asb.sh` — optional Q_asb repopick driver
