"""Sundae on a Tuesday · master edit. One physical camera for each format."""
from draw import *
FORMATS={'main':(1920,1080),'vertical':(1080,1920),'square':(1080,1080),'teaser':(1920,1080)}
# Straight cuts between independently chosen parts of the master, no speed ramp.
EDL=[(0,1.5,2.1),(1.5,3,7.4),(3,5.5,16.21),(5.5,7.5,21.18),(7.5,9,29.12),(9,11.5,39.15),(11.5,15,59.8)]
def source_time(t,teaser):
 if not teaser:return t
 for a,b,start in EDL:
  if a<=t<b:return start+t-a
 return 63
def flash(c,W,H,t,hit,fall=.34):
 a=go(t,hit-.08,hit)*(1-go(t,hit,hit+fall))
 if a>0:c.drawRect(R(0,0,W,H),paint('#fffdf6',a))
def intro(c,W,H,t):
 X,Y=W*.5,H*.5;v=H>W;scale=min(W/1400,1)
 if t<6.74:bg(c,'pearl',W,H,t)
 if t>5.98:bg(c,'berry',W,H,t,go(t,5.98,6.74))
 # The ordinary week rolls by like the drum in a mechanical date display.
 top=Y-225*scale if not v else Y-289
 a=1-go(t,3.95,4.48)
 label(c,'How do you turn',X,top+28*(1-go(t,0,.55)),65*scale,INK,a,w=500)
 label(c,'into a',X,top,68*scale,INK,go(t,4.34,4.83)*(1-go(t,7.95,8.72)),w=500)
 roll=go(t,.54,1.42)
 # A switch of the last letter is given its own space and its own beat.
 E=motion.exchange(t,(5.72,6.46,6.98),width('y',234,True,590),width('e',234,True,590),clearance=18)
 c.save();c.translate(X,Y if not v else Y-40);z=scale*(1+.022*t)*(1-.19*go(t,5.6,7.2))*(1-.06*go(t,8.24,9));c.scale(z,z)
 ystep=308;u=go(t,3.78,4.78);y=(1-roll)*ystep+u*ystep
 c.save();c.clipRect(R(-800,-151,1600,302))
 for i,name in enumerate(['Monday','Tuesday']):
  yy=y-ystep*(1-i)-2*ystep*u
  if abs(yy)<260:label(c,name,0,yy,234,INK,1-smooth((abs(yy)-83)/148),True,590)
 if u:
  c.translate(-51*go(t,6.66,7.36),0)
  b=width('Sunda',234,True,590)
  r=motion.row([b,E.width],0,0)
  label(c,'Sunda',r[0].center,ystep-y,234,INK,smooth(u),True,590)
  o=go(t,5.99,6.49);j=go(t,6.36,6.94)
  label(c,'y',r[1].center,ystep-y-245*o,234,INK,(1-o)*smooth(u),True,590)
  label(c,'e',r[1].center,ystep-y+210*(1-j),234,RUST,j,True,590)
  label(c,'?',r[1].right+61,0,198,RUST,go(t,6.9,7.4),True,590)
 c.restore()
 # An illustrated scoop pops out as the missing letter lands.
 if t>6.25:
  d=spring((t-6.27)*.88);q=go(t,8.08,9.05)
  x=0;yy=(318 if not v else 500)+155*(1-d)+20*q
  art(c,1,x,yy,248*d*(1-.28*q),9-16*d+6*sin(t*2))
 c.restore()
 p=go(t,.12,1.52)*(1-go(t,4.2,5.48))
 if p>0:
  sy=Y+(248 if v else 216*scale)
  for i in range(7):
   active=(1-abs(roll-i)) if i<2 else 0
   dot(c,X+(i-3)*38,sy,6.5+max(0,active)*3,INK,p*(.17+.8*max(0,active)))
 if t>6.45:
  q=go(t,6.5,7.4)*(1-go(t,8.44,9.2))
  for x,y,r in [(-.35,-.225,38),(.32,-.25,22),(-.29,.23,19),(.23,.245,42)]:
   star(c,X+W*x,Y+H*y+14*cos(3*t+x*16),r*q,WHITE,.97,t*30)
