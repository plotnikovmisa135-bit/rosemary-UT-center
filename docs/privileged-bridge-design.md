# Privileged operations and authentication design

The Click app should expose a clear QML interface, but privileged operations must be narrow and explicit.

## Source-level reference: old Ubuntu Touch Tweak Tool

The source repository https://github.com/mutse/utouch-tweak-tool-old contains a QML password dialog and a native Qt/C++ PAM plugin. See `docs/pam-authentication-research.md` for the relevant files and findings.

This is a useful architectural reference for Xenial-era Ubuntu Touch. It does not prove that the exact PAM service configuration or all old APIs are present on this Rosemary image.

## Authentication is not privilege

PAM can verify the logged-in user's password. A successful PAM check does not itself grant root access or authorize an operation. Any privileged action still needs a separately verified authorization path.

Do not copy the old application's practice of forwarding the password into shell command text. In Rosemary UT Center:

- Never put passwords in command-line arguments.
- Never interpolate user-controlled text into shell commands.
- Do not expose a generic command runner to QML.
- Use only fixed operations and fixed executable paths.
- Clear credentials promptly and never log them.
- Require explicit confirmation for reboot and power-off.

## Allowed operation surface

The eventual backend may expose only:

- Read status of the known `fpc-filter` Upstart job.
- Start or stop only that fixed job.
- Request reboot.
- Request power-off.

No arbitrary service names, executable paths, shell commands, or arguments may come from the UI.

## Lomiri PolicyKit agent investigation

The Xenial repository provides `lomiri-polkit-agent`, but its executable aborted when manually launched in the current session with:

```
Notification server doesn't have the capability to show dialogs!
```

Do not assume it is a working authentication route on this image. The app must not depend on it until the notification/snap-decision integration is understood and tested.

## Powerd distinction

The old Tweak Tool's QtPowerd plugin manages system/display wake locks. Its D-Bus methods are not reboot or power-off methods.

## Current implementation status

The repository now ships a privileged bridge (`bridge/`) that the device owner installs once with `bridge/install-bridge.sh`. It replaces the PAM-password route: authorization is the one-time root install, a fixed action allowlist, a uid check and, where the kernel provides it, an AppArmor-label check. Standard and kernel-panic reboot are wired to the UI; the fingerprint-filter actions exist in the bridge but are not wired to the UI yet.
