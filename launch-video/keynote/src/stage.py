from draw import *
BLACK='#020305'
# Low-key cyclorama, with a reflected arc passing behind the product.
C={'blue':('#81caff','#9f94ff','#344ebd'),'amber':('#ffc68c','#ff8f7d','#bd5027'),'mint':('#70ffd5','#92d5f4','#079b80'),'silver':('#d3ecff','#abaefc','#667cb6')}
def cover(c,h=BLACK,a=1):
 if a>.001:c.drawRect(R(0,0,1920,1080),paint(h,a))
def halo(c,x,y,w,h,tint,a):
 if a<.002:return
 c.save();c.translate(x,y);c.scale(w,h)
 p=sk.Paint();p.setShader(sk.GradientShader.MakeRadial((0,0),1,[col(tint,a*i) for i in (1,.78,.27,.06,0)],[0,.14,.41,.71,1]))
 c.drawRect(R(-1,-1,2,2),p);c.restore()
@cache(24)
def field(k,x,y):
 s=sk.Surface(1920,1080);c=s.getCanvas();c.clear(col(BLACK))
 a,b,d=C[k]
 halo(c,x,y,1250,1080,d,.36)
 halo(c,x+120,y+170,760,520,b,.14)
 halo(c,1920-x,990,1090,380,d,.08)
 return s.makeImageSnapshot()
def stage(c,k='blue',x=1390,y=620):
 c.drawImage(field(k,x,y),0,0)
def flare(c,x,y,k,r,amount):
 a,b,d=C[k];halo(c,x,y,r,r*.16,d,.42*amount);halo(c,x,y,r*.46,r*.063,a,.6*amount);halo(c,x,y,r*.18,7,WHITE,amount)
def arc(c,t,k,cx,cy,r,slope=0,scale=.9):
 a,b,d=C[k];c.save();c.translate(cx,cy);c.rotate(slope)
 x=(t*2-1)*min(.77*r,1120);y=r-math.sqrt(r*r-x*x)
 halo(c,x,y,680,350,d,.36*scale)
 for w,alpha,color in [(116,.05,d),(68,.084,d),(32,.15,d),(15,.22,d),(6,.34,a),(2.3,.95,b),(1,.98,WHITE)]:
  p=gradient(x-970,0,x+970,0,[col(color,scale*alpha*v) for v in [0,.09,.38,1,.5,.065,0]],[0,.19,.43,.50,.59,.82,1])
  p.setStyle(sk.Paint.kStroke_Style);p.setStrokeWidth(w)
  c.drawCircle(0,r,r,p)
 c.translate(x,y);c.rotate(math.asin(x/r)*180/pi);flare(c,0,0,k,410,.92*scale);c.restore()
def title(c,txt,x,y,z,progress=1,k='silver',align=.5,weight=595,limit=1650,shine=.5):
 if progress<.001:return
 blob,L=layout(txt,z,False,weight,-.057)
 a,b,d=C[k];c.save();c.translate(x,y);sc=min(1,limit/L);c.scale(sc,sc)
 start=-L*align
 if k=='silver':colors=[a,WHITE,'#f4f6ff','#bfc7e4']
 else:colors=[a,'#f5ffff',a,b]
 p=gradient(start,-z*.37,start+L,z*.34,[col(h,progress) for h in colors],[0,.18+.20*shine,.54+.29*shine,1])
 c.drawTextBlob(blob,start,z*.34,p);c.restore()
def words(c,t,l,r,txt,x=960,y=530,z=125,k='silver',limit=1650,left=False,speed=.48):
 if t<l or t>=r:return
 lines=txt.split('|');phases=motion.sweep(t,[l+speed+.10*i for i in range(len(lines))],speed,attack=.30)
 out=go(t,r-min(.32,(r-l)*.16),r)
 f=min(1,limit/max(width(i,z,w=595,k=-.057) for i in lines));h=z*1.075*f
 for i,(s,p) in enumerate(zip(lines,phases)):
  yy=y+(i-(len(lines)-1)/2)*h
  c.save();c.clipRect(R(0,yy-.525*h,1920,1.09*h));c.translate(x,yy+(.62*(1-p)-.13*out)*h);c.scale(f,f)
  title(c,s,0,0,z,p*(1-out),k if i==len(lines)-1 else 'silver',0 if left else .5,limit=2200,shine=ramp(t,l,r));c.restore()
