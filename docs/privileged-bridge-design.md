# Privileged bridge design

The Click app must remain confined. An empty AppArmor policy group list is intentional for the first UI-only build.

## Important distinction: Ubuntu App Launch helpers

Ubuntu App Launch's "untrusted helper" mechanism does not grant root access. The helper is launched by a trusted component, but it runs with the AppArmor identity associated with its Click AppID. A trusted helper is part of the system image; a Click app cannot install one as a privileged system daemon.

Therefore, do not treat `ubuntu-app-launch` as a generic privilege-escalation API, and do not add an unconfined AppArmor profile.

## Operations the eventual device-side integration may expose

- Read status of the known `fpc-filter` Upstart job.
- Start or stop only that fixed job.
- Request reboot.
- Request power-off.

The app must not submit shell commands, executable paths, service names, or arbitrary arguments.

## Required security properties

- The privileged component must be installed and maintained as part of the device image or a separately reviewed device-side package.
- It must authenticate the calling application using a mechanism actually supported by this Xenial image.
- It must use fixed executable paths and argument arrays; never invoke a shell.
- It must expose only the fixed operations listed above.
- It must log requests and return explicit success or failure.
- Reboot and power-off must require confirmation in the UI.
- If the bridge is absent or unauthorized, controls remain disabled.

## Why we are probing the device first

This phone's Ubuntu Touch environment is a legacy Xenial userspace running on a device-specific Android subsystem. We must verify its actual AppArmor, D-Bus, Upstart, and app-launch versions before choosing an IPC mechanism. Modern Ubuntu Touch examples may not apply.

Run the read-only probe in `tools/probe-xenial.sh` and share its output before we implement the privileged component.

## Current implementation status

The repository contains the UI scaffold and a read-only device probe. No privileged service, D-Bus policy, or system modification is installed by this repository yet.
