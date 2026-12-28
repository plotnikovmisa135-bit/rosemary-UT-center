#!/usr/bin/python3
"""Learn one controller control from a physical input (read-only evdev probe).

Ubuntu Touch Xenial / Python 3 compatible. Does not grab devices, change
permissions, load modules, or create virtual input events.
"""
import glob
import json
import os
import re
import select
import struct
import sys
import time
import fcntl

EV_KEY = 1
EV_ABS = 3
ABS_NAMES = {
    0: "ABS_X", 1: "ABS_Y", 2: "ABS_Z", 3: "ABS_RX",
    4: "ABS_RY", 5: "ABS_RZ", 6: "ABS_THROTTLE",
    7: "ABS_RUDDER", 8: "ABS_WHEEL", 9: "ABS_GAS",
    10: "ABS_BRAKE", 16: "ABS_HAT0X", 17: "ABS_HAT0Y",
    18: "ABS_HAT1X", 19: "ABS_HAT1Y", 20: "ABS_HAT2X",
    21: "ABS_HAT2Y", 22: "ABS_HAT3X", 23: "ABS_HAT3Y"
}
# Friendly Xbox-style labels for the Xbox 360 and GameSir X5 Lite.
KEY_NAMES = {
    304: "A", 305: "B", 306: "C",
    307: "Y", 308: "X", 309: "Z",
    310: "LB", 311: "RB", 312: "LT",
    313: "RT", 314: "View / Back", 315: "Menu / Start",
    316: "Guide", 317: "L3 (Left Stick Click)",
    318: "R3 (Right Stick Click)"
}
EVENT_FORMAT = struct.Struct("llHHi")
ABS_FORMAT = struct.Struct("iiiiii")
IOC_READ = 2
ABS_IOCTL_BASE = (IOC_READ << 30) | (ABS_FORMAT.size << 16) | (ord("E") << 8) | 0x40

def read_text(path):
    try:
        with open(path, "r") as handle:
            return handle.read().strip()
    except (IOError, OSError):
        return ""

def discover():
    found = []
    for sys_path in sorted(glob.glob("/sys/class/input/event*")):
        node = "/dev/input/" + os.path.basename(sys_path)
        name = read_text(os.path.join(sys_path, "device", "name"))
        if not name or not os.path.exists(node):
            continue
        base = os.path.join(sys_path, "device")
        vendor = read_text(os.path.join(base, "id", "vendor"))
        product = read_text(os.path.join(base, "id", "product"))
        bustype = read_text(os.path.join(base, "id", "bustype"))
        lowered = name.lower()
        looks_like_pad = any(word in lowered for word in
                             ("gamepad", "game sir", "gamesir", "x-box",
                              "xbox", "controller", "joystick", "pad"))
        if bustype == "0003" and looks_like_pad:
            found.append({"path": node, "name": name,
                          "vendor": vendor, "product": product})
    return found

def axis_info(fd, code):
    request = ABS_IOCTL_BASE + code
    buffer = bytearray(ABS_FORMAT.size)
    try:
        fcntl.ioctl(fd, request, buffer, True)
        return ABS_FORMAT.unpack(buffer)
    except IOError:
        return None

def classify_axis(fd, code, value, baseline):
    info = axis_info(fd, code)
    axis_name = ABS_NAMES.get(code, "ABS_{}".format(code))
    if not info:
        return None
    _current, minimum, maximum, _fuzz, _flat, _resolution = info
    center = (minimum + maximum) / 2.0
    half_range = max(1.0, (maximum - minimum) / 2.0)
    delta = (value - center) / half_range
    # ABS_Z/ABS_RZ are sticks on some pads and triggers on others. Determine
    # their role from the idle value sampled when the learner starts.
    trigger_axis = code in (6, 7, 9, 10)
    if code in (2, 5):
        idle, _lo, _hi = baseline
        trigger_axis = (idle <= minimum + (maximum - minimum) * 0.20 or
                        idle >= maximum - (maximum - minimum) * 0.20)
    if trigger_axis:
        idle, _lo, _hi = baseline
        if abs(value - idle) < (maximum - minimum) * 0.25:
            return None
        direction = "pressed"
        normalized = (value - idle) / max(1.0, maximum - minimum)
    else:
        if abs(delta) < 0.30:
            return None
        direction = "positive" if delta > 0 else "negative"
        normalized = max(-1.0, min(1.0, delta))
    if trigger_axis:
        if code in (2, 10):
            friendly = "LT"
        elif code in (5, 9):
            friendly = "RT"
        else:
            friendly = axis_name.replace("ABS_", "").replace("_", " ").title()
        direction = "Pressed"
    elif code in (16, 17, 18, 19, 20, 21, 22, 23):
        friendly = "D-pad"
        if code % 2 == 0:
            direction = "Right" if direction == "positive" else "Left"
        else:
            direction = "Down" if direction == "positive" else "Up"
    else:
        stick_names = {
            0: "Left Stick", 1: "Left Stick",
            2: "Right Stick", 3: "Right Stick",
            4: "Right Stick", 5: "Right Stick"
        }
        friendly = stick_names.get(code, axis_name.replace("ABS_", "").replace("_", " ").title())
        if code in (0, 2, 3):
            direction = "Right" if direction == "positive" else "Left"
        elif code in (1, 4, 5):
            direction = "Down" if direction == "positive" else "Up"
    display = friendly if direction == "Pressed" else friendly + " " + direction
    return {"kind": "axis", "code": code, "control": friendly,
            "direction": direction, "display": display, "value": value,
            "normalized": round(max(-1.0, min(1.0, normalized)), 3)}

