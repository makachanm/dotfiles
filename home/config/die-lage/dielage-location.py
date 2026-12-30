#!/usr/bin/env python3
"""Update Die Lage weather_locations to the current English city via ipwho.is."""

import json
import os
import pathlib
import subprocess
import urllib.request

CONFIG = pathlib.Path.home() / ".config" / "die-lage" / "config.json"
CACHE = pathlib.Path.home() / ".local" / "bin" / "dielage-cache.py"

if not CONFIG.is_file():
    raise SystemExit(0)

try:
    req = urllib.request.Request("https://ipwho.is/", headers={"User-Agent": "dielage-location/1.0"})
    with urllib.request.urlopen(req, timeout=8) as r:
        geo = json.loads(r.read().decode())
    if geo.get("success") is not True:
        raise SystemExit(0)
    loc = {
        "name": str(geo.get("city") or geo.get("region") or "Current Location").strip(),
        "lat": round(float(geo["latitude"]), 4),
        "lon": round(float(geo["longitude"]), 4),
    }
except Exception:
    raise SystemExit(0)

cfg = json.loads(CONFIG.read_text(encoding="utf-8"))
if cfg.get("weather_locations") == [loc]:
    raise SystemExit(0)

cfg["weather_locations"] = [loc]
tmp = CONFIG.with_name(f"{CONFIG.name}.tmp.{os.getpid()}")
tmp.write_text(json.dumps(cfg, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
tmp.chmod(0o600)
tmp.replace(CONFIG)

if CACHE.is_file():
    subprocess.run([str(CACHE), "--block", "weather"], check=False)
