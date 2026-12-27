# Rosemary UT Center

A device-specific control panel for Ubuntu Touch on the Xiaomi Redmi Note 10S (rosemary).

## Planned features

- Show device and Ubuntu Touch information.
- Check and control the existing fingerprint keyboard-event filter.
- Provide controlled reboot and power-off actions.
- Diagnose Bluetooth and camera integration using Ubuntu Touch logs.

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

## Repository status

The project now has a native Qt application shell and an initial CI build workflow. The privileged controls remain unimplemented and disabled. No root helper, PAM service, or system service is installed by this app.

## Security model

The Click app stays confined. It must not run arbitrary root commands or use an unconfined AppArmor profile.

Ubuntu App Launch's untrusted-helper mechanism does not itself grant privilege: the helper runs under the Click AppID's AppArmor confinement. Any privileged device integration must be installed and reviewed separately for this device.

PAM authentication and privilege authorization are separate. No password forwarding, arbitrary command execution, or privileged device operation is implemented yet.
