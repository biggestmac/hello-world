"""Edit the supplied instrumental and location beds, add tactile UI foley.
No network, speech model, FFT tempo shift, external recordings or DAW plugins."""
from pathlib import Path
import numpy as np, scipy.io.wavfile as wav,scipy.signal as dsp,json,subprocess as sp
from math import pi
ROOT=Path(__file__).resolve().parents[1]
D=ROOT/'audio'
rate=48000
rng=np.random.default_rng(109)
def load(src):
 sr,x=wav.read(D/src)
 assert sr==rate and x.dtype==np.int16 and x.shape[1]==2
 return x.astype(np.float64)/32768.
def save(dst,y):
 assert abs(y).max()<1.0
 wav.write(D/dst,rate,np.round(y*32767).astype(np.int16))
music=load('score.wav')
ambient=load('harbour.wav')
length=len(music)
timeline=np.arange(length)/rate
fx=np.zeros_like(music)
def place(t,z,pan=0):
 idx=round(rate*t)
 if z.ndim==1:z=z[:,None]
 n=min(len(z),len(fx)-idx)
 fx[idx:idx+n]+=z[:n]*[np.sqrt(1-pan),np.sqrt(1+pan)]
def noise(t,duration,band,level,pan=0,attack=.45):
 n=int(rate*duration);x=np.arange(n)/n
 z=dsp.sosfilt(dsp.butter(2,band,fs=rate,btype='bandpass',output='sos'),rng.standard_normal(n))
 env=np.sin(pi*np.where(x<attack,x/attack/2,.5+(x-attack)/(1-attack)/2))**2
 place(t,level*z*env/np.std(z),pan)
def pop(t,f,db,pan=0,tail=.12):
 u=np.arange(round((tail*4+.02)*rate))/rate
 env=(1-np.exp(-u/.0008))*np.exp(-u/tail)*np.clip((tail*4+.02-u)/.02,0,1)
 z=np.sin(2*pi*f*(u+.003*(1-np.exp(-u/.007))))
 place(t,10**(db/20.)*z*env,pan)
def click(t,pan=0):
 noise(t,.035,(750,5200),.021,pan,.025)
 pop(t,620,-31,pan,.012);pop(t+.009,308,-32,pan,.021)
def shutter(t):
 for dt,gain,pan in [(0,.035,-.16),(.035,.018,0),(.09,.033,.16),(.122,.014,.16)]:
  noise(t+dt,.069,(570,8500),gain,pan,.045)
  pop(t+dt,278,-27,pan,.021)
 pop(t,127,-24,0,.045)
def place_ambience(t,src,seconds,amp):
 n=int(rate*seconds);i=int(rate*src);x=np.arange(n)/rate
 z=ambient[i:i+n];z=z*amp/(np.sqrt((z*z).mean())+1e-9)
 fade=np.interp(x,[0,1.3,seconds-1.4,seconds],[0,1,1,0])
 place(t,z*fade[:,None])
def norm(y,dest):
 # EBU R128 two-pass target and true-peak margin for AAC.
 raw=D/'work.wav'
 wav.write(raw,rate,y.astype('float32'))
 base=['ffmpeg','-hide_banner','-nostats','-y','-i',str(raw),'-af']
 filt='loudnorm=I=-15:TP=-2.3:LRA=13:print_format=json'
 r=sp.run(base+[filt,'-f','null','-'],capture_output=True,text=True,check=True)
 j=json.JSONDecoder().raw_decode(r.stderr[r.stderr.rindex('{'):])[0]
 filt+=':linear=true:measured_I={input_i}:measured_TP={input_tp}:measured_LRA={input_lra}:measured_thresh={input_thresh}:offset={target_offset}'.format(**j)
 r=sp.run(base+[filt,'-ar','48000','-c:a','pcm_s16le',str(D/dest)],capture_output=True,text=True,check=True)
 data=json.JSONDecoder().raw_decode(r.stderr[r.stderr.rindex('{'):])[0]
 (ROOT/'review'/(Path(dest).stem+'-levels.json')).write_text(json.dumps(data,indent=2))
 print(dest,data['output_i'],data['output_tp'],flush=True)
 raw.unlink()
