#!/usr/bin/env python3
"""Turn raw Wikisource Page: wikitext (proofread scan pages) into simple HTML for parse_besant.py.
Rendering follows what Wikisource shows: {{SIC|printed|correction}} shows the printed text,
{{sc|X}} shows X, footnotes (<ref>) are dropped. Usage: wikitext_pages.py out.json page1.wiki ..."""
import json, re, sys

def render(t):
    t = re.sub(r"<noinclude>.*?</noinclude>", "", t, flags=re.S)
    t = re.sub(r"<ref[^>/]*/>", "", t)
    t = re.sub(r"<ref[^>]*>.*?</ref>", "", t, flags=re.S)
    keep_last = {"c", "small-caps", "larger", "smaller", "small", "sc", "larger block", "fine block", "lang block", "block center", "float right", "nowrap", "center"}
    drop = {"-", "dhr", "nop", "rule", "smallrefs", "red", "custom rule", "runningheader"}
    inner = re.compile(r"\{\{([^{}]*)\}\}")
    while True:
        m = inner.search(t)
        if not m:
            break
        parts = m.group(1).split("|")
        name = parts[0].strip().lower()
        if name == "sic":
            rep = parts[1] if len(parts) > 1 else ""
        elif name in drop:
            rep = ""
        elif name in keep_last:
            args = [p for p in parts[1:] if "=" not in p.split("\n")[0][:15] or p.strip().startswith("(")]
            if name == "lang block" and args:
                args = args[1:]          # first arg is the language code
            rep = args[-1] if args else ""
        else:
            raise SystemExit(f"unknown template: {m.group(0)[:80]}")
        t = t[:m.start()] + rep + t[m.end():]
    return t

pages = [render(open(p).read()) for p in sys.argv[2:]]
text = "\n".join(pages)
html = "\n".join(f"<p>{line}</p>" for line in text.split("\n"))
json.dump({"parse": {"text": html}}, open(sys.argv[1], "w"), ensure_ascii=False)
