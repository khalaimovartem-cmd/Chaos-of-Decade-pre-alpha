// A low plume per track, with occasional fragments dropping back to the surface.
const {dds}=require('./texture.cjs')
const dust={rate:13,life:.44,size:.89,alpha:76,speed:3.2}
const grit={rate:6,life:.23,size:.084,alpha:194,speed:3.75}
function system(name,settings,fragment){
  const {rate,life,size,alpha,speed}=settings
  return '    subsystem = {\n'+
    '        name = "'+name+'"\n'+
    '        max_amount = '+(fragment?4:10)+'\n'+
    '        emitter_type = "point"\n'+
    '        billboard = yes\n        local_space = yes\n        hide = no\n        sort = "depth"\n'+
    '        texture = { file = "gfx/particles/'+(fragment?'doc91_grit':'cloud_7')+'.dds" x = 1 y = 1 shader = "ParticleAlphaBlend" }\n'+
    '        color = { '+(fragment?'x = 105 y = 83 z = 54':'x = 177 y = 154 z = 119')+' alpha = '+alpha+',settle }\n'+
    '        position = { x = 0.0 y = 0.0 z = 0.0 }\n'+
    '        start = 0.0\n        duration = -1.0\n'+
    '        emitter_yaw = { 180.0 0.0 }\n        emitter_pitch = { 0.0 0.0 }\n'+
    '        velocity_yaw = { 0.0 16.0 }\n        velocity_pitch = { '+(fragment?'17.0 7.0':'3.0 3.0')+' }\n'+
    '        velocity = { '+speed+' 0.65 }\n        emission = '+rate+'.0\n'+
    '        life = { '+life+(fragment?' 0.035':' 0.08')+' }\n'+
    '        size = { '+size+(fragment?' 0.025':',spread 0.16')+' }\n'+
    '        rotation = { 0.0 180.0 }\n        force = '+(fragment?'fall':'lift')+'\n    }\n'
}
function effect(){
  return 'particle = {\n    name = "doc91_dust_file"\n'+system('haze',dust,false)+system('soil',grit,true)+
    '    animation = {\n        name = "settle"\n        start = 0.0\n        duration = 1.0\n        repeat = no\n'+
    '        minValue = 0.0\n        maxValue = 1.0\n        curve = { 0.0 0.0 0.09 1.0 0.43 0.72 0.86 0.12 1.0 0.0 }\n'+
    '        op = "MUL"\n        time = "life"\n    }\n'+
    '    animation = {\n        name = "spread"\n        start = 0.0\n        duration = 1.0\n        repeat = no\n'+
    '        minValue = 0.0\n        maxValue = 1.0\n        curve = { 0.0 0.31 0.38 0.71 1.0 1.0 }\n'+
    '        op = "MUL"\n        time = "life"\n    }\n'+
    ['fall','lift'].map(name=>'    force = {\n        name = "'+name+'"\n        type = "planar"\n'+
      '        position = { 0.0 0.0 0.0 }\n        direction = { 0.0 '+(name==='fall'?'-1.0':'1.0')+' 0.0 }\n'+
      '        local_force = yes\n        yaw = 0.0\n        division = 16\n        amount = '+(name==='fall'?'9.8':'1.55')+'\n    }\n').join('')+'}\n'
}
function fleck(){
  const n=32,data=Buffer.alloc(4*n*n)
  for(let i=0;i<n*n;i++){
    const x=i%n-15.5,y=(i>>5)-15.5,a=Math.atan2(y,x)
    const r=10+Math.sin(a*5)+Math.cos(a*3)*1.6
    const alpha=Math.max(0,Math.min(255,(r-Math.hypot(x*.83,y*1.19))*139))
    data.set([236,228,214,alpha],i*4)
  }
  return dds(data,n,false)
}
module.exports={dust,grit,effect,fleck}
