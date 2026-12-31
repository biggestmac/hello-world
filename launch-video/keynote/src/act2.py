from stage import *
def journal(c,t,record):
 if t<53.15:
  stage(c,'amber',540,580)
  a=go(t,43.52,45.68);b=go(t,46.62,47.83);d=go(t,49.52,50.64);e=go(t,50.72,53.15)
  phone(c,record,482+43*a+449*e,320-43*a+109*b-94*d+596*e,1510+240*a-556*b+127*d+604*e,t,-5+7*a-3*b+1*d,29-41*a+18*b-6*d,'amber')
  words(c,t,43.56,45.24,'Quest|complete?',1035,528,111,'amber',800,True)
  words(c,t,45.25,47.64,'Capture|a photo.',1035,528,139,'amber',800,True)
  words(c,t,47.64,49.54,'Upload|your proof.',1035,528,130,'amber',800,True)
  words(c,t,49.54,51.28,'We’ll take it|from here.',1035,528,116,'amber',800,True)
  cover(c,WHITE,go(t,47.57,47.64)*go(t,48,47.64)*.87)
  cover(c,'#000000',go(t,43.91,43.52))
 elif t<60.64:
  stage(c,'amber',814,694)
  a=go(t,53.15,55.68);b=go(t,57.81,60.48)
  phone(c,'journal',974-425*a,888-344*a+234*b,1925-980*a+622*b,t,-3*a-2*b,9*a+6*b,'amber')
  words(c,t,53.84,56.45,'Photo|Journal',1000,529,160,'amber',794,True)
  words(c,t,56.45,60.62,'Every quest.|A new page.',1000,529,119,'amber',794,True)
  cover(c,'#000000',go(t,60.32,60.64))
 elif t<65.52:
  stage(c,'amber',960,970)
  a=go(t,60.64,61.56)
  for j,(n,name,deg) in enumerate([('hand','adventures',-7),('sundae','achievements',5),('friends','memories',-2)]):
   at=[60.64,61.98,63.45][j];q=1-(1-go(t,at,at+.68))**2
   if t>=at:
    c.save();c.translate(960+(1-q)*(1380 if j==1 else -1380),427+92*(1-q)-9*(t-at));c.rotate(deg+(1-q)*14)
    box(c,-435,-299,870,616,18,paint(BLACK,.46));box(c,-431,-307,862,614,15,paint('#f9f7f0'));im=img(n);w=im.width();h=min(im.height(),w*568/816)
    pic(c,n,-408,-284,816,568,1,R((w-h*816/568)*(.96 if j==0 else .5),(im.height()-h)/2,h*816/568,h));c.restore()
    words(c,t,at,[61.98,63.45,65.52][j],'Your '+name+'.',960,899,100,'amber',1550,False,.37)
  dim(c,t,60.64,65.52,.24)
 elif t<68.18:
  stage(c,'amber',1440,490);u=ramp(t,65.52,68.18)
  phone(c,'journal',1425-37*u,538,958+33*u,t,4-4*u,-17+12*u,'amber')
  words(c,t,65.6,68.18,'All in one place.',156,533,114,'amber',901,True);dim(c,t,65.52,68.18,.24)
 elif t<74.45:
  stage(c,'amber',960,1090)
  arc(c,.26+.08*(t-68.18),'amber',960,853,2260,-6)
  words(c,t,68.18,70.93,'More than a quest.',z=132)
  words(c,t,70.93,72.55,'A story.',z=174,k='silver')
  words(c,t,72.55,74.45,'Your story.',z=172,k='amber')
  dim(c,t,68.18,74.45,.52)
def moon(c,t,x,y,z):
 c.save();c.translate(x,y);c.rotate(-26);c.scale(z,z)
 halo(c,0,40,527,445,'#20ccad',.18)
 path=sk.Path();path.moveTo(-129,-101);path.cubicTo(-296,138,139,317,180,6);path.cubicTo(97,197,-168,92,-129,-101)
 c.drawPath(path,gradient(-163,-35,167,68,[col('#cefff6'),col('#86ffe6'),col('#189f91')]))
 flare(c,-130,-99,'mint',210,.6);c.restore()
