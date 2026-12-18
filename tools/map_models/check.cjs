const assert=require('node:assert/strict'),path=require('node:path'),fs=require('node:fs')
const {dir,read,bytes,clip,deform}=require('./read.cjs')
const base=path.resolve(__dirname,'../../chaos_of_decade')
const text=p=>fs.readFileSync(path.join(base,p),'utf8')
function config(raw){
  assert(!/[^\x00-\x7f]/.test(raw))
  let stack=[[]],t=raw.match(/"[^"]*"|[{}=]|[\w.-]+/g)
  for(let i=0;i<t.length;){
    const key=t[i++]
    if(key==='}'){assert(stack.length>1);stack.pop();continue}
    assert.equal(t[i++],'=')
    let v=t[i++]
    const value=v==='{'?[]:v.replace(/"/g,'')
    stack.at(-1).push({key,value})
    if(v==='{')stack.push(value)
  }
  assert.equal(stack.length,1)
  return stack[0]
}
function all(group,key){return group.filter(f=>f.key===key).map(f=>f.value)}
function one(group,key){
  const values=all(group,key)
  assert.equal(values.length,1,key)
  return values[0]
}
function byName(group,field='name'){
  const r=new Map(group.map(v=>[one(v,field),v]))
  assert.equal(r.size,group.length)
  return r
}
const objects=one(config(text('gfx/entities/doc91_units.gfx')),'objectTypes')
const meshes=byName(all(objects,'pdxmesh'))
const emitter=one(objects,'pdxparticle')
const dust=text('gfx/particles/vehicles/doc91_dust.asset')
assert(dust.includes('name = "'+one(emitter,'type')+'"'))
assert.equal((dust.match(/subsystem =/g)||[]).length,2)
assert.equal(text('gfx/particles/doc91_grit.dds').slice(0,4),'DDS ')
assert.equal(dust.split('{').length,dust.split('}').length)
const entities=byName(all(config(text('gfx/entities/doc91_units.asset')),'entity'))
const animations=byName(all(config(bytes('animation_doc91.asset').toString()),'animation'))
assert.equal(meshes.size,6);assert.equal(entities.size,6);assert.equal(animations.size,17)
const used=new Set(),usedFiles=new Set(['animation_doc91.asset'])
for(const [id,entity] of entities){
  const mesh=meshes.get(one(entity,'pdxmesh'))
  const file=one(mesh,'file')
  assert.equal(path.dirname(path.join(base,file)),dir)
  const model=read(path.basename(file,'.mesh'))
  usedFiles.add(path.basename(file))
  assert.equal(id,model.key+'_entity')
  const {joints,collision,locators}=model
  const soldier=joints.length===16
  assert.equal(model.parts.length,soldier?1:2)
  let count=0
  for(const [index,part] of model.parts.entries()){
    const {n,p,tri,ix,w,ta,u0,bones,material}=part
    const num=p.length/3
    count+=tri.length/3
    assert.equal(material.shader[0],index?'PdxMeshAdvancedAnim':'PdxMeshAdvanced')
    if(index){
      const rate=Number(one(one(entity,'game_data'),'texture_anim_speed'))
      assert(rate>0&&rate<1)
      assert(ix.every((x,i)=>i%4?x===-1:x===0))
      const ends=new Set()
      for(let i=0;i<num;i+=4){
        const delta=u0[2*i+5]-u0[2*i+1]
        assert(delta>0)
        if(p[i*3+1]<.035&&p[(i+2)*3+1]<.035){
          const length=p[i*3+2]-p[(i+2)*3+2]
          const wheelSpeed=4*Math.PI*(id.includes('t80u')?.34:.365)/1.54
          assert(Math.abs(rate*2*length/delta-wheelSpeed)<.001)
          ends.add(Math.sign(p[i*3]))
        }
      }
      assert.equal(ends.size,2)
    }
    assert(num<65536&&tri.length%3===0&&tri.every(i=>i>=0&&i<num))
    assert(n.length===p.length&&ta.length===num*4&&u0.length===num*2)
    assert(u0.every((x,i)=>x>=0&&x<=(index&&i%2?6:1)))
    assert(ta.every(Number.isFinite)&&n.every(Number.isFinite)&&p.every(Number.isFinite))
    assert.equal(bones[0],soldier?4:1)
    assert(w.length===num*4&&ix.length===w.length)
    for(let i=0;i<w.length;i+=4){
      assert(Math.abs(w[i]+w[i+1]+w[i+2]+w[i+3]-1)<.00001)
      for(let k=i;k<i+4;k++)assert(w[k]?ix[k]>=0&&ix[k]<joints.length:ix[k]===-1)
    }
    const col=collision.children[0]
    assert.equal(col.children.find(c=>c.name==='material').data.shader[0],'Collision')
    for(const k of ['diff','n','spec']){
      const filename=material[k][0],b=bytes(filename)
      usedFiles.add(filename)
      assert.equal(b.toString('ascii',0,4),'DDS ')
      const width=b.readUInt32LE(16)
      assert.equal(width,b.readUInt32LE(12))
      assert.equal(1+Math.log2(width),b.readUInt32LE(28))
      let len=128
      for(let j=width;j>=1;j/=2)len+=k==='diff'?Math.ceil(j/4)**2*8:4*j*j
      assert.equal(b.length,len)
    }
  }
  for(const loc of locators)assert(joints.some(j=>j.name===loc.data.pa[0]))
  const bindings=byName(all(mesh,'animation'),'id')
  for(const [name,binding] of bindings){
    const type=one(binding,'type'),filename=one(animations.get(type),'file')
    used.add(type);usedFiles.add(filename)
    const c=clip(model,filename)
    assert(c.count>1&&c.fps>0)
    const first=c.frame(0)
    for(let i=0;i<c.count;i++){
      const {skin}=c.frame(i)
      for(let j=0;j<skin.length;j++){
        const m=skin[j].elements
        if(name==='idle'&&i===0&&soldier)assert(m.every((v,k)=>Math.abs(v-Number(k%5===0))<.00001))
        if(name!=='death'&&i===c.count-1)assert(m.every((v,k)=>Math.abs(v-first.skin[j].elements[k])<.00001))
      }
      if(i%5===0||i===c.count-1){
        const {positions}=deform(model,skin)
        let low=Infinity,high=-Infinity
        for(let k=1;k<positions.length;k+=3){low=Math.min(low,positions[k]);high=Math.max(high,positions[k])}
        assert(low>-.035&&low<.35&&high<(soldier?8.5:5),id+' '+name+' frame '+i+' height '+low+'..'+high)
      }
    }
  }
  const states=all(entity,'state')
  for(const key of ['idle','move','attack','defend','support_attack','retreat','training'])assert(states.some(v=>one(v,'name')===key))
  for(const state of states){
    assert(bindings.has(one(state,'animation')))
    const trail=all(state,'event').filter(e=>all(e,'particle').includes(one(emitter,'name')))
    assert.equal(trail.length,!soldier&&['move','retreat'].includes(one(state,'name'))?2:0)
    for(const event of all(state,'event'))for(const loc of all(event,'node'))assert(locators.some(l=>l.name===loc))
  }
  console.log(id,count,'triangles,',states.length,'states OK')
}
assert.equal(used.size,animations.size)
assert.deepEqual(usedFiles,new Set(fs.readdirSync(dir)))
const units=path.join(base,'history/units')
let total=0
for(const f of fs.readdirSync(units).filter(f=>f.endsWith('.txt'))){
  const tag=f.split('_')[1]
  const assignments=[...text('history/units/'+f).matchAll(/override_model\s*=\s*(doc91_(\w+)_entity)/g)]
  for(const [,entity,kind] of assignments){
    assert(entities.has(entity))
    if(tag==='UNM')assert(['gulf','m1a1'].includes(kind))
    else if(tag==='USA')assert(['woodland','m1a1'].includes(kind))
    else assert(['sov','t80u'].includes(kind)&&tag!=='IRQ')
  }
  total+=assignments.length
}
assert.equal(total,54)
for(const file of ['common/technologies/doc_tech.txt','history/countries/USA - DOC1991.txt','history/countries/SOV - Soviet union.txt']){
  const list=[...text(file).matchAll(/\bmodel\s*=\s*"(doc91_\w+_entity)"/g)]
  assert(list.length)
  for(const [,key] of list)assert(entities.has(key))
  if(file.startsWith('common/'))assert(list.some(m=>m[1]==='doc91_m1a2_entity'))
}
console.log('Native units OK:',total,'templates,',animations.size,'animations,',usedFiles.size,'registered files')
