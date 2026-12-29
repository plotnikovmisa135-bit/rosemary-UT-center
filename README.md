# Rosemary UT Center

A device-specific control panel for Ubuntu Touch on the Xiaomi Redmi Note 10S (rosemary).

## Features and planned work

- Check and start/stop the existing fingerprint keyboard-event filter.
- Use the rosemary AW8622 haptic driver's device-specific sysfs interface for a short vibration test.
- Restore MT6360 flashlight controls using `/sys/devices/platform/flashlights_mt6360/torch_brightness`, including status, on/off, slider and manual level input. The tested driver wraps values above 9, so userspace validates 0–9.
- Standard reboot, explicit emergency kernel-panic reboot, and power-off through a restricted privileged bridge.
- Capture still photos through QtMultimedia's Ubuntu Touch camera backend and save them in the system Pictures folder.
- Diagnose Bluetooth integration using Ubuntu Touch logs.
- Learn USB game-controller controls by pressing them, rather than relying on per-model presets. Initial test devices: Xbox 360 wired controller and GameSir X5 Lite. Bluetooth controllers are out of scope.

## Camera

The Camera section uses QtMultimedia's `Camera`, `VideoOutput`, and `imageCapture` APIs. On Halium-based Ubuntu Touch, QtUbuntu-Camera provides the `aalCamera` backend that connects QtMultimedia to the Android camera HAL. Photos are saved in the app's private data directory under `Pictures`. The Click profile requests the `camera` and `picture_files` policy groups.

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
- `vibrator_status`, `vibrate_test` — inspect the fixed AW8622 controls at `/sys/bus/platform/devices/aw8622/{duration,activate}` and request a 25 ms test pulse. The generic `/sys/class/leds/vibrator/brightness` interface is not used because this kernel's `mtk_vibrator` brightness callback returns `-ENOTSUPP`. The bridge does not accept a caller-supplied path or duration.
- `flashlight_status`, `flashlight_on`, `flashlight_off`, `flashlight_set` — control the fixed MT6360 torch node; levels are validated from 0 through 9 to avoid the driver's observed wraparound.
- `reboot_standard` — runs `/sbin/reboot`.
- `reboot_panic` — syncs, remounts read-only, then triggers a kernel panic with a configured reboot timeout. This is destructive and may lose unsaved data.
- `power_off` — runs `/sbin/poweroff`.

Power-off and reboot require explicit confirmation in the UI. Fingerprint controls only manage the existing job; they do not create or edit its script.

After installing version 0.4, update the root bridge from the installed package:

    sudo sh /opt/click.ubuntu.com/com.ubuntu.developer.plotnikovmisa135.rosemaryutcenter/0.4/bridge/install-bridge.sh

The app never sees the sudo password. Bridge logs are in `/var/log/upstart/rosemary-bridge.log`.

## Controller mapping

The app now has a learn-by-press interface. Choose an action (Move up, Jump,
Attack, and so on), press Learn, then press the physical control or move the
stick direction. The learner identifies the controller from USB/sysfs metadata
and stores the event type, code, and direction in app settings. It never saves
the unstable eventN device path.

Center both sticks and release triggers before starting a capture. When a
controller reports both an analog trigger axis and a digital trigger key event,
the learner prefers the analog axis.

This version learns and stores bindings only. It does not yet translate them
into virtual keyboard/mouse events; that is the next implementation stage.
See `docs/controller-mapping-design.md` for the design and safety boundaries.
