"""Step 4b: check every card for format errors and made-up facts.

Usage:
    python scripts/validate_cards.py              # English cards
    python scripts/validate_cards.py --lang yo    # a translated set (format checks only)

It never changes a card. It prints a list of problems and writes
data/card_check.csv so you know which cards to fix by hand.
"""

import argparse
import csv
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TEXT = ROOT / "data" / "text"
WORKER_SIDES = {"claimant", "defendant", "none"}
OUTCOMES = {"claimant_won", "claimant_partly_won", "claimant_lost",
            "case_struck_out", "objection_upheld", "other"}
REQUIRED = ["id", "suit_number", "parties", "what_they_asked_for", "outcome",
            "decision", "amount_awarded", "reasons", "what_it_means"]


def norm(s: str) -> str:
    return re.sub(r"\s+", " ", re.sub(r"[\"'‘’“”]", "", s or "")).strip().lower()


def money_numbers(s: str):
    """Pull numbers like 1,000,000 or 1000000 or 1.5 million out of a string."""
    out = set()
    for m in re.finditer(r"(\d[\d,]*(?:\.\d+)?)\s*(million|m\b|billion|bn\b)?", s or "", re.I):
        n = float(m.group(1).replace(",", ""))
        unit = (m.group(2) or "").lower()
        if unit.startswith("m"):
            n *= 1_000_000
        elif unit.startswith("b"):
            n *= 1_000_000_000
        if n >= 100:  # ignore small numbers like paragraph numbers
            out.add(round(n))
    return out


def check(card: dict, source: str, lang: str):
    problems = []
    for k in REQUIRED:
        if k not in card:
            problems.append(f"missing field '{k}'")
    if card.get("outcome") not in OUTCOMES:
        problems.append(f"outcome '{card.get('outcome')}' is not one of the allowed values")
    if lang == "en" and card.get("worker_side") not in WORKER_SIDES:
        problems.append("worker_side must be claimant, defendant or none "
                        "(fix old cards with scripts/add_worker_side.py)")
    reasons = card.get("reasons") or []
    if not isinstance(reasons, list) or len(reasons) != 3:
        problems.append("reasons must be a list of exactly 3 items (use null for missing)")
    for k in ("decision", "what_it_means"):
        v = card.get(k) or ""
        if len(v.split()) > 60:
            problems.append(f"'{k}' is long ({len(v.split())} words); aim for under 40")
    if lang != "en" or not source:
        return problems

    src = norm(source)
    # Amount must appear in the judgment.
    amt = card.get("amount_awarded")
    if amt:
        missing = money_numbers(amt) - money_numbers(source)
        if missing:
            problems.append(f"amount {sorted(missing)} not found in the judgment - possible made-up figure")
    # Quotes must be copied word for word.
    for k, q in (card.get("source_quotes") or {}).items():
        if q and norm(q)[:80] not in src:
            problems.append(f"source quote for '{k}' not found word for word in the judgment")
    # Party names should appear in the judgment.
    parties = card.get("parties") or {}
    for side in ("claimant", "defendant"):
        name = (parties.get(side) or "")
        words = [w for w in re.findall(r"[A-Za-z]{4,}", name)
                 if w.lower() not in {"former", "staff", "member", "limited", "company", "nigeria", "plc", "and", "others"}]
        if words and not any(w.lower() in src for w in words[:3]):
            problems.append(f"{side} name '{name}' not found in the judgment")
    return problems


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--lang", default="en")
    args = ap.parse_args()
    folder = ROOT / "data" / "cards" / ("en" if args.lang == "en" else f"translated/{args.lang}")
    files = sorted(folder.glob("*.json"))
    if not files:
        print(f"No cards in {folder.relative_to(ROOT)} yet.")
        return

    rows, bad = [], 0
    for f in files:
        try:
            card = json.loads(f.read_text(encoding="utf-8"))
        except json.JSONDecodeError as e:
            rows.append({"card": f.name, "problems": f"NOT VALID JSON: {e}"})
            bad += 1
            print(f"!! {f.name}\n     - not valid JSON ({e}); open it and fix the brackets or quotes")
            continue
        src_path = TEXT / f"{f.stem}.txt"
        source = src_path.read_text(encoding="utf-8") if src_path.exists() else ""
        problems = check(card, source, args.lang)
        if args.lang == "en" and not source:
            problems.append("no matching judgment text in data/text/")
        if (args.lang == "en" and card.get("outcome") in {"claimant_won", "claimant_partly_won"}
                and not card.get("amount_awarded")):
            print(f"   note {f.name}: claimant won but no amount - fine if the court only made a "
                  "declaration or ordered reinstatement, otherwise add the amount")
        rows.append({"card": f.name, "problems": " | ".join(problems) or "OK"})
        if problems:
            bad += 1
            print(f"!! {f.name}")
            for p in problems:
                print(f"     - {p}")
    out = ROOT / "data" / f"card_check{'' if args.lang == 'en' else '_' + args.lang}.csv"
    with out.open("w", newline="", encoding="utf-8") as fh:
        w = csv.DictWriter(fh, fieldnames=["card", "problems"])
        w.writeheader()
        w.writerows(rows)
    print(f"\n{len(files) - bad} of {len(files)} cards passed. Report: {out.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
