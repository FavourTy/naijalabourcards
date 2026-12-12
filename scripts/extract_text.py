"""Step 3a: turn saved NICN judgment pages into clean text plus metadata.

Usage (from the project folder):
    python scripts/extract_text.py

Reads every .html / .htm file in data/raw_html/ and every .pdf in the same
folder, and writes for each one:
    data/text/<id>.txt   the cleaned judgment text
    data/judgments.csv   one row per judgment with metadata and checks

Safe to run again: files already extracted are skipped unless you pass --redo.
"""

import argparse
import csv
import hashlib
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RAW = ROOT / "data" / "raw_html"
TEXT = ROOT / "data" / "text"
CSV_PATH = ROOT / "data" / "judgments.csv"
KEEP_PATH = ROOT / "data" / "keep.txt"  # ids you checked by eye and want kept despite a warning

# Lines that come from the website menu/footer, not the judgment.
BOILERPLATE = {
    "home", "feature", "features", "pages", "portfolio", "blogs", "blog",
    "components", "portal", "get ctc of this judgment", "login", "menu",
    "toggle navigation", "search",
}
BOILERPLATE_PATTERNS = [
    re.compile(r"©\s*pepdev", re.I),
    re.compile(r"all rights reserved", re.I),
]

COURT_RE = re.compile(r"IN\s+THE\s+NATIONAL\s+INDUSTRIAL\s+COURT", re.I)
# Accepts NICN/LA/12/2019, older NIC/LA/12/2008, and typed variants such as
# "NICN / ABJ / 12 / 2019", "NICN/A BJ/280/2018", "NICN.LA.12.2019" or "NICN/LA/12A/19".
SUIT_RE = re.compile(r"\bNICN?\s*[/.|\-]\s*[A-Z](?:\s?[A-Z]){1,4}\s*[/.|\-]\s*\d+[A-Z]?\s*[/.|\-]\s*\d{2,4}\b", re.I)
SHORT_WORDS = 1500  # real final judgments are almost always longer than this
JUDGE_RE = re.compile(r"(HON(?:OURABLE|\.)?\s+JUSTICE\s+[A-Z][A-Za-z.\s\-']{2,60}?)(?:\n|,|$)", re.I)
DIVISION_RE = re.compile(r"(?:IN[ \t]+THE[ \t]+)?([A-Za-z]+(?:[ \t][A-Za-z]+)?)[ \t]+JUDICIAL[ \t]+DIVISION", re.I)
DATE_RE = re.compile(
    r"\b(?:Monday|Tuesday|Wednesday|Thursday|Friday|Saturday|Sunday)?,?\s*"
    r"(\d{1,2}(?:st|nd|rd|th)?\s+(?:day\s+of\s+)?"
    r"(?:January|February|March|April|May|June|July|August|September|October|November|December),?\s+\d{4}"
    r"|(?:January|February|March|April|May|June|July|August|September|October|November|December)\s+\d{1,2}(?:st|nd|rd|th)?,?\s+\d{4})",
    re.I,
)
# Words that suggest the page is a ruling on an application, not a final judgment.
RULING_HINT = re.compile(r"\bRULING\b")
MIN_WORDS = 300  # pages shorter than this are probably empty or failed downloads


ID_IN_PAGE = re.compile(rb"(?:ctc/main/index\.php|judgement\.php)\?id=(\d+)")


def judgment_id(path: Path) -> str:
    """Use nicn_<number> as the id. If the file was saved with Chrome's default
    name, read the number from the page's own links, so you never rename files."""
    m = re.fullmatch(r"nicn_(\d+)", path.stem)
    if m:
        return path.stem
    if path.suffix.lower() in (".html", ".htm"):
        found = ID_IN_PAGE.search(path.read_bytes())
        if found:
            return f"nicn_{found.group(1).decode()}"
    return re.sub(r"[^A-Za-z0-9_\-]", "_", path.stem)


def html_to_text(path: Path) -> str:
    try:
        from bs4 import BeautifulSoup
    except ImportError:
        sys.exit("Missing package: run  pip install beautifulsoup4 lxml")
    raw = path.read_bytes()
    # Try UTF-8 first, then Windows-1252, which older Nigerian sites often use.
    for enc in ("utf-8", "cp1252", "latin-1"):
        try:
            html = raw.decode(enc)
            break
        except UnicodeDecodeError:
            continue
    soup = BeautifulSoup(html, "lxml")
    for tag in soup(["script", "style", "nav", "header", "footer", "noscript", "form"]):
        tag.decompose()
    return soup.get_text("\n")


def pdf_to_text(path: Path) -> str:
    try:
        import pdfplumber
    except ImportError:
        sys.exit("Missing package: run  pip install pdfplumber")
    pages = []
    with pdfplumber.open(path) as pdf:
        for page in pdf.pages:
            pages.append(page.extract_text() or "")
    return "\n".join(pages)


MOJIBAKE = {"â‚¦": "₦", "â€™": "’", "â€˜": "‘", "â€œ": "“", "â€\x9d": "”", "â€“": "–", "â€”": "—", "â€¦": "…", "Â ": " ", "Â": ""}


