// Dependency-free Node 22+ GLB writer. Only the offline preview needs Three.js.
const fs=require('node:fs'),path=require('node:path'),z=require('node:zlib')
const {model,seq,unit,sub,dot,mul,cross,add}=require('./geometry.cjs')
const root=path.resolve(__dirname,'../..'), out=path.join(root,'preview/armor'), assets=path.join(root,'models/armor')
fs.mkdirSync(assets,{recursive:true})
let seed=601
const noise=()=>((seed=Math.imul(1664525,seed)+1013904223>>>0)/4294967296)
const clamp=x=>Math.min(1,Math.max(0,x))
const hex=h=>[1,3,5].map(i=>parseInt(h.slice(i,i+2),16))
const colors={s:'#55534c',r:'#292927',c:'#777253',g:'#244853',a:'#9e3522',l:'#e7d8ae',w:'#ebe6d4'}
const floats=a=>Buffer.from(new Float32Array(a).buffer)
function uint(v,be=false){let b=Buffer.alloc(4); if(be)b.writeUInt32BE(v);else b.writeUInt32LE(v);return b}
function chunk(tag,data){
 let b=Buffer.concat([Buffer.from(tag),data])
 return Buffer.concat([uint(data.length,true),b,uint(z.crc32(b),true)])
}
// Periodic value noise; the same oblique UV projection continues across adjacent plates.
function field(n){
 let v=seq(n*n,()=>noise()-.5)
 return (x,y)=>{
   let u=x*n,w=y*n,i=Math.floor(u),j=Math.floor(w),s=u-i,t=w-j
   s=s*s*(3-2*s);t=t*t*(3-2*t)
   let get=(a,b)=>v[(a%n)+n*(b%n)]
   return (1-t)*((1-s)*get(i,j)+s*get(i+1,j))+t*((1-s)*get(i,j+1)+s*get(i+1,j+1))
 }
}
function texture({base,id,low}){
 let n=low?256:512, stride=1+3*n, raw=Buffer.alloc(stride*n), c=hex(base)
 const moss=field(5),earth=field(6),warp=field(12),cloud=field(17),grain=field(69)
 for(let i=0;i<n;i++)for(let j=0;j<n;j++){
   let x=j/n,y=i/n, fine=grain(x,y), broad=cloud(x,y)
   let blot=warp(x,y)*.21+broad*.077+fine*.022
   let a=moss(x,y)+blot,b=earth(x,y)-blot
   let rgb=id!=='m1a2'?c:a>.195?[48,48,42]:b>.123?[126,90,65]:c
   let d=broad*17+fine*16+(noise()-.5)*17+(a+b)*7
   if(noise()<.014)d-=noise()*39
   for(let k=0;k<3;k++)raw[i*stride+j*3+k+1]=Math.max(0,Math.min(255,rgb[k]+d))
 }
 let h=Buffer.concat([uint(n,true),uint(n,true),Buffer.from([8,2,0,0,0])])
 return Buffer.concat([Buffer.from('89504e470d0a1a0a','hex'),chunk('IHDR',h),chunk('IDAT',z.deflateSync(raw)),chunk('IEND',Buffer.alloc(0))])
}
// Bake hemispherical visibility into vertex colour by rasterising orthographic depth maps.
function visibility(tris,low){
 const points=[], N=low?384:576, S=N/13
 for(const f of tris){
   f.idx=points.length;points.push(...f.p)
   f.ao=[0,0,0];f.weight=0
 }
 let coords=new Float32Array(points.length*3), buffer=new Float32Array(N*N)
 const samples=low?18:36
 for(let i=0;i<samples;i++){
   let h=(i+.5)*2/samples-1, r=Math.sqrt(1-h*h),t=i*2.3999632
   let d=[r*Math.cos(t),h,r*Math.sin(t)],right=unit(cross([0,1,0],d)),up=cross(d,right)
   buffer.fill(-100)
   for(let j=0;j<points.length;j++){
     let p=points[j]
     coords[j*3]=dot(p,right)*S+N/2;coords[j*3+1]=dot(p,up)*S+N/2;coords[j*3+2]=dot(p,d)
   }
   for(let j=0;j<coords.length;j+=9){
     const x=coords[j],y=coords[j+1],z0=coords[j+2],a=coords[j+3],b=coords[j+4],c=coords[j+6],e=coords[j+7]
     let dx=a-x,dy=b-y,du=c-x,dv=e-y,det=dx*dv-dy*du
     if(det<.001)continue
     let dz=coords[j+5]-z0,dw=coords[j+8]-z0
     const endX=Math.floor(Math.max(a,c,x)),endY=Math.floor(Math.max(b,e,y)),x0=Math.ceil(Math.min(a,c,x))
     for(let v=Math.ceil(Math.min(b,e,y));v<=endY;v++)for(let u=x0;u<=endX;u++){
       let f=(u-x)*dv-(v-y)*du,g=(v-y)*dx-(u-x)*dy
       if(f<0||g<0||f+g>det)continue
       let depth=z0+(f*dz+g*dw)/det,k=v*N+u
       if(depth>buffer[k])buffer[k]=depth
     }
   }
   for(const f of tris){
     let w=dot(f.n,d)
     if(w<=.05)continue
     f.weight+=w
     for(let k=0;k<3;k++){
       let j=3*(f.idx+k)
       let depth=buffer[Math.round(coords[j])+N*Math.round(coords[j+1])]
       if(depth-coords[j+2]<.023/w)f.ao[k]+=w
     }
   }
 }
}
function exportGLB(id,low){
 const tank=model(id,low),tris=tank.parts.flatMap(g=>g.tris)
 seed=911
 visibility(tris,low)
 const doc={asset:{version:'2.0',generator:'Chaos of Decade / Armor'},scene:0,scenes:[{nodes:[0]}],nodes:[],meshes:[],materials:[],
   buffers:[],bufferViews:[],accessors:[],textures:[{source:0,sampler:0}],samplers:[{magFilter:9729,minFilter:9987,wrapS:10497,wrapT:10497}],images:[]}
 const chunks=[];let size=0
 function block(b,target){
   let num=doc.bufferViews.length
   doc.bufferViews.push({buffer:0,byteOffset:size,byteLength:b.length,target})
   let pad=(-b.length)&3;chunks.push(b,Buffer.alloc(pad));size+=b.length+pad;return num
 }
 function attr(data,type,count,componentType=5126,extra={}){
   return doc.accessors.push({bufferView:block(data,type==='SCALAR'?34963:34962),componentType,count,type,...extra})-1
 }
 doc.images.push({mimeType:'image/png',bufferView:block(texture(tank))})
 let mats={}
 function material(k){
   if(k in mats)return mats[k]
   let [metallicFactor,roughnessFactor]=({p:[.14,.79],s:[.57,.54],g:[.35,.21],l:[.25,.26]})[k]||[.015,.93]
   let pbrMetallicRoughness={metallicFactor,roughnessFactor}
   if(k==='p')pbrMetallicRoughness.baseColorTexture={index:0}
   let mat={name:({p:'Paint',r:'Rubber',s:'Steel',c:'Canvas',w:'Stencil',g:'Optics',a:'Tail lights',l:'Lamps'})[k],pbrMetallicRoughness}
   if(k==='g')mat.emissiveFactor=[.012,.044,.047]
   return mats[k]=doc.materials.push(mat)-1
 }
 for(let group of tank.parts){
   let {pivot,name,parent}=group,primitives=[],mesh=doc.meshes.length
   let prev=tank.parts.find(p=>p.name===parent)
   if(prev)doc.nodes[mesh-1].children=[mesh]
   doc.nodes.push({name,mesh,translation:prev?sub(pivot,prev.pivot):pivot})
   doc.meshes.push({name,primitives})
   for(let [k,faces] of Object.entries(Object.groupBy(group.tris,f=>f.m[0]))){
     let pos=[],nor=[],uv=[],col=[],idx=[],cache=new Map(),min=[100,100,100],max=[-100,-100,-100]
     for(let f of faces)for(let j=0;j<3;j++){
       const pt=f.p[j], [x,y,v]=pt, local=sub(pt,pivot)
       let occ=f.ao[j]/f.weight
       let rgb=k==='p'?[1,1,1]:hex(colors[k]).map(a=>(a/255)**2.2)
       let f0=Number(f.m.slice(1)), mult=(.32+.68*occ)*f0
       let rgba=rgb.map((a,q)=>{
         let dirt=clamp((1.22-y)*.78)*(id==='m1a1'?.32:.18)
         let l=a*mult
         if(k!=='p')l=l*(1-dirt)+[.24,.172,.10][q]*dirt*(.38+.62*occ)
         return Math.round(clamp(l)*255)
       })
       let key=[...local,...f.n,...rgba].map(a=>Math.round(a*10000)).join('/')
       if(!cache.has(key)){
         cache.set(key,pos.length/3);pos.push(...local);nor.push(...f.n);col.push(...rgba,255)
         for(let q=0;q<3;q++){min[q]=Math.min(min[q],Math.fround(local[q]));max[q]=Math.max(max[q],Math.fround(local[q]))}
         uv.push((x+.43*y+.29*v)/4.3,(.34*x-y+.69*v)/4.3)
       }
       idx.push(cache.get(key))
     }
     const count=pos.length/3,large=count>=65536
     let attributes={POSITION:attr(floats(pos),'VEC3',count,5126,{min,max}),NORMAL:attr(floats(nor),'VEC3',count),COLOR_0:attr(Buffer.from(col),'VEC4',count,5121,{normalized:true})}
     if(k==='p')attributes.TEXCOORD_0=attr(floats(uv),'VEC2',count)
     let indices=attr(Buffer.from((large?new Uint32Array(idx):new Uint16Array(idx)).buffer),'SCALAR',idx.length,large?5125:5123)
     primitives.push({attributes,indices,material:material(k)})
   }
 }
 doc.buffers.push({byteLength:size})
 let json=Buffer.from(JSON.stringify(doc)),pad=Buffer.alloc((-json.length)&3,32),len=json.length+pad.length
 let data=Buffer.concat([Buffer.from('glTF'),uint(2),uint(28+len+size),uint(len),Buffer.from('JSON'),json,pad,uint(size),Buffer.from('BIN\0'),...chunks])
 let key=id+(low?'_map':'')
 fs.writeFileSync(path.join(assets,key+'.glb'),data)
 console.log(key,tris.length,'triangles',data.length,'bytes')
}
const keys=['t80u','m1a1','m1a2']
if(!process.argv.includes('--html'))for(let id of keys)for(let low of [true,false])exportGLB(id,low)
if(fs.existsSync(path.join(__dirname,'viewer.html'))){
 const packed={}
 for(let id of keys)for(let k of [id,id+'_map'])packed[k]=z.gzipSync(fs.readFileSync(path.join(assets,k+'.glb'))).toString('base64')
 const html=fs.readFileSync(path.join(__dirname,'viewer.html'),'utf8').replace('/*ASSETS*/',()=>JSON.stringify(packed))
 const three=fs.readFileSync(path.join(out,'lib/three.min.js'),'utf8').replace(/<\/script/gi,'<\\/script')
 const license=fs.readFileSync(path.join(out,'lib/three-LICENSE.txt'),'utf8')
 fs.writeFileSync(path.join(out,'index.html'),html.replace('<script src="lib/three.min.js"></script>',()=>'<script>/*\n'+license+'\n*/\n'+three+'\n</script>'))
}
