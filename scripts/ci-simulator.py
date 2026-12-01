#!/usr/bin/env python3
import json
import re
import subprocess
import sys


def version(runtime):
    match = re.search(r"iOS-(\d+)-(\d+)", runtime)
    return (int(match.group(1)), int(match.group(2))) if match else (0, 0)


name = sys.argv[1]
listing = json.loads(
    subprocess.check_output(["xcrun", "simctl", "list", "devices", "available", "--json"]))
runtimes = sorted(
    (runtime for runtime in listing["devices"] if "iOS" in runtime),
    key=version,
    reverse=True)
for runtime in runtimes:
    for device in listing["devices"][runtime]:
        if device["name"] == name:
            print(device["udid"])
            raise SystemExit
sys.exit(f"No available simulator named {name}")
