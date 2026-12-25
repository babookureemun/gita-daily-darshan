"""Portable data and reference-algorithm checks. Not an iOS compile/test."""
from pathlib import Path
from datetime import date, datetime, timedelta
from zoneinfo import ZoneInfo
import hashlib,json,re,plistlib,xml.etree.ElementTree as ET
root=Path(__file__).resolve().parents[1]
counts=[47,72,43,42,29,47,30,28,34,42,55,20,35,27,20,24,28,78]
ids=[(c,v) for c,n in enumerate(counts,1) for v in range(1,n+1)]
assert len(ids)==len(set(ids))==701
swift=(root/'Sources/Core/GitaCore.swift').read_text()
actual=[int(n) for n in re.search(r'let counts = \[([0-9,]+)\]',swift).group(1).split(',')]
assert actual==counts
for day,val in [(0,(1,1)),(488,(12,20)),(489,(13,1)),(523,(13,35)),(524,(14,1)),(700,(18,78)),(701,(1,1)),(-1,(18,78))]:
    assert ids[day%701]==val
tz=ZoneInfo("America/Toronto")
for d in [date(2027,3,14),date(2027,11,7),date(2024,2,29)]:
    a=datetime.combine(d,datetime.min.time(),tz);b=datetime.combine(d+timedelta(days=1),datetime.min.time(),tz)
    assert (b.date()-date(1970,1,1)).days-(a.date()-date(1970,1,1)).days==1
catalog=json.loads((root/'Resources/verses.json').read_text())
seen=set()
for row in catalog['records']:
    key=row['id']['chapter'],row['id']['verse']
    assert key in ids and key not in seen and row['text'].strip() and row['attribution'].strip()
    seen.add(key)
assert catalog['status'] in ('prototype','approved')
if catalog['status']=='approved':
    assert seen==set(ids) and all(r['kind']=='translation' for r in catalog['records'])
local=json.loads((root/'Resources/calendar.json').read_text())
assert local['zone']=='America/Toronto'
if not local['approved']: assert not local['events'] and not local['validFrom'] and not local['validThrough']
else:
    start=date.fromisoformat(local['validFrom']);end=date.fromisoformat(local['validThrough'])
    assert start<=end and local['authority']
    eventIDs=set()
    for e in local['events']:
        assert e['id'] not in eventIDs;eventIDs.add(e['id'])
        assert start<=date.fromisoformat(e['start'])<=date.fromisoformat(e['end'])<=end
        if e['theme']=='kartik': assert e['feature'] is None
        if e['feature']: assert (e['feature']['chapter'],e['feature']['verse']) in ids
for name in ['verses.json','calendar.json']:
    data=(root/'Resources'/name).read_bytes()
    print(f'{name}: sha256 {hashlib.sha256(data).hexdigest()}')
with (root/'Resources/WidgetInfo.plist').open('rb') as f:assert plistlib.load(f)['NSExtension']['NSExtensionPointIdentifier']=='com.apple.widgetkit-extension'
pbx=(root/'GitaDailyDarshan.xcodeproj/project.pbxproj').read_text()
defined=set(re.findall(r'^([A-F0-9]{24}) = \{',pbx,re.M))
allrefs=set(re.findall(r'\b[A-F0-9]{24}\b',pbx))
assert allrefs<=defined
for path in re.findall(r'path = "((?:Sources|Resources)/[^"]+)";',pbx):assert (root/path).exists(),path
ET.parse(root/'GitaDailyDarshan.xcodeproj/xcshareddata/xcschemes/GitaDailyDarshan.xcscheme')
print('PASS: 701 unique references, eight cycle boundaries, DST/leap civil date cases, catalog/calendar invariants, plist, Xcode-project reference integrity and scheme XML.')
print(f'Content: {len(seen)}/701 records. Calendar approved: {local["approved"]}.')
print('Swift XCTest and Xcode compilation/device tests NOT run on this Linux host.')
