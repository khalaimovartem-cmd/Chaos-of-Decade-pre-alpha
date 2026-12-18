// Read only the self-contained, uncompressed geometry and RGB PNGs from our two GLB builders.
const fs=require('node:fs'),path=require('node:path'),z=require('node:zlib'),assert=require('node:assert/strict')
const {T,V}=require('../infantry/rig.cjs')
function png(b){
  const n=b.readUInt32BE(16),line=3*n+1
  assert.equal(n,b.readUInt32BE(20));assert.equal(b[25],2)
  assert.equal(b.toString('ascii',37,41),'IDAT')
  const data=z.inflateSync(b.subarray(41,41+b.readUInt32BE(33)))
  assert.equal(data.length,n*line)
  for(let j=0;j<n;j++)assert.equal(data[j*line],0)
  return {data,n,line}
}
const seq=(n,fn)=>Array.from({length:n},(_,i)=>fn(i))
// Right-handed change of basis. Native PDX units face -Z.
const axis=v=>V(v.z,v.y,-v.x)
function asset(id,infantry){
  const file=path.resolve(__dirname,'../../models',infantry?'infantry':'armor',id+'_map.glb')
  const bytes=fs.readFileSync(file),len=bytes.readUInt32LE(12)
  const doc=JSON.parse(bytes.toString('utf8',20,20+len))
  function view(i){
    const x=doc.bufferViews[i],start=28+len+x.byteOffset
    return bytes.subarray(start,start+x.byteLength)
  }
  function attr(i){
    const a=doc.accessors[i],b=view(a.bufferView)
    const C=({5126:Float32Array,5123:Uint16Array,5121:Uint8Array})[a.componentType]
    return new C(b.buffer,b.byteOffset,b.byteLength/C.BYTES_PER_ELEMENT)
  }
  const textures=doc.images.map(im=>png(view(im.bufferView)))
  const count=infantry?doc.skins[0].joints.length:doc.nodes.length
  const joints=[],faces=[],scale=infantry?4:1
  for(let i=0;i<count;i++){
    const node=doc.nodes[i],t=V().fromArray(node.translation),q=new T.Quaternion()
    if(node.rotation)q.fromArray(node.rotation)
    const parent=doc.nodes.findIndex(n=>n.children?.includes(i))
    assert(parent<i)
    const bind=new T.Matrix4().compose(t,q,V(1,1,1))
    if(parent>=0)bind.premultiply(joints[parent].bind)
    joints.push({name:node.name,parent,t,q,bind})
  }
  for(const [group,m] of doc.meshes.entries())for(const primitive of m.primitives){
    const a=primitive.attributes,mat=doc.materials[primitive.material]
    const texture=mat.pbrMetallicRoughness.baseColorTexture
    const image=texture?textures[doc.textures[texture.index].source]:null
    const pos=attr(a.POSITION),norm=attr(a.NORMAL),color=attr(a.COLOR_0)
    const uv=image?attr(a.TEXCOORD_0):null,indices=attr(primitive.indices)
    const ix=infantry?attr(a.JOINTS_0):null,w=infantry?attr(a.WEIGHTS_0):null
    const vertices=seq(pos.length/3,i=>{
      const p=V().fromArray(pos,i*3)
      if(!infantry)p.applyMatrix4(joints[group].bind)
      const weights=infantry?seq(4,j=>w[i*4+j]/255):[1,0,0,0]
      return {p,normal:V().fromArray(norm,i*3).normalize(),
         uv:uv?[uv[2*i],uv[2*i+1]]:[0,0],rgb:seq(3,j=>(color[4*i+j]/255)**(1/2.2)),
         weights,ix:weights.map((weight,k)=>weight?(ix?ix[i*4+k]:group):-1)}
    })
    for(let j=0;j<indices.length;j+=3){
      let v=seq(3,k=>vertices[indices[j+k]])
      const edge=i=>v[i].p.distanceToSquared(v[(i+1)%3].p)
      const longest=[0,1,2].sort((a,b)=>edge(b)-edge(a))[0]
      v=v.slice(longest).concat(v.slice(0,longest))
      const u=v[1].p.clone().sub(v[0].p),s=v[2].p.clone().sub(v[0].p)
      const length=u.length(),offset=s.dot(u.normalize()),height=s.cross(u).length()
      if(height>1e-7)faces.push({v,image,kind:mat.name,length,height,offset,tangent:u})
    }
  }
  return {id,infantry,joints,faces,scale}
}
module.exports={axis,asset,seq}
