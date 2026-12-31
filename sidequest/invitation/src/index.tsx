import React from 'react'
import { createRoot } from 'react-dom/client'
import { motion, useDragControls, useReducedMotion } from 'framer-motion'
import { GlassCard } from '@/components/liquid-glass/glass-card'
import { GlassButton } from '@/components/liquid-glass/glass-button'
import css from './style.css?inline'

type Details = { title:string, description:string, group:string, topic:string,
  islamic:boolean, reduceMotion:boolean, intensity:number, finish:(accepted:boolean)=>void }

// Adapted from Skiper UI, Apple play button / Skiper3 by @gurvinder-singh02.
// https://skiper-ui.com/v1/skiper3 (free license and attribution in assets/Skiper-UI.txt)
function Skiper3({ join, reduce }: { join:()=>void, reduce:boolean }) {
  const [opening,setOpening]=React.useState(false)
  const expanded=!opening
  return (
    <motion.button type="button" className="invite-play" aria-label="Join quest"
      style={{borderRadius:9999,width:56}}
      initial={reduce?false:{scale:0,y:'80%',width:56}}
      transition={reduce?{duration:0}:{duration:.30,ease:'easeOut'}}
      animate={{scale:1,y:0,width:expanded?330:56}}
      whileTap={reduce?undefined:{scale:.97}}
      onClick={()=>{if (!opening) { setOpening(true); window.setTimeout(join,reduce?0:270) }}}>
      {expanded && <motion.span initial={reduce?false:{opacity:0}}
        animate={{opacity:1}} transition={{delay:.14,duration:.16}}>Join quest</motion.span>}
      <motion.svg initial={reduce?false:{opacity:0,scale:.5,filter:'blur(4px)'}}
        animate={{opacity:1,scale:1,filter:'blur(0px)'}} transition={{delay:.14,duration:.16}}
        viewBox="-1 0 14 14" aria-hidden="true">
        <path d="M0.9375 13.2422C1.25 13.2422 1.51562 13.1172 1.82812 12.9375L10.9375 7.67188C11.5859 7.28906 11.8125 7.03906 11.8125 6.625C11.8125 6.21094 11.5859 5.96094 10.9375 5.58594L1.82812 0.3125C1.51562 0.132812 1.25 0.015625 0.9375 0.015625C0.359375 0.015625 0 0.453125 0 1.13281V12.1172C0 12.7969 0.359375 13.2422 0.9375 13.2422Z"/>
      </motion.svg>
    </motion.button>
  )
}

function Invitation({title,description,group,topic,islamic,reduceMotion,intensity,finish}:Details){
  const reduce=useReducedMotion() || reduceMotion
  const controls=useDragControls()
  const [ready,setReady]=React.useState(false)
  const landscape=islamic?'north':'summit'
  return <>
    <style>{css}</style>
    <img className="harbor thumb" src={`assets/assets/thumbs/${landscape}.webp`} alt="" />
    <img className={'harbor full'+(ready?' ready':'')} src={`assets/assets/ui/${landscape}.webp`} alt="" onLoad={()=>setReady(true)}/>
    <motion.section
      initial={reduce?false:{opacity:0,y:28}}
      animate={{opacity:1,y:0}}
      transition={reduce?{duration:0}:{type:'spring',stiffness:370,damping:32}}
      drag="y" dragControls={controls} dragListener={false}
      dragConstraints={{top:0,bottom:0}} dragElastic={{top:0,bottom:.72}}
      dragTransition={{bounceStiffness:460,bounceDamping:36}}
      onDragEnd={(_,info)=>{
        if(info.offset.y>100 || (info.offset.y>32 && info.velocity.y>650))finish(false)
      }}>
      <button className="grab" type="button" aria-label="Close invitation" onClick={()=>finish(false)}
        onPointerDown={e=>controls.start(e)}><span/></button>
      <GlassCard className="details rounded-[36px]" surface="liquid" tint={1-.32*intensity} blur={4+12*intensity}>
        <div className="brand"><img src={`assets/assets/ui/${landscape}-mark.webp`} width="36" height="36" alt=""/>Sidequest</div>
        <p className="note">You’re invited to a quest</p>
        <h1 id="invited-title" dir="auto">{title}</h1>
        {description && <p dir="auto">{description}</p>}
        <p className="meta">{group} · {topic} · 24 hours<br/>A private photo is required to finish.</p>
        <Skiper3 reduce={reduce} join={()=>finish(true)}/>
      </GlassCard>
      <GlassButton size="lg" className="bg-white/90 text-slate-900 dark:bg-slate-900/90 dark:text-white" tint={1-.35*intensity}
        onClick={()=>finish(false)}>Maybe later</GlassButton>
    </motion.section>
  </>
}

// Only Dart's validated quest fields reach React. No codes in query strings,
// storage, or network requests. The browser dialog owns focus and Escape.
export function showInvite(title:string,description:string,group:string,topic:string,
  dark:boolean,reduceMotion:boolean,intensity=0.9,islamic=true):Promise<boolean>{
  return new Promise((resolve,reject)=>{
    const dialog=document.createElement('dialog')
    dialog.className='sq-invite'+(islamic?'':' summit')+(dark?' dark':'')
    dialog.setAttribute('aria-labelledby','invited-title')
    document.body.append(dialog)
    let done=false
    const finish=(accepted:boolean,error?:unknown)=>{
      if(done)return
      done=true
      dialog.close()
      queueMicrotask(()=>{root.unmount();dialog.remove();error?reject(error):resolve(accepted)})
    }
    const root=createRoot(dialog,{onUncaughtError:error=>finish(false,error)})
    dialog.addEventListener('cancel',()=>finish(false),{once:true})
    try {
      dialog.showModal()
      root.render(<Invitation {...{title,description,group,topic,islamic,reduceMotion,intensity,finish}} />)
    }catch(error){finish(false,error)}
  })
}
