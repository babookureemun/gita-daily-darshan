# Source text

`besant-4th.json` holds the English translation by Annie Besant, *The Bhagavad-Gita or The Lord's Song*,
4th edition (G. A. Natesan & Co., Madras, 1922), extracted verse by verse from the proofread
Wikisource transcription: https://en.wikisource.org/wiki/Bhagavad-Gita_(Besant_4th)

- Public domain: published before 1929; Annie Besant died in 1933.
- Retrieved 2026-12-30. Chapters were rendered through the Wikisource API; chapter 14 came from the raw
  proofread scan pages 209-218 (`Tools/wikitext_pages.py`), because the API rate-limited that page.
- Verses are anchored on the Sanskrit verse numbers (॥ N ॥), not the printed English numbers, which have a few
  misprints in the book (17.19 printed as 20, 18.14 printed as 15).
- Only mechanical clean-up was done: HTML, footnote markers and scan hyphenation removed. Wording is unchanged,
  including the book's own spelling (Pârtha, Bhârata). Where Wikisource marks a printing error with {{SIC}},
  the printed text is kept, as Wikisource displays it.
- Chapter 13 has 35 verses in this edition (it includes Arjuna's opening question), so it maps one to one onto the
  app's 701-verse cycle.

Rebuild `Resources/verses.json` with `python3 Tools/import_besant.py`.
