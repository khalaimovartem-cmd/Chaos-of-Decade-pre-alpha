const {burst}=require('../infantry/rig.cjs')
function entity(key,infantry,rate){
  let result='entity = {\n    name = "'+key+'_entity"\n    pdxmesh = "'+key+'_mesh"\n    default_state = "idle"\n'
  function state(name,id=name,events=[],extra=''){
    result+='    state = {\n        name = "'+name+'"\n        animation = "'+id+'"\n        animation_blend_time = 0.2\n'
    if(extra)result+='        '+extra+'\n'
    for(const event of events)result+='        event = { '+event+' }\n'
    result+='    }\n'
  }
  state('idle')
  if(infantry){
    const sound=['sound = { soundeffect = "infantry_move_animation" }']
    state('move','march_move',sound,'chance = 1')
    state('move','move',sound,'chance = 2')
    state('retreat')
    state('training')
    state('death','death',[],'looping = no')
    for(const name of ['attack','defend','support_attack']){
      const id=name==='attack'?'attack':'support_attack'
      state(name,id,burst(id,0).map(v=>'time = '+(-v)+' node = "muzzle" particle = "rifle_muzzle_particle" keep_particle = yes light = "muzzle_flash" sound = { soundeffect = "infantry_rifle_attack" }'))
    }
  }else{
    const movement=['trigger_once = yes sound = { soundeffect = "tank_engine_medium_move" }',
      'time = 0 node = "exhaust" particle = "tank_exhaust_particle" trigger_once = yes',
      ...['left','right'].map(side=>'time = 0 node = "'+side+'_tracks" particle = "doc91_dust_particle" keep_particle = no trigger_once = yes')]
    state('move','move',movement)
    state('retreat','move',movement)
    state('training','idle')
    result+='    game_data = { texture_anim_speed = '+rate+' }\n'
    for(const name of ['attack','defend','support_attack'])state(name,'attack',[
      'time = 0.48 node = "barrel" particle = "light_tank_attack_barrel_particle" keep_particle = yes sound = { soundeffect = "medium_armour_fire" }',
      'time = 0.48 node = "barrel" particle = "light_tank_attack_barrel_smoke_particle" keep_particle = yes'])
  }
  return result+'    scale = '+(infantry?'0.8':'0.6')+'\n}\n\n'
}
module.exports={entity}
