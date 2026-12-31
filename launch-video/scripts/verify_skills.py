"""Offline integrity check against the pinned GitHub tree object IDs."""
from pathlib import Path
import json,hashlib
base=Path(__file__).resolve().parents[1]/'.agents'
for name,v in json.loads((base/'sources.json').read_text()).items():
    prefix=v['source'].split('/'+v['revision']+'/')[1]
    for key,expected in v['files'].items():
        src=base/'skills'/name/key.removeprefix(prefix)
        blob=src.read_bytes()
        actual=hashlib.sha1(b'blob '+str(len(blob)).encode()+b'\0'+blob).hexdigest()
        if actual!=expected:raise SystemExit('Source mismatch: '+str(src))
    print('Verified',name,len(v['files']))

