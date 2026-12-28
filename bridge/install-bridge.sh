#!/bin/sh
# Installs (or removes) the Rosemary UT Center privileged bridge.
# Run once, as root, from a terminal on the phone:
#
#   sudo sh /opt/click.ubuntu.com/com.ubuntu.developer.plotnikovmisa135.rosemaryutcenter/current/bridge/install-bridge.sh
#   sudo sh .../install-bridge.sh --uninstall
#
# This is the only time root is needed. The app never sees your password.
set -eu

HERE=$(cd "$(dirname "$0")" && pwd)
BIN=/usr/local/sbin/rosemary-bridge
JOB=/etc/init/rosemary-bridge.conf

if [ "$(id -u)" -ne 0 ]; then
    echo "Run as root: sudo sh $0" >&2
    exit 1
fi

# The Ubuntu Touch rootfs is read-only; remount it writable only while we copy.
WAS_RO=0
case ",$(awk '$2 == "/" { o = $4 } END { print o }' /proc/mounts)," in
    *,ro,*) WAS_RO=1 ;;
esac
restore_root() {
    if [ "$WAS_RO" -eq 1 ]; then
        mount -o remount,ro / || echo "warning: could not remount / read-only" >&2
    fi
}
trap restore_root EXIT
if [ "$WAS_RO" -eq 1 ]; then
    mount -o remount,rw /
fi

if [ "${1:-}" = "--uninstall" ]; then
    /sbin/initctl stop rosemary-bridge 2>/dev/null || true
    rm -f "$BIN" "$JOB"
    echo "Bridge removed."
    exit 0
fi

[ -x /usr/bin/python3 ] || { echo "python3 not found at /usr/bin/python3" >&2; exit 1; }
[ -x /sbin/initctl ] || { echo "initctl not found; this device does not use Upstart" >&2; exit 1; }

/sbin/initctl stop rosemary-bridge 2>/dev/null || true
install -m 0755 "$HERE/rosemary-bridge" "$BIN"
install -m 0644 "$HERE/rosemary-bridge.conf" "$JOB"
/sbin/initctl reload-configuration || true
/sbin/initctl start rosemary-bridge
sleep 1
/sbin/initctl status rosemary-bridge
echo "Installed. Log: /var/log/upstart/rosemary-bridge.log"
