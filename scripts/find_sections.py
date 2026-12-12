"""Step 3b: pick the parts of each judgment that matter for the card.

Usage:
    python scripts/find_sections.py

For every file in data/text/ it writes data/sections/<id>.txt containing four
labelled parts, kept under MAX_WORDS in total so a small model can read it:

    [START]     the opening: parties, suit number, what the case is about
    [RELIEFS]   what the claimant asked the court for
    [DECISION]  the start of the court's decision / reasoning
    [ENDING]    the last part: final orders, amounts, costs

NICN judgments do not all use the same headings, so each part has a fallback.
The report at the end tells you which judgments needed a fallback, so you can
check those by eye.
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TEXT = ROOT / "data" / "text"
OUT = ROOT / "data" / "sections"

MAX_WORDS = 1500        # total budget per judgment
START_WORDS = 300
RELIEF_WORDS = 300
DECISION_WORDS = 350
ENDING_WORDS = 550

RELIEF_RE = re.compile(
    r"(reliefs?\s+(sought|claimed)|claims?\s+(the\s+following|as\s+follows)|"
    r"claimant\s+(seeks|claims|prays)|seeking\s+the\s+following)", re.I)
DECISION_RE = re.compile(
    r"^\s*(court'?s\s+decision|decision\s+of\s+(the\s+)?court|decision|"
    r"resolution\s+of\s+(the\s+)?issues?|determination|court'?s\s+findings|"
    r"issues?\s+for\s+determination|conclusion)\b.*$", re.I | re.M)


def words_from(text: str, start_char: int, n: int) -> str:
    return " ".join(text[start_char:].split()[:n])


def last_words(text: str, n: int) -> str:
    w = text.split()
    return " ".join(w[-n:])


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    files = sorted(TEXT.glob("*.txt"))
    if not files:
        sys.exit("No text files in data/text/. Run scripts/extract_text.py first.")

    # Only use judgments that passed the checks in extract_text.py.
    csv_path = ROOT / "data" / "judgments.csv"
    if csv_path.exists():
        import csv
        with csv_path.open(encoding="utf-8") as f:
            status = {r["id"]: r["status"] for r in csv.DictReader(f)}
        skipped = [p.stem for p in files if status.get(p.stem, "OK") != "OK"]
        files = [p for p in files if status.get(p.stem, "OK") == "OK"]
        for jid in skipped:
            old = OUT / f"{jid}.txt"
            if old.exists():
                old.unlink()  # remove sections made before the file was flagged
            print(f"skip {jid}: {status[jid]}")
        if skipped:
            print(f"({len(skipped)} skipped; fix or delete them, then run extract_text.py again)\n")

    needs_look = []
    for path in files:
        text = path.read_text(encoding="utf-8")
        total = len(text.split())
        notes = []

        if total == 0:
            needs_look.append((path.stem, "empty file"))
            continue

        if total <= MAX_WORDS:
            body = f"[FULL JUDGMENT]\n{text}"
            notes.append("short judgment, kept whole")
        else:
            start = words_from(text, 0, START_WORDS)

            m = RELIEF_RE.search(text)
            if m:
                reliefs = words_from(text, m.start(), RELIEF_WORDS)
            else:
                reliefs = ""
                notes.append("no reliefs heading found")

            # Use the LAST matching decision heading in the first 90% of the text,
            # so we skip a table of contents near the top.
            limit = int(len(text) * 0.9)
            heads = [h for h in DECISION_RE.finditer(text) if h.start() < limit and h.start() > len(text) * 0.2]
            if heads:
                decision = words_from(text, heads[0].start(), DECISION_WORDS)
            else:
                # Fallback: the 60%-70% point of the judgment is usually reasoning.
                decision = words_from(text, int(len(text) * 0.6), DECISION_WORDS)
                notes.append("no decision heading found, used middle-to-late text")

            ending = last_words(text, ENDING_WORDS)
            body = (f"[START]\n{start}\n\n[RELIEFS]\n{reliefs or '(not found)'}\n\n"
                    f"[DECISION]\n{decision}\n\n[ENDING]\n{ending}")

        (OUT / f"{path.stem}.txt").write_text(body, encoding="utf-8")
        if notes and notes != ["short judgment, kept whole"]:
            needs_look.append((path.stem, "; ".join(notes)))
        print(f"{path.stem}: {total} words -> {len(body.split())} words" + (f"  ({'; '.join(notes)})" if notes else ""))

    print(f"\nDone: {len(files)} judgments. {len(needs_look)} need a quick look:")
    for jid, why in needs_look:
        print(f"  - {jid}: {why}")


if __name__ == "__main__":
    main()