def leaf(c,W,H,t,n,ang,dx,dy,sz,X,Y,alpha):
 x=X+dx*W*(1.45-.45*alpha);y=Y+dy*H*(1.5-.5*alpha)+11*sin(t*2+n)
 art(c,n,x,y,sz*alpha,ang+4*sin(2*t+n))
def reveal(c,W,H,t):
 X,Y=W*.5,H*.5
 bg(c,'paper',W,H,t)
 q=go(t,8.79,9.64);a=go(t,9.10,10.24)*(1-go(t,12.24,13.88))
 if H>W:trail(c,-100,1230,W+200,137,go(t,8.71,11.9),.94*a)
 else:trail(c,-75,.70*H,W+150,116,go(t,8.71,11.9),.94*a)
 for i,(x,y,r,j) in enumerate([(-.35,-.295,-17,0),(.345,.30,14,1),(-.31,.33,-10,4),(.365,-.31,8,2)]):
  leaf(c,W,H,t,j,r,x,y,(310 if i<2 else 247)*min(1,W/1420),X,Y,a)
 z=min(W/1200,1.47)
 pop=spring((t-8.95)*.81)
 brand(c,X,Y+75*(1-pop)-120*go(t,13.1,14),z*(.8+.2*pop)*(1-.13*go(t,12.3,14)),q*(1-go(t,13.16,13.88)))
def pitch(c,W,H,t,txt,small,dt,right=False,colour=INK):
 # Copy is laid out beside the action or stacked in the native social frame.
 wide=W>H; tall=H>W;X=W*.5
 if wide:
  x=W*(.695 if right else .305);y=H*.495;lim=850;sz=123
 elif tall:
  x=X;y=H*.153;lim=W*.88;sz=110
 else:
  x=W*(.733 if right else .267);y=H*.49;lim=439;sz=72
 n=txt.count('|')+1
 u=go(dt,0,.71)
 sizeRatio=min(1,lim/max(width(L,sz,True,590) for L in txt.split('|')))
 y-=26 if small else 0
 typeset(c,txt,x,y,sz,colour,u,True,590,limit=lim)
 if small:
  yy=y+(n/2)*sz*sizeRatio+(61 if wide or tall else 48)
  label(c,small,x,yy+16*(1-u),42 if wide else 46 if tall else 28,colour,go(dt,.3,1.01)*.86,w=480,k=-.025,limit=lim)
def camera(W,H,right):
 return (W*.5,H*.615,1208) if H>W else (W*((.284 if right else .716) if W>H else (.267 if right else .733)),H*.5,943 if W>H else 895)
def product(c,W,H,t):
 X=W*.5;Y=H*.5;v=H>W
 p=go(t,16.42,17.36)
 if p<1:bg(c,'tide',W,H,t)
 if p:bg(c,'berry',W,H,t,p)
 x,y,h=camera(W,H,False)
 entry=go(t,13.18,14.82);toInvite=go(t,19.3,20.48)
 if 13.96<t<19.52:
  r=go(t,16.48,16.95)
  c.save();c.translate(-W*.62*go(t,18.93,19.53),0)
  if r<1:
   c.save();c.translate(-W*.62*r,0)
   pitch(c,W,H,t,'Pick a|quest.','Six ideas for today.',t-14)
   c.restore()
  if r>0:
   c.save();c.translate(-W*.62*(1-r),0)
   pitch(c,W,H,t,'Sundae|swap.','One dessert. Two decisions.',t-16.57)
   c.restore()
  c.restore()
 if t>=19.56:
  pitch(c,W,H,t,'Invite|a friend.','Share a link or a code.',t-20.04,True)
 tx,ty,hh=camera(W,H,True)
 x=mix(x,tx,toInvite)
 if v:y-=26*sin(pi*toInvite)
 zoom=1+.048*go(t,15.6,17.2)-.052*toInvite
 out=go(t,23.37,24.06)
 n='swipe' if t<19.45 else 'inviteSheet'
 # Macro phone entrance, settle into the deck and move around it for the invite.
 device(c,n,mix(X,x,entry)-out*W*.65,y+(1-entry)*H*1.61+sin(1.6*t)*9+out*H*.28,h*zoom*(1.68-.68*entry),t,(-14+14*entry)+2*sin(t*1.7)-15*out,26*(1-entry)+7*cos(t*.94)+22*sin(toInvite*pi))
