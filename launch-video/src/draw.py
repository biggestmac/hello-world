"""Reusable, frame-addressable composition primitives, units in design pixels."""
from pathlib import Path
import sys,math,functools
import skia as sk, numpy as np
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'.agents/skills/cinetic-studio/scripts'))
import motion
from math import sin,cos,pi,exp
cache=functools.lru_cache
R=sk.Rect.MakeXYWH
sampling=sk.SamplingOptions(sk.FilterMode.kLinear)
INK='#112e31';BLUE='#0756c5';CITRUS='#f17b23';WHITE='#ffffff';RUST='#9f341a'
def clamp(x):return max(0.,min(1.,x))
def smooth(x):
 x=clamp(x);return x*x*(3-2*x)
def ease(x):
 x=clamp(x);return x*x*x*(10-15*x+6*x*x)
def go(t,a,b):return ease((t-a)/(b-a))
def ramp(t,a,b):return clamp((t-a)/(b-a))
def spring(x):
 x=max(0,x);return 1-exp(-7.3*x)*(cos(10*x)+.73*sin(10*x))
def mix(a,b,x):return a+(b-a)*x
def col(h,a=1):return int(clamp(a)*255+.5)*16777216+int(h.lstrip('#'),16)
def paint(h,a=1):return sk.Paint(AntiAlias=True,Color=col(h,a))
def gradient(x1,y1,x2,y2,colors,at=None):
 p=sk.Paint(AntiAlias=True);p.setShader(sk.GradientShader.MakeLinear([(x1,y1),(x2,y2)],colors,at));return p
def box(c,x,y,w,h,r,fill):
 c.drawRoundRect(R(x,y,w,h),r,r,fill)
def dot(c,x,y,r,h,a=1):c.drawCircle(x,y,r,paint(h,a))
def line(c,x,y,xx,yy,w,h,a=1):
 p=paint(h,a);p.setStrokeCap(sk.Paint.kRound_Cap);p.setStrokeWidth(w);c.drawLine(x,y,xx,yy,p)
def star(c,x,y,r,h=CITRUS,a=1,rot=0):
 if r<.01:return
 c.save();c.translate(x,y);c.rotate(rot)
 q=sk.Path();q.moveTo(0,-r)
 for dx,dy in [(1,-1),(1,1),(-1,1),(-1,-1)]:
  q.quadTo(.233*r*dx,.233*r*dy,r*dx if dx*dy<0 else 0,r*dy if dx*dy>0 else 0)
 c.drawPath(q,paint(h,a));c.restore()
@cache(None)
def face(family,weight):
 base=sk.Typeface.MakeFromFile(str(ROOT/'assets/fonts'/(family+'.ttf')))
 V=sk.FontArguments.VariationPosition
 coords=V.Coordinates([V.Coordinate(int.from_bytes(b'wght','big'),weight)])
 args=sk.FontArguments().setVariationDesignPosition(V(coords))
 return base.makeClone(args)
@cache(190)
def font(size,serif=False,w=580):
 f=sk.Font(face('Fraunces' if serif else 'Inter',w),size)
 f.setSubpixel(True);f.setLinearMetrics(True);f.setHinting(sk.FontHinting.kNone)
 return f
@cache(400)
def layout(text,size,serif,w,space):
 f=font(size,serif,w)
 glyphs=f.textToGlyphs(text)
 if 0 in glyphs:raise ValueError('Missing glyph '+text)
 widths=f.getWidths(glyphs)
 xs=[];u=0
 for width in widths:xs.append(u);u+=width+size*space
 b=sk.TextBlobBuilder();b.allocRunPosH(f,glyphs,xs,0)
 return b.make(),u-size*space
def width(text,size,s=False,w=580,k=-.045):
 return layout(text,size,s,w,k)[1]
def label(c,txt,x,y,size,h=INK,a=1,s=False,w=580,align=.5,k=-.045,limit=None):
 if not txt or a<=.002:return
 b,L=layout(txt,size,s,w,k)
 c.save();c.translate(x,y)
 if limit and L>limit:c.scale(limit/L,limit/L)
 c.drawTextBlob(b,-L*align,size*(.321 if s else .34),paint(h,a))
 c.restore()
