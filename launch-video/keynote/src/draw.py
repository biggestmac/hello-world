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
