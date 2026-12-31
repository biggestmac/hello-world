from pathlib import Path
import subprocess as sp, json,sys,re
root=Path(__file__).resolve().parents[1]
for name in sys.argv[1:] or ['SideQuest-IRL','watch']:
 f=root/'renders'/(name+'.mp4')
 def probe(*args):
  return json.loads(sp.check_output(['ffprobe','-v','error','-of','json',*args,str(f)]))
 v,a=probe('-show_streams')['streams']
 ts=sorted(float(p['pts_time']) for p in probe('-select_streams','v:0','-show_entries','packet=pts_time')['packets'])
 print(name,v['width'],v['height'],v['codec_name'],a['codec_name'],v['duration'],a['duration'],len(ts),flush=True)
 assert len(ts)==3600 and v['codec_name']=='h264' and a['codec_name']=='aac'
 delta=max(abs(t-i/30) for i,t in enumerate(ts))
 print('Max frame deviation',delta,flush=True)
 assert delta<.002 and abs(float(a['duration'])-120)<.04
 assert f.read_bytes()[:150].find(b'moov')>=0
 s=sp.run(['ffmpeg','-v','error','-threads','2','-i',str(f),'-f','null','-'],capture_output=True,check=True)
 assert not s.stderr,s.stderr[:300]
c=(root/'captions/keynote.vtt').read_text()
lines=' '.join(' '.join(p.splitlines()[1:]) for p in c.strip().split('\n\n')[1:])
assert lines==' '.join(json.loads((root/'audio/voiceover/lines.json').read_text()))
print('Exact words',len(lines.split()),'Cues',c.count('-->'))

