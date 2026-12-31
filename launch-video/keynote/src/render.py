import sys,argparse,subprocess as sp,time
from keynote import *
def render(fmt,preview=0,fps=30,still=None,nosound=False,start=0,end=3600):
 W,H=FORMATS[fmt];short=fmt=='teaser';duration=15 if short else 120
 w,h=(round(W*preview/2160)*2,round(H*preview/2160)*2) if preview else (W,H)
 pixels=np.zeros((h,w,4),np.uint8)
 surf=sk.Surface(pixels,colorType=sk.ColorType.kBGRA_8888_ColorType)
 canvas=surf.getCanvas()
 canvas.scale(w/W,h/H)
 def one(t):
  canvas.save();draw(canvas,W,H,t);canvas.restore()
 if still:
  for when in still:
   one(when);surf.makeImageSnapshot().save(str(ROOT/'review'/f'{fmt}-{when:g}.png'),sk.kPNG)
  return
 outfile=ROOT/('review' if preview or nosound else 'renders')/(fmt+str(start)+('-picture' if nosound else '')+'.mp4')
 score=ROOT/'audio'/('teaser.wav' if short else 'voiceover/mix.wav')
 audio=[] if nosound else ['-i',str(score),'-c:a','aac','-b:a','224k','-ar','48000']
 args=['ffmpeg','-v','error','-y','-f','rawvideo','-s',f'{w}x{h}','-pixel_format','bgra','-r',str(fps),'-i','pipe:0',*audio,
  '-filter_threads','1','-vf','scale=in_range=full:out_range=tv:out_color_matrix=bt709,format=yuv420p','-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709',
  '-c:v','libx264','-preset','ultrafast','-threads','2','-crf','18' if not preview else '21','-g',str(2*fps),'-movflags','+faststart','-t',str(duration),str(outfile)]
 p=sp.Popen(args,stdin=sp.PIPE)
 started=time.monotonic()
 try:
  for i in range(start,end):
   one(i/fps)
   p.stdin.write(memoryview(pixels).cast('B'))
   if i%(4*fps)==0:print(fmt,i,round(time.monotonic()-started,2),'seconds',flush=True)
 finally:
  p.stdin.close()
  if p.wait():raise SystemExit('Encoder error')
 print(outfile,round(time.monotonic()-started,2),flush=True)
if __name__=='__main__':
 a=argparse.ArgumentParser()
 a.add_argument('formats',nargs='+',choices=FORMATS)
 a.add_argument('--preview',type=int,default=0,help='Short edge, e.g. 360 for drafts')
 a.add_argument('--fps',type=int,default=30)
 a.add_argument('--still',type=float,nargs='+')
 a.add_argument('--silent',action='store_true')
 a.add_argument("--start",type=int,default=0);a.add_argument("--end",type=int,default=3600)
 opts=a.parse_args()
 for fmt in opts.formats:render(fmt,opts.preview,opts.fps,opts.still,opts.silent,opts.start,opts.end)