def faith(c,t):
 if t<80.64:
  stage(c,'mint',960,1180);arc(c,go(t,74.7,81.72),'mint',960,918,2100,4)
  q=go(t,76.68,78.6);moon(c,t,960,318+450*(1-q),q*.69)
  words(c,t,74.91,77.56,'But there’s something else.',z=101)
  words(c,t,77.61,80.64,'Something more meaningful.',960,628,99,'mint')
  dim(c,t,74.45,80.64,.65)
 elif t<88.04:
  stage(c,'mint',1411,486)
  a=go(t,80.64,82.62);b=go(t,83.85,87.18)
  phone(c,'islamic',1410+286*(1-a),543+423*(1-a)+214*b,956+654*(1-a)+426*b,t,9*(1-a)-3*b,58*(1-a)-8+26*b,'mint')
  words(c,t,80.87,82.97,'Muslim|Mode',149,525,164,'mint',831,True)
  words(c,t,82.97,85.89,'Meaningful|spiritual habits.',149,531,106,'mint',869,True)
  words(c,t,85.89,88.04,'One day|at a time.',149,531,119,'mint',830,True)
  cover(c,'#000000',go(t,81.32,80.64))
 elif t<92.58:
  stage(c,'mint',1411,486)
  def read(cv,T):
   for j,(n,at) in enumerate([('islamic',0),('reader',88.04),('dhikr',89.56),('list',90.94)]):
    u=go(T,at,at+.52)
    if u==0:break
    pic(cv,'@'+n,0,88*(1-u),390,844,u)
  a=go(t,89.16,90.02);b=go(t,90.63,91.42)
  phone(c,read,1410,757-431*a+407*b,1382+40*a-66*b,t,-3+6*a-4*b,18-30*a+20*b,'mint')
  for l,r,txt in [(88.04,89.56,'Read the|Quran.'),(89.56,90.94,'Practise|dhikr.'),(90.94,92.58,'Learn a new|surah.')]:
   words(c,t,l,r,txt,149,522,129,'mint',843,True,.35)
  cover(c,'#000000',go(t,92.31,92.58))
 elif t<102.5:
  photo(c,'mosque',1,.32)
  for l,r,txt in [(92.58,96.13,'Reflect.|Be grateful.|Do good.'),(96.13,97.73,'Not for|competition.'),(97.73,99.31,'Not for|recognition.'),(99.31,102.5,'A stronger|connection|with Allah.')]:
   words(c,t,l,r,txt,152,539,117,'mint',907,True,.35)
  dim(c,t,92.58,102.5,.52)
def close(c,t,lockup):
 if t<110.61:
  stage(c,'blue',1066,779)
  a=go(t,102.55,104.25);b=go(t,103.06,105.05);d=go(t,106.2,107.77);e=go(t,109.96,111.41)
  for sign,n in [(-1,'everyday'),(1,'islamic')]:
   q=go(t,103.09+.11*sign,104.89+.11*sign)
   phone(c,n,960+sign*(436*q+17*d+308*e),598+572*(1-a)-26*d+619*e,666+29*d,t,sign*(7*q+3*e),-sign*(32-14*q),'mint' if sign>0 else 'blue',2*sign)
  phone(c,'journal',960,562+630*(1-a)+649*e,764+23*d,t,0,0,'amber')
  words(c,t,102.83,106.31,'Another app that takes up your time?',960,118,65,'silver')
  words(c,t,106.32,110.61,'Time worth remembering.',960,106,75,'blue')
  dim(c,t,102.5,110.61,.48)
 elif t<114.86:
  stage(c,'silver',960,1340)
  for l,r,txt,k in [(110.61,111.96,'Less scrolling.','silver'),(111.96,113.16,'More living.','amber'),(113.16,114.86,'More meaning.','mint')]:
   words(c,t,l,r,txt,z=147,k=k,speed=.31)
  dim(c,t,110.61,114.86,.34)
 else:
  stage(c,'blue',960,1300)
  lockup(c,t,114.86,120,1.12,True);dim(c,t,114.86,120,.57)
def second(c,t):
 from keynote import record,lockup
 if t<74.45:journal(c,t,record)
 elif t<102.5:faith(c,t)
 else:close(c,t,lockup)
