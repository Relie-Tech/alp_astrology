#!/usr/bin/env python3
"""Build offline location seed from GeoNames (cities15000 + admin1 + countryInfo)."""

from __future__ import annotations

import json
import io
import sys
import urllib.request
import zipfile
from pathlib import Path

GEONAMES_BASE = "https://download.geonames.org/export/dump"
OUTPUT = (
    Path(__file__).resolve().parents[1]
    / "apps"
    / "mobile_app"
    / "assets"
    / "locations"
    / "locations_seed.jsonl"
)


def download(url: str) -> bytes:
    print(f"Downloading {url} ...")
    with urllib.request.urlopen(url, timeout=120) as response:
        return response.read()


def load_country_names() -> dict[str, str]:
    raw = download(f"{GEONAMES_BASE}/countryInfo.txt").decode("utf-8")
    countries: dict[str, str] = {}
    for line in raw.splitlines():
        if not line or line.startswith("#"):
            continue
        parts = line.split("\t")
        if len(parts) < 5:
            continue
        code = parts[0].strip()
        name = parts[4].strip()
        if code and name:
            countries[code] = name
    return countries


def load_admin1_names() -> dict[str, str]:
    raw = download(f"{GEONAMES_BASE}/admin1CodesASCII.txt").decode("utf-8")
    admin1: dict[str, str] = {}
    for line in raw.splitlines():
        if not line:
            continue
        parts = line.split("\t")
        if len(parts) < 2:
            continue
        code = parts[0].strip()
        name = parts[1].strip()
        if code and name:
            admin1[code] = name
    return admin1


def make_location_id(country: str, state: str, city: str) -> str:
    return f"{country.lower()}|{state.lower()}|{city.lower()}"


def main() -> int:
    countries = load_country_names()
    admin1 = load_admin1_names()

    zip_bytes = download(f"{GEONAMES_BASE}/cities15000.zip")
    rows: list[dict[str, object]] = []
    seen: set[str] = set()

    with zipfile.ZipFile(io.BytesIO(zip_bytes)) as archive:
        txt_name = next(n for n in archive.namelist() if n.endswith(".txt"))
        with archive.open(txt_name) as handle:
            for raw_line in handle:
                line = raw_line.decode("utf-8").rstrip("\n")
                parts = line.split("\t")
                if len(parts) < 18:
                    continue

                city = parts[1].strip()
                country_code = parts[8].strip()
                admin1_code = parts[10].strip()
                latitude = float(parts[4])
                longitude = float(parts[5])
                timezone = parts[17].strip()

                if not city or not country_code or not timezone:
                    continue

                country = countries.get(country_code, country_code)
                state_key = f"{country_code}.{admin1_code}" if admin1_code else ""
                state = admin1.get(state_key, admin1_code or "—")

                location_id = make_location_id(country, state, city)
                if location_id in seen:
                    continue
                seen.add(location_id)

                rows.append(
                    {
                        "locationId": location_id,
                        "country": country,
                        "state": state,
                        "city": city,
                        "latitude": latitude,
                        "longitude": longitude,
                        "timezone": timezone,
                    }
                )

    rows.sort(key=lambda r: (str(r["country"]), str(r["state"]), str(r["city"])))

    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    with OUTPUT.open("w", encoding="utf-8") as out:
        for row in rows:
            out.write(json.dumps(row, ensure_ascii=False) + "\n")

    print(f"Wrote {len(rows)} locations to {OUTPUT}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