def fix_mojibake(t):
    """Some court pages were saved with the wrong text encoding, so ₦ shows as â‚¦."""
    for bad, good in MOJIBAKE.items():
        t = t.replace(bad, good)
    return t


def clean(text: str) -> str:
    text = text.replace("\r", "\n").replace(" ", " ").replace("​", "")
    lines = []
    for line in text.split("\n"):
        s = re.sub(r"[ \t]+", " ", line).strip()
        if not s:
            lines.append("")
            continue
        low = s.lower().strip(" .:|")
        if low in BOILERPLATE or any(p.search(s) for p in BOILERPLATE_PATTERNS):
            continue
        if re.fullmatch(r"(page\s*)?\d{1,4}(\s*of\s*\d{1,4})?", low):  # page numbers
            continue
        lines.append(s)
    out = "\n".join(lines)
    out = re.sub(r"\n{3,}", "\n\n", out)  # collapse blank runs
    # The website menu often appears before the judgment. Start at the court's
    # name if we can find it, otherwise a little before the first suit number.
    c = COURT_RE.search(out)
    if c:
        out = out[out.rfind("\n", 0, c.start()) + 1:]
    else:
        m = SUIT_RE.search(out)
        if m and m.start() > 0:
            start = out.rfind("\n\n", 0, m.start())
            out = out[start + 2:] if start != -1 else out[m.start():]
    return out.strip()


def first(regex, text, group=1):
    m = regex.search(text[:6000])  # metadata is near the top
    return re.sub(r"\s+", " ", m.group(group)).strip() if m else ""


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--redo", action="store_true", help="re-extract files already done")
    args = ap.parse_args()

    TEXT.mkdir(parents=True, exist_ok=True)
    files = sorted([p for p in RAW.iterdir() if p.suffix.lower() in (".html", ".htm", ".pdf")])
    if not files:
        sys.exit(f"No .html or .pdf files found in {RAW}. Save some judgments there first (Step 2).")

    keep = set()
    if KEEP_PATH.exists():
        keep = {l.strip() for l in KEEP_PATH.read_text(encoding="utf-8").splitlines()
                if l.strip() and not l.startswith("#")}

    rows, seen_hash, seen_suit = [], {}, {}
    for path in files:
        jid = judgment_id(path)
        out_path = TEXT / f"{jid}.txt"
        if out_path.exists() and not args.redo:
            text = out_path.read_text(encoding="utf-8")
        else:
            try:
                raw = pdf_to_text(path) if path.suffix.lower() == ".pdf" else html_to_text(path)
            except Exception as e:  # corrupt file, password-protected PDF, etc.
                print(f"  ! could not read {path.name}: {e}")
                rows.append({"id": jid, "file": path.name, "status": f"ERROR: {e}"})
                continue
            text = clean(fix_mojibake(raw))
            out_path.write_text(text, encoding="utf-8")

        words = len(text.split())
        suit = re.sub(r"[./|\-]+", "/", re.sub(r"\s+", "", first(SUIT_RE, text, 0).upper()))
        digest = hashlib.sha1(re.sub(r"\s+", " ", text).encode()).hexdigest()

        problems = []
        if words < MIN_WORDS:
            problems.append("TOO SHORT - probably an empty or failed page")
        elif words < SHORT_WORDS:
            problems.append(f"short ({words} words) - open it and check the whole judgment is there")
        if not COURT_RE.search(text[:4000]):
            problems.append("NOT AN NICN JUDGMENT? the text doesn't start with 'In the National Industrial Court' (Court of Appeal and other courts' decisions are also on the site)")
        elif not suit:
            problems.append("no NICN suit number found - check it is an NICN judgment")
        if digest in seen_hash:
            problems.append(f"DUPLICATE of {seen_hash[digest]}")
        elif suit and suit in seen_suit:
            problems.append(f"same suit number as {seen_suit[suit]} - check if ruling vs judgment")
        if RULING_HINT.search(text[:3000]) and "JUDGMENT" not in text[:3000].upper():
            problems.append("looks like a RULING, not a final judgment")
        if jid in keep and problems and not any(p.startswith(("TOO SHORT", "DUPLICATE")) for p in problems):
            problems = []  # you checked it by eye and listed it in data/keep.txt
        seen_hash.setdefault(digest, jid)
        if suit:
            seen_suit.setdefault(suit, jid)

        rows.append({
            "id": jid,
            "file": path.name,
            "suit_number": suit,
            "judge": first(JUDGE_RE, text),
            "division": first(DIVISION_RE, text),
            "date": first(DATE_RE, text),
            "words": words,
            "status": "; ".join(problems) if problems else "OK",
        })
        flag = "OK " if not problems else "!! "
        print(f"{flag}{jid}: {words} words, suit {suit or '?'}" + (f"  [{'; '.join(problems)}]" if problems else ""))

    fields = ["id", "file", "suit_number", "judge", "division", "date", "words", "status"]
    with CSV_PATH.open("w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=fields)
        w.writeheader()
        for r in rows:
            w.writerow({k: r.get(k, "") for k in fields})
    ok = sum(1 for r in rows if r.get("status") == "OK")
    print(f"\nDone: {ok} OK, {len(rows) - ok} need a look. Details in {CSV_PATH.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