def dessert(c,W,H,t):
 X,Y=W/2,H/2;v=H>W
 bg(c,'berry',W,H,t)
 q=spring((t-23.78)*1.09);z=(660 if W>H else 742 if v else 508)*q
 p=go(t,25.36,26.12);a=go(t,26.94,27.8)
 x=X+(0 if v else W*.218*(1-2*p))*(1-a)
 y=Y+((199 if v else 0)+13*sin(2*t))*(1-a)
 if t<25.78:
  c.save();c.translate(0,-H*go(t,25.24,25.80))
  pitch(c,W,H,t,'You pick|the base.','',t-24.02)
  c.restore()
 else:
  c.save();c.translate(W*.8*a,0)
  pitch(c,W,H,t,'They pick|the toppings.','',t-25.63,True)
  c.restore()
 for i in range(3):
  theta=i*1.99-t*.36
  star(c,x+cos(theta)*z*.54,y+sin(theta)*z*.48,[22,40,27][i]*q,WHITE,.99,90*t)
 art(c,1,x,y,z*(1+a*.3),10*(1-q)-7*sin(p*pi))
def still(c,W,H,t,friend=False):
 # The photographs are still prints. A moving aperture and reflected light
 # carry the cut. All body proportions remain exactly as photographed.
 v=H>W;X=W*.5;Y=H*.5
 n='friends' if friend else 'sundae'
 if friend and v:
  bg(c,'night',W,H,t)
  w=W*.933;h=w*.795
  c.save();c.translate(X,Y-76);c.rotate(-3+go(t,48,53)*3)
  box(c,-w/2-13,-h/2-13,w+26,h+125,14,paint('#fff8ed'))
  im=img(n);sw=im.height()*w/h
  pic(c,n,-w/2,-h/2,w,h,1,R((im.width()-sw)/2,0,sw,im.height()))
  label(c,'Tuesday, Dec 29',0,h*.5+51,44,INK,.9,True,510)
  c.restore()
 else:
  fill(c,n,W,H,1,(.5,.48 if friend else .59))
 if friend:
  if not v:
   c.drawRect(R(0,0,W,H),gradient(0,H*.35,0,H,[col('#172432',0),col('#07141b',.75)]))
  u=go(t,48.7,49.69)
  typeset(c,'Remember|that Tuesday?' if v else 'Remember that Tuesday?',X,H*.837,92 if W>H else 78,WHITE,u,True,535,limit=W*.86)
 else:
  # Camera corners land on the dessert. Two audible clicks lead to the capture.
  z=go(t,29.5,30.35)
  if z:
   d=min(W,H)*(.45-.061*z);l=62
   for i in [-1,1]:
    for j in [-1,1]:
     xx=X+d*i;yy=Y+d*j
     line(c,xx,yy,xx-l*i,yy,6,WHITE,z);line(c,xx,yy,xx,yy-l*j,6,WHITE,z)
def record(c,W,H,t):
 bg(c,'sky',W,H,t);x,y,h=camera(W,H,False)
 p=go(t,31.81,32.78);s=go(t,34.6,35.48)
 if 32.5<t<34.99:
  c.save();c.translate(-W*.9*go(t,34.46,34.98),0)
  pitch(c,W,H,t,'Take a|photo.','',t-32.59);c.restore()
 elif t>=34.99:pitch(c,W,H,t,'Finish the|quest.','Your photo stays on this device.',t-34.98)
 device(c,'record',mix(W*.5,x,p),y+20*sin(t*1.27)-H*.21*(1-p),h*(2.24-1.24*p+.044*s),t,5*(1-p)-3*sin(s*pi),-16*(1-p)+5*cos(t*1.7))
