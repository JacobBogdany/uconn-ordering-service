"""Refresh a demo snapshot of UConn Dining's public retail location directory.

This deliberately scrapes the public retail-hours page only. It does not include
dining halls, food franchises, or event-only mobile catering, and it never writes
to Supabase. The resulting JSON is a source snapshot for team review/seed work.
"""

from __future__ import annotations

import argparse
from datetime import datetime, timezone
from html.parser import HTMLParser
import json
from pathlib import Path
import re
import sys
import unicodedata
from urllib.error import URLError
from urllib.parse import urljoin
from urllib.request import Request, urlopen


SOURCE_URL = "https://dining.uconn.edu/retail-hours/"
DEFAULT_OUTPUT = Path(__file__).resolve().parents[1] / "data" / "uconn_retail_locations.json"


def normalize(value: str) -> str:
    value = value.replace("ß", "ss").replace("&", " and ")
    value = unicodedata.normalize("NFKD", value)
    value = "".join(ch for ch in value if not unicodedata.combining(ch))
    value = re.sub(r"[^a-z0-9]+", " ", value.casefold())
    return " ".join(value.split())


# The directory is the public source for names/schedules; this small registry
# adds stable demo slugs and campus/category labels that the page does not encode.
LOCATION_REGISTRY = [
    ("beanery", "Beanery Cafe", ("beanery cafe", "beanery"), "cafe", "Storrs"),
    ("bookworms", "Bookworms Cafe", ("bookworms cafe", "bookworms cafe"), "cafe", "Storrs"),
    ("crossroads", "CrossRoads Cafe", ("crossroads cafe", "crossroads"), "cafe", "Storrs"),
    ("nanobyte", "nanoByte Cafe", ("nanobyte cafe", "nanobyte"), "cafe", "Storrs"),
    ("market-cafe", "Market Cafe", ("market cafe",), "cafe", "Storrs"),
    ("union-central-exchange", "Union Central Exchange C-Store", ("convenience store",), "retail", "Storrs"),
    ("earth-wok-and-fire", "Earth, Wok & Fire", ("earth wok and fire", "earth wok fire"), "eatery", "Storrs"),
    ("sambazon-acai", "SAMBAZON Açaí Bowls", ("sambazon acai bowls", "sambazon"), "eatery", "Storrs"),
    ("the-coop", "The Coop", ("the coop", "coop"), "eatery", "Storrs"),
    ("union-street-market", "Union Street Market", ("union street market",), "eatery", "Storrs"),
    ("dairy-bar", "Dairy Bar", ("dairy bar",), "retail", "Storrs"),
    ("food-truck", "Food Truck", ("food truck",), "seasonal-retail", "Storrs"),
    ("mango", "Mango", ("mango",), "eatery", "Storrs"),
    ("morts-cafe", "Mort's Cafe", ("morts cafe", "morts"), "cafe", "Avery Point"),
    ("brown-family-campus-center-cafe", "Brown Family Campus Center Cafe", ("brown family campus center cafe",), "cafe", "School of Law"),
    ("hartford-times-cafe", "Hartford Times Cafe", ("hartford times cafe",), "cafe", "Hartford"),
]


class SectionParser(HTMLParser):
    """Collect visible heading sections and their text/links using stdlib only."""

    def __init__(self) -> None:
        super().__init__(convert_charrefs=True)
        self.sections: list[dict] = []
        self._heading_tag: str | None = None
        self._heading_parts: list[str] = []
        self._body_parts: list[str] = []
        self._anchor_href: str | None = None
        self._anchor_parts: list[str] = []
        self._links: list[dict[str, str]] = []

    def _finish(self) -> None:
        if self._heading_tag:
            self.sections.append({
                "level": int(self._heading_tag[1]),
                "heading": " ".join("".join(self._heading_parts).split()),
                "text": " ".join("".join(self._body_parts).split()),
                "links": self._links,
            })
        self._heading_tag = None
        self._heading_parts = []
        self._body_parts = []
        self._links = []

    def handle_starttag(self, tag: str, attrs) -> None:
        if tag in {"h1", "h2", "h3", "h4", "h5", "h6"}:
            self._finish()
            self._heading_tag = tag
            return
        if tag == "a":
            self._anchor_href = dict(attrs).get("href")
            self._anchor_parts = []

    def handle_endtag(self, tag: str) -> None:
        if self._heading_tag == tag:
            self._finish()
        elif tag == "a" and self._anchor_href:
            label = " ".join("".join(self._anchor_parts).split())
            self._links.append({"label": label, "href": self._anchor_href})
            self._anchor_href = None
            self._anchor_parts = []

    def handle_data(self, data: str) -> None:
        if self._heading_tag:
            if self._heading_parts:
                self._heading_parts.append(" ")
            self._heading_parts.append(data)
            return
        if self._body_parts:
            self._body_parts.append(" ")
        self._body_parts.append(data)
        if self._anchor_href:
            self._anchor_parts.append(data)


