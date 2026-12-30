#!/usr/bin/env python3
"""Extract Annie Besant's English translation (Wikisource, 4th ed. 1922) verse by verse.

Input: the MediaWiki API `action=parse` JSON for each discourse (h1.json ... h18.json).
Output: JSON {"1": {"1": {"text": ..., "speaker": ..., "sanskrit": ...}, ...}, ...}

Only mechanical clean-up is done: HTML tags, footnote markers like [1], zero-width
spaces and line-break hyphenation from the scan. Wording is never changed.
"""
import html, json, re, sys
from pathlib import Path

SPEAKER = re.compile(r"^(?:[A-Z][\w\u00C0-\u024F\.\- ]{1,40}) said:\s*$")
DEV_NUM = str.maketrans("०१२३४५६७८९", "0123456789")


def to_lines(raw_html):
    t = re.sub(r"""\s(?:data-mw|data-parsoid|typeof|about)=('[^']*'|"[^"]*")""", "", raw_html)  # Parsoid HTML
    t = re.sub(r"<style.*?</style>", "", t, flags=re.S)
    t = re.sub(r'<div class="mw-references-wrap.*', "", t, flags=re.S)   # footnote bodies
    t = re.sub(r'<ol class="references".*', "", t, flags=re.S)
    t = re.sub(r"<sup[^>]*>.*?</sup>", "", t, flags=re.S)                 # footnote markers
    t = re.sub(r'<span class="pagenum.*?</span>', "", t, flags=re.S)
    t = re.sub(r"<br\s*/?>", "\n", t)
    t = re.sub(r"</(p|div|dd|li|h\d)>", "\n", t)
    t = re.sub(r"<[^>]+>", "", t)
    t = html.unescape(t).replace("\u200b", "").replace("\xa0", " ")
    return [l.strip() for l in t.split("\n")]


def clean(text):
    text = re.sub(r"\[\d+\]", "", text)
    text = re.sub(r"\s*\(?\s*\d+\s*\)?\s*$", "", text)       # trailing printed number, incl. "(23" or "32)"
    text = re.sub(r"(\w)- (\w)", r"\1\2", text)                    # scan hyphenation across lines
    return re.sub(r"\s+", " ", text).strip()


SK_END = re.compile(r"॥\s*([०-९]+)(?:\s*[-–]\s*([०-९]+))?\s*॥")


def parse(raw_html):
    """Anchor each verse on the Sanskrit verse number (॥ N ॥); the English that follows belongs to it."""
    lines = to_lines(raw_html)
    verses, cur, speaker, pending_speaker, eng, dev, printed = {}, None, None, None, [], [], {}
    def flush():
        if cur is not None and eng:
            text = " ".join(eng)
            m = re.search(r"\(?(\d+)\)?\s*$", text)
            printed[cur] = int(m.group(1)) if m else None
            verses.setdefault(cur, []).append({"text": clean(text), "speaker": speaker, "sanskrit": " ".join(dev).strip()})
    for line in lines:
        if not line:
            continue
        if re.search(r"[\u0900-\u097F]", line):
            if "उवाच" in line and not SK_END.search(line):
                continue
            if eng:                      # a new Sanskrit verse starts: close the previous English
                flush(); eng, dev = [], []
            dev.append(line)
            m = SK_END.search(line)
            if m:
                cur = int(m.group(1).translate(DEV_NUM))
                speaker, pending_speaker = pending_speaker, None
            continue
        if SPEAKER.match(line):
            if cur is not None and not eng:   # label printed between the Sanskrit and its English
                speaker = line[:-1].strip()
            else:
                pending_speaker = line[:-1].strip()
            continue
        if re.match(r"^Thus,? in the", line) or "discourse, entitled" in line or re.search(r"Copies\.|Natesan", line):
            flush(); eng, dev = [], []; cur = None
            continue
        if cur is None:
            continue
        eng.append(line)
    flush()
    return verses, printed

if __name__ == "__main__":
    src = Path(sys.argv[1])
    out, report = {}, {}
    for n in range(1, 19):
        f = src / f"h{n}.json"
        try:
            raw = json.loads(f.read_text())["parse"]["text"]
        except Exception:
            report[n] = "missing"
            continue
        verses, printed = parse(raw)
        dups = {k: len(v) for k, v in verses.items() if len(v) > 1}
        nums = sorted(verses)
        gaps = [k for k in range(1, max(nums) + 1) if k not in verses] if nums else []
        report[n] = {"count": len(nums), "max": max(nums) if nums else 0, "gaps": gaps, "dups": dups, "printed_mismatch": {k: v for k, v in printed.items() if v != k}}
        out[str(n)] = {str(k): v for k, v in verses.items()}
    Path(sys.argv[2]).write_text(json.dumps(out, ensure_ascii=False, indent=1))
    print(json.dumps(report, indent=1, ensure_ascii=False))
