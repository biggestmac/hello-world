"""Align Fish word timestamps to the locked edit. All retiming happens locally."""
import numpy as np, scipy.io.wavfile as wav, scipy.signal as dsp
from pathlib import Path
import subprocess as sp,json,textwrap,re,wave
ROOT=Path(__file__).resolve().parents[1]
V=ROOT/'audio/voiceover'
R=48000
# Entrance of first syllable, available spoken time, corresponding subtitle group lengths.
edits=[(1.14,13.79,[3,10,6,4,5,5]),(15.34,5.95,[3,8]),(22.13,7.06,[3,5,8]),(29.74,6.79,[3,3,9]),(36.97,6.22,[3,5,7]),(43.78,8.36,[5,9,8]),(53.25,7,[3,5,6]),(60.87,7.08,[4,2,6]),(68.27,5.77,[7,4,2]),(74.99,5.21,[8,5]),(80.98,6.78,[3,8,5]),(88.16,7.78,[3,2,4,5]),(96.21,5.96,[3,3,7]),(102.91,7.48,[5,7,6,6]),(110.81,3.77,[2,2,2]),(114.98,4.52,[2,7])]
def clock(t):
 v=round(t*1000);return f'00:{v//60000:02}:{(v//1000)%60:02}.{v%1000:03}'
def normalize(s):return re.sub(r'[^a-z0-9]','',s.lower())
def main():
 voice=np.zeros(R*120)
 cues=[];stats=[]
 lines=json.loads((V/'lines.json').read_text())
 assert ' '.join(lines)==' '.join(i.strip() for i in (V/'script.txt').read_text().splitlines() if i.strip() and not i.startswith('['))
 for idx,(start,target,parts) in enumerate(edits):
  f=V/f'scene-{idx:02}.wav'
  if not f.exists():break
  timings=json.loads(f.with_suffix('.json').read_text());raw=[]
  for offset,chunk in timings.values():
   for seg in chunk['segments']:
    raw.append([seg['text'],offset+seg['start'],offset+seg['end']])
  with wave.open(str(f)) as handle:
   l=len(handle.readframes(handle.getnframes()))/(handle.getframerate()*handle.getnchannels()*handle.getsampwidth())
  stretch=np.clip(target/l,.84,1.095)
  if l*stretch>target+.16:stretch=target/l
  print(idx,round(l,2),round(stretch,3),' '.join(f'{s}:{start+a*stretch:.2f}' for s,a,b in raw if s[0].isupper()),flush=True)
  stats.append([idx,round(start,3),round(l,3),round(stretch,4)])
  words=lines[idx].split()
  if len(words)!=sum(parts):raise ValueError((idx,words,len(words),sum(parts)))
  indices=np.cumsum([len(normalize(s)) for s,*_ in raw])
  if normalize(lines[idx])!=normalize(''.join(s for s,*_ in raw)):print('Check',idx,[s for s,*_ in raw])
  n=0
  for m in parts:
   i=min(len(raw)-1,np.searchsorted(indices,len(normalize(''.join(words[:n])))+1))
   j=min(len(raw)-1,np.searchsorted(indices,len(normalize(''.join(words[:n+m])))))
   txt=' '.join(words[n:n+m])
   if len(txt)>40:txt=textwrap.fill(txt,max(30,len(txt)//2+6))
   cues.append([max(0,start+raw[i][1]*stretch-.048),min(start+target+.09,start+raw[j][2]*stretch+.28),txt])
   n+=m
  cmd=['ffmpeg','-v','error','-threads','1','-filter_threads','1','-i',str(f),'-af',f'highpass=f=74,atempo={1/stretch},aresample=48000','-ac','1','-f','f32le','-']
  X=np.frombuffer(sp.check_output(cmd),np.float32).astype(float)
  # Gated RMS and soft peak compression. Clip boundaries are tapered.
  g=X[:len(X)//960*960].reshape(-1,960);power=np.mean(g*g,axis=1)
  X*=.112/np.sqrt(power[power>power.max()*.012].mean())
  X=.805*np.tanh(X/.805)
  X[:120]*=np.linspace(0,1,120);X[-800:]*=np.linspace(1,0,800)
  a=round(start*R);voice[a:a+len(X)]+=X
 if len(stats)<len(edits):return
 for i in range(len(cues)-1):cues[i][1]=min(cues[i+1][0]-.015,cues[i][1])
 for ext in ['srt','vtt']:
  s='WEBVTT\n\n' if ext=='vtt' else ''
  for i,(a,b,t) in enumerate(cues):
   time=clock(a)+' --> '+clock(b);assert b>a
   s+=('' if ext=='vtt' else str(i+1)+'\n')+(time if ext=='vtt' else time.replace('.',','))+'\n'+t+'\n\n'
  for p in [V,ROOT/'captions']:(p/('keynote.'+ext)).write_text(s)
 (V/'edits.json').write_text(json.dumps(stats,indent=2))
 wav.write(V/'master.wav',R,np.int16(np.round(voice*32767)))
if __name__=='__main__':main()
