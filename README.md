# Rosemary UT Center

A device-specific control panel for Ubuntu Touch on the Xiaomi Redmi Note 10S (rosemary).

## Planned features

- Show device and Ubuntu Touch information.
- Check and control the existing fingerprint keyboard-event filter.
- Provide controlled reboot and power-off actions.
- Diagnose Bluetooth and camera integration using Ubuntu Touch logs.
- Detect and map USB game controllers (initial test devices: Xbox 360 wired controller and GameSir X5 Lite). Bluetooth controllers are out of scope.

## Compatibility

- Target platform: Ubuntu Touch 16.04.7 LTS (Xenial).
- Click framework: `ubuntu-sdk-16.04`.
- Target architecture: `arm64`.
- UI: Qt Quick / Ubuntu.Components.
- Native shell: Qt 5 / CMake.

## Build

The repository includes a GitHub Actions workflow at `.github/workflows/build.yml`. Pushes to `main`, pull requests, and manual workflow dispatches trigger an arm64 Click build using the Clickable Xenial CI image.

The resulting `.click` package is uploaded as the workflow artifact `rosemary-ut-center-arm64`.

The phone itself is not used as a compiler. The native executable is built in the CI environment and packaged for installation on the device.

## Project structure

- `Main.qml` — Ubuntu.Components interface.
- `src/main.cpp` — native Qt application entry point.
- `src/qml.qrc` — embeds the QML entry point.
- `CMakeLists.txt` — native Qt build definition.
- `clickable.json` — Clickable build configuration.
- `tools/probe-xenial.sh` — read-only target-device environment probe.
- `tools/probe-usb-controllers.sh` — read-only USB controller/input/uinput capability probe; run it with the controllers connected.
- `src/bridgeclient.cpp` / `.h` — QML-facing client for the privileged bridge.
- `bridge/` — the root helper, its Upstart job and the one-time installer.

## Repository status

The project now has a native Qt application shell and an initial CI build workflow. The reboot controls work through a small root helper (the bridge) that the device owner installs once; see [Privileged bridge](#privileged-bridge). The other privileged controls remain disabled. The app itself never installs anything or runs root commands.

## Security model

The Click app stays confined. It must not run arbitrary root commands or use an unconfined AppArmor profile.

Ubuntu App Launch's untrusted-helper mechanism does not itself grant privilege: the helper runs under the Click AppID's AppArmor confinement. Any privileged device integration must be installed and reviewed separately for this device.

The bridge does not use passwords: root access is granted once, by the device owner, when the installer is run with sudo. No password forwarding or arbitrary command execution is implemented.

## Privileged bridge

`bridge/rosemary-bridge` is a small Python 3 root helper started by an Upstart job. It listens on a Unix socket inside the app's own data directory (`~/.local/share/<package>/bridge.sock`), so the confined app can reach it without extra AppArmor rules. It accepts only these fixed actions:

- `ping`
- `reboot_standard` — runs `/sbin/reboot`, the same as `sudo reboot`; if the command fails quickly, its output is shown in the app.
- `reboot_panic` — syncs, remounts read-only, sets a 3 second reboot-after-panic timeout, then triggers a kernel panic through sysrq.
- `fpc_status`, `fpc_start`, `fpc_stop` — the `fpc-filter` Upstart job only (not wired to the UI yet).

It checks that the peer is the `phablet` user and, when the kernel reports it, that the peer's AppArmor profile belongs to this package.

Install it once from a terminal on the phone (it asks for your sudo password; the app never sees it). This locates the installed script without assuming a fixed Click package path:

    SCRIPT=$(find /opt/click.ubuntu.com -path '*/current/bridge/install-bridge.sh' -type f -print -quit)
    [ -n "$SCRIPT" ] && sudo sh "$SCRIPT"

Remove it with the same command plus `--uninstall`. Logs are in `/var/log/upstart/rosemary-bridge.log`.
