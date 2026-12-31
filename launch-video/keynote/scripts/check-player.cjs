const {chromium}=require('playwright')
;(async()=>{
const b=await chromium.launch({executablePath:process.env.CHROMIUM||'/usr/bin/chromium',args:['--no-sandbox','--autoplay-policy=no-user-gesture-required']})
try {
for (const url of process.argv.slice(2)){
const page=await b.newPage({viewport:{width:1280,height:810}})
page.on('pageerror',e=>console.log('page error',String(e).slice(0,100)))
page.on('response',res=>{if(res.status()>399)console.log('http',res.status(),res.url().slice(0,65))})
await page.goto(url,{waitUntil:'domcontentloaded',timeout:90000})
await page.waitForFunction(()=>document.querySelector("video").readyState>=1,null,{timeout:60000})
const result=await page.evaluate(async()=>{
const v=document.querySelector('video')
v.textTracks[0].mode='hidden'
await v.play()
return [v.duration,v.videoWidth,v.videoHeight,document.title]})
console.log(result)
await page.waitForFunction(()=>document.querySelector('video').currentTime>.18)
await page.evaluate(()=>{const v=document.querySelector('video');v.pause();v.currentTime=88.88})
await page.waitForFunction(()=>{const v=document.querySelector('video');return !v.seeking&&v.currentTime>88&&v.readyState>=2},{},{timeout:30000})
console.log(await page.evaluate(()=>{const v=document.querySelector('video');return [v.currentTime,v.textTracks[0].cues?.length,v.textTracks[0].activeCues?.[0]?.text,v.error?.code]}))
await page.screenshot({path:'review/'+(!url.includes('offline')?'browser':'portable')+'.jpg'})
await page.setViewportSize({width:390,height:844})
console.log('Mobile width',await page.evaluate(()=>document.body.scrollWidth))
await page.close()
}
}finally{await b.close()}
})().catch(e=>{console.error(String(e).slice(0,260));process.exitCode=1})
