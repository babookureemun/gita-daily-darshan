"""Release data gate; checks structure only, not legal permission."""
import subprocess,sys,json
from pathlib import Path
root=Path(__file__).resolve().parents[1]
subprocess.run([sys.executable,str(root/'Tools/validate.py')],check=True)
v=json.loads((root/'Resources/verses.json').read_text())
c=json.loads((root/'Resources/calendar.json').read_text())
if v['status']!='approved' or not c['approved']:
    sys.exit("BLOCKED: full rights-cleared translation and local calendar not approved.")
print("Structural data gate passed; editorial/rights sign-off and Xcode/device checks still required.")