def fetch_directory(url: str = SOURCE_URL) -> str:
    request = Request(url, headers={"User-Agent": "HuskyBite-demo-location-refresh/1.0"})
    with urlopen(request, timeout=20) as response:
        if response.status != 200:
            raise RuntimeError(f"UConn retail directory returned HTTP {response.status}")
        charset = response.headers.get_content_charset() or "utf-8"
        return response.read().decode(charset, errors="replace")


def extract_locations(html: str) -> list[dict]:
    parser = SectionParser()
    parser.feed(html)
    sections_by_key: dict[str, dict] = {}
    for section in parser.sections:
        key = normalize(section["heading"])
        if key:
            sections_by_key[key] = section

    locations = []
    missing = []
    for slug, display_name, aliases, category, campus in LOCATION_REGISTRY:
        section = next((sections_by_key.get(normalize(alias)) for alias in aliases if sections_by_key.get(normalize(alias))), None)
        if section is None:
            missing.append(display_name)
            continue

        text = section["text"]
        location_match = re.search(r"\bLocation\s*:\s*(.+?)(?=\b(?:Menu|Info)\b|$)", text, re.IGNORECASE)
        building = location_match.group(1).strip(" .;,") if location_match else ""
        schedule = []
        for part in re.split(r"(?<=[.!])\s+|\s{2,}", text):
            clean = " ".join(part.split()).strip(" .;,")
            if not clean:
                continue
            if re.search(r"\b(Monday|Tuesday|Wednesday|Thursday|Friday|Saturday|Sunday|Closed for the season|Check .* current hours)\b", clean, re.IGNORECASE):
                schedule.append(clean)
        hours_text = "; ".join(dict.fromkeys(schedule)) or "See UConn Dining for current hours"

        menu_link = next((urljoin(SOURCE_URL, link["href"]) for link in section["links"]
                          if "menu" in link["label"].casefold()), None)
        locations.append({
            "slug": slug,
            "name": display_name,
            "category": category,
            "campus": campus,
            "building": building,
            "hours_text": hours_text,
            "source_url": SOURCE_URL,
            "menu_url": menu_link,
            "directory_heading": section["heading"],
            "ordering_ready": False,
        })

    if missing:
        raise RuntimeError("Directory headings changed or were not found: " + ", ".join(missing))
    return locations


def main() -> int:
    argp = argparse.ArgumentParser(description=__doc__)
    argp.add_argument("--output", type=Path, default=DEFAULT_OUTPUT, help="JSON output file (default: backend/data/uconn_retail_locations.json)")
    argp.add_argument("--stdout", action="store_true", help="Print JSON instead of writing the file")
    args = argp.parse_args()

    try:
        locations = extract_locations(fetch_directory())
    except (URLError, TimeoutError, RuntimeError) as exc:
        print(f"Scrape failed; no output was written: {exc}", file=sys.stderr)
        return 1

    payload = {
        "source": SOURCE_URL,
        "scraped_at": datetime.now(timezone.utc).isoformat(),
        "scope": "UConn Dining retail and cafes only; dining halls, private franchises, and event-only truck rental excluded.",
        "schedule_note": "The source schedule is term-dependent and can change; verify the linked UConn page before treating a venue as open.",
        "locations": locations,
    }
    rendered = json.dumps(payload, ensure_ascii=False, indent=2) + "\n"
    if args.stdout:
        print(rendered, end="")
        return 0

    args.output.parent.mkdir(parents=True, exist_ok=True)
    temp_path = args.output.with_suffix(args.output.suffix + ".tmp")
    temp_path.write_text(rendered, encoding="utf-8")
    temp_path.replace(args.output)
    print(f"Wrote {len(locations)} UConn retail locations to {args.output}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
