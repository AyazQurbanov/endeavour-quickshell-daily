#!/usr/bin/env python3
"""Async weather helper for Quickshell using Open-Meteo with wttr.in fallback."""

from __future__ import annotations

import argparse
import json
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

CACHE_FILE = Path.home() / ".cache" / "endeavour-quickshell-daily" / "weather.json"
USER_AGENT = "endeavour-quickshell-daily/1.0 (https://github.com/AyazQurbanov/endeavour-quickshell-daily)"
TIMEOUT = 8


def http_json(url: str) -> dict:
    req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT, "Accept": "application/json"})
    with urllib.request.urlopen(req, timeout=TIMEOUT) as resp:
        return json.loads(resp.read().decode("utf-8"))


def map_wmo(code: int, is_day: bool, precipitation: float) -> tuple[str, str]:
    no_rain = ", no rain" if precipitation <= 0.0 else ""
    if code == 0:
        return ("Clear sky", "clear-day" if is_day else "clear-night")
    if code == 1:
        return ("Mainly clear" + no_rain, "partly-cloudy-day" if is_day else "partly-cloudy-night")
    if code == 2:
        return ("Partly cloudy" + no_rain, "partly-cloudy-day" if is_day else "partly-cloudy-night")
    if code == 3:
        return ("Overcast" + no_rain, "cloudy")
    if code in (45, 48):
        return ("Foggy", "fog")
    if code in (51, 53, 55, 56, 57):
        return ("Light drizzle", "rain")
    if code in (61, 63, 66, 80):
        return ("Light rain", "rain")
    if code in (65, 67, 81, 82):
        return ("Heavy rain", "rain")
    if code in (71, 73, 75, 77, 85, 86):
        return ("Snowfall", "snow")
    if code in (95, 96, 99):
        return ("Thunderstorm", "thunder")
    return ("Cloudy" + no_rain, "cloudy")


def resolve_ip_location() -> tuple[str, float, float]:
    try:
        data = http_json("https://ipwho.is/")
        if data.get("success") is not False and "latitude" in data and "longitude" in data:
            city = str(data.get("city") or data.get("region") or "Local").strip()
            return city, float(data["latitude"]), float(data["longitude"])
    except Exception:
        pass

    data = http_json("https://ipapi.co/json/")
    city = str(data.get("city") or data.get("region") or "Local").strip()
    return city, float(data["latitude"]), float(data["longitude"])


def geocode_city(city_query: str) -> tuple[str, float, float]:
    encoded = urllib.parse.quote(city_query)
    url = f"https://geocoding-api.open-meteo.com/v1/search?name={encoded}&count=1&language=en&format=json"
    data = http_json(url)
    results = data.get("results") or []
    if not results:
        raise ValueError(f"City not found: {city_query}")
    top = results[0]
    name = str(top.get("name") or city_query).strip()
    return name, float(top["latitude"]), float(top["longitude"])


def fetch_open_meteo(city: str, unit: str) -> dict:
    if not city or city.strip().lower() == "auto":
        resolved_city, lat, lon = resolve_ip_location()
    else:
        resolved_city, lat, lon = geocode_city(city.strip())

    temp_unit = "fahrenheit" if unit.upper() == "F" else "celsius"
    url = (
        "https://api.open-meteo.com/v1/forecast"
        f"?latitude={lat:.4f}&longitude={lon:.4f}"
        "&current=temperature_2m,weather_code,is_day,precipitation"
        f"&temperature_unit={temp_unit}&timezone=auto"
    )
    data = http_json(url)
    current = data.get("current") or {}
    temp = round(float(current["temperature_2m"]))
    code = int(current.get("weather_code", 0))
    is_day = bool(int(current.get("is_day", 1)))
    precip = float(current.get("precipitation", 0.0) or 0.0)
    condition, icon = map_wmo(code, is_day, precip)
    return {
        "ok": True,
        "city": resolved_city,
        "temperature": temp,
        "unit": "F" if temp_unit == "fahrenheit" else "C",
        "condition": condition,
        "icon": icon,
        "isDay": is_day,
        "source": "open-meteo",
        "stale": False,
        "timestamp": int(time.time()),
    }


