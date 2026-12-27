# Next implementation steps

This plan keeps the first install useful without granting the Click app privileged access.

## Phase 1 — safe app shell

- Keep the QML app confined.
- Add a diagnostics page that reads only information available to the app itself.
- Add a bridge-status indicator that clearly distinguishes "not installed", "unavailable", and "connected".
- Do not display fake success states or enable power controls without a working bridge.

## Phase 2 — trusted bridge integration

Ubuntu Touch's trusted-helper mechanism is device-image integration, not something a normal Click app can install as root. The bridge must be reviewed and installed as a separate device-side component.

Before writing the service, verify on the actual Xenial image:

- Which trusted-helper API and package version are present.
- The app's actual AppArmor profile name and application ID.
- The available Upstart job-control interface.
- The correct shutdown/reboot mechanism supported by this image.

Do not assume that a modern Ubuntu Touch API exists on this legacy 16.04 image.

## Phase 3 — fingerprint filter

- Read the status of the known `fpc-filter` Upstart job.
- Start or stop only that fixed job.
- Verify that the event filter remains stable after screen rotation, suspend/resume, and reboot.
- Keep a manual recovery path in case the filter fails.

## Phase 4 — power controls

- Add reboot and power-off only after the bridge has passed authorization tests.
- Require an in-app confirmation.
- Show a clear error if the system refuses the request.
- Test on a non-critical session before relying on these controls.

## Phase 5 — Bluetooth and camera diagnostics

- Gather logs from Ubuntu Touch itself.
- Report service state and recent relevant errors.
- Keep diagnostics read-only; do not blindly restart hardware services.

## Device-side information needed before Phase 2

Run these read-only commands in the Ubuntu Touch terminal and share the output:

```sh
echo "=== USER AND APPARMOR ==="
id
aa-status 2>&1 | head -60

echo "=== TRUSTED HELPER TOOLS ==="
command -v ubuntu-app-launch
ubuntu-app-launch --help 2>&1 | head -80

echo "=== UPSTART ==="
initctl version 2>&1
initctl list 2>&1 | grep -E 'fpc-filter|unity8|dbus'

echo "=== DBUS ==="
ls -l /usr/share/dbus-1/system-services 2>/dev/null | head -40
ls -l /etc/dbus-1/system.d 2>/dev/null | head -40

echo "=== APPARMOR PROFILE FILES ==="
ls -l /etc/apparmor.d 2>/dev/null | head -40
```

These commands do not change the device. Their purpose is to identify the exact interfaces available on this particular Xenial image before we write a service that might not work there.
