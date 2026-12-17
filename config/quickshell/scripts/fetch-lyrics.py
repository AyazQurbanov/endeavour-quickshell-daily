#!/usr/bin/env python3
"""Synced lyrics fetcher using LRCLIB API with local disk caching."""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

CACHE_DIR = Path.home() / ".cache" / "endeavour-quickshell-daily" / "lyrics"
USER_AGENT = "endeavour-quickshell-daily/1.0 (https://github.com/AyazQurbanov/endeavour-quickshell-daily)"
TIMEOUT = 7
HIT_TTL = 14 * 24 * 3600
MISS_TTL = 6 * 3600

TIMESTAMP_RE = re.compile(r"\[(\d{1,3}):(\d{2})(?:\.(\d{1,3}))?\]")


def parse_lrc(raw: str) -> list[dict]:
    entries: list[dict] = []
    for line in raw.splitlines():
        matches = list(TIMESTAMP_RE.finditer(line))
        if not matches:
            continue
        lyric_text = TIMESTAMP_RE.sub("", line).strip()
        for match in matches:
            minutes = int(match.group(1))
            seconds = int(match.group(2))
            frac = match.group(3) or "0"
            if len(frac) == 1:
                ms = int(frac) * 100
            elif len(frac) == 2:
                ms = int(frac) * 10
            else:
                ms = int(frac[:3])
            timestamp = minutes * 60.0 + seconds + ms / 1000.0
            entries.append({"time": round(timestamp, 3), "text": lyric_text})
    entries.sort(key=lambda item: item["time"])
    return entries


def http_json(url: str) -> object | None:
    req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT, "Accept": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=TIMEOUT) as resp:
            return json.loads(resp.read().decode("utf-8"))
    except urllib.error.HTTPError as err:
        if err.code == 404:
            return None
        raise


def fetch_lrclib(artist: str, title: str, album: str, duration: float) -> dict:
    params: dict[str, str] = {"track_name": title}
    if artist:
        params["artist_name"] = artist
    if album:
        params["album_name"] = album
    if duration > 1:
        params["duration"] = str(round(duration))

    exact = http_json("https://lrclib.net/api/get?" + urllib.parse.urlencode(params))
    if isinstance(exact, dict) and exact.get("syncedLyrics"):
        lines = parse_lrc(str(exact["syncedLyrics"]))
        if lines:
            return {"ok": True, "hasSynced": True, "lines": lines}

    search_params: dict[str, str] = {"track_name": title}
    if artist:
        search_params["artist_name"] = artist
    results = http_json("https://lrclib.net/api/search?" + urllib.parse.urlencode(search_params))
    if isinstance(results, list):
        candidates = [item for item in results if isinstance(item, dict) and item.get("syncedLyrics")]
        if duration > 1 and candidates:
            candidates.sort(key=lambda item: abs(float(item.get("duration") or 0) - duration))
        for item in candidates:
            lines = parse_lrc(str(item["syncedLyrics"]))
            if lines:
                return {"ok": True, "hasSynced": True, "lines": lines}

    return {"ok": True, "hasSynced": False, "lines": []}


def main() -> int:
    parser = argparse.ArgumentParser(description="Fetch synced LRC lyrics from LRCLIB.")
    parser.add_argument("--artist", default="")
    parser.add_argument("--title", default="")
    parser.add_argument("--album", default="")
    parser.add_argument("--duration", type=float, default=0.0)
    args = parser.parse_args()

    artist = args.artist.strip()
    title = args.title.strip()
    album = args.album.strip()
    if not title:
        print(json.dumps({"ok": False, "hasSynced": False, "lines": []}))
        return 0

    key_src = f"{artist.lower()}|{title.lower()}|{album.lower()}|{round(args.duration)}"
    cache_path = CACHE_DIR / (hashlib.sha1(key_src.encode("utf-8")).hexdigest() + ".json")

    try:
        if cache_path.is_file():
            cached = json.loads(cache_path.read_text(encoding="utf-8"))
            ttl = HIT_TTL if cached.get("hasSynced") else MISS_TTL
            if time.time() - float(cached.get("timestamp", 0)) < ttl:
                print(json.dumps(cached, ensure_ascii=False))
                return 0
    except Exception:
        pass

    try:
        payload = fetch_lrclib(artist, title, album, args.duration)
        payload["timestamp"] = int(time.time())
        try:
            CACHE_DIR.mkdir(parents=True, exist_ok=True)
            cache_path.write_text(json.dumps(payload, ensure_ascii=False), encoding="utf-8")
        except Exception:
            pass
        print(json.dumps(payload, ensure_ascii=False))
    except Exception:
        print(json.dumps({"ok": False, "hasSynced": False, "lines": []}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
