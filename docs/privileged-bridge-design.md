# Privileged bridge design

The Click app runs confined and must not be made unconfined just to gain root access.

## Why a bridge is needed

The UI needs a small trusted component for operations that ordinary Click apps cannot perform directly. Ubuntu App Launch documents a trusted-helper / untrusted-helper model: a trusted system component launches a helper associated with the Click app's AppArmor identity.

A normal Click package cannot safely install a root-owned system daemon by itself. The device-side integration therefore needs to be installed separately by the device owner, or provided by the device image.

## Fixed API

The bridge should expose only these operations:

- `GetFingerprintFilterStatus()`
- `StartFingerprintFilter()`
- `StopFingerprintFilter()`
- `Reboot()`
- `PowerOff()`

It must not accept command strings, file paths, shell fragments, or arbitrary service names from the app.

## Required checks

- Authorize only the expected Rosemary UT Center application identity.
- Use fixed executable paths and argument arrays; never invoke a shell.
- Restrict filter control to the single known Upstart job: `fpc-filter`.
- Return explicit success or failure to the UI.
- Log every requested operation.
- Keep reboot and power-off behind a confirmation dialog in the app.
- If the bridge is absent or unauthorized, the UI must leave controls disabled and show that status.

## Current implementation status

The app currently contains only the UI scaffold. No privileged service, D-Bus policy, or system modification is installed by this repository yet.
