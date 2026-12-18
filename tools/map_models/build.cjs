const fs=require('node:fs'),path=require('node:path')
const {T,V}=require('../infantry/rig.cjs')
const {axis,asset}=require('./source.cjs')
const {Writer}=require('./binary.cjs')
const {bake}=require('./texture.cjs')
const {axles,animation,durations,tankDurations,local}=require('./animation.cjs')
const {entity}=require('./states.cjs')
const tracks=require('./tracks.cjs'),dust=require('./dust.cjs')
const gfx=path.resolve(__dirname,'../../chaos_of_decade/gfx')
const folder='models/units/doc91'
const out=path.join(gfx,folder),entities=path.join(gfx,'entities')
for(const dir of [out,entities])fs.mkdirSync(dir,{recursive:true})
const vec=v=>v.toArray()
const identity=[0,0,0,1]
function collision(file,lo,hi){
  const x=Math.max(hi.x,-lo.x),h=hi.y,z=Math.max(hi.z,-lo.z)
  const p=[-x,0,-z,x,0,-z,x,h,-z,-x,h,-z,-x,0,z,x,0,z,x,h,z,-x,h,z]
  const tri=[0,2,1,0,3,2,4,5,6,4,6,7,0,4,7,0,7,3,1,6,5,1,2,6,0,1,5,0,5,4,3,7,6,3,6,2]
  file.node(2,'doc91_collisionShape').node(3,'mesh').f('p',p).i('tri',tri)
  file.node(4,'aabb').f('min',[-x,0,-z]).f('max',[x,h,z])
  file.node(4,'material').s('shader','Collision')
}
function mesh(obj,key){
  const {scale,infantry,joints,faces,id}=obj
  const positions=[],normals=[],uv=[],tangents=[],indices=[],weights=[],bones=[]
  const bounds=new T.Box3()
  let muzzle=0
  const width=infantry?0:tracks.dimensions(id).z
  const body=infantry?faces:faces.filter(f=>!tracks.staticBelt(f,width))
  if(!infantry&&faces.length-body.length!==480)throw Error('Unexpected static belt on '+id)
  for(const f of body)for(const [i,v] of f.v.entries()){
    const point=axis(v.p).multiplyScalar(scale),normal=axis(v.normal)
    const tangent=axis(f.tangent)
    tangent.addScaledVector(normal,-normal.dot(tangent))
    if(tangent.lengthSq()<1e-9)tangent.crossVectors(normal,Math.abs(normal.y)>.96?V(1,0,0):V(0,1,0))
    bounds.expandByPoint(point)
    indices.push(indices.length);positions.push(...vec(point));normals.push(...vec(normal))
    tangents.push(...vec(tangent.normalize()),1);uv.push(...f.uv[i])
    bones.push(...v.ix);weights.push(...v.weights)
    if(!infantry&&v.ix[0]===2)muzzle=Math.max(muzzle,v.p.x)
  }
  const b=new Writer().i('pdxasset',[1,0]).node(1,'object').node(2,key+'Shape').node(3,'mesh')
  b.f('p',positions).f('n',normals).f('ta',tangents).f('u0',uv).i('tri',indices)
  b.node(4,'aabb').f('min',vec(bounds.min)).f('max',vec(bounds.max))
  b.node(4,'material').s('shader','PdxMeshAdvanced').s('diff',key+'_diffuse.dds').s('n',key+'_normal.dds').s('spec',key+'_specular.dds')
  b.node(4,'skin').i('bones',[infantry?4:1]).i('ix',bones).f('w',weights)
  if(!infantry)tracks.addTracks(b,id)
  b.node(3,'skeleton')
  const world=[]
  for(const [index,j] of joints.entries()){
    const {t,q}=local(j.t,j.q,scale)
    const m=new T.Matrix4().compose(V(...t),new T.Quaternion(...q),V(1,1,1))
    if(j.parent>=0)m.premultiply(world[j.parent])
    world.push(m)
    b.node(4,j.name).i('ix',[index])
    if(j.parent>=0)b.i('pa',[j.parent])
    b.f('tx',m.clone().invert().elements.filter((_,k)=>k%4!==3))
  }
  // Keep the long cannon and antenna out of the selection box.
  collision(b,infantry?V(-1.42,0,-.87):V(-1.93,0,-3.79),infantry?V(1.42,7.26,.87):V(1.93,2.84,3.86))
  b.node(1,'locator')
  function locate(name,parent,p){
    b.node(2,name).f('p',vec(axis(p).multiplyScalar(scale))).f('q',identity).s('pa',parent)
  }
  if(infantry)locate('muzzle','Rifle',V(id==='sov'?.667:.683,.014,0))
  else{
    locate('barrel','Gun',V(muzzle-joints[1].t.x-joints[2].t.x,0,0))
    for(const s of [-1,1])locate(s<0?'left_tracks':'right_tracks','Hull',V(id==='t80u'?-3.13:-3.28,.21,s*width))
    locate('exhaust','Hull',V(id==='t80u'?-3.53:-3.87,1.13,0))
  }
  return b.bytes()
}
const particles=path.join(gfx,'particles')
fs.mkdirSync(path.join(particles,'vehicles'),{recursive:true})
fs.writeFileSync(path.join(particles,'vehicles/doc91_dust.asset'),dust.effect())
fs.writeFileSync(path.join(particles,'doc91_grit.dds'),dust.fleck())
for(const [suffix,b] of Object.entries(tracks.textures()))fs.writeFileSync(path.join(out,'doc91_tracks_'+suffix+'.dds'),b)
let gfxText='objectTypes = {\n',animations='',states=''
for(const id of ['sov','woodland','gulf','t80u','m1a1','m1a2']){
  const infantry=['sov','woodland','gulf'].includes(id)
  const obj=asset(id,infantry),key='doc91_'+id
  if(!infantry)axles(obj)
  for(const [map,data] of Object.entries(bake(obj)))fs.writeFileSync(path.join(out,key+'_'+map+'.dds'),data)
  fs.writeFileSync(path.join(out,key+'.mesh'),mesh(obj,key))
  gfxText+='    pdxmesh = {\n        name = "'+key+'_mesh"\n        file = "gfx/'+folder+'/'+key+'.mesh"\n'
  for(const [name,length] of Object.entries(infantry?durations:tankDurations)){
    const anim=(infantry?'doc91_rifle':key)+'_'+name
    if(!infantry||id==='sov'){
      fs.writeFileSync(path.join(out,anim+'.anim'),animation(obj,name,length))
      animations+='animation = {\n    name = "'+anim+'_animation"\n    file = "'+anim+'.anim"\n}\n\n'
    }
    gfxText+='        animation = { id = "'+name+'" type = "'+anim+'_animation" }\n'
  }
  gfxText+='    }\n'
  states+=entity(key,infantry,infantry?0:tracks.dimensions(id).rate)
  console.log(key,obj.joints.length,'joints')
}
gfxText+='    pdxparticle = { name = "doc91_dust_particle" type = "doc91_dust_file" scale = 1 }\n'
fs.writeFileSync(path.join(entities,'doc91_units.gfx'),gfxText+'}\n')
fs.writeFileSync(path.join(entities,'doc91_units.asset'),states.trimEnd()+'\n')
fs.writeFileSync(path.join(out,'animation_doc91.asset'),animations.trimEnd()+'\n')
