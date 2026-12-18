const {beltPath}=require('../armor/geometry.cjs')
const {V}=require('../infantry/rig.cjs')
const {axis}=require('./source.cjs')
const {dds}=require('./texture.cjs')
const {tankDurations}=require('./animation.cjs')
const assert=require('node:assert/strict')
const {abs,cos,sin,PI,hypot}=Math
const repeats=6
function dimensions(id){
  const sov=id==='t80u',z=sov?1.405:1.444
  const path=beltPath(sov).map(([x,y])=>V(x,y,0))
  assert(path.at(-1).distanceTo(path[0])<1e-5)
  path.pop()
  const edges=path.map((p,i)=>path[(i+1)%path.length].clone().sub(p))
  const outward=edges.map(e=>V(e.y,-e.x,0).normalize())
  const joins=outward.map((v,i)=>{
    const m=v.clone().add(outward.at(i-1)).normalize()
    return m.divideScalar(m.dot(v))
  })
  // Follow the actual outside contact surface, including the mitres at the bends.
  const outer=path.map((v,i)=>v.clone().addScaledVector(joins[i],.046))
  const distances=outer.map((v,i)=>v.distanceTo(outer[(i+1)%outer.length]))
  const length=distances.reduce((sum,d)=>sum+d,0)
  const speed=4*PI*(sov?.34:.365)/tankDurations.move
  // UV_ANIM adds twice texture_anim_speed to V per second.
  return {path,edges,z,joins,outward,distances,length,speed,rate:Number((speed*repeats/(2*length)).toFixed(6))}
}
function staticBelt(face,z){
  return face.kind==='Rubber'&&face.v.every(v=>abs(abs(abs(v.p.z)-z)-.287)<1e-4)
}
function addTracks(file,id){
  const {path,edges,z,length,joins,outward,distances}=dimensions(id)
  const p=[],n=[],ta=[],uv=[],tri=[],ix=[],w=[]
  const low=[Infinity,Infinity,Infinity],high=low.map(x=>-x)
  function point(i,side,width,depth){
    const v=path[i].clone().addScaledVector(joins[i],depth)
    v.z=side*z+width
    return axis(v)
  }
  for(const side of [-1,1]){
    let cursor=0
    for(let i=0;i<edges.length;i++){
      const j=(i+1)%edges.length,delta=distances[i]*repeats/length
      function strip(left,right,u0,u1,normal){
        const a=point(i,side,...left),b=point(i,side,...right)
        const c=point(j,side,...left),d=point(j,side,...right)
        const t=b.clone().sub(a).normalize(),v=c.clone().sub(a)
        const sign=t.clone().cross(v).dot(normal)>0?1:-1
        const k=p.length/3
        for(const pt of [a,b,c,d]){
          pt.toArray().forEach((x,l)=>{low[l]=Math.min(low[l],x);high[l]=Math.max(high[l],x)})
          p.push(...pt.toArray());n.push(...normal.toArray());ta.push(...t.toArray(),sign)
          ix.push(0,-1,-1,-1);w.push(1,0,0,0)
        }
        uv.push(u0,cursor,u1,cursor,u0,cursor+delta,u1,cursor+delta)
        tri.push(...(sign===1?[0,1,2,2,1,3]:[0,2,1,2,3,1]).map(x=>x+k))
      }
      const normal=axis(outward[i])
      strip([-.292,.046],[.292,.046],.01,.60,normal)
      strip([-.292,-.043],[.292,-.043],.8,.99,normal.clone().negate())
      for(const s of [-1,1])strip([s*.292,-.043],[s*.292,.046],.635,.762,V(s,0,0))
      cursor+=delta
    }
    assert(abs(cursor-repeats)<1e-6)
  }
  file.node(3,'mesh').f('p',p).f('n',n).f('ta',ta).f('u0',uv).i('tri',tri)
  file.node(4,'aabb').f('min',low).f('max',high)
  file.node(4,'material').s('shader','PdxMeshAdvancedAnim')
  for(const [prop,suffix] of [['diff','diffuse'],['n','normal'],['spec','specular']])file.s(prop,'doc91_tracks_'+suffix+'.dds')
  file.node(4,'skin').i('bones',[1]).i('ix',ix).f('w',w)
}
// One repeat covers sixteen links. Model both the raised rubber pads and exposed pins.
function textures(){
  const size=512,data=Buffer.alloc(size*size*4),normal=Buffer.alloc(data.length),spec=Buffer.alloc(data.length)
  const relief=new Float32Array(size*size)
  let seed=42
  function grit(){seed=(Math.imul(seed,1664525)+1013904223)>>>0;return seed/4294967296-.5}
  for(let y=0;y<size;y++)for(let x=0;x<size;x++){
    const u=(x+.5)/size,v=(y+.5)*16/size,t=v%1-.5,b=abs(t)
    const k=4*(y*size+x),wear=sin(PI*2*v/16+u*9)*7+cos(13*v+u*42)*3
    let height=0,light=40,steel=0
    if(u<.618){
      const a=abs((u-.305)/.59)
      if(b<.448){height=.29;light=85;steel=1}
      if(a<.393&&a>.022&&b<.326){height=.68;light=50;steel=0}
      if(b>.35&&b<.42&&a<.45){height=.52;light=114}
      if(a>.418&&b<.24){height=.74;light=103;steel=1}
    }else if(u<.78){
      const d=abs((u-.6985)/.127),r=hypot(d,t*1.8)
      if(d<.43&&b<.435){height=.46;light=96;steel=1}
      if(d>.28&&d<.401&&b<.42)light=133
      if(r<.344){height=.64;light=60}
      if(r<.23){height=.89;light=153}
      if(r<.114){height=.79;light=92}
    }else if(b<.421){height=.18;light=68;steel=1}
    light+=grit()*21+wear
    data.set([light+5,light,light-9,255],k)
    spec.set(steel?[0,104,81,114]:[0,37,0,36],k)
    relief[k/4]=height
  }
  const h=(x,y)=>relief[((y+size)%size)*size+(x+size)%size]
  for(let y=0;y<size;y++)for(let x=0;x<size;x++){
    normal.set([0,128+90*(h(x-1,y)-h(x+1,y)),0,128+90*(h(x,y+1)-h(x,y-1))],4*(y*size+x))
  }
  return {diffuse:dds(data,size,true),normal:dds(normal,size,false),specular:dds(spec,size,false)}
}
module.exports={dimensions,addTracks,staticBelt,textures}
