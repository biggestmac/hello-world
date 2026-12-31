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
# Air crosses picture cuts, while the quiet taps stay attached to the glass.
place_ambience(24.4,0,9.8,.011)
place_ambience(46.5,4.3,9.4,.012)
place_ambience(57.1,.4,6.9,.0035)
for t,d,pan in [(.5,.86,.08),(3.86,.82,-.18),(6.11,.56,.31),(8.55,.66,0),(13.22,1.1,.32),(16.33,.72,-.34),(19.36,.78,-.2),(23.23,.71,-.27),(25.28,.77,.16),(37.57,.68,0),(41.06,.81,0),(44.21,.42,-.17),(52.4,1.05,.32),(56.64,.8,0)]:
 noise(t,d,(160,990),.009,pan,.62)
 noise(t+.07,d*.77,(1500,4800),.00145,-pan,.66)
for at in [1.42,4.78,6.48,9.06,16.42,19.42,23.42,33.42,34.92,37.43,44.5,53.48,53.95]:
 click(at,.18 if at<19 else -.14)
for at in (6.57,9,14.47,24,27.48,37.98,47.98,57.34):
 pop(at,79,-25,0,.105)
shutter(31.97)
# A late answering tap on the glass and the final print settling on paper.
noise(38.01,.38,(680,6800),.009,.15,.09)
noise(41.36,.68,(360,3500),.004,-.15,.37)
noise(60.04,.28,(540,2800),.005,.1,.23)
pop(60.17,422,-39,.08,.07)
# Keep the spacious rest in the source. Lower it under the real-world shutter.
duck=np.interp(timeline,[0,12.5,15,24,27,31.7,31.97,32.25,36,38,48,52,55,59,64],[1.16,1.16,.88,.83,.8,.85,.36,.93,1.17,.85,.79,.9,1.07,.98,0])
master=music*duck[:,None]+fx
save('foley.wav',fx)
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
norm(master,'voiceover/mix.wav')
# The social spot has a continuous new 15-second audio edit, independent of its camera cuts.
b=music[int(45.5*rate):int(60.5*rate)].copy()
b*=np.interp(np.arange(len(b))/rate,[0,.095,13.7,15],[0,1,1,0])[:,None]
fx=np.zeros_like(b)
place_ambience(6.52,1,6.2,.010)
for t,pan in [(1.49,.1),(3.18,.25),(5.47,-.25),(7.45,.1),(9.01,-.1),(11.47,0)]:
 click(t,pan);noise(t-.26,.47,(230,1250),.009,pan,.63)
shutter(8.92);pop(11.51,83,-25,0,.11)
norm(b+fx,'teaser.wav')

