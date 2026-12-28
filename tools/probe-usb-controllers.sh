#!/bin/sh
# Read-only USB game-controller capability probe for Ubuntu Touch Xenial.
# Connect the controller(s) by USB, then run as the phablet user.
# Does not open input event nodes, change permissions, or load modules.
set -u

section() { printf '\n===== %s =====\n' "$1"; }

section "USB DEVICES"
if command -v lsusb >/dev/null 2>&1; then
    lsusb 2>&1
else
    echo "lsusb is not installed"
    if [ -d /sys/bus/usb/devices ]; then
        for d in /sys/bus/usb/devices/*; do
            [ -r "$d/idVendor" ] || continue
            printf '%s vendor=%s product=%s' "$(basename "$d")" "$(cat "$d/idVendor")" "$(cat "$d/idProduct" 2>/dev/null)"
            [ ! -r "$d/manufacturer" ] || printf ' manufacturer=%s' "$(cat "$d/manufacturer")"
            [ ! -r "$d/product" ] || printf ' product=%s' "$(cat "$d/product")"
            printf '\n'
        done
    fi
fi

section "KERNEL INPUT DEVICES"
cat /proc/bus/input/devices 2>&1

section "INPUT EVENT NODE PERMISSIONS"
if [ -d /dev/input ]; then
    ls -la /dev/input 2>&1
else
    echo "/dev/input does not exist"
fi

section "INPUT SYSFS NODES"
if [ -d /sys/class/input ]; then
    for d in /sys/class/input/event*; do
        [ -e "$d" ] || continue
        node="/dev/input/$(basename "$d")"
        printf '%s -> %s\n' "$node" "$(readlink -f "$d/device" 2>/dev/null || echo unknown)"
        for f in name phys uniq; do
            [ ! -r "$d/device/$f" ] || printf '  %s: %s\n' "$f" "$(cat "$d/device/$f")"
        done
    done
else
    echo "/sys/class/input does not exist"
fi

section "UINPUT"
if [ -e /dev/uinput ]; then
    ls -l /dev/uinput
else
    echo "/dev/uinput is absent"
fi
if [ -d /sys/module/uinput ]; then
    echo "uinput module is loaded"
else
    echo "uinput module is not visible as loaded"
fi
grep -E '^(uinput|joydev|xpad) ' /proc/modules 2>/dev/null || true

section "USER AND INPUT GROUP"
id
if command -v getent >/dev/null 2>&1; then
    getent group input 2>&1 || true
fi

section "TOOLS"
for tool in evtest jstest lsusb; do
    if command -v "$tool" >/dev/null 2>&1; then
        printf '%s: %s\n' "$tool" "$(command -v "$tool")"
    else
        printf '%s: not installed\n' "$tool"
    fi
done

section "END"
echo "Read-only probe complete. No controller events were captured."
