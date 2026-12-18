// Diffuse BC1 and BGRA8 normal / property maps, with complete mip chains.
const assert=require('node:assert/strict')
const clamp=(x,lo=0,hi=255)=>Math.min(hi,Math.max(lo,x))
function shrink(data,n){
  const out=Buffer.alloc(n*n)
  for(let y=0;y<n;y+=2)for(let x=0;x<n;x+=2)for(let k=0;k<4;k++){
    let j=(y*n+x)*4+k
    out[y*n+x*2+k]=(data[j]+data[j+4]+data[j+4*n]+data[j+4*n+4]+2)>>2
  }
  return out
}
function bc1(data,n){
  const out=Buffer.alloc(Math.ceil(n/4)**2*8),ix=new Uint32Array(16)
  const rgb=i=>((data[i]>>3)<<11)|((data[i+1]>>2)<<5)|(data[i+2]>>3)
  const unpack=x=>[(x>>11)*255/31,((x>>5)&63)*255/63,(x&31)*255/31]
  let p=0
  for(let y=0;y<n;y+=4)for(let x=0;x<n;x+=4){
    let min=Infinity,max=-Infinity,a,b
    for(let j=0;j<16;j++){
      const u=Math.min(n-1,x+j%4),v=Math.min(n-1,y+(j>>2))
      const i=ix[j]=(u+v*n)*4,lum=2*data[i]+4*data[i+1]+data[i+2]
      if(lum<min){min=lum;a=rgb(i)}
      if(lum>max){max=lum;b=rgb(i)}
    }
    if(a<b)[a,b]=[b,a]
    const c=unpack(a),d=unpack(b)
    let bits=0
    if(a!==b)for(let j=0;j<16;j++){
      const i=ix[j]
      let best=Infinity,which=0
      for(let k=0;k<4;k++){
        const f=k===0?0:k===1?1:k===2?1/3:2/3
        let err=0
        for(let l=0;l<3;l++)err+=(data[i+l]-c[l]*(1-f)-d[l]*f)**2
        if(err<best){best=err;which=k}
      }
      bits|=which<<(2*j)
    }
    out.writeUInt16LE(a,p);out.writeUInt16LE(b,p+2);out.writeUInt32LE(bits>>>0,p+4);p+=8
  }
  return out
}
function dds(pixels,size,compressed){
  const header=Buffer.alloc(128)
  const u=(pos,val)=>header.writeUInt32LE(val,pos)
  header.write('DDS ');u(4,124);u(8,compressed?0xa1007:0x2100f)
  u(12,size);u(16,size);u(20,compressed?size*size/2:size*4);u(28,1+Math.log2(size));u(76,32)
  if(compressed){u(80,4);header.write('DXT1',84)}
  else{
    u(80,0x41);u(88,32);u(92,0xff0000);u(96,0xff00);u(100,0xff);u(104,0xff000000)
  }
  u(108,0x401008)
  const chunks=[header]
  for(let n=size;n>=1;n>>=1){
    if(compressed)chunks.push(bc1(pixels,n))
    else{
      const bgra=Buffer.from(pixels)
      for(let i=0;i<bgra.length;i+=4){bgra[i]=pixels[i+2];bgra[i+2]=pixels[i]}
      chunks.push(bgra)
    }
    if(n>1)pixels=shrink(pixels,n)
  }
  return Buffer.concat(chunks)
}
// Size charts by projected area. Keep each triangle's border inside its own aligned BC block.
function pack(faces,n){
  function attempt(density){
    for(let f of faces){
      f.w=4*Math.ceil((f.length*density+6)/4)
      f.h=4*Math.ceil((f.height*density+6)/4)
    }
    const order=faces.slice().sort((a,b)=>b.h-a.h||a.kind.localeCompare(b.kind,'en')||b.w-a.w)
    let x=0,y=0,row=0
    for(let f of order){
      if(x+f.w>n){x=0;y+=row;row=0}
      if(y+f.h>n||f.w>n)return false
      f.x=x;f.y=y
      x+=f.w;row=Math.max(row,f.h)
    }
    return true
  }
  let lo=0,hi=1500
  for(let k=0;k<14;k++){
    let m=(lo+hi)*.5
    if(attempt(m))lo=m;else hi=m
  }
  assert(lo>0&&attempt(lo))
}
const reflectance={Paint:[0,81,34,90],Steel:[0,120,149,130],Rubber:[0,35,0,35],
  Optics:[0,176,65,201],gear:[0,76,23,86],cloth:[0,45,0,32],vest:[0,47,0,39]}