def main():
    target = sys.argv[1] if len(sys.argv) > 1 else "unassigned"
    if not re.match(r"^[a-z][a-z0-9_]{0,31}$", target):
        sys.stderr.write("Invalid binding target.\n")
        return 2
    devices = discover()
    if not devices:
        sys.stderr.write("No USB gamepad-like input devices found.\n")
        return 2
    opened = []
    try:
        for device in devices:
            try:
                fd = os.open(device["path"], os.O_RDONLY | os.O_NONBLOCK)
                device["fd"] = fd
                device["axis_baselines"] = {}
                device["trigger_axes"] = set()
                for axis_code in range(24):
                    info = axis_info(fd, axis_code)
                    if info:
                        _cur, low, high, _fuzz, _flat, _res = info
                        device["axis_baselines"][axis_code] = (_cur, low, high)
                        if axis_code in (6, 7, 9, 10):
                            device["trigger_axes"].add(axis_code)
                        elif axis_code in (2, 5) and (
                                _cur <= low + (high - low) * 0.20 or
                                _cur >= high - (high - low) * 0.20):
                            device["trigger_axes"].add(axis_code)
                opened.append(device)
            except OSError as exc:
                sys.stderr.write("{}: {}\n".format(device["path"], exc))
        if not opened:
            sys.stderr.write("Could not open any detected controller event node. Check android_input group membership.\n")
            return 3
        sys.stdout.write("Detected controllers:\n")
        for device in opened:
            sys.stdout.write("  {name} [{vendor}:{product}] {path}\n".format(**device))
        sys.stdout.write("\nPress the control you want to bind. Axis movement must cross a 30% threshold. Ctrl+C cancels.\n")
        sys.stdout.flush()
        fd_to_device = dict((item["fd"], item) for item in opened)
        while True:
            ready, _write, _error = select.select(list(fd_to_device.keys()), [], [], 1.0)
            for fd in ready:
                data = os.read(fd, EVENT_FORMAT.size)
                if len(data) != EVENT_FORMAT.size:
                    continue
                _sec, _usec, event_type, code, value = EVENT_FORMAT.unpack(data)
                device = fd_to_device[fd]
                result = None
                if event_type == EV_KEY and value == 1:
                    # Prefer the analog axis when a trigger reports both an
                    # EV_KEY trigger code and an EV_ABS trigger value.
                    if code == 312 and any(
                            axis in device["trigger_axes"] for axis in (2, 10)):
                        continue
                    if code == 313 and any(
                            axis in device["trigger_axes"] for axis in (5, 9)):
                        continue
                    button_name = KEY_NAMES.get(code, "Button {}".format(code))
                    result = {"kind": "button", "code": code,
                              "control": button_name,
                              "direction": "Pressed", "display": button_name}
                elif event_type == EV_ABS:
                    baseline = device["axis_baselines"].get(code)
                    if baseline:
                        result = classify_axis(fd, code, value, baseline)
                if result:
                    result["target"] = target
                    result["device"] = device["name"]
                    result["vendor"] = device["vendor"]
                    result["product"] = device["product"]
                    result["event_node"] = device["path"]
                    result["captured_at"] = int(time.time())
                    print(json.dumps(result, sort_keys=True))
                    return 0
    except KeyboardInterrupt:
        sys.stderr.write("\nLearning cancelled. No mapping was changed.\n")
        return 130
    finally:
        for device in opened:
            try:
                os.close(device["fd"])
            except OSError:
                pass

if __name__ == "__main__":
    sys.exit(main())
