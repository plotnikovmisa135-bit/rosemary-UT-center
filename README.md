# Rosemary UT Center

A device-specific control panel for Ubuntu Touch on the Xiaomi Redmi Note 10S (rosemary).

## Features and planned work

- Check and start/stop the existing fingerprint keyboard-event filter.
- Standard reboot, explicit emergency kernel-panic reboot, and power-off through a restricted privileged bridge.
- Diagnose Bluetooth and camera integration using Ubuntu Touch logs.
- Learn USB game-controller controls by pressing them, rather than relying on per-model presets. Initial test devices: Xbox 360 wired controller and GameSir X5 Lite. Bluetooth controllers are out of scope.

## Compatibility

- Target platform: Ubuntu Touch 16.04.7 LTS (Xenial).
- Click framework: `ubuntu-sdk-16.04`.
- Target architecture: `arm64`.
- UI: Qt Quick / Ubuntu.Components.
- Native shell: Qt 5 / CMake.

## Build

The repository includes a GitHub Actions workflow at `.github/workflows/build.yml`. Pushes to `main`, pull requests, and manual workflow dispatches trigger an arm64 Click build using the Clickable Xenial CI image.

The resulting `.click` package is uploaded as the workflow artifact `rosemary-ut-center-arm64`.

## Project structure

- `Main.qml` — Ubuntu.Components interface.
- `src/main.cpp` — native Qt application entry point.
- `src/bridgeclient.cpp` / `.h` — QML-facing client for the privileged bridge.
- `bridge/` — root helper, Upstart job and one-time installer.
- `tools/probe-xenial.sh` — read-only target-device environment probe.
- `tools/probe-usb-controllers.sh` — read-only USB controller/input/uinput capability probe.\n- `tools/controller-learn.py` — read-only, one-control-at-a-time input learner.

## Security model

The Click app stays confined. It does not execute arbitrary root commands and does not receive or store a password. The root bridge accepts only a fixed action name, checks the peer UID and verifies the exact installed app executable before dispatching an action. Do not weaken these checks or replace them with a general command interface.

The bridge is installed once by the device owner with sudo. Its actions are limited to the operations listed below.

## Privileged bridge

The bridge runs as a Python 3 Upstart service and listens on a Unix socket in the app user's data directory. Supported actions:

- `ping`
- `fpc_status`, `fpc_start`, `fpc_stop` — query/start/stop the `fpc-filter` Upstart job.
- `reboot_standard` — runs `/sbin/reboot`.
- `reboot_panic` — syncs, remounts read-only, then triggers a kernel panic with a configured reboot timeout. This is destructive and may lose unsaved data.
- `power_off` — runs `/sbin/poweroff`.

Power-off and reboot require explicit confirmation in the UI. Fingerprint controls only manage the existing job; they do not create or edit its script.

After installing a new app package, update the root bridge too, because Click package updates do not replace the separately installed helper:

    sudo sh /opt/click.ubuntu.com/com.ubuntu.developer.plotnikovmisa135.rosemaryutcenter/0.2/bridge/install-bridge.sh

The app never sees the sudo password. Bridge logs are in `/var/log/upstart/rosemary-bridge.log`.

## Controller mapping prototype

The first learner is included in the installed package at
`share/rosemary-ut-center/tools/controller-learn.py`. It discovers USB
gamepad-like event devices at runtime and reports the first deliberate button,
hat, stick, or trigger input as JSON. It does not grab the device or create
virtual keyboard/mouse events yet.

Run it from the phone's terminal:

    LEARNER="$(find /opt/click.ubuntu.com/com.ubuntu.developer.plotnikovmisa135.rosemaryutcenter -type f -name controller-learn.py -print -quit)"
    [ -n "$LEARNER" ] && "$LEARNER"

Select a control to bind in the future UI, run the learner, then press that
control. Ctrl+C cancels. The resulting event identity uses device metadata and
Linux event type/code/direction; it does not save the unstable eventN node.
See `docs/controller-mapping-design.md` for the staged implementation plan.
