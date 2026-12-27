# Next implementation steps

This plan uses the source-level architecture found in the old Ubuntu Touch Tweak Tool as a reference, while avoiding its unsafe password-forwarding pattern.

## Phase 1 — finish the QML app shell

- Keep the existing QtQuick / Ubuntu.Components app.
- Organize the UI into Overview, Fingerprint, Power, and Diagnostics sections.
- Keep unavailable controls visibly disabled until a working backend exists.
- Add clear status and error reporting; never display fake success.

## Phase 2 — implement a native PAM QML module

The reference project `mutse/utouch-tweak-tool-old` demonstrates a QML password dialog backed by a native Qt/C++ plugin linked against `libpam`.

Before implementation, verify:
- Whether `/etc/pam.d/ut-tweak-tool` exists on this device.
- Which PAM service definition is appropriate for the logged-in `phablet` account.
- Whether PAM development headers and the Xenial Qt development packages are available in the build environment.
- Whether the old QML / Qt module APIs used by the reference are compatible with this device's Qt version.

PAM validation is authentication only; it does not itself grant root privileges.

## Phase 3 — fixed privileged operations

- Expose only named operations: fingerprint-filter status/start/stop, reboot, and power-off.
- Never expose arbitrary shell commands, paths, service names, or arguments to QML.
- Never place passwords in command-line arguments or shell strings.
- If a privileged process is needed, use a fixed helper and a strict action allowlist.
- Clear credential buffers promptly and never log passwords.
- Require confirmation for reboot and power-off.

## Phase 4 — fingerprint filter

- Read the status of the known `fpc-filter` Upstart job.
- Start or stop only that fixed job.
- Verify behavior after suspend/resume and reboot.
- Keep a terminal recovery path.

## Phase 5 — power controls

- Do not confuse powerd's keep-awake/display-state methods with reboot or shutdown.
- Verify the actual Xenial-supported power operation and authorization path.
- Add confirmation and explicit result handling.

## Phase 6 — Bluetooth and camera diagnostics

- Gather logs and service state from Ubuntu Touch itself.
- Keep diagnostics read-only initially.
- Avoid blind service restarts.

## Current status

The app is still a UI scaffold. The Lomiri PolicyKit agent package installed, but its executable aborts in this session because the notification server does not provide the dialog capability it expects. Do not make the app depend on that agent yet.

The old Tweak Tool source suggests a separate QML + native PAM module as a better candidate for interactive password verification. The target device's PAM service configuration still needs inspection before implementing it.
