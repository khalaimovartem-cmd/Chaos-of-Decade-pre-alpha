// Read the installed file formats back without consulting the modelling/animation sources.
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict')
const {parse}=require('./binary.cjs')
const T=require('../../preview/armor/lib/three.min.js')
const dir=path.resolve(__dirname,'../../chaos_of_decade/gfx/models/units/doc91')
const bytes=name=>fs.readFileSync(path.join(dir,name))
const native=name=>parse(bytes(name))
function read(key){
  const file=native(key+'.mesh')
  assert.deepEqual(file.data.pdxasset,[1,0])
  const [object,locators]=file.children,[main,collision]=object.children
  const mesh=main.children.find(n=>n.name==='mesh'),skeleton=main.children.find(n=>n.name==='skeleton')
  const {p,n,ta,u0,tri}=mesh.data
  const get=k=>mesh.children.find(c=>c.name===k).data
  const {ix,w,bones}=get('skin'),material=get('material')
  const joints=skeleton.children.map(({name,data},i)=>{
    const {tx,pa}=data
    assert.equal(data.ix[0],i)
    assert.equal(tx.length,12)
    assert(i===0?!pa:pa[0]>=0&&pa[0]<i)
    const inverse=new T.Matrix4().set(tx[0],tx[3],tx[6],tx[9],tx[1],tx[4],tx[7],tx[10],
       tx[2],tx[5],tx[8],tx[11],0,0,0,1)
    return {name,inverse,parent:pa?pa[0]:-1}
  })
  return {key,p,n,ta,u0,tri,ix,w,bones,material,joints,collision,locators:locators.children,bounds:get('aabb')}
}
function clip(model,filename){
  const [info,samples]=native(filename).children
  const count=info.data.sa[0],fps=info.data.fps[0]
  assert.deepEqual(info.children.map(j=>j.name),model.joints.map(j=>j.name))
  assert.equal(info.data.j[0],model.joints.length)
  const stride={t:0,q:0}
  const offsets=info.children.map(({data})=>{
    const fields={}
    for(const k of data.sa[0]){
      assert(k==='t'||k==='q')
      fields[k]=stride[k];stride[k]+=k==='t'?3:4
    }
    return fields
  })
  for(const k of ['t','q'])assert.equal(stride[k]*count,samples.data[k]?.length||0)
  function frame(index){
    assert(index>=0&&index<count)
    const world=[],skin=[]
    for(const [i,j] of model.joints.entries()){
      const value=(k,v)=>offsets[i][k]===undefined?v.fromArray(info.children[i].data[k]):
        v.fromArray(samples.data[k],index*stride[k]+offsets[i][k])
      const t=value('t',new T.Vector3()),q=value('q',new T.Quaternion())
      assert(Math.abs(q.length()-1)<1e-5&&Number.isFinite(t.length()))
      const m=new T.Matrix4().compose(t,q,new T.Vector3(1,1,1))
      if(j.parent>=0)m.premultiply(world[j.parent])
      world.push(m);skin.push(m.clone().multiply(j.inverse))
    }
    return {world,skin}
  }
  return {count,fps,frame}
}
function deform(model,skin){
  const {p,n,w,ix}=model,positions=new Float32Array(p.length),normals=new Float32Array(p.length)
  const pt=new T.Vector3(),normal=new T.Vector3(),tmp=new T.Vector3()
  for(let i=0;i<p.length/3;i++){
    pt.set(0,0,0);normal.set(0,0,0)
    for(let k=4*i;k<4*i+4;k++)if(w[k]){
      const m=skin[ix[k]]
      pt.addScaledVector(tmp.fromArray(p,3*i).applyMatrix4(m),w[k])
      normal.addScaledVector(tmp.fromArray(n,3*i).transformDirection(m),w[k])
    }
    pt.toArray(positions,i*3);normal.normalize().toArray(normals,i*3)
  }
  return {positions,normals}
}
module.exports={read,clip,bytes,deform,dir}