def frame(c,n,t,a=1):
 pic(c,'@'+n,0,0,390,844,a)
def touch(c,x,y,dt):
 u=ramp(dt,-.12,.37)
 if 0<u<1:
  dot(c,x,y,16*(.6+.4*u),WHITE,.75*sin(pi*u))
  p=paint(WHITE,1-u);p.setStyle(sk.Paint.kStroke_Style);p.setStrokeWidth(1.55);c.drawCircle(x,y,11+26*smooth(u),p)
def phone(c,n,x,y,H,t,angle=0,yaw=0,k='blue',light=0):
 c.save();c.translate(x,y);c.scale(H/880,H/880);c.rotate(angle)
 A=yaw*pi/180;c.concat(sk.Matrix.MakeAll(cos(A),0,0,0,1,0,sin(A)/1680,0,1))
 a,b,d=C[k];u=290*sin(.99*t+light)
 steel=gradient(-202,u-550,172,u+540,[col(h) for h in ['#555567',a,WHITE,'#505569','#171922','#828798',WHITE,b,'#2e303e']],[0,.13,.15,.235,.47,.73,.81,.825,1])
 for xx,yy,wid,ht in [(-213,-268,7,43),(-213,-197,7,78),(-213,-99,7,78),(206,-177,7,124)]:box(c,xx,yy,wid,ht,3,steel)
 box(c,-211+sin(A)*24,-438,422,876,67,gradient(0,-435,0,435,[col(h) for h in ['#050713','#4b4f66','#1d2131','#5a6172','#020307']]))
 for i,p in [(0,steel),(2.5,paint('#16171b')),(4,steel),(5.1,paint('#050608'))]:box(c,-210+i,-438+i,420-2*i,876-2*i,68-i,p)
 c.save();c.translate(-195,-422);c.clipRRect(sk.RRect.MakeRectXY(R(0,0,390,844),54,54),True)
 if callable(n):n(c,t)
 else:frame(c,n,t)
 v=680*sin(t*.64+light)+156
 if -430<v<780:c.drawRect(R(0,0,390,844),gradient(v-192,350,v+140,588,[col(WHITE,0),col(WHITE,.093),col(WHITE,0)]))
 c.restore()
 c.save();c.translate(-208,-u);c.rotate(90);flare(c,0,0,k,160,.75);c.restore();c.restore()
def photo(c,n,alpha=1,shade=0):
 im=img(n);w=max(1920,1080*im.width()/im.height());h=w*im.height()/im.width()
 pic(c,n,960-w/2,540-h/2,w,h,alpha)
 if shade:c.drawRect(R(0,0,1920,1080),gradient(0,0,1480,0,[col(BLACK,.9*shade),col(BLACK,.62*shade),col(BLACK,0)]))
def logo(c,x,y,size,q,t,k='blue'):
 c.save();c.translate(x,y);c.scale(size/256,size/256);c.translate(-128,-128)
 p=sk.Path();p.moveTo(127,52);p.lineTo(90,52);p.cubicTo(36.5,52,36.5,132,90,132);p.lineTo(163,132);p.cubicTo(216.4,132,216.4,212,163,212);p.lineTo(38.45,212)
 m=sk.PathMeasure(p,False);linepath=sk.Path();m.getSegment(0,m.getLength()*q,linepath,True)
 a,b,d=C[k];ink=gradient(80,24,174,246,[col(WHITE),col(a),col('#568eff'),col('#335bef')]);ink.setStyle(sk.Paint.kStroke_Style);ink.setStrokeWidth(40)
 if q>0:
  c.save();clip=sk.Path();clip.moveTo(0,0);clip.lineTo(260,0);clip.lineTo(260,256);clip.lineTo(64,256);clip.lineTo(0,145);clip.close();c.clipPath(clip,True)
  if q==1:linepath.lineTo(24,212)
  c.drawPath(linepath,ink);c.restore()
  if q<.999:
   pos,_=m.getPosTan(m.getLength()*q);flare(c,pos.x(),pos.y(),k,200,sin(q*pi))
 f=go(q,.54,1);halo(c,188,52,110,110,'#ffaf46',.21*f);star(c,188,52,46*f,'#ffae49',f,90*f);c.restore()
def dim(c,t,l,r,d=.42):
 cover(c,'#000000',1-min(go(t,l,l+d),go(t,r,r-d)))
