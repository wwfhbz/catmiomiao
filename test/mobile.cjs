// Run from repository root with Node and @napi-rs/canvas installed.
const vm=require('node:vm'),fs=require('node:fs'),assert=require('node:assert/strict')
const {createCanvas,Image}=require('@napi-rs/canvas')
const scripts=name=>Array.from(fs.readFileSync('public/'+name+'.html','utf8').matchAll(/<script>([\s\S]*?)<\/script>/g),m=>new vm.Script(m[1]))
scripts('health')
const app=scripts('index')
async function boot(touch,lite,blocked=false,store={}){
 const canvas=createCanvas(400,800),events={},box={hidden:false},images=[]
 let raf
 canvas.addEventListener=(k,f)=>events[k]=f
 canvas.setPointerCapture=()=>{throw Error('unsupported')}
 const env=vm.createContext({innerWidth:400,innerHeight:800,location:{search:lite?'?lite=1':''},
  window:{devicePixelRatio:4,PointerEvent:!touch,requestAnimationFrame:f=>raf=f,addEventListener(){}},
  document:{querySelector:()=>canvas,getElementById:()=>box,addEventListener(){}},
  localStorage:{getItem:k=>{if(blocked)throw Error();return store[k]},setItem:(k,v)=>{if(blocked)throw Error();store[k]=v}},
  Image:class extends Image{set src(url){images.push(url);if(!blocked)super.src=fs.readFileSync('public/'+url)}},
  setTimeout(){}
 })
 app.forEach(s=>s.runInContext(env))
 assert(box.hidden)
 assert.equal(canvas.width,lite?400:800)
 assert.equal(canvas.getContext('2d').getImageData(120,120,1,1).data[3],255)
 function tap(clientX,clientY){
  const t={clientX,clientY,identifier:0}
  if(touch)for(const type of ['touchstart','touchend'])events[type]({type,changedTouches:[t]})
  else {events.pointerdown(t);events.pointerup(t)}
  raf()
 }
 await new Promise(resolve=>setTimeout(resolve,80));raf()
 tap(200,580)
 await new Promise(resolve=>setTimeout(resolve,80));raf()
 assert.deepEqual(images,lite?[]:['./cover.jpg','./sea.jpg'])
 if(blocked)return
 const saved=()=>JSON.parse(store['meowInn.rc1'])
 assert(saved().slots.main)
 if(saved().stars.length){assert.equal(saved().slots.main.n,2);return}
 for(const pos of [[92,280],[146,500],[308,280],[92,280],[200,280],[308,280],[146,500],[200,280]])tap(...pos)
 assert.equal(saved().coins,16)
 assert.equal(saved().stars[0],3)
}
;(async()=>{
 const store={}
 await boot(false,false,false,store)
 await boot(true,true,false,store)
 await boot(true,true)
 await boot(true,false,true)
 console.log('Passed pointer, touch, lite, level 1, resume level 2, blocked storage and images')
})().catch(e=>{console.error(e);process.exitCode=1})
