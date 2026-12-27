# PAM authentication research

## Reference project

Reference: https://github.com/mutse/utouch-tweak-tool-old

This is an old Ubuntu Touch QML application (2015-era) with source code for a native Qt/C++ PAM plugin. It is GPL-3.0 licensed. Use it as an architectural reference; do not copy source files wholesale without making the project's licensing compatible.

Relevant source files in the reference repository:

- `plugins/pamauthentication/AuthenticationDialog.qml`: password-entry dialog and accept/cancel signals.
- `plugins/pamauthentication/AuthenticationService.qml`: coordinates the dialog and password validation.
- `plugins/pamauthentication/pamauthentication.cpp/.h`: native Qt object that calls `pam_start()`, `pam_authenticate()`, and `pam_acct_mgmt()`.
- `plugins/pamauthentication/CMakeLists.txt` and `qmldir`: build and expose the native plugin as a QML module.
- `app/main.qml`: imports and instantiates the authentication service.

The reference project uses Qt Quick / Ubuntu.Components and links its plugin against `libpam`. Its README lists `libpam0g-dev` as a build dependency.

## What this establishes

- A password dialog can be implemented in QML.
- PAM verification can be exposed to QML through a native Qt/C++ plugin.
- The old project's chosen service name is `ut-tweak-tool`; its C++ code passes that name to `pam_start()`.
- The reference source does not itself establish that a matching `/etc/pam.d/ut-tweak-tool` service file exists on this device. We must inspect the device's PAM configuration before choosing our service name.
- PAM authentication confirms the user's credentials. It does not, by itself, grant root privileges or authorize a particular system operation.

## Security improvements for Rosemary UT Center

Do not copy the reference project's password-forwarding pattern as-is.

- Never put a password in a command-line argument.
- Never interpolate a password or action into a shell command.
- Do not expose a generic command runner to QML.
- If a privileged process is ultimately needed, use a fixed executable and a strict allowlist of actions; pass data through a controlled process interface, not shell text.
- Clear password buffers as soon as possible and never log credentials.
- Require explicit confirmation for reboot and power-off.
- Prefer the platform's authorization mechanism when it is verified to work; do not assume PAM validation alone is privilege escalation.

## Power-management note

The reference project's `QtPowerd` plugin calls the `com.canonical.powerd` D-Bus interface for `requestSysState`, `clearSysState`, `requestDisplayState`, and `clearDisplayState`. These methods manage wake/display state. They are not reboot or shutdown methods and should not be repurposed as such.

## Device checks required before implementation

Run read-only checks on the target Xenial device:

```sh
echo "===== PAM SERVICE FILES ====="
ls -la /etc/pam.d
test -f /etc/pam.d/ut-tweak-tool && cat /etc/pam.d/ut-tweak-tool
test -f /etc/pam.d/sudo && sed -n '1,100p' /etc/pam.d/sudo

echo "===== PAM DEVELOPMENT FILES ====="
dpkg -l | grep -E 'libpam0g-dev|qtbase5-dev|qtdeclarative5-dev'
test -f /usr/include/security/pam_appl.h && echo "PAM headers present" || echo "PAM headers missing"

echo "===== SUDO POLICY ====="
sudo -l
```

Do not create a PAM service file or change sudoers until the existing configuration has been reviewed.
