from stage import *
FORMATS={'keynote':(1920,1080)}
def swipe(c,t):
 u=go(t,28.19,29.12)
 frame(c,'swap' if u>.5 else 'everyday',t)
 if 0<u<1:
  c.save();c.clipRect(R(0,250,390,435))
  pic(c,'@everyday',-310*u,0,348,844,1,R(0,0,696,1688))
  pic(c,'@swap',38+310*(1-u),0,352,844,1,R(76,0,704,1688))
  c.restore()
 touch(c,174,716,t-28.24)
def record(c,t):
 if t<36:
  frame(c,'swap',t);touch(c,167,629,t-35)
 elif t<44.83:frame(c,'active',t)
 elif t<45.49:
  frame(c,'active',t);u=go(t,44.83,45.49)
  pic(c,'@upload',0,0,390,844,u*u)
  c.save();c.translate(0,550*(1-u));c.clipRRect(sk.RRect.MakeRectXY(R(0,303,390,600),31,31),True);frame(c,'upload',t);c.restore()
 elif t<47.64:frame(c,'upload',t)
 elif t<50.83:frame(c,'review',t)
 else:
  v=go(t,50.83,51.91)
  if v<1:frame(c,'review',t)
  frame(c,'journal',t,v)
  if v<1:
   w=mix(347,345,v);h=mix(227,320,v);y=mix(383,144,v)
   c.save();c.clipRRect(sk.RRect.MakeRectXY(R(195-w/2,y,w,h),21,21),True)
   sw=min(1536,w/h*1024);sh=sw*h/w
   pic(c,'sundae',195-w/2,y,w,h,1-go(v,.84,1),R(768-sw/2,512-sh/2,sw,sh))
   c.restore()
 for x,y,a in [(131,544,44.76),(195,769,47.48),(196,718,50.71)]:touch(c,x,y,t-a)
def lockup(c,t,l,r,z=1,closing=False):
 dt=t-l;q=go(dt,.04,1.23);f=go(dt,.62,1.6);w=width('SideQuest IRL',134,w=620,k=-.057)
 c.save();c.translate(960,540-58*go(dt,.85,2.3));c.scale(z,z)
 spot,word=motion.row([167,w],0,28)
 logo(c,mix(0,spot.center,f),0,mix(288,167,f),q,t)
 if f>0:
  reveal=go(dt,1.08,1.74)
  c.save();c.clipRect(R(max(mix(0,spot.center,f)+85,word.left-2),-120,w*reveal,240))
  title(c,'SideQuest IRL',word.center+30*(1-f),0,134,reveal,'silver',weight=620,shine=ramp(t,l,r));c.restore()
 c.restore()
 if closing:words(c,t,l+1.52,r,'Make every day a story worth keeping.',960,655,58,'silver')
 else:words(c,t,l+2.42,r,'A completely new way to experience everyday life.',960,654,52,'silver')
def intro(c,t):
 if t<3:
  stage(c,'blue',1240,1250)
  arc(c,go(t,-1,4.12),'blue',960,796,3140,-7)
  words(c,t,.83,3,'Life moves fast.',960,500,159,'silver')
  cover(c,'#000000',1-go(t,.25,1.3))
 elif t<7.02:
  photo(c,'hand',1,.6);words(c,t,3.1,7.02,'Hundreds of|little moments.',145,539,107,'amber',900,True)
  dim(c,t,3,7.02,.27)
 elif t<10.55:
  stage(c,'silver',960,1300)
  c.save();c.rotate(-7,960,540)
  for i in range(-3,4):
   y=540+i*250+430*(8.8-t)
   if -200<y<1280:title(c,'endless scrolling',960,y,195,.25*exp(-((y-540)/540)**2),'silver')
  c.restore();cover(c,BLACK,.36)
  words(c,t,7.11,10.55,'Daily routines.',960,542,157,'silver')
  dim(c,t,7.02,10.55,.33)
 elif t<15.3:
  stage(c,'amber',960,1430)
  words(c,t,10.55,12.92,'Actually live.',z=179,k='amber')
  words(c,t,12.95,15.26,'We wanted to change that.',z=108)
  dim(c,t,10.55,15.3,.41)
 else:
  stage(c,'blue',960,953);arc(c,.23+.096*(t-15.3),'blue',960,967,2640,0,.92)
  lockup(c,t,15.3,21.64);dim(c,t,15.3,21.65,.4)
def everyday(c,t):
 if t<32.94:
  stage(c,'blue',1390,514)
  a=go(t,21.65,23.48);b=go(t,24,26.58);v=go(t,28.98,30.38);d=go(t,31.85,33.52)
  phone(c,swipe,1390+177*(1-a)+69*b-35*v-45*d,532+530*(1-a)-62*b+63*v+34*d,935+893*(1-a)+402*b-415*v+240*d+18*sin(t),t,9*(1-a)+4*b-9*v+3*d,56*(1-a)+10-26*b+28*v,'blue')
  words(c,t,21.91,24.05,'Everyday|Mode',145,523,154,'blue',818,True)
  words(c,t,24.06,26.62,'Every day, a new|opportunity.',145,526,103,'blue',841,True)
  words(c,t,26.63,29.64,'Try something|new.',145,518,121,'blue',840,True)
  words(c,t,29.65,31.28,'Make someone|smile.',145,525,115,'amber',842,True,.35)
  words(c,t,31.28,32.94,'Discover.',145,525,158,'silver',820,True,.32)
  cover(c,'#000000',1-go(t,21.65,22.36))
 elif t<36.78:
  photo(c,'friends',1,.87);words(c,t,33.15,36.78,'Time|together.',136,600,144,'amber',850,True)
  dim(c,t,32.94,36.78,.28)
 elif t<40.69:
  stage(c,'amber',1390,487);a=go(t,36.78,38.34);b=go(t,38.13,38.69);e=go(t,39.91,40.85)
  def start(cv,T):
   frame(cv,'swap',T);touch(cv,173,630,T-38.06)
   frame(cv,'active',T,b)
  phone(c,start,1380-29*a+572*e,177+357*a,1750-790*a,t,-5+6*a,21-26*a+44*e,'amber')
  for l,r,txt in [(36.83,38.16,'Choose your|quest.'),(38.16,39.22,'Go out.'),(39.22,40.69,'Make it|happen.')]:
   words(c,t,l,r,txt,146,531,137,'amber',825,True,.31)
 elif t<43.52:
  stage(c,'amber',960,1260)
  arc(c,.22+.21*(t-40.69),'amber',960,840,2400,7,.75)
  words(c,t,40.81,43.48,'Here’s where it gets|really interesting.',z=118,k='amber')
  dim(c,t,40.69,43.52,.19)
def draw(c,W,H,t):
 c.clear(col(BLACK))
 if t<21.65:intro(c,t)
 elif t<43.52:everyday(c,t)
 else:second(c,t)
from act2 import second
