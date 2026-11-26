#!/usr/bin/env python3
"""Read a single key press and print its Hyprland keycode."""

from contextlib import ExitStack
from selectors import DefaultSelector, EVENT_READ
import sys
from time import monotonic

from evdev import InputDevice, ecodes, list_devices


def capture_key():
    with ExitStack() as stack:
        selector = stack.enter_context(DefaultSelector())
        for path in list_devices():
            try:
                device = InputDevice(path)
            except OSError:
                continue
            stack.callback(device.close)
            keys = device.capabilities().get(ecodes.EV_KEY, [])
            if any(0 < key < ecodes.BTN_MISC or key >= ecodes.KEY_OK for key in keys):
                selector.register(device, EVENT_READ)

        if not selector.get_map():
            print("Устройства с клавишами не найдены.", file=sys.stderr)
            return None

        print("Нажмите Fn или другую клавишу в течение 15 секунд. Esc — пропустить.", file=sys.stderr)
        deadline = monotonic() + 15
        while (remaining := deadline - monotonic()) > 0 and selector.get_map():
            for entry, _ in selector.select(remaining):
                device = entry.fileobj
                try:
                    for event in device.read():
                        if event.type != ecodes.EV_KEY or event.value != 1:
                            continue
                        if event.code == ecodes.KEY_ESC:
                            return None
                        if 0 < event.code < ecodes.BTN_MISC or event.code >= ecodes.KEY_OK:
                            # Hyprland expects XKB keycodes, which are evdev codes + 8.
                            return event.code + 8
                except BlockingIOError:
                    continue
                except OSError:
                    selector.unregister(device)

    return None


if __name__ == "__main__":
    keycode = capture_key()
    if keycode is None:
        sys.exit(1)
    print(keycode)
