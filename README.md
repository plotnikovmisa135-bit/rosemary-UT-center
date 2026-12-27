# Rosemary UT Center

A device-specific control panel for Ubuntu Touch on the Xiaomi Redmi Note 10S (rosemary).

## Planned features

- Show device and Ubuntu Touch information.
- Check and control the existing fingerprint keyboard-event filter.
- Provide controlled reboot and power-off actions.
- Diagnose Bluetooth and camera integration using Ubuntu Touch logs.

## Compatibility

Target platform: Ubuntu Touch 16.04 (Xenial), using the `ubuntu-sdk-16.04` Click framework.

## Safety design

The app UI will not execute arbitrary root commands. Privileged operations will be exposed through a small, fixed-function system service with explicit caller checks. Reboot and power-off controls will only report success after the system service accepts the request.

## Status

Initial project setup. Hardware controls and the privileged service are not implemented yet.
