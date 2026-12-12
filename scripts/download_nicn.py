"""Step 2 (bulk): download NICN judgment pages politely.

ONLY run this after the National Industrial Court has replied to your email
and agreed. Until then, save pages by hand (see the runbook, Step 2).

Usage:
    python scripts/download_nicn.py --ids 9100-9150
    python scripts/download_nicn.py --ids 9108,9112,9120

What it does to stay polite and safe:
  * checks the site's robots.txt and stops if downloading is not allowed
  * waits DELAY seconds between pages (default 8)
  * skips pages you already have, so it can be stopped and restarted
  * saves pages that look empty to data/raw_html/_empty/ instead of mixing them in
"""

import argparse
import sys
import time
import urllib.robotparser
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RAW = ROOT / "data" / "raw_html"
EMPTY = RAW / "_empty"
BASE = "https://nicnadr.gov.ng/judgement/judgement.php?id={}"
USER_AGENT = "NaijaLabourCards-research/0.1 (M.Eng research project; contact: see README)"


def parse_ids(spec: str):
    ids = []
    for part in spec.split(","):
        part = part.strip()
        if "-" in part:
            a, b = part.split("-", 1)
            ids.extend(range(int(a), int(b) + 1))
        elif part:
            ids.append(int(part))
    return ids


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--ids", required=True, help="e.g. 9100-9150 or 9108,9112")
    ap.add_argument("--delay", type=float, default=8.0, help="seconds between requests (min 5)")
    ap.add_argument("--i-have-permission", action="store_true",
                    help="confirm the court has agreed to bulk download")
    args = ap.parse_args()
    if not args.i_have_permission:
        sys.exit("Stop: only bulk-download after the court agrees. Re-run with --i-have-permission once it has.")
    delay = max(args.delay, 5.0)

    try:
        import requests
    except ImportError:
        sys.exit("Missing package: run  pip install requests")

    rp = urllib.robotparser.RobotFileParser("https://nicnadr.gov.ng/robots.txt")
    try:
        rp.read()
    except Exception:
        print("Could not read robots.txt; continuing carefully with the long delay.")
    if rp.mtime() and not rp.can_fetch(USER_AGENT, BASE.format(1)):
        sys.exit("robots.txt does not allow downloading judgment pages. Ask the court for a bulk copy instead.")

    RAW.mkdir(parents=True, exist_ok=True)
    EMPTY.mkdir(parents=True, exist_ok=True)
    session = requests.Session()
    session.headers["User-Agent"] = USER_AGENT

    for jid in parse_ids(args.ids):
        out = RAW / f"nicn_{jid}.html"
        if out.exists() or (EMPTY / out.name).exists():
            continue
        try:
            r = session.get(BASE.format(jid), timeout=60)
        except requests.RequestException as e:
            print(f"  {jid}: network error ({e}); will retry next run")
            time.sleep(delay * 2)
            continue
        if r.status_code == 429 or r.status_code >= 500:
            print(f"  {jid}: server busy ({r.status_code}); pausing 2 minutes")
            time.sleep(120)
            continue
        if r.status_code != 200:
            print(f"  {jid}: HTTP {r.status_code}, skipped")
            time.sleep(delay)
            continue
        text_len = len(r.text)
        target = out if text_len > 15000 and "NICN" in r.text.upper() else EMPTY / out.name
        target.write_bytes(r.content)
        print(f"  {jid}: saved ({text_len:,} chars){'' if target == out else '  -> looks empty, put in _empty/'}")
        time.sleep(delay)


if __name__ == "__main__":
    main()
