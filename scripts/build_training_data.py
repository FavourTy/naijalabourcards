"""Turn your checked cards into training files for fine-tuning.

Usage:
    python scripts/build_training_data.py

Reads   data/sections/<id>.txt            (the model's input)
        data/cards/en/<id>.json           (English answers)
        data/cards/translated/<lang>/<id>.json
Writes  data/train/train.jsonl, val.jsonl, test.jsonl
        data/split.json                   (which judgment is in which split)

Rules that stop the model from cheating on the test:
- The split is by JUDGMENT. All five languages of one judgment land in the
  same split, so the model never sees a judgment in training that it is later
  tested on.
- data/split.json is written once and then only added to. When you add new
  judgments next week, the old ones keep their split, so your test set never
  leaks into training.

Each line is {"id", "lang", "prompt", "completion"}. The prompt is exactly the
one the app sends (lib/services/model_service.dart -> buildPrompt). If you
change one, change the other.
"""

import hashlib
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))
from validate_cards import check  # noqa: E402

SECTIONS = ROOT / "data/sections"
TEXT = ROOT / "data/text"
OUT = ROOT / "data/train"
SPLIT_FILE = ROOT / "data/split.json"
LANG_DIRS = {"en": ROOT / "data/cards/en"}
for code in ("pcm", "yo", "ig", "ha"):
    LANG_DIRS[code] = ROOT / f"data/cards/translated/{code}"

# Fields the model writes. Anything else (division, date, source_url) is added
# by the app, not generated, so it is removed from the training answer.
MODEL_FIELDS = ["id", "suit_number", "language", "parties", "what_they_asked_for",
                "outcome", "worker_side", "decision", "amount_awarded", "reasons", "what_it_means",
                "source_quotes"]


def build_prompt(lang: str, sections: str) -> str:
    # Must match buildPrompt() in the app character for character.
    return f"Language: {lang}\nWrite the explainer card for this judgment as JSON.\n\n{sections}"


def assign_splits(ids, existing):
    """Keep old assignments; give new ids a split that keeps roughly 80/10/10."""
    split = dict(existing)
    new = sorted((i for i in ids if i not in split),
                 key=lambda i: hashlib.sha256(i.encode()).hexdigest())
    for i in new:
        counts = {s: sum(1 for v in split.values() if v == s) for s in ("train", "val", "test")}
        total = sum(counts.values()) + 1
        # Fill whichever split is furthest below its target share.
        gaps = {s: share * total - counts[s] for s, share in
                (("train", 0.8), ("val", 0.1), ("test", 0.1))}
        split[i] = max(gaps, key=gaps.get)
    return split


def main():
    if not SECTIONS.exists() or not any(SECTIONS.glob("*.txt")):
        sys.exit("No files in data/sections/. Run extract_text.py and find_sections.py first.")

    examples, skipped = [], 0
    for lang, folder in LANG_DIRS.items():
        for f in sorted(folder.glob("*.json")):
            sec = SECTIONS / f"{f.stem}.txt"
            if not sec.exists():
                print(f"  skip {lang}/{f.name}: no data/sections/{f.stem}.txt")
                skipped += 1
                continue
            try:
                card = json.loads(f.read_text(encoding="utf-8"))
            except json.JSONDecodeError:
                print(f"  skip {lang}/{f.name}: not valid JSON")
                skipped += 1
                continue
            src = TEXT / f"{f.stem}.txt"
            problems = check(card, src.read_text(encoding="utf-8") if src.exists() else "", lang)
            if problems:
                print(f"  skip {lang}/{f.name}: {problems[0]}")
                skipped += 1
                continue
            answer = {k: card.get(k) for k in MODEL_FIELDS}
            answer["id"] = f.stem
            answer["language"] = lang
            examples.append({
                "id": f.stem,
                "lang": lang,
                "prompt": build_prompt(lang, sec.read_text(encoding="utf-8").strip()),
                # Compact JSON = fewer tokens for a small model to produce.
                "completion": json.dumps(answer, ensure_ascii=False, separators=(",", ":")),
            })

    if not examples:
        sys.exit("No usable cards yet. Run validate_cards.py and fix what it reports.")

    existing = json.loads(SPLIT_FILE.read_text()) if SPLIT_FILE.exists() else {}
    split = assign_splits({e["id"] for e in examples}, existing)
    SPLIT_FILE.write_text(json.dumps(split, indent=1, sort_keys=True))

    OUT.mkdir(parents=True, exist_ok=True)
    counts = {}
    for name in ("train", "val", "test"):
        rows = [e for e in examples if split[e["id"]] == name]
        with (OUT / f"{name}.jsonl").open("w", encoding="utf-8") as fh:
            for r in rows:
                fh.write(json.dumps(r, ensure_ascii=False) + "\n")
        counts[name] = (len({r["id"] for r in rows}), len(rows))

    for name, (j, n) in counts.items():
        print(f"{name:5}: {j:3} judgments, {n:4} examples")
    print(f"skipped {skipped} cards. Files are in data/train/. Upload that folder to Google Drive.")
    if counts["val"][0] == 0 or counts["test"][0] == 0:
        print("WARNING: val or test is empty. You need at least ~10 judgments with cards.")


if __name__ == "__main__":
    main()