def memory(c,W,H,t):
 X=W*.5;Y=H*.5;v=H>W
 bg(c,'paper',W,H,t)
 x,y,h=camera(W,H,True)
 intro=go(t,37.83,39.59);push=go(t,40.98,42.24);pull=go(t,43.87,45.2)
 # Match the photo's midline from proof to album. Go close enough to read the date.
 x=mix(X,x,intro-push+pull)
 zoom=1+.85*(1-intro)+(.32 if v else .74)*(push-pull)
 if 38.6<t<42:
  c.save();c.translate(W*.66*go(t,40.93,41.77),0)
  pitch(c,W,H,t,'Keep the|memory.','Your private photo journal.',t-39.25,True)
  c.restore()
 if t>=44:
  pitch(c,W,H,t,'Day one.','10 XP and a new streak.',t-44.72,True)
 if t<44.5:
  device(c,'journal',x,y+zoom*h*(.029 if v else .086)*(push-pull)+9*sin(t),h*zoom,t,-6*(1-intro)+2*sin(t)*(.8-push*.7),-13*(1-intro)+4*cos(2*t))
 else:
  device(c,'progress',x,y+8*sin(t),h*(1+.06*(1-pull)),t,2*sin(t),6*cos(t))
def boards(c,W,H,t):
 X=W*.5;Y=H*.5;v=H>W
 bg(c,'pearl',W,H,t)
 u=go(t,52.32,53.52);v2=go(t,52.69,54.02)
 h=980 if v else 742 if W>H else 722
 offset=254 if v else 270 if W>H else 214
 y=H*(.579 if v else .604)
 if W>H:trail(c,0,H*.67,W,142,u,.67)
 for i,q in [(-1,u),(1,v2)]:
  device(c,'everyday' if i==-1 else 'islamic',X+offset*i,y+(1-q)*H*1.16+i*10*sin(t*1.8),h,t,i*((2 if v else 4)+7*(1-q)),i*-9)
 label(c,'What will you do tomorrow?',X,H*(.166 if v else .131),86 if W>H else 73,INK,u,True,585,limit=W*.86)
def end(c,W,H,t):
 X=W*.5;Y=H*.5;v=H>W
 bg(c,'paper',W,H,t)
 q=go(t,56.93,58.19)
 z=(1.44 if W>H else .965)*(1+.018*go(t,58.4,64))
 brand(c,X,Y+72*(1-q)-(103 if not v else 118)*go(t,57.86,58.82),z*(.75+.25*spring((t-56.99)*.7)),q)
 a=go(t,58.25,59.41)
 typeset(c,'Life is the|main quest.' if v else 'Life is the main quest.',X,Y+(119 if v else 84),82 if W>H else 76,INK,a,True,535,limit=.88*W)
def draw(c,W,H,t):
 if t<9: intro(c,W,H,t)
 elif t<13.23: reveal(c,W,H,t)
 elif t<23.98:
  product(c,W,H,t)
  if t<13.83:brand(c,W*.5,H*.5-120-180*go(t,13.2,13.88),min(W/1200,1.47)*.87,1-go(t,13.16,13.88))
 elif t<27.48:dessert(c,W,H,t)
 elif t<31.98:still(c,W,H,t)
 elif t<37.98:record(c,W,H,t)
 elif t<47.98:memory(c,W,H,t)
 elif t<52.83:still(c,W,H,t,True)
 elif t<57:boards(c,W,H,t)
 else:end(c,W,H,t)
 for hit,fall in [(9,.31),(27.48,.26),(31.98,.46),(37.98,.43),(57,.36)]:
  if hit-.10<t<hit+fall:flash(c,W,H,t,hit,fall)

