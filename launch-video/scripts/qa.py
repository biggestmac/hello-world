"""Probe actual exports and inspect every decoded video frame."""
from pathlib import Path
import json,subprocess as sp,sys, re
from fractions import Fraction
ROOT=Path(__file__).resolve().parents[1]
sizes={'main':(1920,1080),'square':(1080,1080),'vertical':(1080,1920),'teaser':(1920,1080)}
def verify(name):
 p=ROOT/'renders'/f'{name}.mp4';stem=ROOT/'review'/name
 w,h=sizes[name];duration=15 if name=='teaser' else 64
 cmd=[sys.executable,'.agents/skills/video-qa/scripts/probe.py',str(p),'--expect-width',str(w),'--expect-height',str(h),'--expect-fps','30']
 r=sp.run(cmd,capture_output=True,text=True,cwd=ROOT)
 stem.with_suffix('.txt').write_text(r.stdout+r.stderr)
 assert r.returncode==0,r.stdout+r.stderr
 raw=sp.check_output(['ffprobe','-v','error','-print_format','json','-show_streams','-show_format',str(p)])
 d=json.loads(raw);v,a=d['streams'][:2]
 assert v['codec_name']=='h264' and v['pix_fmt']=='yuv420p'
 assert a['codec_name']=='aac' and int(a['sample_rate'])==48000 and a['channels']==2
 assert abs(float(v['duration'])-duration)<.001 and abs(float(a['duration'])-duration)<.024
 with p.open('rb') as f:data=f.read(512*1024)
 assert 0<data.find(b'moov')<data.find(b'mdat')
 # Inspect presentation timestamps as well as the declared frame count.
 packets=sp.check_output(['ffprobe','-v','error','-select_streams','v:0','-show_packets','-show_entries','packet=pts','-print_format','json',str(p)])
 pts=sorted(int(o['pts']) for o in json.loads(packets)['packets'])
 dt=Fraction(v['time_base'])
 assert len(pts)==30*duration and all(t*dt==Fraction(i,30) for i,t in enumerate(pts))
 filters='blackdetect=d=0.12:pix_th=0.075,freezedetect=n=-55dB:d=1.5'
 report=sp.run(['ffmpeg','-nostdin','-xerror','-nostats','-threads','2','-hide_banner','-i',str(p),'-vf',filters,'-af','ebur128=peak=true:framelog=verbose,silencedetect=n=-60dB:d=1.5','-f','null','-'],capture_output=True,text=True,check=True)
 log=report.stderr
 stem.with_suffix('.decode.log').write_text(log)
 assert 'black_start:' not in log
 frames=int(re.findall(r'frame=\s*(\d+)',log)[-1]);assert frames==duration*30
 loudness=float(re.findall(r'I:\s*(-?[\d.]+) LUFS',log)[-1])
 peak=float(re.findall(r'Peak:\s*(-?[\d.]+) dBFS',log)[-1])
 assert peak<-.8
 metrics={'width':w,'height':h,'seconds':duration,'decoded_frames':frames,'cfr':30,'colour':v.get('color_space'),'audio':'AAC 48 kHz stereo','true_peak_db':peak,'integrated_lufs':loudness,'black_segments':0,'freeze_flags':log.count('freeze_start:'),'silence_flags':log.count('silence_start:'),'size_bytes':p.stat().st_size}
 stem.with_suffix('.json').write_text(json.dumps(metrics,indent=2))
 # Select representative decoded frames, avoiding flash frames.
 times=[.65,2.25,3.99,6.4,8.3,10.48,12.53,14.8] if name=='teaser' else [2.84,5.32,7.58,11.15,15.63,16.88,18.18,21.73,24.96,26.53,29.08,30.77,33.3,34.57,36.78,39.96,42.84,46.14,50.66,55.77,58.29,61.93,63.2,63.96]
 select='+'.join('eq(n\\,%d)'%round(30*t) for t in times)
 dim='174:-2' if name=='vertical' else '204:-2' if name=='square' else '306:-2'
 tile='4x2' if name=='teaser' else '6x4' if name in ['vertical','square'] else '4x6'
 sp.run(['ffmpeg','-v','error','-nostdin','-y','-threads','2','-i',str(p),'-an','-filter_threads','1','-vf',f'select={select},scale={dim},tile={tile}:padding=2','-frames:v','1','-q:v','2',str(ROOT/'review'/f'{name}-final.jpg')],check=True)
 print(name,metrics,flush=True)
if __name__=='__main__':
 for name in sys.argv[1:] or sizes:verify(name)