def fetch_wttr(city: str, unit: str) -> dict:
    target = "" if (not city or city.strip().lower() == "auto") else urllib.parse.quote(city.strip())
    data = http_json(f"https://wttr.in/{target}?format=j1")
    current = (data.get("current_condition") or [{}])[0]
    area = (data.get("nearest_area") or [{}])[0]
    use_f = unit.upper() == "F"
    temp = round(float(current["temp_F" if use_f else "temp_C"]))
    desc = str(((current.get("weatherDesc") or [{}])[0]).get("value") or "Clear").strip()
    area_name = str(((area.get("areaName") or [{}])[0]).get("value") or city or "Local").strip()
    lower = desc.lower()
    if "thunder" in lower or "storm" in lower:
        icon = "thunder"
    elif "snow" in lower or "sleet" in lower or "ice" in lower:
        icon = "snow"
    elif "rain" in lower or "drizzle" in lower or "shower" in lower:
        icon = "rain"
    elif "fog" in lower or "mist" in lower or "haze" in lower:
        icon = "fog"
    elif "partly" in lower:
        icon = "partly-cloudy-day"
    elif "cloud" in lower or "overcast" in lower:
        icon = "cloudy"
    else:
        icon = "clear-day"

    return {
        "ok": True,
        "city": area_name if area_name else (city or "Local"),
        "temperature": temp,
        "unit": "F" if use_f else "C",
        "condition": desc,
        "icon": icon,
        "isDay": True,
        "source": "wttr.in",
        "stale": False,
        "timestamp": int(time.time()),
    }


def load_cache(cache_key: str) -> dict | None:
    try:
        raw = json.loads(CACHE_FILE.read_text(encoding="utf-8"))
        if raw.get("cacheKey") == cache_key and raw.get("payload", {}).get("ok"):
            return raw["payload"]
    except Exception:
        return None
    return None


def save_cache(cache_key: str, payload: dict) -> None:
    try:
        CACHE_FILE.parent.mkdir(parents=True, exist_ok=True)
        CACHE_FILE.write_text(json.dumps({"cacheKey": cache_key, "payload": payload}), encoding="utf-8")
    except Exception:
        pass


def main() -> int:
    parser = argparse.ArgumentParser(description="Fetch current weather for Quickshell.")
    parser.add_argument("--city", default="auto", help="City name or 'auto'")
    parser.add_argument("--unit", default="C", choices=["C", "F", "c", "f"], help="Temperature unit")
    parser.add_argument("--cache-ttl", type=int, default=900, help="Cache TTL in seconds")
    parser.add_argument("--force", action="store_true", help="Bypass fresh cache")
    args = parser.parse_args()

    unit = args.unit.upper()
    city = args.city.strip() or "auto"
    cache_key = f"{city.lower()}::{unit}"
    cached = load_cache(cache_key)

    if cached and not args.force:
        age = time.time() - float(cached.get("timestamp", 0))
        if age < max(60, args.cache_ttl):
            print(json.dumps(cached, ensure_ascii=False))
            return 0

    try:
        payload = fetch_open_meteo(city, unit)
        save_cache(cache_key, payload)
        print(json.dumps(payload, ensure_ascii=False))
        return 0
    except Exception:
        pass

    try:
        payload = fetch_wttr(city, unit)
        save_cache(cache_key, payload)
        print(json.dumps(payload, ensure_ascii=False))
        return 0
    except Exception as exc:
        if cached:
            stale = dict(cached)
            stale["stale"] = True
            print(json.dumps(stale, ensure_ascii=False))
            return 0
        fallback = {
            "ok": False,
            "city": "Offline" if city.lower() == "auto" else city,
            "temperature": None,
            "unit": unit,
            "condition": "Weather unavailable",
            "icon": "cloudy",
            "error": str(exc),
        }
        print(json.dumps(fallback, ensure_ascii=False))
        return 0


if __name__ == "__main__":
    sys.exit(main())
