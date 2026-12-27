#!/bin/sh
# Read-only capability probe for the target Ubuntu Touch Xenial device.
# Run as the phablet user; no root access is required.

section() {
    printf '\n===== %s =====\n' "$1"
}

section "IDENTITY"
id
printf 'PID 1: '
ps -p 1 -o comm= 2>/dev/null || true
printf 'Kernel: '
uname -a

section "PACKAGE VERSIONS"
dpkg-query -W -f='${Package} ${Version}\n' \
    ubuntu-app-launch lomiri-app-launch apparmor click click-apparmor \
    upstart dbus 2>&1

section "APP LAUNCH"
if command -v ubuntu-app-launch >/dev/null 2>&1; then
    command -v ubuntu-app-launch
    echo "Help probing skipped: this version treats --help as an app ID."
elif command -v lomiri-app-launch >/dev/null 2>&1; then
    command -v lomiri-app-launch
    echo "Help probing skipped: this version may treat --help as an app ID."
else
    echo "No app-launch CLI found in PATH"
fi

section "APPARMOR"
if command -v aa-status >/dev/null 2>&1; then
    aa-status 2>&1 | head -80
else
    echo "aa-status not installed"
fi

section "UPSTART"
if command -v initctl >/dev/null 2>&1; then
    initctl version 2>&1
    initctl status fpc-filter 2>&1
    initctl list 2>&1 | grep -E 'fpc-filter|unity8|dbus' || true
else
    echo "initctl not found"
fi

section "DBUS SYSTEM SERVICE FILES"
find /usr/share/dbus-1/system-services /etc/dbus-1/system.d \
    -maxdepth 1 -type f -printf '%p\n' 2>/dev/null | head -100

section "APPARMOR PROFILE DIRECTORIES"
find /etc/apparmor.d /var/lib/apparmor/profiles \
    -maxdepth 2 -type f -printf '%p\n' 2>/dev/null | head -100

section "END"
echo "Probe complete. No files or services were changed."
