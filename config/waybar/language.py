"""Show Hyprland's active layout, including the custom RPD keymap."""

import json
import os
import socket
import subprocess
from pathlib import Path

LABELS = {"English (US)": "US", "Russian": "RU", "English (RPD)": "RPD"}


def show(layout):
    print(json.dumps({"text": LABELS.get(layout, layout), "tooltip": layout}), flush=True)


def main():
    runtime = Path(os.environ["XDG_RUNTIME_DIR"]) / "hypr" / os.environ["HYPRLAND_INSTANCE_SIGNATURE"]
    with socket.socket(socket.AF_UNIX) as events:
        events.connect(str(runtime / ".socket2.sock"))
        keyboards = json.loads(subprocess.check_output(["hyprctl", "-j", "devices"]))["keyboards"]
        show(next(k["active_keymap"] for k in keyboards if k["main"]))
        for line in events.makefile():
            if line.startswith("activelayout>>"):
                show(line.rstrip().split(",", 1)[1])


if __name__ == "__main__":
    main()
