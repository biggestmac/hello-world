"""Fish Audio only. Defaults to offline preflight. No paid-model fallback."""
import argparse,json,os
from pathlib import Path
ROOT=Path(__file__).resolve().parent
def run():
 p=argparse.ArgumentParser()
 p.add_argument('job',choices=['check','audition','scenes'],default='check',nargs='?')
 p.add_argument('--voice',choices=list('ABC'))
 p.add_argument('--confirm-rights-and-send',action='store_true')
 opts=p.parse_args()
 cfg=json.loads((ROOT/'direction.json').read_text())
 if cfg['model']!='s3-pro-free': p.error('Only the free model is permitted.')
 assert all(a<b for a,b,_ in cfg['scenes'])
 assert all(x[1]<=y[0] for x,y in zip(cfg['scenes'],cfg['scenes'][1:]))
 if opts.job=='check':
  print(len(cfg['scenes']),'cues prepared. No network use. API key configured:',bool(os.getenv("FISH_API_KEY")))
  return
 if not opts.confirm_rights_and_send: p.error('Confirm testing and voice permissions before sending script text to Fish.')
 if not os.environ.get('FISH_API_KEY'): p.error('Provide FISH_API_KEY in the environment.')
 if opts.job=='scenes' and not opts.voice:p.error('Audition first and specify --voice A, B or C')
 voices=[v for v in cfg['auditions'] if opts.job=='audition' or v['id']==opts.voice]
 refs=[os.getenv(v['reference_env']) for v in voices]
 if not all(refs) or len(set(refs))!=len(refs):p.error('Set distinct licensed reference IDs in the configured environment variables.')
 from fishaudio import FishAudio
 from fishaudio.types import TTSConfig,Prosody
 from fishaudio.utils import save
 client=FishAudio()
 for v,ref in zip(voices,refs):
  cues=[(0,0,cfg['test_line'])] if opts.job=='audition' else cfg['scenes']
  for i,(_,_,text) in enumerate(cues,1):
   target=ROOT/f"{opts.job}-{v['id']}-{i:02d}.wav"
   if target.exists():continue
   conf=TTSConfig(format='wav',reference_id=ref,latency='normal',prosody=Prosody(speed=v['speed']))
   sound=client.tts.convert(text=text,model="s3-pro-free",config=conf)
   save(sound,str(target))
if __name__=="__main__":run()

