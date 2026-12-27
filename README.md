# Rosemary UT Center

A device-specific control panel for Ubuntu Touch on the Xiaomi Redmi Note 10S (rosemary).

## Planned features

- Show device and Ubuntu Touch information.
- Check and control the existing fingerprint keyboard-event filter.
- Provide controlled reboot and power-off actions.
- Diagnose Bluetooth and camera integration using Ubuntu Touch logs.

## Compatibility

Target platform: Ubuntu Touch 16.04.7 LTS (Xenial), using the `ubuntu-sdk-16.04` Click framework.

## Repository status

The first QML screen and Click package metadata are in place. The privileged controls are not implemented yet.

## Device probe

The script `tools/probe-xenial.sh` gathers read-only information about the exact Xenial environment: app-launch tools, AppArmor, Upstart, D-Bus service files, and package versions.

Run it from the Ubuntu Touch terminal:

```sh
sh probe-xenial.sh
```

If you cloned/downloaded the repository into a different directory, use the actual path to the script.

## Security model

The Click app stays confined. It must not run arbitrary root commands or use an unconfined AppArmor profile.

Ubuntu App Launch's untrusted-helper mechanism does not itself grant privilege: the helper runs under the Click AppID's AppArmor confinement. Any privileged device integration must be installed and reviewed separately for this device.

We will choose the IPC and service implementation only after checking the actual Xenial image. No privileged service or system modification is installed by this repository yet.