def typeset(c,txt,x,y,size,h=INK,a=1,s=False,w=580,align=.5,k=-.045,limit=None):
 # Lines spring from their own baselines with staggered in-points.
 rows=txt.split('|');ratio=min(1,limit/max(width(l,size,s,w,k) for l in rows)) if limit else 1
 for i,l in enumerate(rows):
  u=clamp(1.18*a-.13*i)
  Y=y+(i-(len(rows)-1)/2)*size*1.03*ratio
  label(c,l,x,Y+size*.44*(1-u)**2,size,h,u,s,w,align,k,limit=size*ratio*width(l,size,s,w,k)/size)
@cache(None)
def img(n):
 fn=ROOT/'assets'/('screens' if n[0]=='@' else 'art')/(n.lstrip('@')+'.png')
 assert fn.exists(),fn
 return sk.Image.open(str(fn)).makeRasterImage()
def pic(c,n,x,y,w,h=None,a=1,src=None):
 im=img(n) if type(n)==str else n
 if h is None:h=w*im.height()/im.width()
 if a<=.001 or w<.01 or h<.01:return
 if src is None:src=R(0,0,im.width(),im.height())
 c.drawImageRect(im,src,R(x,y,w,h),sampling,paint(WHITE,a),sk.Canvas.kFast_SrcRectConstraint)
def fill(c,n,W,H,ratio=1,focus=(.5,.5),amount=1):
 im=img(n);w=im.width();h=im.height();s=max(W/w,H/h)*ratio
 pic(c,n,(W-w*s)*focus[0],(H-h*s)*focus[1],w*s,h*s,amount)
