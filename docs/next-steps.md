# Next implementation steps

This plan uses two Ubuntu Touch Tweak Tool source repositories as architectural references:
- https://github.com/mutse/utouch-tweak-tool-old
- https://github.com/sverzegnassi/ut-tweak-tool

The newer reference demonstrates a native Qt application that embeds QML, registers C++ objects with the QML engine, and builds a PAM QML plugin using CMake. We should follow that general structure, not copy its privileged command execution patterns.

## Phase 1 — establish a buildable native app

- Keep the existing phone-friendly QML interface.
- Move the app entry point to a small Qt/C++ executable that loads the QML UI.
- Register only narrow, documented C++ objects with QML.
- Build with Clickable/CMake in a compatible arm64 Ubuntu Touch SDK environment.
- Do not attempt to compile on the phone: qmake and Qt development packages are absent there.
- Confirm the exact Qt/Ubuntu SDK target before choosing APIs.

## Phase 2 — implement the UI shell

- Organize the UI into Overview, Fingerprint, Power, and Diagnostics sections.
- Keep unavailable controls visibly disabled until a working backend exists.
- Add clear status and error reporting; never display fake success.

## Phase 3 — authentication design

The reference projects demonstrate a QML password dialog backed by a native Qt/C++ plugin linked against `libpam`. The newer project registers `PamAuthentication` from its C++ entry point and packages the plugin as a QML module through CMake.

Current device findings:
- `/etc/pam.d/ut-tweak-tool` does not exist.
- `/etc/pam.d/sudo` includes `common-auth`, `common-account`, and `common-session-noninteractive`.
- `/usr/include/security/pam_appl.h` is absent.
- The PAM runtime library `libpam.so.0` is present.
- The phone has no `qmake`, Qt development packages, or `clickable` command.

Before writing the plugin, establish a supported build environment and select an intentional PAM service policy. Do not blindly create a custom PAM service by copying `sudo`.

PAM validation is authentication only; it does not itself grant root privileges.

## Phase 4 — fixed privileged operations

- Expose only named operations: fingerprint-filter status/start/stop, reboot, and power-off.
- Never expose arbitrary shell commands, paths, service names, or arguments to QML.
- Never place passwords in command-line arguments or shell strings.
- If a privileged process is needed, use a fixed helper and a strict action allowlist.
- Clear credential buffers promptly and never log passwords.
- Require confirmation for reboot and power-off.

## Phase 5 — fingerprint filter

- Read the status of the known `fpc-filter` Upstart job.
- Start or stop only that fixed job.
- Verify behavior after suspend/resume and reboot.
- Keep a terminal recovery path.

## Phase 6 — power controls

- Do not confuse powerd's keep-awake/display-state methods with reboot or shutdown.
- Verify the actual Xenial-supported power operation and authorization path.
- Add confirmation and explicit result handling.

## Phase 7 — Bluetooth and camera diagnostics

- Gather logs and service state from Ubuntu Touch itself.
- Keep diagnostics read-only initially.
- Avoid blind service restarts.

## Current status

The app is still a UI scaffold. The Lomiri PolicyKit agent package installed, but its executable aborts in this session because the notification server does not provide the dialog capability it expects. Do not make the app depend on that agent yet.

The two Tweak Tool repositories provide useful references for QML dialogs, native Qt/QML registration, CMake plugin packaging, and Clickable configuration. Both are GPL-3.0 projects; do not copy source code into this project without preserving license obligations. The target app should use a clean, narrow backend designed for Rosemary and this Xenial-based Ubuntu Touch environment.