// Bake small hardware and weathering in object space, so shared panel edges line up.
function surface(asset,f,x,y,z){
  const {id,infantry,joints}=asset
  const {abs,cos,sin,atan2,hypot}=Math
  const normal=f.v[0].normal
  if(infantry){
    const crease=sin(87*y+18*x+4*sin(62*z))
    const cloth=f.kind==='cloth'||f.kind==='vest'
    return (cloth?1+.04*crease+.025*cos(112*x+9*y):1)*(1-.14*clamp((.36-y)*4,0,1))
  }
  const sov=id==='t80u',side=abs(normal.z)>.88,axle=f.v[0].ix[0]
  const weather=sin(24*x+sin(4*y))*sin(21*z+16*y)+.44*cos(55*x+19*y+17*z)
  let light=1+.019*weather+.017*cos(12*x+6*y+8*z)
  if(axle>=3&&side){
    const center=joints[axle].t,dx=x-center.x,dy=y-center.y
    const r=hypot(dx,dy)/(sov?.34:.365),angle=atan2(dy,dx)
    if(r>.702&&r<.773)light*=.41
    if(r>.663&&r<.704)light*=1.18
    if(r>.529&&r<.62&&cos(angle*8)<-.1)light*=.35
    if(r>.37&&r<.49)light*=cos(angle*8)>.42?1.52:.72
    if(r>.21&&r<.29)light*=1.32
    if(r<.125)light*=.67
    if(r>.79&&cos(23*angle)>.55)light*=.69
  }
  if(axle===0&&abs(z)>1.08&&y<1.12&&f.kind==='Rubber'&&abs(z)<1.763){
    const tile=cos(x*37.7+sin(y*5)*1.4)
    light*=tile>.59?.64:1.21
  }
  if(axle===0&&side&&abs(z)>1.76&&y>.574&&y<1.28){
    const step=sov?.8325:1.0014,u=((sov?3.358:3.678)-x)/step
    const edge=abs(u-Math.round(u))
    if(y>1.222)light*=1.07
    if(abs(y-1.203)<.012||edge<.024)light*=.64
    if(abs(edge-.11)<.029&&(abs(y-1.148)<.026||abs(y-(sov?.925:.692))<.027))light*=.54
    if(!sov&&abs(edge-.49)<.062&&abs(y-.89)<.059)light*=abs(y-.89)<.029?.44:.85
    if(sov&&y<.9)light*=.79
  }
  if(axle===0&&normal.y>.8&&sov&&x>1.38&&x<3.07&&abs(z)<1.19&&y>1.10){
    const u=abs(z/.351-Math.round(z/.351))
    if(u>.42)light*=.66
    if(u>.22&&u<.37&&(abs(x-1.66)<.038||abs(x-2.82)<.038))light*=.42
  }
  if(axle===1&&side&&abs(z)>1.22&&y>1.76&&y<2.18){
    const u=(x+.32)*(sov?2.2:1.66)
    if(abs(u-Math.round(u))<.05&&y>2.02)light*=.55
  }
  return light
}
function bake(asset){
  const {faces,infantry}=asset,n=infantry?1024:2048
  pack(faces,n)
  const diffuse=Buffer.alloc(n*n*4),spec=Buffer.alloc(n*n*4)
  const base=infantry?[73,69,52]:asset.id==='m1a1'?[142,124,91]:[63,65,46]
  for(let i=0;i<diffuse.length;i+=4){diffuse.set(base,i);diffuse[i+3]=255}
  let seed=7907
  const noise=()=>((seed=(Math.imul(seed,1664525)+1013904223)>>>0)/4294967296)-.5
  for(const f of faces){
    const {image,x,y,w,h,kind}=f,[a,b,c]=f.v
    const specular=reflectance[kind]||reflectance.gear
    const span=w-5,rise=h-5,offset=span*clamp(f.offset/f.length,0,1)
    f.uv=[[0,0],[span,0],[offset,rise]].map(([u,v])=>[(x+2.5+u)/n,(y+2.5+v)/n])
    for(let j=0;j<h;j++)for(let i=0;i<w;i++){
      const idx=4*(x+i+(j+y)*n)
      spec.set(specular,idx)
      let t=clamp((j-2)/rise,0,1),s=clamp((i-2-t*offset)/span,0,1-t),r=1-s-t
      let q
      if(image){
        const u=a.uv[0]*r+b.uv[0]*s+c.uv[0]*t,v=a.uv[1]*r+b.uv[1]*s+c.uv[1]*t
        q=1+Math.floor((v-Math.floor(v))*image.n)*image.line+Math.floor((u-Math.floor(u))*image.n)*3
      }
      const x0=a.p.x*r+b.p.x*s+c.p.x*t,y0=a.p.y*r+b.p.y*s+c.p.y*t,z0=a.p.z*r+b.p.z*s+c.p.z*t
      const shade=surface(asset,f,x0,y0,z0)
      const dust=clamp(((infantry?.34:1.09)-y0)*(infantry?.59:.28),0,.29)
      const dirt=noise()*(infantry?9:17)
      for(let k=0;k<3;k++){
        const albedo=a.rgb[k]*r+b.rgb[k]*s+c.rgb[k]*t
        const value=albedo*(image?image.data[q+k]:255)
        diffuse[idx+k]=clamp(Math.round((value*(1-dust)+[99,79,51][k]*dust)*shade+dirt))
      }
      diffuse[idx+3]=255
    }
  }
  // PdxMeshAdvanced reads tangent X from G, Y from alpha and emissive from B.
  const normal=Buffer.alloc(128*128*4)
  for(let i=0;i<normal.length;i+=4){normal[i+1]=Math.round(127.5+noise()*5);normal[i+3]=Math.round(127.5+noise()*5)}
  let gloss=spec
  for(let size=n;size>256;size/=2)gloss=shrink(gloss,size)
  return {diffuse:dds(diffuse,n,true),normal:dds(normal,128,false),specular:dds(gloss,256,false)}
}
module.exports={bake,dds}
