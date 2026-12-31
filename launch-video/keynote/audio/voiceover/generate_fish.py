from pathlib import Path
import base64,json,os,urllib.request as req,urllib.error as err,time,sys
root=Path(__file__).resolve().parent
voices={'Owen':'a47bfeff3bc1493cb92a04c8fe4eb762','Clara':'1c8ce946e6c847e6a3b32a88cce2a1e4','Jonah':'c2bc3b0c9c7943f3a49e5b7cdb730792'}
class NoRedirect(req.HTTPRedirectHandler):
 def redirect_request(self,*args):return None
def generate(file,voice,words):
 dest=root/(file+'.wav')
 if dest.exists():return
 key=os.getenv("FISH_API_KEY") or os.environ["apikey"]
 data={'text':words,'format':'wav','latency':'normal','reference_id':voices[voice]}
 timed=file.startswith('scene')
 r=req.Request('https://api.fish.audio/v1/tts'+('/stream/with-timestamp' if timed else ''),data=json.dumps(data).encode(),headers={'Authorization':'Bearer '+key,'Content-Type':'application/json','model':'s3-pro-free'})
 try:
  with req.build_opener(NoRedirect()).open(r,timeout=180) as res:
   if timed:
    sound=bytearray()
    marks={}
    for line in res:
     if line.startswith(b'data:') and b'{' in line:
      part=json.loads(line[5:])
      sound+=base64.b64decode(part.get('audio_base64',''))
      if part.get('alignment'):
       marks[part['chunk_seq']]=[part['chunk_audio_offset_sec'],part['alignment']]
    dest.with_suffix('.json').write_text(json.dumps(marks))
   else:sound=res.read()
   if not sound.startswith(b'RIFF'):raise SystemExit('Unexpected format')
   dest.write_bytes(sound)
   print(file,len(sound),flush=True)
 except err.HTTPError as e:
  print('HTTP',e.code, 'Retry-After',e.headers.get('Retry-After'))
  try:
   msg=json.loads(e.read()).get('message','')
   if not any(i in msg.lower() for i in [key.lower(),'key','bearer','sk-','token']):print(msg[:100])
  except Exception:pass
  raise SystemExit(1)
if __name__=='__main__':
 if 'audition' in sys.argv:
  for v in voices:generate('test-'+v,v,'Life moves fast. SideQuest IRL. Make every day a story worth keeping.')
 else:
  for i,words in enumerate(json.loads((root/'lines.json').read_text())):
   if len(sys.argv)>1 and str(i) not in sys.argv[1:]:continue
   generate('scene-%02d'%i,'Jonah',words)
