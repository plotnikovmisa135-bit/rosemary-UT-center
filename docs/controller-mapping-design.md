# Universal controller mapping design

## Goal

Use a Terraria-style learn-by-press workflow. The app does not ship a mandatory
button layout for each controller model. The user chooses an action (for
example, Jump), presses a physical control, and the mapper stores that
control's identity as the binding.

## Input identity

Profiles are kept separately for each controller identity. A binding is identified by the physical input, not by an event node number:

- USB vendor/product ID when available;
- controller name (combined with VID:PID to select its saved profile);
- Linux event type and code;
- direction for signed axes and hats.

The /dev/input/eventN node is discovered at runtime and is never persisted.
The node number can change after unplugging/replugging or rebooting.

## Learning rules

- A button is captured on its key-down event (EV_KEY, value 1). Key-up and
  repeat events are ignored.
- An axis is captured only after crossing a movement threshold relative to its
  kernel-reported center and range. This filters idle jitter.
- Hat axes retain their signed direction, so left/right and up/down are four
  separate bindable controls.
- Trigger axes are treated as analog controls; their digital key event must not
  also be bound automatically, preventing duplicate activation.
- The capture operation ends after one recognized physical control.
- The learner is read-only: it does not grab the physical device,
  change permissions, or emit virtual events.

## Runtime modes

1. Direct — do not intercept or transform controller input.
2. Keyboard/mouse mapping — translate selected controls into virtual
   keyboard/mouse events through a narrowly scoped privileged service.

The first implementation should not enable exclusive device grabbing by
default. Some games may receive both the physical gamepad and mapped keyboard
events; the UI should explain this and offer an explicit per-profile exclusive
mode only after it has been tested.

## Next implementation stages

1. Complete cross-device learning and verify event identities on the Xbox 360
   and GameSir X5 Lite.
2. Add a profile format with action-to-control bindings and safe import/export.
3. Add a QML learn button beside each action and persist profiles in app data. (Implemented: profiles are keyed by USB VID:PID and controller name.)
4. Implement virtual output through /dev/uinput in the privileged bridge,
   with fixed supported event types and no arbitrary shell command interface.
5. Add analog stick deadzone/sensitivity settings and optional right-stick mouse
   emulation.

## Current prototype

tools/controller-learn.py is a standalone, read-only capture prototype for
Xenial Python 3. It detects USB gamepad-like devices by sysfs metadata and
prints one captured control as JSON. It is not yet connected to the app UI and
does not create or save a binding.


## Friendly control labels

The learner stores both the raw Linux event code and a display label. For the
Xbox 360 and GameSir X5 Lite, the UI uses familiar labels such as A/B/X/Y,
LB/RB, LT/RT, View/Back, Menu/Start, Guide, L3/R3, D-pad directions, and
Left/Right Stick directions. Raw event codes remain in the profile so the
friendly label never replaces the actual input identity.
