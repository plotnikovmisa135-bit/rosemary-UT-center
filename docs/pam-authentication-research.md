# PAM authentication research

## Reference project

Reference: https://github.com/mutse/utouch-tweak-tool-old

This older Ubuntu Touch application demonstrates a QML password dialog backed by a native Qt/C++ PAM plugin. Relevant source files include:

- `plugins/pamauthentication/AuthenticationDialog.qml`
- `plugins/pamauthentication/AuthenticationService.qml`
- `plugins/pamauthentication/pamauthentication.cpp` and `.h`
- `plugins/pamauthentication/CMakeLists.txt` and `qmldir`
- `app/main.qml`

The native plugin uses the PAM API, including `pam_start()`, `pam_authenticate()`, and `pam_acct_mgmt()`. The plugin is linked against PAM. This is a source-level reference for a Xenial-era QML architecture, not proof that its exact PAM service configuration exists on this device.

## Current Rosemary findings

- Installed PAM runtime packages include `libpam0g`, `libpam-modules`, and `libpam-runtime`.
- `/etc/pam.d/ut-tweak-tool` does not exist.
- `/etc/pam.d/sudo` includes `common-auth`, `common-account`, and `common-session-noninteractive`.
- `/usr/include/security/pam_appl.h` is absent, so PAM development headers are not currently installed.
- The old project's service name must not be copied without a matching service policy.
- PAM credential verification alone does not grant root privileges or authorize system operations.

## Safe design requirements

- Do not copy the old application's password-forwarding pattern into shell commands.
- Never put passwords in command-line arguments, logs, or shell strings.
- Do not expose a generic command runner to QML.
- Do not create a new PAM service policy by blindly copying `sudo`.
- Any privileged backend must expose only fixed, reviewed operations.
- Require explicit confirmation for reboot and power-off.
- Keep the UI honest about unavailable operations and errors.

## Power-management distinction

The reference project's QtPowerd component manages wake/display state. It is not a reboot or shutdown API.

## Current status

The app remains a UI scaffold. The Lomiri PolicyKit agent package is installed, but its executable aborts in this session because the notification server lacks the dialog capability it expects. The PAM-native plugin is a candidate for authentication UI, but its service policy and secure privilege boundary remain unresolved.
