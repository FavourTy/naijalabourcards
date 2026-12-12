"""Copy your checked cards into the Flutter app as one JSON file per language.

Usage:
    python scripts/export_app_cards.py --out ../rightful/assets/cards

Writes en.json, pcm.json, yo.json, ig.json, ha.json. Only cards that pass
validate_cards.py are exported, and each card gets its division, date and a link
to the full judgment from data/judgments.csv.

The app tells people the library is "checked by a person", so by default only
cards whose id is listed in data/reviewed.txt (one id per line, added after you
have read the card against the judgment) are exported. For testing, add
--include-unreviewed: those cards are exported without the "checked" label.
"""

import argparse
import csv
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))
from validate_cards import check  # noqa: E402

LANGS = {"en": ROOT / "data/cards/en"}
for code in ("pcm", "yo", "ig", "ha"):
    LANGS[code] = ROOT / f"data/cards/translated/{code}"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", required=True, help="the app's assets/cards folder")
    ap.add_argument("--include-unreviewed", action="store_true",
                    help="also export cards nobody has read yet (testing only)")
    args = ap.parse_args()
    out = Path(args.out).resolve()
    if not out.is_dir():
        sys.exit(f"{out} is not a folder. Point --out at the app's assets/cards folder.")

    meta = {}
    csv_path = ROOT / "data/judgments.csv"
    if csv_path.exists():
        with csv_path.open(encoding="utf-8") as f:
            meta = {r["id"]: r for r in csv.DictReader(f)}

    reviewed_file = ROOT / "data/reviewed.txt"
    reviewed = set()
    if reviewed_file.exists():
        reviewed = {l.strip() for l in reviewed_file.read_text().splitlines()
                    if l.strip() and not l.startswith("#")}
    english = {}
    for f in LANGS["en"].glob("*.json"):
        try:
            english[f.stem] = json.loads(f.read_text(encoding="utf-8"))
        except json.JSONDecodeError:
            pass

    for code, folder in LANGS.items():
        cards = []
        for f in sorted(folder.glob("*.json")):
            try:
                card = json.loads(f.read_text(encoding="utf-8"))
            except json.JSONDecodeError:
                print(f"  skip {code}/{f.name}: not valid JSON")
                continue
            src = ROOT / "data/text" / f"{f.stem}.txt"
            problems = check(card, src.read_text(encoding="utf-8") if src.exists() else "", code)
            if problems:
                print(f"  skip {code}/{f.name}: {problems[0]}")
                continue
            is_reviewed = f.stem in reviewed
            if not is_reviewed and not args.include_unreviewed:
                continue
            card["checked_by_person"] = is_reviewed
            # Translations keep the English card's worker_side.
            card.setdefault("worker_side", english.get(f.stem, {}).get("worker_side", "claimant"))
            m = meta.get(f.stem, {})
            card.setdefault("division", m.get("division", ""))
            card.setdefault("date", m.get("date", ""))
            num = re.fullmatch(r"nicn_(\d+)", f.stem)
            if num:
                card.setdefault("source_url", f"https://nicnadr.gov.ng/judgement/judgement.php?id={num.group(1)}")
            cards.append(card)
        if not cards:
            hint = "" if reviewed or args.include_unreviewed else " (add checked ids to data/reviewed.txt)"
            print(f"{code}: no cards to export, file not written{hint}")
            continue
        (out / f"{code}.json").write_text(json.dumps(cards, ensure_ascii=False, indent=1), encoding="utf-8")
        print(f"{code}: {len(cards)} cards -> {out / (code + '.json')}")


if __name__ == "__main__":
    main()
