// Local axes: +X forward, Y vertical, +Z right. Analytic IK is baked into local joint transforms.
const T=require('../../preview/armor/lib/three.min.js')
const V=(...args)=>new T.Vector3(...args), Q=()=>new T.Quaternion()
const {PI,sin,cos,max,min,sqrt}=Math, tau=PI*2
const rot=(roll,yaw,pitch)=>Q().setFromEuler(new T.Euler(roll,-yaw,pitch,'YZX'))
const sub=(a,b)=>a.clone().sub(b)
const clips={idle:4,march_move:1.16,move:.76,attack:2.4,support_attack:3,retreat:.84}
const pulse=(a,w)=>Math.exp(-((a/w)**2))
function burst(clip,t){
 if(clip==='attack')return [.23,.37,.51,1.42,1.56].map(v=>t-v)
 if(clip==='support_attack')return [.38,1.36,2.31].map(v=>t-v)
 return []
}
function pose(clip,phase){
 const p=phase*tau, t=phase*clips[clip], bones={}
 const run=clip==='move'||clip==='retreat', gait=run||clip==='march_move'
 const kneel=clip==='support_attack', aim=kneel||clip==='attack', back=clip==='retreat'
 const fire=burst(clip,t).reduce((a,b)=>a+pulse(b-.039,.043),0)
 const breath=sin(p), hipY=kneel?.519:aim?.885:run?.852-.051*sin(2*p):gait?.911-.023*cos(2*p):.931+.004*breath
 const hipTurn=gait?.10*cos(p):aim?.226:-.09
 function put(id,parent,point,orientation){
   const prev=bones[parent], world=new T.Matrix4().compose(point,orientation,V(1,1,1))
   const local=prev?prev.world.clone().invert().multiply(world):world
   const q=Q(),v=V();local.decompose(v,q,V())
   bones[id]={parent,point,orientation,world,q:q.normalize(),v}
 }
 const base=V(0,hipY,gait?.023*sin(p):.011*breath),hip=rot(gait?.04*sin(p):0,hipTurn,0)
 put('Hips',null,base,hip)
 const relative=(key,x,y,z)=>V(x,y,z).applyMatrix4(bones[key].world)
 const spine=rot(gait?-.038*sin(p):.009*breath,aim?.115:gait?-.116*cos(p)-(back?.32*pulse(phase-.55,.18):0):.036*breath,
    aim?-.134+.041*fire:run?-.238+.024*sin(2*p):gait?-.065+.016*sin(2*p):-.025+.011*breath)
 put('Spine','Hips',relative('Hips',0,.095,0),spine)
 const look=back?-1.19*pulse(phase-.55,.178):aim?-.045:gait?.049*sin(p):.44*sin(p)*(.7-.3*cos(p))
 put('Head','Spine',relative('Spine',.008,.492,aim?.043:0),
   rot(aim?.205:.02*breath,look,aim?-.145+.035*fire:gait?-.032+.032*sin(2*p):-.03+.041*sin(2*p)))
 const dir=(a,b)=>Q().setFromUnitVectors(V(0,-1,0),sub(b,a).normalize())
 function chain(root,ids,start,goal,pole,a,b,endQ){
   const d=sub(goal,start),dist=min(a+b-.0001,max(Math.abs(a-b)+.0001,d.length()))
   d.normalize()
   const bend=pole.addScaledVector(d,-pole.dot(d)).normalize()
   const along=(a*a-b*b+dist*dist)/(2*dist)
   const middle=start.clone().addScaledVector(d,along).addScaledVector(bend,sqrt(max(0,a*a-along*along)))
   const end=start.clone().addScaledVector(d,dist)
   put(ids[0],root,start,dir(start,middle))
   put(ids[1],ids[0],middle,dir(middle,end))
   put(ids[2],ids[1],end,endQ)
 }
 const stock=aim?relative('Spine',.324-.033*fire,.569+.003*breath,.062):
   relative('Spine',.308+.016*breath,.214+(gait?.016*sin(2*p):.012*breath),.137)
 const weapon=aim?rot(0,-.065,.012+fire*.04+.006*breath):
   rot(-.094,-1.066+(gait?.104*cos(p):.06*breath),back?-.41:run?-.26+.077*sin(p):gait?.146+.06*sin(p):.218+.043*breath)
 put('Rifle','Spine',stock,weapon)
 for(const s of [-1,1]){
   const side=s<0?'L':'R'
   let ankle=V(-s*(aim?.19:.088),.0935,s*(aim?.208:.151)),pitch=0,yaw=s*.154
   if(kneel){
     if(s===1){ankle=V(-.448,.239,.136);pitch=-1.22;yaw=.06}
     else{ankle=V(.462,.0935,-.159);yaw=-.063}
   }else if(gait){
     const u=(phase+(s>0?.5:0))%1, contact=run?.369:.603, span=back?.293:run?.335:.344
     let x, lift=0
     if(u<=contact){
       const f=u/contact
       x=span*(1-2*f)
       pitch=(run?.104:.192)*max(0,1-f*5)-(run?.584:.356)*max(0,4.5*f-3.5)
     }else{
       const f=(u-contact)/(1-contact)
       x=-span*cos(PI*f)-(run?.161:.052)*sin(tau*f)
       lift=(back?.188:run?.234:.095)*sin(PI*f)*(1+.226*cos(PI*f))
       pitch=-(run?.584:.356)*cos(PI*.61*f)-(run?.58:.17)*sin(PI*f)+((run?.104:.192)+(run?.584:.356)*cos(PI*.61))*f
     }
     ankle=V(x,.0935*cos(pitch)+max(.078*sin(pitch),-.22*sin(pitch))+lift,s*(.097+.025*max(0,sin(PI*(u-contact)/(1-contact)))))
     yaw=s*.04
   }
   chain('Hips',['Thigh'+side,'Shin'+side,'Foot'+side],relative('Hips',0,0,s*.102),ankle,V(1,0,s*.144),.445,.431,rot(0,yaw,pitch))
   const wrist=s>0?relative('Rifle',-.058,-.092,.042):relative('Rifle',.186,-.095,-.029)
   chain('Spine',['Arm'+side,'Forearm'+side,'Hand'+side],relative('Spine',0,.411,s*.202),wrist,
      V(-.5,-.96,s*(aim?.89:.65)),.321,.291,weapon)
 }
 return bones
}
module.exports={T,V,rot,pose,clips,burst}
