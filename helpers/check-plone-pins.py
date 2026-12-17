"""Check that docker-bake.hcl uses the ZEO version each Plone release pins.

Reads the release matrix from `docker buildx bake --print` and compares it
with https://dist.plone.org/release/<plone>-latest/constraints.txt.
"""
import json
import re
import subprocess
import sys
import urllib.request

CONSTRAINTS = "https://dist.plone.org/release/{}-latest/constraints.txt"


def bake_releases():
    out = subprocess.run(
        ["docker", "buildx", "bake", "--print", "zeo"],
        check=True, capture_output=True, text=True,
    ).stdout
    for name, target in sorted(json.loads(out)["target"].items()):
        yield name, target["args"]["PLONE_VERSION"], target["args"]["ZEO_VERSION"]


def plone_zeo_pin(plone):
    with urllib.request.urlopen(CONSTRAINTS.format(plone), timeout=30) as resp:
        text = resp.read().decode()
    match = re.search(r"^ZEO==(\S+)", text, re.MULTILINE | re.IGNORECASE)
    return match.group(1) if match else None


def same_version(a, b):
    # "6.3" and "6.3.0" are the same release.
    def norm(v):
        parts = v.split(".")
        while len(parts) > 1 and parts[-1] == "0":
            parts.pop()
        return parts
    return norm(a) == norm(b)


failed = False
for name, plone, zeo in bake_releases():
    pin = plone_zeo_pin(plone)
    ok = pin is not None and same_version(pin, zeo)
    failed |= not ok
    print(f"{'ok  ' if ok else 'FAIL'} {name}: Plone {plone} pins ZEO {pin}, image has {zeo}")
sys.exit(1 if failed else 0)
