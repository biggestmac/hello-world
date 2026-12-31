# Assemble the commissioned score, location bed and transient design.
from mix import *
source=music
bed=np.zeros_like(music)
def splice(start,stop,src,db=0,attack=.16,release=.9):
 n=min(round((stop-start)*rate),len(source)-round(src*rate))
 x=np.arange(n)/rate
 envelope=np.interp(x,[0,attack,n/rate-release,n/rate],[0,1,1,0])
 a=round(start*rate);b=round(src*rate)
 bed[a:a+n]+=source[b:b+n]*(envelope*10**(db/20))[:,None]
splice(0,16.47,3.38,25,.09,1.4)
splice(15.17,22.22,21.29,2,.15,.9)
splice(21.52,46.82,36.86,5,.20,.8)
splice(45.88,74.52,60.65,1.5,.58,1.6)
splice(74.82,101.78,93.04,1,.55,1.33)
splice(101.61,116.82,71.88,1,.94,1.76)
splice(114.83,120,3.45,24,.18,.95)
for s,p,d,l in [(2.77,.32,4.4,.007),(32.6,.21,4.5,.008),(46.97,2.13,5.3,.006),(60.3,1.4,5.2,.006),(93.48,1.4,9.2,.0028)]:
 place_ambience(s,p,d,l)
for at,pan in [(1.69,-.19),(7.19,.24),(10.5,-.14),(16.16,.20),(21.72,.26),(24.72,-.12),(28.56,.14),(33,.23),(36.98,-.19),(40.68,.2),(43.57,-.28),(45,.21),(51.55,.14),(54.34,-.22),(61.02,-.15),(62.32,.17),(63.74,-.18),(65.44,.25),(72.58,-.22),(78.22,.13),(81.63,-.15),(88.3,.22),(90.04,-.14),(91.84,.15),(103.65,.15),(105.2,-.16),(110.45,.2),(115.97,.11)]:
 noise(at-.49,1.05,(121,910),.0062,pan,.56)
 noise(at-.27,.65,(930,4670),.0013,-pan,.49)
for t in (16.5,21.86,38.36,43.62,51.17,54.31,60.95,72.57,81.52,103.06,116.03):pop(t,75,-26,0,.153)
for t in (28.24,38.06,44.76,47.48,50.71):click(t,.14 if t<43 else -.14)
for t in (61.03,62.36,63.81):
 noise(t,.27,(550,4200),.009,.12,.1);pop(t,133,-34,-.07,.09)
shutter(47.641)
save('foley.wav',fx)
bed*=np.interp(timeline,[0,7,15,25,32,38,46.8,47.54,47.81,49.8,57,66,71,74,84,88,93,96,101,104,113,118,120],[1,1,1,1,.83,1,1,.29,.35,1,.9,.91,1.15,1,.83,.16,.19,.38,.75,.95,1,1,0])[:,None]
voice=wav.read(D/'voiceover/master.wav')[1].astype(float)/32768
env=np.sqrt(np.mean(voice.reshape(-1,960)**2,axis=1))
from scipy.ndimage import maximum_filter1d,gaussian_filter1d
duck=1-.37*gaussian_filter1d(maximum_filter1d(np.minimum(1,env/.042),size=17),5)
music=bed*1.39*np.repeat(duck,960)[:,None]+fx
save('music-effects.wav',music)
norm(music+voice[:,None]*.92,'voiceover/mix.wav')
