// Run from repository root with Node + sharp. Normalized landscape fields,
// generated offline so every Flutter frame draws just one cached texture.
const sharp = require('sharp')
const fs = require('node:fs')
const ramps = {
  summit: ['FFB45C','FF7D14','B0502A','33303C','05070D'],
  north: ['B9EC8A','80CD66','3E9C55','176239','05231A'],
  violet: ['F5EBFF','DBBCFF','894DE3','492285','0D051F']
}
const rgb = h=>[0,2,4].map(i=>parseInt(h.slice(i,i+2),16))
const clamp = t=>Math.max(0,Math.min(1,t))
const mix = (a,b,t)=>a.map((v,i)=>v+(b[i]-v)*clamp(t))
const white=[255,255,255], black=[1,1,7]
const soft = x=>Math.exp(-x*x)
const fade = x=>clamp(x)**2*(3-2*clamp(x))
let seed=617
const random = ()=> (seed=(Math.imul(1664525,seed)+1013904223)>>>0)/4294967296
const grain=Array.from({length:4096},random)
const noise=x=>{
  const i=Math.floor(x)
  return (1-fade(x-i))*grain[i&4095]+fade(x-i)*grain[(i+1)&4095]-.5
}
const ridge=x=>noise(x*40)*.047+noise(x*110)*.023+noise(x*250)*.012+noise(x*610)*.005+noise(x*1200)*.002
function pixel(name,[a,b,c,d,e],night,x,y) {
  const u=x-.84
  const v=y-.32
  const left=1-fade((x-.69)*6)
  let col
  if(name==='north'){
    const ribbon=.365+.11*Math.sin((x-.76)*8.6)-.1*Math.cos(x*10)
    const r=y-ribbon
    const dust=Math.sin(71*x-37*y)*.009+noise(70*x-21*y)*.045
    col=mix(e,d,.2+y*.5+noise(x*3)*.45)
    col=mix(col,c,soft((r-.14)/.28)*.92)
    col=mix(col,b,soft((r-.09)/.16)*.7)
    col=mix(col,a,(.88+dust)*soft(r/.049)+.28*soft((r+.08)/.15))
    col=mix(col,a,.65*soft((r-.24)/.057))
    if(!night) col=mix(col,mix(a,white,.57),.3+left*.62)
    else col=mix(col,e,left*.62)
    const dx=u*2,dy=v+.012
    const dist=Math.hypot(dx,dy)
    col=mix(col,white,.56*soft(dist/.055)+soft(dist/.011)+.83*soft(dx/.002)*soft(dy/.055)+.76*soft(dx/.04)*soft(dy/.002))
    if(Math.abs(dx*dy)<.00011 && Math.abs(dx)+.72*Math.abs(dy)<.029) col=white
    if(random()>.99947 && y<.46) col=mix(col,white,random()*.75)
  }else if(name==='violet'){
    const h=(x-.836)*2.6
    const line=.355-h*.69
    const height=y-line
    const t=Math.exp(-Math.max(-h,0)*4.5)
    const width=.016+.16*(1-t)+.035*Math.max(h,0)
    col=mix(e,d,.5+.25*Math.sin(x*11+y*5))
    col=mix(col,c,.9*soft((height+.07)/(.17+width)))
    col=mix(col,b,soft((height+.018)/(width+.047))*.91)
    col=mix(col,a,soft(height/width)*(.82+.18*soft(h/.16)))
    col=mix(col,white,.9*soft(height/(width*.17))*soft(h/.36))
    const edge=height-.015-1.36*Math.pow(Math.max(-h,0),1.6)
    col=mix(col,mix(e,c,.48*soft((edge-.45)/.3)),fade(edge/(.028+width*1.3)))
    if(!night)col=mix(col,a,.27+left*.67)
    else {
      // Keep the illuminated crease narrow against a deep plum sky.
      const pool=soft((x-.892)/.14)*soft((y-.35)/.34)
      col=mix(col,e,.32+.40*left-.26*pool)
      col=mix(col,d,soft((height+.18)/.19)*.23)
      col=mix(col,b,soft(height/(width*.68+.019))*.58*pool)
      col=mix(col,white,soft(height/(width*.15+.003))*.99*pool)
      col=mix(col,e,fade(edge/.1)*.64)
    }
  }else{
    const altitude=.245+Math.abs(u)*2.32+ridge(x)*fade(Math.abs(u)*100)
    col=mix(c,b,fade(y*1.9+.22))
    col=mix(col,a,soft((y-.49)/.23)*.93)
    if(night)col=mix(col,e,left*.87+.28*soft(y/.15))
    else col=mix(col,mix(a,white,.60),.29+left*.58)
    for(let i=0;i<3;i++){
      const k=x+10*i
      if(y>.43+i*.067+noise(12*k)*.19+ridge(k)*.6)col=mix(col,i===2?e:d,.33+i*.15)
    }
    if(y>altitude){
      const q=(x-.84)/(y-.232)
      const rock=ridge(1.2*x+.21*y)+ridge(q*.8)+.032*noise(q*13+y*10)
      const snow=clamp(.43-(y-.245)*2.2-q*1.1+rock*14+ridge(x-y*.25)*8)
      col=mix(mix(e,d,.43+rock*10),mix(a,white,.68),snow*.85)
      col=mix(col,e,fade((y-.3)*2.65))
    }
    if(!night) col=mix(col,mix(a,white,.65),fade((y-.315)*3.5)*.88)
    else col=mix(col,e,left*fade((y-.23)*5)*.69)
  }
  const base=night?e:mix(a,white,.79)
  col=mix(col,base,fade((y-.43)/.55))
  const g=(random()+random()-1)*14
  return col.map(v=>Math.max(0,Math.min(255,v+g)))
}
async function render(){
  const width=1920,height=960
  for(const [name,stops] of Object.entries(ramps)){
    if(process.argv[2] && process.argv[2]!==name) continue
    seed=617
    const colors=stops.map(rgb)
    for(const dark of [true,false]){
      const file=name+(dark?'-dark':'')+'.webp'
      const data=Buffer.alloc(width*height*3)
      for(let y=0;y<height;y++)for(let x=0;x<width;x++){
        data.set(pixel(name,colors,dark,x/width,y/height),(y*width+x)*3)
      }
      const img=sharp(data,{raw:{width,height,channels:3}})
      await img.clone().webp({quality:91}).toFile('assets/ui/'+file)
      await img.resize(96).webp().toFile('assets/thumbs/'+file)
    }
    const svg=fs.readFileSync('design/brand/icon.svg','utf8').replace('#3E9C55','#'+stops[2]).replace('#05231A','#'+stops[4]).replace('#B9EC8A','#'+stops[0])
    const icon=sharp(Buffer.from(svg))
    await icon.clone().resize(192).webp({quality:95}).toFile('assets/ui/'+name+'-mark.webp')
    await icon.resize(32).webp().toFile('assets/thumbs/'+name+'-mark.webp')
  }
}
render()
