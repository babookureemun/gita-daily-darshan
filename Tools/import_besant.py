#!/usr/bin/env python3
"""Build Resources/verses.json from Annie Besant's public-domain translation.

Source: Wikisource, "Bhagavad-Gita (Besant 4th)", The Bhagavad-Gita or The Lord's Song,
translated by Annie Besant, 4th edition, G. A. Natesan & Co., Madras, 1922.
Besant (1847-1933): public domain worldwide (published before 1929; author died 1933).

Steps (needs network, run on a machine that may reach en.wikisource.org):
  1. Download each discourse with the MediaWiki API (action=parse, prop=text) into a folder
     as h1.json ... h18.json.
  2. python3 Tools/parse_besant.py <folder> SourceText/besant-4th.json
  3. python3 Tools/import_besant.py

This edition numbers chapter 13 with 35 verses (it includes Arjuna's opening question),
so it lines up one to one with the app's 701-verse cycle. No renumbering is done.
"""
import json
from pathlib import Path

root = Path(__file__).resolve().parents[1]
counts = [47, 72, 43, 42, 29, 47, 30, 28, 34, 42, 55, 20, 35, 27, 20, 24, 28, 78]
src = json.loads((root / "SourceText/besant-4th.json").read_text())
ATTRIBUTION = "Annie Besant, 1922"

records, problems = [], []
for ch, n in enumerate(counts, 1):
    chapter = src.get(str(ch), {})
    if len(chapter) != n:
        problems.append(f"chapter {ch}: {len(chapter)} verses, expected {n}")
    for v in range(1, n + 1):
        rows = chapter.get(str(v), [])
        if len(rows) != 1:
            problems.append(f"{ch}.{v}: {len(rows)} entries")
            continue
        r = rows[0]
        rec = {"id": {"chapter": ch, "verse": v}, "text": r["text"], "attribution": ATTRIBUTION, "kind": "translation"}
        if r.get("speaker"):
            rec["speaker"] = r["speaker"]
        if r.get("sanskrit"):
            rec["sanskrit"] = r["sanskrit"]
        records.append(rec)

if problems:
    raise SystemExit("Not importing:\n  " + "\n  ".join(problems))

catalog = {
    "version": "besant-4th-1922",
    "status": "approved",
    "edition": "The Bhagavad-Gita or The Lord's Song, translated by Annie Besant, 4th edition (G. A. Natesan & Co., Madras, 1922). Public domain. Text from Wikisource.",
    "records": records,
}
(root / "Resources/verses.json").write_text(json.dumps(catalog, ensure_ascii=False, indent=1) + "\n")
print(f"Wrote {len(records)} verses")
