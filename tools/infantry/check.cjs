const assert=require('node:assert/strict'),fs=require('node:fs'),z=require('node:zlib'),path=require('node:path')
const {pose,V,clips}=require('./rig.cjs')
const root=path.resolve(__dirname,'../..')
const html=fs.readFileSync(path.join(root,'preview/infantry/index.html'),'utf8')
const packed=JSON.parse(html.match(/^const packed=(.+)$/m)[1])
assert.equal(Object.keys(packed).length,6)
assert(!html.includes('<script src='))
const bind=pose('idle',0)
for(const id of ['sov','gulf','woodland'])for(const key of [id,id+'_map']){
 const b=fs.readFileSync(path.join(root,'models/infantry/'+key+'.glb'))
 assert(b.equals(z.gunzipSync(Buffer.from(packed[key],'base64'))),'HTML mismatch: '+key)
 assert.equal(b.toString('ascii',0,4),'glTF')
 assert.equal(b.readUInt32LE(4),2)
 assert.equal(b.readUInt32LE(8),b.length)
 const len=b.readUInt32LE(12),doc=JSON.parse(b.toString('utf8',20,20+len))
 assert.equal(doc.buffers[0].byteLength,b.length-len-28)
 function values(i){
   const a=doc.accessors[i],v=doc.bufferViews[a.bufferView]
   const type=({5121:Uint8Array,5123:Uint16Array,5126:Float32Array})[a.componentType]
   return new type(b.buffer,b.byteOffset+28+len+v.byteOffset,v.byteLength/type.BYTES_PER_ELEMENT)
 }
 const skin=doc.skins[0]
 assert.deepEqual(skin.joints.map(i=>doc.nodes[i].name),Object.keys(bind))
 assert.equal(values(skin.inverseBindMatrices).length,skin.joints.length*16)
 assert(doc.images.length&&doc.images.every(im=>im.bufferView!==undefined&&!im.uri))
 let tris=0
 for(const p of doc.meshes[0].primitives){
   const a=p.attributes,ix=values(p.indices),weights=values(a.WEIGHTS_0)
   const n=doc.accessors[a.POSITION].count
   assert(ix.length%3===0&&ix.every(i=>i<n))
   assert(values(a.POSITION).every(Number.isFinite))
   assert(values(a.JOINTS_0).every(i=>i<skin.joints.length))
   for(let i=0;i<n*4;i+=4)assert.equal(weights[i]+weights[i+1]+weights[i+2]+weights[i+3],255)
   tris+=ix.length/3
 }
 assert(tris>0&&tris<(key===id?13000:3400))
 assert.deepEqual(doc.animations.map(a=>a.name),Object.keys(clips))
 for(const a of doc.animations){
   assert(a.channels.some(c=>doc.nodes[c.target.node].name==='Rifle'))
   for(const {sampler,target} of a.channels){
     const s=a.samplers[sampler],times=values(s.input),v=values(s.output),rotation=target.path==='rotation'
     const width=rotation?4:3
     assert.equal(v.length,times.length*width)
     assert.equal(times[0],0)
     assert(Math.abs(times.at(-1)-clips[a.name])<1e-5)
     assert(times.every((t,i)=>!i||t>times[i-1]))
     assert(v.every(Number.isFinite))
     assert.deepEqual(v.slice(0,width),v.slice(-width),'Loop seam: '+a.name)
     if(rotation)for(let i=0;i<v.length;i+=4)assert(Math.abs(Math.hypot(v[i],v[i+1],v[i+2],v[i+3])-1)<1e-5)
   }
 }
 console.log(key+' OK, '+tris+' triangles, '+doc.animations.length+' loops')
}
// Sample both hand targets and the lowest boot/knee points, including between export keys.
const faces=require('./soldier.cjs')('sov',false)
const points=Object.keys(bind).filter(n=>/^(Foot|Shin|Thigh)/.test(n)).map(n=>
 [n,[...new Set(faces.filter(f=>f.joint===n).flatMap(f=>f.p))]])
for(const clip of Object.keys(clips))for(let i=0;i<100;i++){
 const p=pose(clip,i/100)
 for(const [dst,grip] of [['HandR',V(-.058,-.092,.042)],['HandL',V(.186,-.095,-.029)]]){
   assert(grip.applyMatrix4(p.Rifle.world).distanceTo(p[dst].point)<1e-5,clip+' grip '+dst)
 }
 let low=Infinity
 for(const [n,vertices] of points)for(const v of vertices)low=Math.min(low,v.clone().applyMatrix4(p[n].world).y)
 assert(low>=-.001&&low<=(['move','retreat'].includes(clip)?.09:.004),clip+' ground '+low)
}
console.log('Infantry OK: grips and ground checked at 600 poses')
