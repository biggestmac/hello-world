// Fresh profile only. No invitation ever leaves this browser.
const {chromium}=require('playwright')
const path=require('node:path')
const root=path.resolve(__dirname,'..')
const host=process.env.SIDEQUEST_URL||'http://127.0.0.1:3000/'
;(async()=>{
const browser=await chromium.launch({executablePath:process.env.CHROMIUM||'/usr/bin/chromium',args:['--disable-webgl']})
const page=await browser.newPage({viewport:{width:390,height:844},deviceScaleFactor:+(process.env.DPR||2),reducedMotion:'reduce'})
page.setDefaultTimeout(90000)
page.on('pageerror',e=>console.log('pageerror',e.message.slice(0,220)))
page.on('console',m=>{if(m.type()==='error')console.log('error',m.text().slice(0,210))})
const wait=ms=>page.waitForTimeout(ms)
async function snap(label){
 await wait(900)
 const b=await page.screenshot({path:path.join(root,'assets/screens/'+label+'.png')})
 console.log(label,b.length,(await page.locator('body').ariaSnapshot()).slice(-375))
}
async function tap(name,exact=true){
 const loc=page.getByRole('button',{name,exact}).first()
 await loc.waitFor({state:'attached',timeout:11000})
 const b=await loc.boundingBox()
 await page.mouse.click(b.x+b.width/2,b.y+b.height/2)
 await page.mouse.move(2,21)
 await wait(550)
}
async function load(){
 await page.goto(host,{waitUntil:'networkidle'})
 await page.waitForSelector('flutter-view',{state:'attached'})
 await wait(2300)
 await page.locator('flt-semantics-placeholder').evaluate(e=>e.click())
 await wait(800)
}
try{
await load()
if(!process.env.QUICK)await snap('islamic')
await tap('Everyday');if(!process.env.QUICK)await snap('everyday')
await tap('Next quest');if(!process.env.QUICK)await snap('swap')
if(!(await page.locator('body').ariaSnapshot()).includes('Sundae swap'))throw Error('Check daily deck')
if(!process.env.QUICK){await tap('Invite a friend');await snap('invite');await tap('Close')}
await tap('Start quest');await page.mouse.click(238,794);await wait(1200);if(!process.env.QUICK)await snap('active')
await tap('Add photo');if(!process.env.QUICK)await snap('upload')
let pick=page.waitForEvent('filechooser',{timeout:30000});await tap('Choose photo')
await (await pick).setFiles(path.join(root,'assets/art/sundae.png'));await wait(1400);if(!process.env.QUICK)await snap('review')
await tap('Complete quest');await wait(1700);await snap('journal')
if(!(await page.locator('body').ariaSnapshot()).includes('Photo journal')) throw Error('save failed')
await page.reload({waitUntil:'networkidle'});await wait(2200)
await page.locator('flt-semantics-placeholder').evaluate(e=>e.click());await wait(800)
await tap('Progress');await snap('progress')
await page.mouse.click(170,498);await snap('reloaded')
await page.mouse.click(165,355);await snap('viewer')
if(!(await page.locator("body").ariaSnapshot()).includes("1 of 1"))throw Error("Verify full screen image")
} catch(e){await snap('error');throw e} finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1})

