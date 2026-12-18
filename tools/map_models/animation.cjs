const {Writer}=require('./binary.cjs')
const {axis,seq}=require('./source.cjs')
const {pose,T,V,rot,clips}=require('../infantry/rig.cjs')
const {PI,sin,cos,exp}=Math
const smooth=t=>t<0?0:t>1?1:t*t*(3-2*t)
const durations={...clips,training:3.6,death:1.25}
const tankDurations={idle:7,move:1.54,attack:3.9}
function local(v,q,scale){
  return {t:axis(v).multiplyScalar(scale).toArray(),q:[q.z,q.y,-q.x,q.w]}
}
// Both sides of an axle share one wheel pivot. The road wheels in the source
// GLBs are concentric cylinders, with each rim at one of three known radii.
function axles({id,faces,joints}){
  const sov=id==='t80u',r=sov?.34:.365,count=sov?6:7,step=sov?.86:.797
  const list=seq(count,j=>[.036+((count-1)*.5-j)*step,r+.095,r])
  list.push([sov?3.016:3.195,.722,.30],[sov?-3.11:-3.23,.763,.325])
  for(const [x,y,radius] of list){
    const index=joints.length,t=V(x,y,0)
    joints.push({name:'Axle'+(index-2),t,q:new T.Quaternion(),parent:0,bind:new T.Matrix4().makeTranslation(x,y,0)})
    let selected=0
    for(const {v} of faces){
      if(!v.every(({p})=>{
        const z=Math.abs(p.z)-(sov?1.405:1.444)
        const k=Math.hypot(p.x-x,p.y-y)/radius
        return [-.21,.224,.258,.304].some(d=>Math.abs(z-d)<.0001)&&[0,.35,.78,1].some(d=>Math.abs(k-d)<.0001)
      }))continue
      for(const vert of v)vert.ix[0]=index
      selected++
    }
    if(selected<60)throw Error(id+': missing wheel '+index+' ('+selected+')')
  }
}
function infantryPose(name,phase){
  if(name!=='death'&&name!=='training')return pose(name,phase)
  if(name==='training'){
    const a=pose('idle',phase),b=pose('attack',.33)
    const w=smooth((phase-.12)*5)*(1-smooth((phase-.64)*5))
    for(const k of Object.keys(a)){a[k].q.slerp(b[k].q,w);a[k].v.lerp(b[k].v,w)}
    return a
  }
  const a=pose('idle',0),b=pose('support_attack',0),w=smooth(phase*2.5)
  for(const k of Object.keys(a)){a[k].q.slerp(b[k].q,w);a[k].v.lerp(b[k].v,w)}
  const fall=smooth((phase-.32)*1.83)
  a.Hips.v.y-=.245*fall
  a.Hips.v.z+=.38*fall
  a.Hips.q.premultiply(rot(1.45*fall,0,-.12*fall))
  a.Spine.q.multiply(rot(0,0,-.24*fall))
  a.Head.q.multiply(rot(0,0,-.26*fall))
  return a
}
function tankPose(name,phase){
  const t=2*PI*phase
  if(name==='idle')return {Turret:{q:rot(0,.153*sin(t),0)},Gun:{q:rot(0,0,.035+.025*sin(2*t))}}
  if(name==='move')return {
    Hull:{v:V(0,.013+.013*sin(t*6),0),q:rot(.005*sin(t*3),0,.006*sin(t*4))},
    Turret:{q:rot(0,.019*sin(t),0)},Gun:{q:rot(0,0,.048-.008*sin(t*4))},
    Axle:{q:rot(0,0,-t*2)}
  }
  const dt=phase*3.9-.48,k=dt<=0?0:(1-exp(-dt*40))*exp(-dt*3.6)
  return {Hull:{v:V(-.067*k,0,0),q:rot(0,0,.016*k)},
    Turret:{q:rot(0,.006*sin(t),0)},Gun:{delta:V(-.37*k,0,0),q:rot(0,0,.029+.041*k)}}
}
// Pin the lowest vertex to the ground as the rig rotates onto its side.
function groundFall(asset,changes){
  const world=[],skin=[],v=V()
  for(const j of asset.joints){
    const p=changes[j.name]
    const m=new T.Matrix4().compose(p.v,p.q,V(1,1,1))
    if(j.parent>=0)m.premultiply(world[j.parent])
    world.push(m);skin.push(m.clone().multiply(j.bind.clone().invert()))
  }
  let lowest=Infinity
  for(const f of asset.faces)for(const vertex of f.v){
    let y=0
    for(let k=0;k<4;k++)if(vertex.weights[k])y+=vertex.weights[k]*v.copy(vertex.p).applyMatrix4(skin[vertex.ix[k]]).y
    lowest=Math.min(lowest,y)
  }
  changes.Hips.v.y+=.0025-lowest
}
function animation(asset,name,seconds){
  const {infantry,joints,scale}=asset
  const count=Math.round(seconds*30)+1
  const frames=seq(count,i=>{
    const phase=(name!=='death'&&i===count-1)?0:i/(count-1)
    const transforms=infantry?infantryPose(name,phase):tankPose(name,phase)
    if(name==='death')groundFall(asset,transforms)
    return joints.map(j=>{
      let key=j.name.startsWith('Axle')?'Axle':j.name
      const changes=transforms[key]||{}
      const t=changes.delta?j.t.clone().add(changes.delta):changes.v||j.t
      return local(t,changes.q||j.q,scale)
    })
  })
  const file=new Writer().i('pdxasset',[1,0])
  file.node(1,'info').f('fps',[count/seconds]).i('sa',[count]).i('j',[joints.length])
  const channels=[]
  for(const [i,j] of joints.entries()){
    const initial=frames[0][i]
    let sa=''
    for(let k=1;k<count;k++){
      const q=frames[k][i].q
      if(q.reduce((v,x,n)=>v+x*frames[k-1][i].q[n],0)<0)frames[k][i].q=q.map(x=>-x)
    }
    for(const t of ['t','q'])if(frames.some(f=>f[i][t].some((x,k)=>Math.abs(x-initial[t][k])>1e-6)))sa+=t
    channels.push(sa)
    file.node(2,j.name).s('sa',sa).f('t',initial.t).f('q',initial.q).f('s',[1])
  }
  file.node(1,'samples')
  for(const t of ['t','q']){
    const data=[]
    for(const frame of frames)for(let i=0;i<joints.length;i++)if(channels[i].includes(t))data.push(...frame[i][t])
    if(data.length)file.f(t,data)
  }
  return file.bytes()
}
module.exports={axles,animation,durations,tankDurations,local}
