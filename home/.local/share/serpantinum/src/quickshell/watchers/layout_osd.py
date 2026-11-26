#!/usr/bin/env python3
"""Observe Hyprland's main keyboard; emit initial layout and subsequent changes."""
import json
import os
import socket
import subprocess
import time


def current_keyboard():
    result = subprocess.run(['hyprctl', 'devices', '-j'], capture_output=True, text=True, timeout=3)
    if result.returncode:
        return {}
    keyboards = json.loads(result.stdout).get('keyboards', [])
    main = next((k for k in keyboards if k.get('main')), keyboards[0] if keyboards else {})
    return main


def current_layout():
    return current_keyboard().get('active_keymap', '')


def watch():
    last = ''
    while True:
        try:
            path = os.path.join(os.environ['XDG_RUNTIME_DIR'], 'hypr',
                                os.environ['HYPRLAND_INSTANCE_SIGNATURE'], '.socket2.sock')
            with socket.socket(socket.AF_UNIX) as connection:
                connection.connect(path)
                keyboard = current_keyboard()
                main_name = keyboard.get("name", "")
                layout = keyboard.get("active_keymap", "")
                if layout and layout != last:
                    print(layout, flush=True)
                    last = layout
                with connection.makefile() as events:
                    for event in events:
                        if not event.startswith('activelayout>>'):
                            continue
                        # The event already contains the new layout. Do not queue
                        # per-device subprocesses behind one physical key press.
                        name, separator, layout = event.strip().partition('>>')[2].partition(',')
                        if not separator or (main_name and name != main_name):
                            continue
                        if layout and layout != last:
                            print(layout, flush=True)
                            last = layout
        except (OSError, ValueError, KeyError, subprocess.SubprocessError):
            pass
        time.sleep(2)


if __name__ == '__main__':
    watch()
