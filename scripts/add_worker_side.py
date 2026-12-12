"""Add "worker_side" to English cards made before the field existed.

Usage:
    python scripts/add_worker_side.py nicn_10568=defendant nicn_11419=none

Every English card without worker_side gets "claimant" (the worker brought the
case), except the ids you list. Cards that already have it are left alone
unless you list them.
"""

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CARDS = ROOT / "data/cards/en"
SIDES = {"claimant", "defendant", "none"}


def main():
    overrides = {}
    for arg in sys.argv[1:]:
        cid, _, side = arg.partition("=")
        if side not in SIDES:
            sys.exit(f"'{arg}': use id=claimant, id=defendant or id=none")
        overrides[cid] = side
    changed = 0
    for f in sorted(CARDS.glob("*.json")):
        try:
            card = json.loads(f.read_text(encoding="utf-8"))
        except json.JSONDecodeError:
            print(f"  skip {f.name}: not valid JSON")
            continue
        side = overrides.get(f.stem) or (None if "worker_side" in card else "claimant")
        if side is None:
            continue
        # Keep worker_side right after outcome so cards read naturally.
        new = {}
        for k, v in card.items():
            if k == "worker_side":
                continue
            new[k] = v
            if k == "outcome":
                new["worker_side"] = side
        new.setdefault("worker_side", side)
        f.write_text(json.dumps(new, ensure_ascii=False, indent=1), encoding="utf-8")
        changed += 1
        print(f"  {f.stem}: worker_side = {side}")
    missing = set(overrides) - {f.stem for f in CARDS.glob('*.json')}
    for cid in sorted(missing):
        print(f"  no card for {cid}")
    print(f"Updated {changed} cards.")


if __name__ == "__main__":
    main()
