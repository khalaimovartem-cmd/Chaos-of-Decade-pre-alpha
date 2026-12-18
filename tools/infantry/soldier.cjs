module.exports=function soldier(id,low){
 const {T,rot,V}=require('./rig.cjs'),{PI,sin,cos}=Math
 const sov=id==='sov', desert=id==='gulf', fine=!low
 const sides=[-1,1], seq=(n,f)=>Array.from({length:n},(_,i)=>f(i,i*2*PI/n))
 const black='252526',dark='383836',gun='474946',silver='787972',ink='181b1c',web=sov?'655939':'43482d',trim=sov?'a28d5a':'737355',canvas=sov?'786d44':'585f3d'
 const leather=sov?'574a38':desert?'675941':'454831'
 const cloth='cloth', shell=sov?'536041':cloth,boot=desert?'ac8756':'302f2b', glove=leather
 const tris=[]
 let joint,mat=new T.Matrix4(),ao=1
 function bone(name){joint=name}
 function at(x,y,z,a,b,c,fn){
   const prev=mat
   mat=mat.clone().multiply(new T.Matrix4().compose(V(x,y,z),rot(a,b,c),V(1,1,1)))
   fn();mat=prev
 }
 function dim(v,fn){const prev=ao;ao*=v;fn();ao=prev}
 function face(pts,color,inside){
   const p=pts.map(a=>V(...a).applyMatrix4(mat))
   if(inside){
     const n=p[1].clone().sub(p[0]).cross(p[2].clone().sub(p[0]))
     if(n.dot(p[0].clone().sub(V(...inside).applyMatrix4(mat)))<0)p.reverse()
   }
   for(let i=1;i<p.length-1;i++){
     let n=p[i].clone().sub(p[0]).cross(p[i+1].clone().sub(p[0]))
     if(n.lengthSq()>1e-17)tris.push({joint,p:[p[0],p[i],p[i+1]],n:n.normalize(),color,ao})
   }
 }
 const mean=p=>p.reduce((a,v)=>a.map((k,j)=>k+v[j]/p.length),[0,0,0])
 function skinMesh(rows,m){
   let o=mean(rows.flat())
   face(rows[0],m,o);face(rows.at(-1),m,o)
   for(let k=1;k<rows.length;k++){
     const a=rows[k-1],b=rows[k],c=mean([...a,...b])
     for(let i=0;i<a.length;i++){
       const j=(i+1)%a.length
       face([a[i],a[j],b[j],b[i]],m,c)
     }
   }
 }
 const pow=(x,p)=>Math.sign(x)*Math.abs(x)**p
 // Cross sections: height, half depth, half width, front offset, side offset, fold, tilt.
 function loft(rows,m,n=12,p=.78){
   if(low)n=Math.max(6,Math.floor(n*.55))
   skinMesh(rows.map(([y,a,b=a,x=0,z=0,f=0,l=0],k)=>seq(n,(i,t)=>{
     let v=1+f*sin(t*3+k*.94)
     return [x+a*pow(cos(t),p)*v,y+l*cos(t)+f*.078*sin(t*2+k*.45),z+b*pow(sin(t),p)*v]
   })),m)
 }
 function oval(x,y,z,a,b,c,m,n=10){
   loft((low?[-1,-.38,.38,1]:[-1,-.76,-.37,0,.37,.76,1]).map(h=>{
     const r=Math.sqrt(1-.965*h*h);return [y+h*b,r*a,r*c,x,z]
   }),m,n,.97)
 }
 function box(x,y,z,l,h,w,m,r=0){
   if(low)r=0
   let a=l*.5,b=w*.5,c=h*.5;r=Math.min(r,a*.77,b*.77,c*.77)
   const row=(v,d)=>[[-a+d,-b+d],[a-d,-b+d],[a-d,b-d],[-a+d,b-d]].map(([u,t])=>[x+u,y+v,z+t])
   skinMesh(r?[row(-c,r),row(-c+r,0),row(c-r,0),row(c,r)]:[row(-c,0),row(c,0)],m)
 }
 function rod(p,q,r,m,n=8,r2=r){
   const d=V(...q).sub(V(...p)).normalize(),a=V(0,0,1)
   if(Math.abs(d.z)>.93)a.set(1,0,0)
   const u=d.clone().cross(a).normalize(),v=d.clone().cross(u)
   const ring=(a,b)=>seq(low?Math.max(4,n>>1):n,(_,t)=>V(...a).addScaledVector(u,b*cos(t)).addScaledVector(v,b*sin(t)).toArray())
   skinMesh([ring(p,r),ring(q,r2)],m)
 }
 const line=(p,r,m,n=6)=>{for(let i=1;i<p.length;i++)rod(p[i-1],p[i],r,m,n)}
 const barrel=(x,y,z,r,l,m,n=10)=>rod([x,y,z],[x+l,y,z],r,m,n)
 function pouch(x,y,z,l,h,w,m=canvas){
   box(x,y,z,l,h,w,m,.012)
   box(x+l*.113,y+h*.235,z,l*.938,h*.42,w*1.036,trim,.007)
   box(x+l*.59,y,z,.012,h*.58,w*.215,web,.003)
   if(fine){
     barrel(x+l*.58,y-h*.119,z,.007,.01,dark,7)
     box(x+l*.55,y+h*.376,z,.006,.004,w,web)
   }
 }
 function head(){
   bone('Head')
   // Close-fitting wool hood, sun-faded scarf, wind goggles and their retaining straps.
   const hood=sov?'454938':desert?'aa926d':'3f4433'
   const seam=sov?'33372f':desert?'746549':'303626'
   const glass=desert?'4a3926':sov?'292c24':'18221e'
   const highlight=desert?'987649':sov?'52564c':'435347'
   loft([[-.071,.09,.095,-.009],[-.019,.09,.084],[.023,.096,.079,.012],[.087,.107,.091,.004],[.14,.107,.093],[.193,.101,.091],[.238,.079,.072,-.005]],hood,18,.89)
   // The lower wrap follows the nose, jaw and neck, with undercut folds and a raised seam.
   loft([[-.065,.124,.134,-.006,0,.063,-.027],[-.034,.115,.118,-.006,0,.046,-.008],[-.018,.113,.106,0,0,.038,.006],[.014,.108,.099,.007,0,.035,.001],[.033,.115,.094,.012,0,.021,.003],[.067,.117,.097,.014,0,.025,-.002],[.091,.121,.098,.016,0,0,.007]],hood,16)
   at(.011,-.012,0,.238,0,.11,()=>loft([[-.034,.112,.117,0,0,.052],[-.023,.122,.126],[.002,.111,.105]],hood,16))
   loft([[.085,.12,.097,.016,0,0,.007],[.094,.12,.098,.016,0,0,.007]],seam,16)
   if(fine){
     for(let s of sides){
       line([[.091,.067,s*.074],[.068,.046,s*.087],[.034,.028,s*.095],[-.042,.017,s*.088]],.0035,seam)
       line([[.109,.013,0],[.066,.018,s*.076],[.014,.025,s*.091]],.0025,trim)
     }
   }
   loft([[.101,.109,.104,-.006],[.137,.107,.106,-.006]],black,16)
   for(let s of sides){
     at(.101,.122,s*.049,0,s*.373,.05,()=>{
       box(0,0,0,.043,.068,.104,sov?'34372a':ink,.012)
       box(.021,.001,0,.012,.053,.092,glass,.005)
       if(fine){
         box(.0272,.013,.002,.001,.006,.079,highlight)
         box(.0276,.009,.021*s,.001,.002,.031,highlight)
       }
     })
     at(.012,.098,.095*s,-s*.21,0,-.235,()=>box(0,0,0,.021,.165,.01,web))
     if(fine){
       line([[.034,.042,s*.094],[.062,.0,s*.079],[.095,-.008,0]],.006,web)
       box(.046,.046,s*.092,.021,.018,.012,trim,.002)
     }
   }
   box(.125,.128,0,.016,.03,.027,black,.003)
   // Steel SSh-68 with flared lower rim or cloth-covered PASGT with ear protection.
   const rim=sov?[[.149,.163,.144,0,0,0,.025],[.173,.144,.13,-.008,0,0,.012],[.212,.134,.122,-.008],[.258,.116,.109,-.009],[.292,.077,.076,-.008],[.304,.037,.035,-.008]]:
      [[.134,.153,.145,-.008,0,0,.035],[.168,.153,.148,-.011,0,0,.022],[.221,.143,.137,-.008],[.266,.12,.117,-.01],[.297,.077,.081,-.01],[.311,.029,.038,-.01]]
   loft(rim,shell,24,.956)
   const [h,a,b,x,,,tilt]=rim[0]
   loft([[h-.005,a+.001,b+.001,x,0,0,tilt],[h+.005,a+.002,b+.002,x,0,0,tilt]],sov?'3e4633':web,24,.956)
   if(sov){
     if(fine)for(let s of sides)rod([-.048,.216,.102*s],[-.048,.216,.121*s],.005,web,8)
   }else{
     loft([[.185,.155,.149,-.009],[.208,.153,.144,-.009]],web,22,.956)
     for(let s of sides){
       oval(-.025,.139,.129*s,.067,.043,.022,cloth,12)
       if(fine)box(-.163,.196,s*.036,.006,.011,.02,'adab7e')
     }

   }
 }
 function torso(){
   bone('Hips')
   loft([[-.096,.086,.157],[-.049,.127,.192],[.016,.136,.188],[.122,.112,.166]],cloth,16)
   bone('Spine')
   loft([[-.136,.144,.201,0,0,.032],[-.082,.137,.194],[.004,.123,.178],[.224,.133,.19],[.359,.135,.208],[.424,.111,.206],[.466,.084,.136]],cloth,16)
   dim(.84,()=>loft([[.056,.147,.192],[.241,.154,.196],[.356,.147,.197],[.415,.124,.164],[.443,.114,.134]],sov?canvas:'vest',16,.69))
   loft([[.424,.099,.109],[.49,.094,.099,.001,0,.034]],sov?cloth:'vest',12)
   loft([[-.014,.155,.203],[.061,.152,.201]],web,20,.62)
   box(.16,.023,0,.024,.067,.089,sov?'af9352':black,.007)
   if(fine)box(.175,.023,0,.006,.041,.058,sov?'877542':web)
   for(let s of sides){
     // Web harness passes under the shoulder seam and down the back.
     for(let q of sides){
       at(q*.136,.313,s*.108,s*.074,0,q*.104,()=>box(0,0,0,.03,.253,.057,web,.008))
       box(.159*q,.311,s*.111,.013,.047,.063,trim,.005)
     }
     box(-.006,.444,s*.126,.225,.042,.068,web,.009)
     at(.17,.146,s*.086,0,.166*s,0,()=>pouch(0,0,0,.071,.164,.122))
     at(.066,.04,s*.204,0,s*1.24,0,()=>pouch(0,0,0,.07,.143,.103))
     if(fine){
       for(let j of [0,1])box(.152,.266+j*.026,.108*s,.018,.008,.054,dark)
       box(.137,.358,s*.077,.02,.038,.109,trim,.006)
       box(.148,.356,s*.077,.006,.022,.089,web)
       box(.16,.264,s*.109,.036,.04,.061,web,.003)
     }
   }
   if(fine){
     for(let i=0;i<4;i++)barrel(.148,.287+i*.031,0,.005,.008,deepGreen,6)
     if(!sov){
       box(.169,.347,-.074,.006,.024,.096,canvas)
       for(let i=-3;i<=3;i++)box(.173,.344,-.074+i*.01,.003,.012,.004,black)
     }
   }
   // Field pack, webbing, spare roll and canteen.
   box(-.216,.229,0,.153,.331,.31,sov?canvas:web,.032)
   box(-.225,.373,0,.173,.113,.351,sov?trim:canvas,.022)
   for(let s of sides){
     box(-.308,.233,s*.096,.018,.32,.032,web)
     if(fine){
       box(-.32,.306,s*.096,.019,.042,.043,trim,.004)
       at(-.313,.123,s*.081,0,PI,0,()=>pouch(0,0,0,.062,.142,.14))
     }
   }
   if(sov){
     rod([-.238,.451,-.217],[-.238,.451,.217],.065,canvas,14)
     for(let s of sides)rod([-.238,.451,s*.128-.014],[-.238,.451,s*.128+.014],.07,web,12)
   }else{
     for(let s of sides)at(-.207,.211,.195*s,0,PI/2*s,0,()=>pouch(0,0,0,.065,.222,.121,canvas))
     if(fine){
       box(-.219,.434,-.111,.089,.113,.069,web,.008)
       rod([-.221,.481,-.111],[-.315,.841,-.117],.006,dark,6,.003)
     }
   }
   oval(-.113,.009,-.194,.071,.103,.061,canvas)
   rod([-.113,.088,-.194],[-.113,.133,-.194],.028,dark,9)
   at(-.111,-.038,.193,0,1.874,0,()=>pouch(0,0,0,.098,.18,.15,canvas))
 }
 const deepGreen='3d4228'


 function limbs(s){
   const tag=s===1?'R':'L'
   bone('Thigh'+tag)
   loft([[-.487,.058,.059],[-.456,.092,.082,0,0,.058],[-.391,.098,.092,.005,0,.078,.014],[-.348,.088,.078,0,0,.026,-.01],[-.285,.103,.087,0,0,.031],[-.162,.108,.099],[-.051,.119,.103],[.019,.097,.085]],cloth,12)
   if(!low||s>0){
     box(-.014,-.246,.094*s,.138,.171,.046,cloth,.019)
     dim(.8,()=>box(-.009,-.205,.119*s,.149,.067,.018,cloth,.005))
     if(fine)for(let q of sides)rod([q*.038,-.216,.125*s],[q*.038,-.216,.133*s],.007,web,6)
   }
   bone('Shin'+tag)
   const hem=sov?[[-.186,.077,.07,-.01],[-.159,.092,.082,-.009,0,.057]]:
     [[-.273,.073,.07,-.007],[-.237,.093,.084,.0,0,.073,.018],[-.184,.086,.078,-.01,0,.087,-.017]]
   loft([...hem,[-.122,.091,.081,-.012,0,.039],[-.068,.08,.074,0,0,.086,.018],[-.019,.086,.079,.004],[.043,.074,.072]],cloth,12)
   dim(.87,()=>oval(.014,.0,0,.083,.075,.075,cloth))
   const cuff=sov?-.174:-.264
   loft([[-.445,.064,.058],[-.389,.069,.063],[-.356,.064,.058,.0,0,.055],[-.309,.072,.064,-.009,0,.036],[cuff,.087,.077,-.012]],boot,12)
   loft([[cuff-.027,.087,.077,-.012],[cuff,.089,.078,-.012]],desert?'896942':ink)
   if(fine&&!sov)for(let i=0;i<4;i++){
     const y=-.307-i*.027
     for(let d of sides)rod([.063,y,d*.027],[.064,y-.027,-d*.027],.004,web,5)
   }
   bone('Foot'+tag)
   loft([[-.091,.149,.071,.071],[-.064,.149,.071,.071],[-.055,.142,.068,.071]],ink,12,.49)
   loft([[-.057,.14,.067,.07],[-.011,.138,.066,.07],[.008,.119,.062,.053,0,0,-.021],[.057,.068,.06],[.082,.061,.052]],boot,12,.624)
   if(fine)for(let i=0;i<7;i++)box(-.046+.04*i,-.086,0,.026,.015,.135,dark)
   bone('Arm'+tag)
   loft([[-.368,.058,.054],[-.319,.078,.074,.004,0,.065],[-.281,.067,.064,0,0,.104,.012],[-.239,.077,.067,0,0,.055,-.011],[-.14,.085,.079],[-.046,.094,.084],[.015,.093,.08],[.056,.072,.067],[.079,.039,.037]],cloth,12)
   dim(.81,()=>box(.005,-.132,s*.075,.115,.13,.031,cloth,.011))
   box(.005,-.098,s*.089,.119,.047,.014,cloth,.005)
   if(fine){
     if(sov){
       box(.003,-.145,s*.093,.058,.067,.008,deepGreen,.002)
       for(let j of [0,1])box(.003,-.14-.013*j,s*.099,.042,.006,.005,trim)
     }else{
       box(0,-.142,s*.096,.079,.046,.008,deepGreen)
       for(let i=0;i<4;i++)box(0,-.155+.009*i,s*.101,.073,.004,.004,trim)
       box(.02,-.134,s*.105,.034,.024,.005,web)
     }
   }
   bone('Forearm'+tag)
   loft([[-.291,.045,.04],[-.25,.051,.046],[-.221,.069,.064,0,0,.072,.015],[-.192,.061,.053,0,0,.075,-.008],[-.161,.073,.064,0,0,.086,.011],[-.119,.067,.061,0,0,.06,-.012],[-.074,.08,.072,0,0,.049],[-.011,.074,.071],[.048,.059,.057]],cloth,12)
   dim(.72,()=>loft([[-.292,.05,.046],[-.249,.052,.049]],cloth))
   if(s<0&&fine){
     rod([0,-.29,0],[0,-.269,0],.052,black,12)
     box(.049,-.278,0,.017,.031,.034,gun,.005)
   }
   // Wrist axes in the rifle frame. Fingers close around the grip and the fore-end.
   bone('Hand'+tag)
   if(s>0){
     oval(.039,.014,.003,.057,.05,.032,glove,10)
     if(fine)for(let i=0;i<4;i++){
       let y=.047-i*.024
       rod([.048,y,.017],[.089,y,.004],.0135,glove,7)
       rod([.089,y,.004],[.092,y,-.028],.0135,glove,7)
       rod([.092,y,-.028],[.082,y,-.067],.013,glove,7)
     }
     rod([.027,.039,0],[.075,.061,-.049],.018,glove,8)
   }else{
     oval(.065,.034,.016,.078,.042,.049,glove,10)
     if(fine)for(let i=0;i<4;i++)rod([.049+i*.023,.036,.04],[.043+i*.023,.093,.068],.014,glove,7)
     rod([.046,.041,-.008],[.062,.111,-.006],.019,glove,8)
   }
 }
 function rifle(){
   bone('Rifle')
   const bakelite='854829',wood='663a25',trimWood='985c38'
   box(.055,.002,0,.22,.077,.062,black,.005)
   box(.053,.039,0,.215,.026,.055,gun,.008)
   at(-.009,-.083,0,0,0,-.201,()=>box(0,0,0,.052,.128,.041,sov?wood:black,.006))
   if(fine){
     line([[.004,-.038,0],[.004,-.079,0],[.083,-.079,0],[.083,-.036,0]],.005,gun)
     for(let s of sides){
       box(.057,.012,s*.031,.154,.024,.006,dark,.002)
       rod([.006,.014,s*.031],[.006,.014,s*.039],.008,silver,7)
     }
   }
   if(sov){
     at(-.17,-.014,0,0,0,.092,()=>{
       box(0,0,0,.252,.081,.053,wood,.012)
       box(-.102,-.008,0,.059,.108,.054,wood,.007)
       box(-.132,-.008,0,.012,.11,.059,black,.002)
       for(let s of sides)if(fine)box(-.001,0,.027*s,.175,.018,.003,bakelite)
     })
     barrel(.126,.011,0,.02,.477,gun)
     box(.247,.003,0,.199,.061,.066,bakelite,.009)
     barrel(.235,.046,0,.023,.162,wood)
     barrel(.395,.046,0,.016,.089,gun)
     rod([.484,.046,0],[.508,.012,0],.016,gun)
     box(.562,.042,0,.026,.067,.022,black,.005)
     barrel(.59,.012,0,.023,.077,black)
     for(let x of [.167,.34])box(x,.009,0,.018,.097,.071,black,.005)
     box(.141,.058,0,.074,.024,.043,black,.005)
     // Curving polymer magazine.
     for(let i=0;i<5;i++)at(.109+.074*(i/4)**2,-.053-i*.037,0,0,0,i*.192,()=>{
       box(0,0,0,.077,.057,.042,i===4?wood:bakelite)
       if(fine)for(let s of sides)box(-.019,0,.022*s,.006,.047,.002,trimWood)
     })
     if(fine){
       for(let j=0;j<4;j++)box(.222+.03*j,.031,0,.019,.011,.067,black)
       line([[-.235,-.035,0],[-.107,-.21,0],[.056,-.273,0],[.262,-.229,0],[.471,.001,0]],.009,web)
     }
   }else{
     barrel(-.31,.017,0,.03,.29,dark)
     at(-.18,-.02,0,0,0,.135,()=>box(.001,.002,0,.267,.089,.059,black,.011))
     box(-.317,-.034,0,.022,.128,.063,ink,.005)
     barrel(.141,.016,0,.016,.506,gun)
     rod([.152,.014,0],[.477,.014,0],.048,black,12,.034)
     for(let x of [.166,.479])barrel(x,.015,0,.05,.016,gun)
     if(fine)for(let i=0;i<13;i++)barrel(.186+i*.022,.014,0,.051-i*.001,.009,dark,12)
     line([[.487,.014,0],[.503,.095,0],[.551,.014,0]],.011,black)
     box(.498,.092,0,.02,.023,.025,black)
     barrel(.632,.016,0,.021,.051,black)
     box(.043,.096,0,.175,.023,.035,black,.004)
     for(let x of [-.03,.12])box(x,.073,0,.026,.059,.035,black)
     at(.11,-.111,0,0,0,.134,()=>{
       box(0,0,0,.073,.161,.044,gun,.006)
       box(.008,-.079,0,.074,.039,.045,dark)
       if(fine)for(let j=-1;j<=1;j++)box(j*.016,-.014,0,.006,.117,.046,dark)
     })
     if(fine)line([[-.308,-.067,0],[-.08,-.207,0],[.221,-.224,0],[.486,.003,0]],.009,web)
   }
 }
 head();torso();limbs(-1);limbs(1);rifle()
 // Scale around the neck and sleeve axes. Preserve wrist, boot and weapon attachment points.
 const adjusted=new Set()
 for(const f of tris){
   const scale=f.joint==='Head'?[.886,.915,.874]:/^(Arm|Forearm)/.test(f.joint)?[.927,1,.93]:
     f.joint==='Spine'?[.933,1,.966]:[1,1,1]
   for(const p of f.p)if(!adjusted.has(p)){
     p.multiply(V(...scale))
     adjusted.add(p)
   }
   f.n.divide(V(...scale)).normalize()
 }
 return tris
}
