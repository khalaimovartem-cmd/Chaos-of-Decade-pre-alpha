const fs=require('node:fs'),path=require('node:path'),z=require('node:zlib')
const {T,V,pose,clips}=require('./rig.cjs'),soldier=require('./soldier.cjs')
const visibility=require('../armor/visibility.cjs')
const root=path.resolve(__dirname,'../..')
const out=path.join(root,'preview/infantry'),models=path.join(root,'models/infantry')
for(let d of [out,models])fs.mkdirSync(d,{recursive:true})
function u32(x,be=false){const b=Buffer.alloc(4);if(be)b.writeUInt32BE(x);else b.writeUInt32LE(x);return b}
function pngChunk(tag,bytes){
 const a=Buffer.concat([Buffer.from(tag),bytes])
 return Buffer.concat([u32(bytes.length,true),a,u32(z.crc32(a),true)])
}
function textile(pattern){
 const n=256,raw=Buffer.alloc(n*(n*3+1))
 let state=48342
 function random(){state=(Math.imul(state,1664525)+1013904223)>>>0;return state/4294967296}
 function field(n,m){
   const values=Array.from({length:n*m},()=>random()-.5)
   return (x,y)=>{
     x=(x+1)*n;y=(y+1)*m
     const i=Math.floor(x),j=Math.floor(y),get=(a,b)=>values[a%n+(b%m)*n]
     const soft=t=>t*t*(3-2*t),s=soft(x-i),t=soft(y-j)
     return ((1-s)*get(i,j)+s*get(i+1,j))*(1-t)+((1-s)*get(i,j+1)+s*get(i+1,j+1))*t
   }
 }
 const large=field(6,9),mid=field(7,13),warp=field(14,18),grit=field(36,36),flecks=field(47,50)
 const palette=pattern==='woodland'?[[78,92,54],[129,124,83],[98,74,51],[42,43,36]]:
 pattern==='sov'?[[139,130,92]]:[[185,162,122],[215,189,149],[151,109,76],[118,82,59],[60,48,42],[249,221,171]]
 for(let i=0;i<n;i++)for(let j=0;j<n;j++){
   const x=i/n,y=j/n,g=grit(x,y),w=warp(x,y)
   const a=large(x+w*.039,y+g*.01)+.16*w+.035*g,b=mid(x,y+w*.04)-.21*w
   let c=0
   if(pattern==='woodland')c=b>.244?3:a<-.145?2:a>.179?1:0
   if(pattern==='gulf'){
     c=a>.14?1:a<-.31?3:a<-.22?2:0
     if(b>.065){
       if(flecks(x,y)>.212)c=4
       if(flecks(x-.005,y+.005)>.248)c=5
     }
   }
   let d=(random()-.5)*24+g*23+((i+j)%2)*5+w*16
   for(let k=0;k<3;k++)raw[j*(n*3+1)+1+i*3+k]=Math.max(0,Math.min(255,palette[c][k]+d))
 }
 return Buffer.concat([Buffer.from('89504e470d0a1a0a','hex'),pngChunk('IHDR',Buffer.concat([u32(n,true),u32(n,true),Buffer.from([8,2,0,0,0])])),pngChunk('IDAT',z.deflateSync(raw)),pngChunk('IEND',Buffer.alloc(0))])
}
const bind=pose('idle',0),joints=Object.keys(bind), index=j=>joints.indexOf(j)
const frames=Object.entries(clips).map(([name,seconds])=>{
 const total=Math.round(seconds*30)
 return {name,times:Array.from({length:total+1},(_,i)=>i*seconds/total),
   poses:Array.from({length:total+1},(_,i)=>pose(name,i===total?0:i/total))}
})
// Smooth fabric and rounded shells, retaining the hard edges of armour, weapon and harness.
// Project the bind pose into the same 13-unit AO volume used by the armour tools.
function shade(parts,low){
 const adjacent=new Map()
 const baked=parts.map(f=>{
   const j=bind[f.joint],normal=f.n.clone().applyQuaternion(j.orientation)
   f.corners=f.p.map(v=>{
     const key=f.joint+'/'+v.toArray().map(x=>Math.round(x*1e5)).join('/')
     if(!adjacent.has(key))adjacent.set(key,[])
     const a=adjacent.get(key)
     if(!a.some(n=>n.dot(normal)>.9999))a.push(normal)
     return a
   })
   f.normal=normal
   return {n:normal.toArray(),p:f.p.map(v=>v.clone().applyMatrix4(j.world).sub(V(0,.92,0)).multiplyScalar(5.45).toArray())}
 })
 visibility(baked,low)
 parts.forEach((f,i)=>{
   const a=baked[i]
   f.normals=f.corners.map(list=>{
     const n=V(),limit=f.joint==='Rifle'?.83:.54
     for(const k of list)if(f.normal.dot(k)>limit)n.add(k)
     return n.normalize()
   })
   f.baked=a.ao.map(v=>.47+.53*v/a.weight)
 })
}
function make(id,low){
 const parts=soldier(id,low),key=id+(low?'_map':'')
 shade(parts,low)
 const chunks=[];let length=0
 const doc={asset:{version:'2.0',generator:'Chaos of Decade - Infantry'},scenes:[{nodes:[0,joints.length]}],scene:0,animations:[],skins:[],materials:[],images:[],textures:[],buffers:[],bufferViews:[],accessors:[],nodes:[],meshes:[{name:key,primitives:[]}]}
 function block(buf,target){
   const v=doc.bufferViews.push({buffer:0,byteOffset:length,byteLength:buf.length,target})-1
   const pad=-buf.length&3;length+=buf.length+pad;chunks.push(buf,Buffer.alloc(pad))
   return v
 }
 function attribute(arr,type,componentType=5126,target,bounds=false,normalized){
   const ctor=({5126:Float32Array,5123:Uint16Array,5121:Uint8Array})[componentType]
   const values=new ctor(arr),w=({SCALAR:1,VEC3:3,VEC4:4,VEC2:2,MAT4:16})[type]
   const a={bufferView:block(Buffer.from(values.buffer),target),type,count:values.length/w,componentType,normalized}
   if(bounds){
     a.min=Array(w).fill(Infinity);a.max=Array(w).fill(-Infinity)
     for(let i=0;i<values.length;i++){const j=i%w;a.min[j]=Math.min(a.min[j],values[i]);a.max[j]=Math.max(a.max[j],values[i])}
   }
   return doc.accessors.push(a)-1
 }
 for(const name of joints){
   const p=bind[name],children=joints.filter(k=>bind[k].parent===name).map(index)
   doc.nodes.push({name,translation:p.v.toArray(),rotation:p.q.toArray(),children:children.length?children:undefined})
 }
 doc.nodes.push({name:key,skin:0,mesh:0})
 doc.skins.push({skeleton:0,joints:joints.map(index),inverseBindMatrices:attribute(joints.flatMap(j=>bind[j].world.clone().invert().toArray()),'MAT4')})
 const groups=Object.groupBy(parts,p=>p.color==='cloth'||p.color==='vest'?p.color:'gear')
 for(const [name,faces] of Object.entries(groups)){
   const pos=[],norm=[],uv=[],colors=[],ids=[],weights=[],ix=[],verts=new Map()
   for(const f of faces){
     let bone=bind[f.joint],world=bone.world
     for(const [i,point] of f.p.entries()){
       const normal=f.normals[i]
       const v=point.clone().applyMatrix4(world)
       const fade=f.ao*f.baked[i]*(.94+.06*normal.y)*(v.y<.29?.85:1)
       const c=new T.Color(name==='gear'?'#'+f.color:'#ffffff').multiplyScalar(fade)
       const tint=c.toArray().map(k=>Math.round(255*k))
       // Slight skin blending around sleeve, jacket and trouser seams only.
       let blend=0
       if(name==='cloth'){
         if(/^(Shin|Forearm)/.test(f.joint))blend=Math.min(.30,Math.max(0,(point.y+.025)*4.5))
         if(f.joint==='Spine')blend=Math.min(.65,Math.max(0,-point.y*5))
       }
       const n=normal.toArray(),k=[f.joint,...v.toArray(),...n,...tint].map(x=>typeof x==='number'?Math.round(1e5*x):x).join('/')
       if(!verts.has(k)){
         verts.set(k,pos.length/3)
         pos.push(...v.toArray());norm.push(...n);colors.push(...tint,255)
         ids.push(index(f.joint),blend>0?index(bone.parent):0,0,0)
         const w=Math.round(blend*255);weights.push(255-w,w,0,0)
         uv.push((v.z+.715*v.x+.09*v.y)/.71,(v.y-.38*v.x+.127*v.z)/.71)
       }
       ix.push(verts.get(k))
     }
   }
   const pbr={metallicFactor:name==='gear'?.086:0,roughnessFactor:name==='gear'?.714:.966}
   const attributes={POSITION:attribute(pos,'VEC3',5126,34962,true),NORMAL:attribute(norm,'VEC3',5126,34962),
    COLOR_0:attribute(colors,'VEC4',5121,34962,false,true),JOINTS_0:attribute(ids,'VEC4',5121,34962),WEIGHTS_0:attribute(weights,'VEC4',5121,34962,false,true)}
   if(name!=='gear'){
     let pattern=name==='vest'?'woodland':id
     let tex=doc.images.findIndex(im=>im.name===pattern)
     if(tex<0){
       tex=doc.images.push({name:pattern,mimeType:'image/png',bufferView:block(textile(pattern))})-1
       doc.textures.push({source:tex})
     }
     attributes.TEXCOORD_0=attribute(uv,'VEC2',5126,34962)
     pbr.baseColorTexture={index:tex}
   }
   const material=doc.materials.push({name,pbrMetallicRoughness:pbr})-1
   doc.meshes[0].primitives.push({attributes,material,indices:attribute(ix,'SCALAR',5123,34963)})
 }
 for(const {name,times,poses} of frames){
   const clip={name,channels:[],samplers:[]}
   const input=attribute(times,'SCALAR',5126,undefined,true)
   for(const joint of joints)for(const path of ['translation','rotation']){
     const data=[]
     let last=null
     for(let p of poses){
       if(path==='translation')data.push(...p[joint].v.toArray())
       else{
         let q=p[joint].q.toArray()
         if(last&&q.reduce((v,k,i)=>v+k*last[i],0)<0)q=q.map(x=>-x)
         data.push(...q);last=q
       }
     }
     const w=path==='translation'?3:4, ref=doc.nodes[index(joint)][path]
     if(data.every((x,i)=>Math.abs(x-ref[i%w])<1e-6))continue
     const output=attribute(data,'VEC'+w)
     clip.channels.push({sampler:clip.samplers.push({input,output,interpolation:'LINEAR'})-1,target:{node:index(joint),path}})
   }
   doc.animations.push(clip)
 }
 doc.buffers.push({byteLength:length})
 const json=Buffer.from(JSON.stringify(doc)),pad=Buffer.alloc(-json.length&3,32),len=json.length+pad.length
 fs.writeFileSync(path.join(models,key+'.glb'),Buffer.concat([Buffer.from('glTF'),u32(2),u32(28+len+length),u32(len),Buffer.from('JSON'),json,pad,u32(length),Buffer.from('BIN\0'),...chunks]))
 console.log(key,parts.length,'triangles',joints.length,'joints',doc.animations.length,'clips')
}
const packed={}
for(const id of ['sov','gulf','woodland'])for(const low of [false,true]){
 if(!process.argv.includes('--html'))make(id,low)
 const key=id+(low?'_map':'')
 packed[key]=z.gzipSync(fs.readFileSync(path.join(models,key+'.glb'))).toString('base64')
}
const src=path.join(__dirname,'viewer.html')
if(fs.existsSync(src)){
 const lib=name=>fs.readFileSync(path.join(root,'preview/armor/lib',name),'utf8')
 const three=lib('three.min.js').replace(/<\/script/gi,'<\\/script')
 const viewer=fs.readFileSync(src,'utf8').replace('/*THREE*/',()=> '/*\n'+lib('three-LICENSE.txt')+'\n*/\n'+three).replace('/*MODELS*/',()=>JSON.stringify(packed))
 fs.writeFileSync(path.join(out,'index.html'),viewer)
}
