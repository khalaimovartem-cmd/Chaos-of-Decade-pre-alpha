const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict'),z=require('node:zlib')
const root=path.resolve(__dirname,'../..')
const html=fs.readFileSync(path.join(root,'preview/armor/index.html'),'utf8')
assert(!html.includes('<script src='))
const packed=JSON.parse(html.match(/^const packed=(.+)$/m)[1])
assert.equal(Object.keys(packed).length,6)
for(const id of ['t80u','m1a1','m1a2']){
  for(const key of [id,id+'_map']){
    const b=fs.readFileSync(path.join(root,'models/armor',key+'.glb'))
    assert.ok(b.equals(z.gunzipSync(Buffer.from(packed[key],'base64'))),'Preview mismatch: '+key)
    assert.equal(b.toString('ascii',0,4),'glTF')
    assert.equal(b.readUInt32LE(4),2)
    assert.equal(b.readUInt32LE(8),b.length)
    const len=b.readUInt32LE(12), doc=JSON.parse(b.toString('utf8',20,20+len))
    assert.equal(doc.buffers[0].byteLength,b.length-len-28)
    assert.deepEqual(doc.nodes.map(n=>n.name),['Hull','Turret','Gun'])
    assert.deepEqual(doc.nodes[0].children,[1])
    assert.deepEqual(doc.nodes[1].children,[2])
    assert.ok(doc.images.every(im=>im.bufferView!==undefined&&!im.uri))
    let count=0
    for(const mesh of doc.meshes)for(const p of mesh.primitives){
      const v=doc.accessors[p.attributes.POSITION]
      assert.ok([...v.min,...v.max].every(Number.isFinite))
      const indices=doc.accessors[p.indices]
      assert.equal(indices.count%3,0)
      count+=indices.count/3
    }
    assert.ok(count>0 && count<(key===id?60000:6500))
    console.log(key+': OK, '+count+' triangles')
  }
}
