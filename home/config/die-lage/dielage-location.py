#!/usr/bin/env python3
"""Detect approximate current location via IP geolocation and prepend it to Die Lage weather_locations."""

from __future__ import annotations

import json
import os
import pathlib
import subprocess
import sys
import urllib.error
import urllib.request

CONFIG_PATH = pathlib.Path.home() / ".config" / "die-lage" / "config.json"
CACHE_BIN = pathlib.Path.home() / ".local" / "bin" / "dielage-cache.py"
AUTO_PREFIX = "현재 위치"


def fetch_json(url: str, timeout: float = 8.0) -> dict:
    req = urllib.request.Request(url, headers={"User-Agent": "dielage-location/1.0"})
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        return json.loads(resp.read().decode("utf-8"))


def detect_location() -> tuple[str, float, float] | None:
    providers = [
        ("https://ipwho.is/", lambda d: d.get("success") is True),
        ("https://get.geojs.io/v1/ip/geo.json", lambda d: "latitude" in d and "longitude" in d),
    ]
    for url, ok in providers:
        try:
            data = fetch_json(url)
            if not isinstance(data, dict) or not ok(data):
                continue
            lat = round(float(data["latitude"]), 4)
            lon = round(float(data["longitude"]), 4)
            city = str(data.get("city") or data.get("region") or "").strip()
            label = f"{AUTO_PREFIX} ({city})" if city else AUTO_PREFIX
            return label, lat, lon
        except (urllib.error.URLError, TimeoutError, ValueError, KeyError, json.JSONDecodeError) as exc:
            print(f"dielage-location: {url} failed: {exc}", file=sys.stderr)
    return None


def same_entry(a: dict, label: str, lat: float, lon: float) -> bool:
    try:
        return (
            a.get("name") == label
            and abs(float(a["lat"]) - lat) < 0.001
            and abs(float(a["lon"]) - lon) < 0.001
        )
    except (KeyError, TypeError, ValueError):
        return False


def main() -> int:
    if not CONFIG_PATH.is_file():
        return 0

    detected = detect_location()
    if detected is None:
        return 0

    label, lat, lon = detected
    config = json.loads(CONFIG_PATH.read_text(encoding="utf-8"))
    existing = config.get("weather_locations")
    if not isinstance(existing, list):
        existing = []

    if existing and same_entry(existing[0], label, lat, lon):
        return 0

    static_locations = [
        entry for entry in existing
        if isinstance(entry, dict) and not str(entry.get("name", "")).startswith(AUTO_PREFIX)
    ]
    config["weather_locations"] = [{"name": label, "lat": lat, "lon": lon}] + static_locations

    tmp = CONFIG_PATH.with_name(f"{CONFIG_PATH.name}.tmp.{os.getpid()}")
    try:
        tmp.write_text(json.dumps(config, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        tmp.chmod(0o600)
        tmp.replace(CONFIG_PATH)
    except BaseException:
        tmp.unlink(missing_ok=True)
        raise

    if CACHE_BIN.is_file():
        subprocess.run([str(CACHE_BIN), "--block", "weather"], check=False)

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