def art(c,i,x,y,z,r=0,a=1):
 if z<1:return
 c.save();c.translate(x,y);c.rotate(r)
 pic(c,'outings',-z/2,-z/2,z,z,a,R(512*(i%3)+6,512*(i//3)+6,500,500))
 c.restore()
PALETTES={
 'dawn':['#fffaf0','#ffbe84','#a6eddf','#fff9f3'],
 'pearl':['#fffdf5','#c3ddfb','#afedde','#fff2d9'],
 'berry':['#ffefe0','#ff9768','#ffd8ce','#fff9e5'],
 'night':['#10263d','#186888','#081329','#2d354d'],
 'tide':['#eafff8','#70d5be','#8dccee','#fff5dd'],
 'paper':['#fffaf0','#ffe6c3','#bcf0dc','#fffaf6'],
 'sky':['#f7fbfe','#97c5ff','#c9f5fd','#fbefda']}
@cache(10)
def backdrop(name,W,H):
 # Large soft pools of light baked once with a fine paper grain.
 W,H=round(W*1.09),round(H*1.09)
 n=PALETTES[name];sf=sk.Surface(W,H);c=sf.getCanvas()
 c.clear(col(n[0]))
 for i,(x,y,r) in enumerate([(1,0,.86),(.07,1.04,.76),(.93,1,.58)]):
  p=sk.Paint();p.setShader(sk.GradientShader.MakeRadial((W*x,H*y),max(W,H)*r,[col(n[i+1]),col(n[i+1],0)]))
  c.drawPaint(p)
 px=sf.toarray();noise=np.random.default_rng(330).normal(0,1.25,(H,W)).astype(np.int16)
 for k in range(3):px[:,:,k]=np.clip(px[:,:,k].astype(np.int16)+noise,0,255)
 return sk.Image.fromarray(px,colorType=sk.ColorType.kBGRA_8888_ColorType,alphaType=sk.AlphaType.kOpaque_AlphaType)
def bg(c,name,W,H,t,alpha=1):
 if alpha<=0:return
 b=backdrop(name,W,H)
 c.drawImage(b,round((W-b.width())*(.5+.49*sin(t*.8))),round((H-b.height())*(.5+.5*cos(t*.6))),sk.SamplingOptions(),paint(WHITE,alpha) if alpha<1 else None)
@cache(None)
def shadow():
 sf=sk.Surface(780,1250);c=sf.getCanvas();c.clear(0)
 for sigma,alpha,dy in [(58,.27,45),(21,.17,16),(7,.14,6)]:
  p=paint('#172736',alpha);p.setMaskFilter(sk.MaskFilter.MakeBlur(sk.kNormal_BlurStyle,sigma))
  box(c,178,158+dy,424,934,68,p)
 return sf.makeImageSnapshot()
def touch(c,x,y,time):
 u=ramp(time,-.16,.32)
 if u<=0 or u>=1:return
 r=10+23*smooth(u)
 dot(c,x,y,r,'#061f30',.15*(1-u))
 dot(c,x,y,r*.84,WHITE,.63*sin(pi*u))
 p=paint(WHITE,1-u);p.setStyle(sk.Paint.kStroke_Style);p.setStrokeWidth(2.3)
 c.drawCircle(x,y,r,p)
def screen(c,n):
 pic(c,'@'+n,0,0,390,844)
def glass(c,n,t):
 # All screen pixels are 2x captures. Only the moving areas are composited.
 if n=='swipe':
  u=go(t,16.42,17.24)
  screen(c,'swap' if u>.5 else 'everyday')
  if 0<u<1:
   c.save();c.clipRect(R(0,250,390,435))
   # Clip at centers of adjacent card spacings. Incoming card takes over.
   pic(c,'@everyday',-310*u,0,348,844,1,R(0,0,696,1688))
   pic(c,'@swap',38+310*(1-u),0,352,844,1,R(76,0,704,1688))
   c.restore()
  touch(c,174,716,t-16.42);touch(c,298,632,t-19.42)
 elif n=='inviteSheet':
  u=go(t,19.44,20.1)
  if u<1:screen(c,'swap')
  if u>0:
   pic(c,'@invite',0,0,390,844,u*u)
   if u<1:
    c.save();c.translate(0,542*(1-u));c.clipRRect(sk.RRect.MakeRectXY(R(0,303,390,600),31,31),True)
    screen(c,'invite');c.restore()
  touch(c,195,798,t-23.42)
 elif n=='record':
  u=go(t,33.42,34.10)
  if u<1:screen(c,'active')
  touch(c,137,544,t-33.42)
  if u>0 and t<35.39:pic(c,'@upload',0,0,390,844,u)
  touch(c,194,770,t-34.92)
  v=go(t,34.98,35.39)
  if v>0:pic(c,'@review',0,0,390,844,v)
  touch(c,195,718,t-37.43)
 else:screen(c,n)
def device(c,n,x,y,H,t,angle=0,yaw=0):
 c.save();c.translate(x,y);scale=H/880;c.scale(scale,scale);c.rotate(angle)
 # Perspective projection of screen plane with titanium side, rim and chamfers.
 A=yaw*pi/180
 m=sk.Matrix.MakeAll(cos(A),0,0,0,1,0,sin(A)/1680,0,1)
 c.concat(m)
 pic(c,shadow(),-382,-604,764,1218)
 steel=gradient(-210,-420,200,450,[col(h) for h in ['#576876','#fffefe','#8d9295','#202b30','#dce2de','#9aaba9','#f8f7ee','#4b5256']],[0,.08,.17,.46,.74,.89,.965,1])
 for xx,yy,wid,ht in [(-213,-268,7,43),(-213,-197,7,78),(-213,-99,7,78),(206,-177,7,124)]:
  box(c,xx,yy,wid,ht,3,steel)
 box(c,-211+sin(A)*22,-438,422,876,67,paint('#455359'))
 box(c,-210,-438,420,876,68,steel)
 box(c,-207,-435,414,870,65,paint('#24282d'))
 box(c,-205,-433,410,866,64,paint('#080a0e'))
 c.save();c.translate(-195,-422)
 c.clipRRect(sk.RRect.MakeRectXY(R(0,0,390,844),54,54),True)
 glass(c,n,t)
 u=90+330*sin(t*.72)
 c.drawRect(R(0,0,390,844),gradient(u-120,250,u+210,370,[col(WHITE,0),col(WHITE,.09),col(WHITE,0)]))
 c.restore();c.restore()
def brand(c,x,y,z,a=1):
 txt='IRL Sidequest'
 L=width(txt,100,w=635)
 c.save();c.translate(x,y);c.scale(z,z)
 icon,word=motion.row([136,L],0,32)
 c.save();c.clipRRect(sk.RRect.MakeRectXY(R(icon.left,-68,136,136),32,32),True)
 pic(c,'mark',icon.left,-68,136,136,a);c.restore()
 label(c,txt,word.center,-3,100,INK,a,w=635)
 c.restore()
def trail(c,x,y,length,r,t,alpha=1,colour=WHITE):
 for i in range(61):
  u=i/60
  if u>t:break
  p=x+u*length;q=y+r*sin((u*2.4-.34)*pi)
  dot(c,p,q,2.8,colour,alpha*(.52+.42*sin(pi*u)))
 v=clamp(t)
 star(c,x+v*length,y+r*sin((v*2.4-.34)*pi),27,CITRUS,alpha,180*v)

