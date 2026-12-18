// Geometry, textures and poses from native files. Add ?drive for a motion test with approximate dust.
// node tools/map_models/proof.cjs <output-directory>
const fs=require('node:fs'),path=require('node:path'),z=require('node:zlib')
const {read,bytes,clip,deform}=require('./read.cjs')
const target=process.argv[2]
if(!target)throw Error('Pass the output directory for the proof pages.')
fs.mkdirSync(target,{recursive:true})
const lib=name=>fs.readFileSync(path.resolve(__dirname,'../../preview/armor/lib',name),'utf8')
const packed=data=>z.gzipSync(Buffer.from(data.buffer)).toString('base64')
function newModel(id,name,time,infantry){
  const m=read('doc91_'+id)
  const a=clip(m,(infantry?'doc91_rifle':m.key)+'_'+name+'.anim')
  const encode=part=>{
    const {positions,normals}=deform(part,a.frame(Math.round((a.count-1)*time)).skin)
    return {positions:packed(positions),normals:packed(normals),uv:packed(new Float32Array(part.u0)),tri:packed(new Uint16Array(part.tri)),tex:bytes(part.material.diff[0]).toString('base64')}
  }
  const model=encode(m)
  if(!infantry){
    const drive=clip(m,m.key+'_move.anim')
    const {speed,rate}=require('./tracks.cjs').dimensions(id)
    const {dust,grit}=require('./dust.cjs')
    const wheels=m.ix.filter((_,i)=>i%4===0)
    const fleck=fs.readFileSync(path.join(__dirname,'../../chaos_of_decade/gfx/particles/doc91_grit.dds')).subarray(128,128+4096)
    for(let k=0;k<fleck.length;k+=4)[fleck[k],fleck[k+2]]=[fleck[k+2],fleck[k]]
    Object.assign(model,{id,fleck:fleck.toString('base64'),belt:encode(m.parts[1]),speed,rate,dust,grit,
      origins:m.locators.filter(x=>x.name.endsWith('_tracks')).map(x=>x.data.p),
      duration:drive.count/drive.fps,indices:packed(new Uint8Array(wheels)),
      points:packed(new Float32Array(m.p)),directions:packed(new Float32Array(m.n)),
      keys:Array.from({length:drive.count},(_,i)=>drive.frame(i).skin.map(x=>x.toArray()))})
  }
  return model
}
async function render(models){
  const T=THREE
  const bytes=key=>Uint8Array.from(atob(key),s=>s.charCodeAt(0))
  async function unpack(data,Type=Float32Array){
    const stream=new Blob([bytes(data)]).stream().pipeThrough(new DecompressionStream('gzip'))
    return new Type(await new Response(stream).arrayBuffer())
  }
  function diffuse(s){
    const raw=bytes(s),b=new DataView(raw.buffer),n=b.getUint32(16,true),out=new Uint8Array(n*n*4)
    const color=c=>[(c>>11)*255/31,((c>>5)&63)*255/63,(c&31)*255/31]
    let ptr=128
    for(let y=0;y<n;y+=4)for(let x=0;x<n;x+=4){
      const a=color(b.getUint16(ptr,true)),d=color(b.getUint16(ptr+2,true)),bits=b.getUint32(ptr+4,true)
      for(let j=0;j<16;j++){
        const p=4*(x+j%4+(y+(j>>2))*n),v=(bits>>>(j*2))&3
        const f=[0,1,1/3,2/3][v]
        for(let k=0;k<3;k++)out[p+k]=Math.round(a[k]*(1-f)+d[k]*f)
        out[p+3]=255
      }
      ptr+=8
    }
    const tx=new T.DataTexture(out,n,n)
    tx.colorSpace=T.SRGBColorSpace;tx.magFilter=T.LinearFilter;tx.minFilter=T.LinearMipmapLinearFilter
    tx.generateMipmaps=true;tx.anisotropy=8;tx.needsUpdate=true
    return tx
  }
  const scene=new T.Scene(),camera=new T.PerspectiveCamera(29,innerWidth/innerHeight,.05,200)
  const renderer=new T.WebGLRenderer({antialias:true,preserveDrawingBuffer:true})
  renderer.shadowMap.enabled=true;renderer.shadowMap.type=T.PCFSoftShadowMap
  renderer.setSize(innerWidth,innerHeight);document.body.appendChild(renderer.domElement)
  scene.background=new T.Color(0x43494b)
  scene.fog=new T.FogExp2(0x43494b,.006)
  scene.add(new T.HemisphereLight(0xfff7e9,0x96907d,1.67))
  const sun=new T.DirectionalLight(0xffe4ba,2.66)
  sun.position.set(-6,9,6);sun.castShadow=true;sun.shadow.mapSize.set(2048,2048)
  Object.assign(sun.shadow.camera,{left:-7,right:7,top:6,bottom:-7,near:.2,far:36})
  sun.shadow.camera.updateProjectionMatrix();sun.shadow.bias=-.00018;sun.shadow.normalBias=.004
  const rim=new T.DirectionalLight(0xc4d8ff,3.3)
  rim.position.set(-2,5,-8);scene.add(rim,sun)
  const fill=new T.DirectionalLight(0xe1e9ff,.89);fill.position.set(6,1.5,3);scene.add(fill)
  const stone=new Uint8Array(512*512*4)
  let seed=31
  for(let i=0;i<stone.length;i+=4){
    seed=(Math.imul(seed,1664525)+1013904223)>>>0
    const x=i%2048/2048,y=Math.floor(i/2048)/512
    const a=33+(seed/4294967296-.5)*19+2.3*Math.cos(12*Math.PI*x+3*Math.sin(31*y))+4*Math.sin(4*Math.PI*x)*Math.cos(10*Math.PI*y)
    stone.set([a,a+3,a+5,255],i)
  }
  const tile=new T.DataTexture(stone,512,512)
  tile.wrapS=tile.wrapT=T.RepeatWrapping;tile.repeat.set(130,130);tile.colorSpace=T.SRGBColorSpace;tile.generateMipmaps=true
  tile.magFilter=T.LinearFilter;tile.minFilter=T.LinearMipmapLinearFilter;tile.needsUpdate=true
  const ground=new T.Mesh(new T.PlaneGeometry(840,840),new T.MeshStandardMaterial({map:tile,roughness:1}))
  ground.rotation.x=-Math.PI/2;ground.receiveShadow=true;scene.add(ground)
  function shadow(x,z,width,depth,alpha){
    const c=document.createElement('canvas');c.width=c.height=256
    const g=c.getContext('2d'),r=g.createRadialGradient(128,128,0,128,128,128)
    r.addColorStop(0,'#000');r.addColorStop(.45,'#000b');r.addColorStop(1,'#0000')
    g.fillStyle=r;g.fillRect(0,0,256,256)
    const m=new T.Mesh(new T.PlaneGeometry(width,depth),new T.MeshBasicMaterial({map:new T.CanvasTexture(c),transparent:true,opacity:alpha,depthWrite:false}))
    m.rotation.x=-Math.PI/2;m.position.set(x,.009,z);scene.add(m)
  }
  const angle=new URLSearchParams(location.search),drive=angle.has('drive')
  const pieces=[]
  async function make(m,i){
    const geo=new T.BufferGeometry()
    geo.setAttribute('position',new T.BufferAttribute(await unpack(m.positions),3))
    geo.setAttribute('normal',new T.BufferAttribute(await unpack(m.normals),3))
    geo.setAttribute('uv',new T.BufferAttribute(await unpack(m.uv),2))
    geo.setIndex(new T.BufferAttribute(await unpack(m.tri,Uint16Array),1))
    const mesh=new T.Mesh(geo,new T.MeshStandardMaterial({map:diffuse(m.tex),roughness:i?.91:.75,metalness:i?.03:.11}))
    mesh.castShadow=mesh.receiveShadow=true
    return mesh
  }
  for(const [i,m] of models.entries()){
    if(i&&drive)break
    const mesh=await make(m,i)
    scene.add(mesh)
    if(!i){
      const belt=await make(m.belt,0)
      belt.material.map.wrapT=T.RepeatWrapping
      mesh.add(belt)
    }
    mesh.scale.setScalar(i?.25:1)
    mesh.position.set(...[[-.91,0,0],[-3.02,0,3.99],[-1.46,0,4.41]][i])
    mesh.rotation.y=[-2.22,-2.48,-2.26][i];pieces.push(mesh)
    if(!drive)shadow(mesh.position.x,mesh.position.z,i?1.85:9.4,i?1.15:7.9,i?.65:.98)
  }
  camera.position.set(0,+(angle.get('y')||3.36),+(angle.get('z')||13.66))
  camera.lookAt(0,1.47,.52)
  function draw(){
    camera.aspect=innerWidth/innerHeight;camera.updateProjectionMatrix()
    renderer.setSize(innerWidth,innerHeight);renderer.render(scene,camera)
  }
  if(drive){
    const tank=pieces[0],m=models[0],belt=tank.children[0]
    tank.position.set(-.64,0,0);tank.rotation.y=-1.21
    camera.position.set(0,2.1,13.72);camera.lookAt(0,1.51,0)
    shadow(-.64,0,10,6,.9)
    const ids=await unpack(m.indices,Uint8Array),points=await unpack(m.points),norms=await unpack(m.directions)
    const {position,normal}=tank.geometry.attributes
    const particles=[]
    const canvas=document.createElement('canvas');canvas.width=canvas.height=128
    const g=canvas.getContext('2d'),fade=g.createRadialGradient(64,64,0,64,64,64)
    fade.addColorStop(0,'#fff');fade.addColorStop(.46,'#ffffff89');fade.addColorStop(1,'#ffffff00')
    g.fillStyle=fade;g.fillRect(0,0,128,128)
    const soft=new T.CanvasTexture(canvas),fleck=new T.DataTexture(bytes(m.fleck),32,32)
    fleck.magFilter=T.LinearFilter;fleck.needsUpdate=true
    for(const origin of m.origins)for(const settings of [m.dust,m.grit]){
      const haze=settings===m.dust
      for(let j=0;j<settings.rate;j++){
        const sprite=new T.Sprite(new T.SpriteMaterial({map:haze?soft:fleck,color:haze?0xc8af86:0x725034,transparent:true,depthWrite:false}))
        tank.add(sprite)
        particles.push({origin,sprite,haze,settings,j})
      }
    }
    const p=new T.Vector3()
    window.frame=(time)=>{
      const f=(time/m.duration%1)*(m.keys.length-1),start=Math.floor(f),frac=f-start
      const mats=m.keys[start].map((a,j)=>new T.Matrix4().fromArray(a.map((x,k)=>x+(m.keys[start+1][j][k]-x)*frac)))
      for(let j=0;j<ids.length;j++){
        const mat=mats[ids[j]]
        p.fromArray(points,j*3).applyMatrix4(mat).toArray(position.array,j*3)
        p.fromArray(norms,j*3).transformDirection(mat).toArray(normal.array,j*3)
      }
      position.needsUpdate=normal.needsUpdate=true
      belt.matrixAutoUpdate=false;belt.matrix.copy(mats[0]);belt.matrixWorldNeedsUpdate=true
      belt.material.map.offset.y=time*m.rate*2
      tile.offset.set(m.speed*time*130/840*Math.sin(-tank.rotation.y),m.speed*time*130/840*Math.cos(tank.rotation.y))
      for(const {origin,sprite,haze,settings,j} of particles){
        const a=(time+j/settings.rate+(origin[0]>0?.027:0))%1
        const t=a/settings.life
        sprite.visible=t<1
        if(!sprite.visible)continue
        const r=Math.sin(j*465+origin[0]*381)
        const y=haze?.22*a+.775*a*a:1.12*a-4.9*a*a
        sprite.position.set(origin[0]+r*a*.8,origin[1]+y,origin[2]+a*(settings.speed+.5*r))
        const size=settings.size*(haze?.31+.69*t:1)*(.98+.21*r)
        sprite.scale.set(size,size*(haze?.91:.65),1)
        sprite.material.opacity=settings.alpha/255*Math.min(1,t/.09,(1-t)*1.22)
        sprite.material.rotation=r*4+a
      }
      renderer.render(scene,camera)
    }
    const start=performance.now()
    function animate(now){window.frame((now-start)/1000);requestAnimationFrame(animate)}
    if(angle.has('time'))window.frame(+angle.get('time'));else requestAnimationFrame(animate)
    addEventListener('resize',draw)
  }else{addEventListener('resize',draw);draw()}
  document.body.dataset.ready='true'
}
for(const [id,soldier] of [['t80u','sov'],['m1a1','gulf'],['m1a2','woodland']]){
  const models=[newModel(id,'idle',.04,false),newModel(soldier,'idle',.07,true),newModel(soldier,'support_attack',.19,true)]
  fs.writeFileSync(path.join(target,id+'.html'),'<!doctype html><meta charset="utf-8"><body style="margin:0;overflow:hidden;background:#43494b"><script>/*\n'+lib('three-LICENSE.txt')+'\n*/\n'+lib('three.min.js').replace(/<\/script/gi,'<\\/script')+'</script><script>('+render.toString()+')('+JSON.stringify(models)+')</script>')
}
