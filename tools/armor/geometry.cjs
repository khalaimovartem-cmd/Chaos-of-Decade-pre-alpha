// Original game art. Metres, Y up, hull facing +X. All measurements are visual approximations.
const {sin,cos,PI,hypot,atan2}=Math, TAU=PI*2
const add=(p,q)=>p.map((x,i)=>x+q[i]), sub=(p,q)=>p.map((x,i)=>x-q[i]), mul=(p,f)=>p.map(x=>x*f)
const dot=(a,b)=>a[0]*b[0]+a[1]*b[1]+a[2]*b[2]
const cross=([x,y,z],[a,b,c])=>[y*c-z*b,z*a-x*c,x*b-y*a]
const unit=p=>mul(p,1/(hypot(...p)||1)), avg=p=>mul(p.reduce(add),1/p.length)
const seq=(n,f)=>Array.from({length:n},(_,i)=>f(i,i*TAU/n))
const sides=[-1,1], O=[0,0,0]
function beltPath(sov){
   const front=sov?3.016:3.195,back=sov?-3.11:-3.23,count=sov?6:7,step=sov?.86:.797
   let path=[[front,.99],[back,1.052]]
   for(let [x,y,r,a,b] of [[back,.763,.289,PI/2,4.24],[front,.722,.268,5.22,PI*2.5]]){
     for(let i=1;i<=8;i++){
       let t=a+(b-a)*i/8;path.push([x+r*cos(t),y+r*sin(t)])
     }
     if(x===back)path.push([-(count-1)*step*.5,.053],[(count-1)*step*.5+.09,.053],[front+r*cos(5.22),y+r*sin(5.22)])
   }
   return path
}
function model(id,low=false){
 const sov=id==='t80u', a2=id==='m1a2', fine=!low, parts=[]
 const base=sov?'#657047':a2?'#5f704f':'#d4b27f'
 // First letter selects the surface, followed by its linear colour multiplier.
 const paint='p1', light='p1.16', shade='p.73', deep='p.47', steel='s1', edge='s1.85',
 rubber='r1', tire='r1.48', voids='r.23', cloth='c1', glass='g1', white='w1', black='r.62'
 let group, transform=p=>p
 function part(name,pivot,parent=''){
   group={name,pivot,parent,tris:[]}; parts.push(group)
 }
 function at([x,y,z],[a=0,b=0,c=0],fn){
   const old=transform,A=cos(a),B=sin(a),C=cos(b),D=sin(b),E=cos(c),F=sin(c)
   transform=([i,j,k])=>{
     let t=A*j-B*k,v=A*k+B*j,u=E*i-F*t
     return old([x+C*u-D*v,y+E*t+F*i,z+D*u+C*v])
   }
   fn(); transform=old
 }
 function face(points,m,center){
   if(points.length<3)return
   let pts=points.map(transform)
   if(center && dot(sub(pts[0],transform(center)),cross(sub(pts[1],pts[0]),sub(pts[2],pts[0])))<0) pts.reverse()
   for(let i=2;i<pts.length;i++){
     let a=pts[0],b=pts[i-1],c=pts[i],n=cross(sub(b,a),sub(c,a))
     if(hypot(...n)>0.00000001) group.tris.push({p:[a,b,c],n:unit(n),m})
   }
 }
 function skin(rings,m,caps=true){
   const center=avg(rings.flat())
   if(caps){face(rings[0],m,center);face(rings.at(-1),m,center)}
   for(let i=1;i<rings.length;i++){
     let a=rings[i-1],b=rings[i]
     for(let j=0;j<a.length;j++){
       let k=(j+1)%a.length
       face([a[j],a[k],b[k],b[j]],m,avg([avg(a),avg(b)]))
     }
   }
 }
 const layer=(y,p)=>p.map(([x,z])=>[x,y,z])
 const prism=(p,y,h,m)=>skin([layer(y,p),layer(y+h,p)],m)
 function box(x,y,z,l,h,w,m=paint,d=0){
   let a=l/2,b=w/2; d=low?0:Math.min(d,a*.8,b*.8)
   const p=d?[[-a+d,-b],[a-d,-b],[a,-b+d],[a,b-d],[a-d,b],[-a+d,b],[-a,b-d],[-a,-b+d]]:[[-a,-b],[a,-b],[a,b],[-a,b]]
   prism(p.map(([i,j])=>[x+i,z+j]),y-h/2,h,m)
 }
 function tube(p,q,r,m,n=10,r2=r,cap=true){
   if(low)n=Math.min(10,Math.max(4,Math.floor(n*.5)))
   let axis=unit(sub(q,p)),u=unit(cross(axis,Math.abs(axis[1])>.98?[0,0,1]:[0,1,0])),v=cross(axis,u)
   const ring=(a,b)=>seq(n,(_,t)=>add(a,add(mul(u,b*cos(t)),mul(v,b*sin(t)))))
   skin([ring(p,r),ring(q,r2)],m,cap)
 }
 const up=(x,y,z,r,h,m,n=16,r2=r)=>tube([x,y,z],[x,y+h,z],r,m,n,r2)
 const long=(x,y,z,r,l,m,n=14,r2=r)=>tube([x,y,z],[x+l,y,z],r,m,n,r2)
 const axial=(x,y,z,r,w,m,n=16,r2=r)=>tube([x,y,z],[x,y,z+w],r,m,n,r2)
 function line(p,r,m,n=6){for(let i=1;i<p.length;i++)tube(p[i-1],p[i],r,m,n)}
 function handle(x,y,z,l,axis=0){
   if(low)return
   at([x,y,z],[0,axis],()=>line([[-l/2,0,0],[-l/2,.053,0],[l/2,.053,0],[l/2,0,0]],.012,steel))
 }
 function rim(x,y,z,r,h,m){
   up(x,y,z,r,h*.78,m,24); if(fine)up(x,y+h*.78,z,r,h*.22,light,24,r*.94)
 }
 function wheels(s){
   let z=s*(sov?1.405:1.444), r=sov?.34:.365, h=r+.095
   const count=sov?6:7, step=sov?.86:.797
   const front=sov?3.016:3.195, back=sov?-3.11:-3.23
   const wheel=(x,y,r,type)=>{
     const drive=type===1, road=!type
     const disk=(dist,rad,depth,m,r2=rad,n=20)=>axial(x,y,z+s*dist,rad,s*depth,m,n,r2)
     if(low){disk(-.21,r,.434,road?rubber:steel);disk(.224,r*.78,.034,shade);disk(.258,r*.35,.046,paint);return}
     for(let a of [-.20,.064])disk(a,r,.14,road?tire:steel)
     disk(-.065,r*.71,.14,deep)
     disk(.202,r*.925,.017,black)
     disk(.219,r*.85,.032,light,r*.73)
     disk(.251,r*.72,.006,deep)
     disk(.257,r*.66,.03,shade,r*.45)
     disk(.287,r*.4,.025,light,r*.32)
     disk(.312,r*.30,.038,shade,r*.22,12)
     disk(.35,r*.17,.008,paint)
     seq(drive?12:8,(_,t)=>{
       let u=cos(t),v=sin(t),ra=r*(drive?.58:.425)
       axial(x+ra*u,y+ra*v,z+s*.282,drive?.043:.016,s*.016,drive?black:light,6)
       if(road){
         let rr=r*.608
         axial(x+rr*u,y+rr*v,z+s*.265,sov?.035:.023,s*.012,'p.28',7)
         axial(x+rr*u,y+rr*v,z+s*.276,sov?.023:.012,s*.005,deep,6)
       }
       if(drive)at([x+r*u,y+r*v,z+s*.167],[0,0,t],()=>box(0,0,0,.07,.067,.10,steel))
     })
   }
   for(let j=0;j<count;j++)wheel(.036+((count-1)*.5-j)*step,h,r,0)
   wheel(front,.722,.30,2);wheel(back,.763,.325,1)
   // Continuous running belt and individually spaced shoes on the high detail model.
   const path=beltPath(sov)
   for(let i=1;i<path.length;i++){
     let [x,y]=path[i-1],[X,Y]=path[i],l=hypot(X-x,Y-y),N=Math.max(1,Math.round(l/.167))
     at([(X+x)/2,(Y+y)/2,z],[0,0,atan2(Y-y,X-x)],()=>{
       box(0,0,0,l+.028,.083,.574,black)
       if(low)return
       for(let j=0;j<N;j++){
         let u=(j+.5)*l/N-l*.5
         box(u,-.006,s*.29,l/N*.884,.101,.049,'s1.48')
         axial(u,.0,s*.309,.023,s*.018,black,6)
         axial(u,.0,s*.319,.012,s*.016,edge,6)
         box(u,-.054,0,l/N*.78,.031,.486,sov?'s1.42':rubber)
         if(y>.11||Math.abs(x)>2.55){
           box(u,-.07,0,.034,.016,.534,edge)

         }
       }
     })
   }
 }
 function grille(x,y,z,l,w,n,along=false){
   box(x,y,z,l,.036,w,black)
   if(low){for(let i=-2;i<=2;i++)box(x+l*i*.184,y+.028,z,.042,.032,w,shade);return}
   for(let i=0;i<n;i++){
     let u=(i+.5)/n-.5
     box(x+(along?0:u*l),y+.031,z+(along?u*w:0),along?l:l*.54/n,.036,along?w*.55/n:w,shade)
   }
   for(let s of sides)box(x,y+.033,z+s*w/2,l,.047,.028,paint)
 }
 function lamp(x,y,z){
   long(x,y,z,.083,.13,deep);long(x+.13,y,z,.079,.025,steel);long(x+.155,y,z,.063,.013,'l1')
   if(fine)for(let off of [.025,.159])line([[off+x,y-.1,z-.1],[off+x,y+.09,z-.1],[off+x,y+.12,z+.08],[off+x,y-.1,z+.1]],.011,shade)
 }
 function hull(){
   part('Hull',O)
   let a=sov?3.43:3.75,b=sov?-3.51:-3.86,w=sov?1.76:1.81
   // Lower glacis, sloping shoulders and raised engine compartment.
   skin([layer(.415,[[b+.47,-1.1],[a-.77,-1.1],[a-.77,1.1],[b+.47,1.1]]),
         layer(.97,[[b,-1.12],[a,-1.12],[a,1.12],[b,1.12]])],deep)
   box((a+b)/2,.978,0,a-b,.096,2.36,shade,.04)
   box((b+1.16)/2,1.142,0,1.16-b,.281,3.036,shade,.062)
   let toe=sov?1.23:1.08, deck=sov?1.36:1.40
   skin([layer(.99,[[b,-1.29],[a,-1.28],[a,1.28],[b,1.29]]),
         layer(deck,[[b+.05,-1.28],[toe,-1.27],[toe,1.27],[b+.05,1.28]])],paint)
   let slope=atan2(deck-.99,a-toe)
   at([(toe+a)/2,(deck+.99)/2,0],[0,0,-slope],()=>{
     let l=hypot(a-toe,deck-.99)
     box(0,.015,0,l+.06,.063,2.55,paint)
     if(fine)for(let s of sides)box(0,.068,1.21*s,l-.07,.066,.054,shade)
     if(sov){
       for(let j=-3;j<=3;j++){
         box(-.04,.081,j*.351,1.61,.098,.338,j%2?shade:paint)
         if(fine){
           box(-.067,.137,j*.351,1.50,.029,.319,paint)
           for(let i of [-.69,.53])up(i,.151,j*.351,.024,.017,light,6)
         }
       }
       box(.854,.072,0,.096,.09,2.51,light)
       if(fine)for(let j=-3;j<=3;j++){
         box(.738,.15,j*.351,.046,.034,.293,shade)
         for(let z of [-.106,.106])up(.738,.169,j*.351+z,.016,.012,edge,6)
       }
     }else{
       box(.52,.06,0,.082,.044,2.28,light)
       if(fine)for(let s of sides){
         box(.937,.049,s*.57,.019,.018,.944,shade)
         for(let i=0;i<8;i++)up(.938,.061,s*(.187+i*.111),.014,.01,light,6)
         line([[.887,.067,.793*s],[.899,.115,.793*s],[1.04,.115,.79*s],[1.05,.07,.79*s]],.018,steel)
         box(.13,.063,s*.995,.282,.055,.16,shade,.016)
         for(let j=0;j<4;j++)up(.025+.07*j,.09,s*.995,.018,.015,light,6)
       }
     }
   })
   up(toe+.32,deck-.028,0,.391,.098,shade,16)
   up(toe+.32,deck+.07,0,.34,.043,paint,16)
   for(let k=-1;k<=1;k++){
     box(toe+.58,deck+.116,k*.152,.128,.092,.142,deep)
     box(toe+.646,deck+.13,k*.152,.013,.05,.121,glass)
   }
   if(fine){
     for(let s of sides){
       let x=a-.312
       line([[x,.921,s*.871],[x+.16,.914,s*.87],[x+.16,.804,s*.87],[x-.055,.792,s*.87]],.038,steel)
       box(x-.056,.849,s*.87,.23,.239,.182,shade)
       box(a-.03,.932,s*.907,.143,.178,.168,deep,.03)
       line([[a,.958,s*.907],[a+.128,.939,s*.907],[a+.126,.835,s*.907],[a,.816,s*.907]],.027,steel)
     }
     box(a-.064,.722,0,.04,.105,.56,deep)
   }
   for(let s of sides){
     wheels(s)
     let z=s*(w-.31)
     box((a+b)*.5,1.144,z,a-b,.217,.641,paint,.053)
     if(fine){
       box(a-.071,1.061,z,.16,.054,.626,shade)
       for(let j=0;j<4;j++)long(a+.006,1.071,z-.221+.144*j,.015,.012,edge,6)
       if(!sov){
         box(2.421,1.268,z,1.573,.049,.571,shade,.045)
         box(2.414,1.297,z,1.526,.031,.523,paint,.035)
         for(let i of [-.558,.558])box(2.414+i,1.314,z,.066,.023,.551,light)
         handle(2.47,1.314,z,.241)
       }
     }
     box(a-.18,1.233,z,.47,.13,.605,shade,.053)
     lamp(a-.229,1.37,z)
     if(!sov)lamp(a-.25,1.37,z+s*.18)
     if(sov){
       for(let i=0;i<3;i++) {
         box(a-.23,.712,s*(.2+i*.41),.086,.526,.398,rubber)
         if(fine)box(a-.18,.926,s*(.2+i*.41),.021,.048,.39,shade)
       }
     }
     at([a-.035,.889,z],[0,0,.115],()=>box(0,0,0,.077,.535,.628,rubber))
     let n=sov?8:7, step=(a-b-(sov?.28:.60))/n
     for(let i=0;i<n;i++){
       let x=a-.072-step*(i+.5),h=sov?.563:(i===n-1?.48:.671)
       let out=s*(w+.019)
       box(x,1.264-h*.5,out,step-.019,h,sov?.067:.117,sov?'r1.67':paint)
       if(sov&&i<3){
         box(x,1.045,out+.079*s,step-.034,.453,.111,shade)
         box(x,1.058,out+.139*s,step-.078,.383,.032,paint)
       }
       if(low)continue
       let zz=out+s*(sov&&i<3?.157:sov?.042:.061)
       box(x,1.247,zz,step-.021,.041,.023,sov?shade:light)
       for(let q of sides){
         box(x+.32*q*step,1.272,out,.117,.055,.146,steel)
         for(let yy of [1.173,1.342-h]) axial(x+.398*q*step,yy,zz,.019,s*.014,sov?steel:shade,6)
       }
       if(!sov&&i<6){
         axial(x-.058,.87,zz,.037,s*.027,shade,6)
         box(x,.89,zz,.124,.119,.029,shade,.01)
         box(x,.895,zz+s*.018,.073,.055,.013,deep)
       }
     }
     if(sov){
       for(let i=0;i<4;i++){
         let x=-2.625+i*1.367
         box(x,1.352,z,1.301,.212,.567,paint,.056)
         box(x,1.463,z,1.27,.028,.556,shade,.037)
         if(fine)for(let q of sides){
           box(x+.426*q,1.485,z,.055,.042,.571,light)
           box(x+.426*q,1.38,z+.29*s,.056,.197,.033,shade)
           box(x+.426*q,1.388,z+.31*s,.071,.068,.022,light)
         }
       }
     }else{
       box(-2.78,1.337,z,2.12,.199,.679,shade)
       grille(-2.988,1.44,z,1.397,.51,16)
     }
     if(!sov&&!a2)for(let x of [1.671,-1.329]){
       for(let u of sides)at([x+.128*u,.936,s*1.895],[0,0,-u*.89],()=>box(0,0,0,.413,.072,.014,black))
     }
     box(b-.033,1.153,z,.097,.18,.527,shade)
     box(b-.09,1.16,z,.02,.084,.226,'a1')
   }
   let motor=sov?-2.51:-2.735
   box(motor,1.39,0,sov?1.92:2.22,.17,2.34,paint,.044)
   for(let s of sides)grille(motor-.195,1.475,.57*s,sov?1.29:1.58,1.04,20)
   box(b-.018,.95,0,.076,.565,2.29,deep)
   for(let j=-1;j<=1;j++){
     box(b-.067,.989,j*.74,.035,.508,.683,black)
     if(fine)for(let k=0;k<10;k++)box(b-.101,.761+k*.05,j*.74,.08,.026,.67,steel)
   }
   if(sov)for(let s of sides){
     let z=s*.943
     axial(-3.68,1.498,z-.421,.278,.842,shade,20)
     for(let i of [-.41,-.24,.24,.41])axial(-3.68,1.498,z+i-.017,.292,.035,light,20)
     if(fine)for(let i of [-.30,.30])line([[-3.27,1.22,z+i],[-3.821,1.173,z+i],[-3.98,1.37,z+i]],.045,deep)
   }
 }


 function cupola(x,y,z,r,chief){
   rim(x,y,z,r,.086,deep)
   let h=chief?.16:.061
   up(x,y+.078,z,r*.935,h,paint,20)
   if(chief||fine)seq(chief?10:6,(_,a)=>{
     at([x,y+.09+h*.45,z],[0,a],()=>{
       box(r*.914,0,0,.055,h*.95,r*.45,deep)
       box(r*.914+.031,0,0,.021,h*.60,r*.39,glass)
     })
   })
   let v=y+.078+h
   rim(x,v,z,r*.98,.056,shade)
   rim(x,v+.056,z,r*.83,.036,paint)
   box(x-r*.786,v+.078,z,.115,.08,.283,deep)
   handle(x+.063,v+.089,z,.144,PI/2)
   if(fine)axial(x-r*.82,v+.122,z-.16,.039,.32,shade,8)
 }
 function scope(x,y,z,w,h,l,side=0){
   at([x,y,z],[0,side],()=>{
     box(0,h*.5,0,l,h,w,paint,.029)
     box(0,h+.012,0,l+.041,.037,w+.026,shade,.02)
     box(l*.5,h*.54,0,.046,h*.67,w*.87,black)
     box(l*.5+.024,h*.54,0,.021,h*.49,w*.76,glass)
     if(fine)box(l*.5+.031,h*.69,0,.021,h*.06,w*.71,'g2')
   })
 }
 function aerial(x,y,z,h){
   up(x,y,z,.058,.149,deep,9,.029)
   tube([x,y+.13,z],[x-.126,y+h,z+.04],low?.015:.011,rubber,6,.005)
   if(fine)for(let k=0;k<3;k++)up(x,y+.053+k*.028,z,.051,.012,steel,8)
 }
 function smoke(x,y,z,s,n){
   at([x,y,z],[0,s*(sov?.87:.55)],()=>{
     box(0,0,0,.16,.159,n*.112,shade)
     for(let j=0;j<n;j++){
       let a=(j-(n-1)/2)*.113,t=sov?.69:.97
       at([0,.025,a],[0,a*.6,t],()=>{
         long(0,0,0,.048,sov?.271:.209,steel,10)
         long(sov?.241:.181,0,0,.052,.041,deep,10)
       })
     }
   })
 }
 function mg(x,y,z,big,angle){
   at([x,y,z],[0,angle,.053],()=>{
     const d=big?.029:.021, l=big?1.075:.79
     up(0,0,0,.052,.239,deep,9)
     box(-.058,.217,0,big?.542:.383,.135,.115,steel)
     box(-.108,.291,0,.301,.027,.119,black)
     long(.121,.225,0,d,l,black,8)
     long(.159,.225,0,d*1.44,.318,steel,8)
     long(l+.072,.225,0,d*1.37,.091,steel,8)
     box(.018,.189,-.156,.252,.203,.18,cloth,.011)
     if(fine){
       line([[-.299,.203,.071],[-.397,.185,.069],[-.397,.257,.069],[-.281,.257,.069]],.013,steel)
       box(-.134,.246,0,.346,.067,.14,black)
       box(.018,.281,-.156,.264,.033,.194,shade)
       box(.026,.165,0,.142,.114,.178,shade)
       for(let s of sides)box(-.345,.211,s*.064,.043,.144,.026,black)
       box(l+.02,.269,0,.023,.074,.023,steel)
       for(let j=0;j<6;j++)axial(.20+j*.045,.231,-.048,.011,.096,voids,6)
       line([[-.185,.28,0],[-.185,.37,0],[-.032,.37,0],[-.032,.28,0]],.012,steel)
     }
   })
 }
 // Stencilled tactical markings are geometry so they also survive the small LOD.
 function numbers(x,y,z,str,s,scale,ink){
   const digits=['abcdef','bc','abged','abgcd','fgbc','afgcd','afgecd','abc','abcdefg','abcdfg']
   at([x,y,z],[0,s<0?PI:0],()=>{
     for(let j=0;j<str.length;j++){
       let u=(j-(str.length-1)*.5)*.173*scale
       for(let ch of digits[Number(str[j])]){
         let i='abcdefg'.indexOf(ch),side=[0,1,1,0,-1,-1,0][i],v=[2,1,-1,-2,-1,1,0][i]
         let a=u+side*.055*scale,b=v*.057*scale,h=scale*(side?.111:.026)/2,w=scale*(side?.026:.124)/2
         face([[a-w,b-h,0],[a+w,b-h,0],[a+w,b+h,0],[a-w,b+h,0]],ink)
       }
     }
   })
 }
 function roll(x,y,z,len,r,angle=0){
   at([x,y,z],[0,angle],()=>{
     long(-len/2,0,0,r,len,cloth,11)
     for(let i of sides){
       long(i*len*.314-.025,0,0,r+.012,.05,deep,11)
       if(fine)long(i*len*.50,0,0,r*.68,.014*i,'c.81',10)
     }
   })
 }
 function east(){
   up(.16,1.392,0,1.196,.151,deep,32)
   const levels=[[1.461,1.25,1.23],[1.598,1.55,1.384],[1.889,1.61,1.411],[2.063,1.478,1.329],[2.179,1.255,1.165],[2.252,1.01,.977]]
   skin(levels.map(([y,a,b])=>seq(low?12:32,(_,t)=>[.127+a*cos(t),y,b*sin(t)])),paint)
   // Radial wedges of Kontakt-5, with hanging rubber flaps on the lower row.
   for(let s of sides){
     for(let i=0;i<5;i++){
       let a=s*(.304+i*.254),w=.442, x=.155+1.565*cos(a),z=1.411*sin(a)
       at([x,1.937,z],[0,a],()=>{
         skin([layer(-.251,[[-.11,-.151],[.299,-w/2],[.299,w/2],[-.11,.151]]),
               layer(-.071,[[-.14,-.151],[.467,-w/2],[.467,w/2],[-.14,.151]]),
               layer(.208,[[-.181,-.15],[-.078,-.193],[-.078,.193],[-.181,.15]])],shade)
         at([.197,.082,0],[0,0,-.485],()=>{
           box(0,0,0,.612,.074,w-.018,paint,.02)
           if(fine){
             for(let k of sides){
               up(.182,.036,k*.129,.024,.021,light,6)
               up(-.143,.036,k*.129,.017,.009,shade,6)
             }
             box(-.169,.04,0,.187,.018,.18,shade,.01)
             box(-.161,.05,0,.123,.01,.123,paint)
             box(.237,.04,0,.021,.014,.381,shade)
           }
         })
         at([.334,-.257,0],[0,0,.305],()=>{
           box(0,0,0,.055,.338,w-.006,tire)
           if(fine){box(.034,.113,0,.022,.037,w-.031,shade);for(let k of sides)long(.04,.111,k*.133,.018,.017,steel,6)}
         })
       })
     }
     // Side lockers, lashings and rear bustle.
     box(-.598,1.896,s*1.329,1.09,.448,.37,shade,.043)
     box(-.598,2.132,s*1.329,1.126,.048,.405,light,.018)
     box(-.598,1.909,s*1.526,1.049,.364,.036,paint)
     numbers(-.594,1.903,s*1.548,'218',s,1.19,white)
     if(fine)for(let x of [-1.041,-.147]){
       box(x,2.072,s*1.554,.067,.126,.036,steel)
       box(x,2.088,s*1.576,.061,.063,.015,light)
     }
     smoke(-.178,2.148,s*1.139,s,4)
     box(-1.284,1.933,s*.872,.53,.477,.509,shade,.049)
     if(fine)line([[-1.569,1.735,s*1.13],[-1.569,2.217,s*1.13],[-1.22,2.217,s*1.348],[-1.18,2.05,s*1.348]],.025,steel)
   }
   box(-1.551,1.94,0,.409,.519,1.415,paint,.079)
   box(-1.551,2.211,0,.468,.052,1.451,shade,.027)
   roll(-1.824,1.832,0,2.19,.146,PI/2)
   cupola(-.072,2.2,.561,.388,true)
   cupola(-.184,2.203,-.541,.361,false)
   scope(.714,2.114,-.634,.438,.323,.443)
   scope(.439,2.203,.504,.303,.243,.27,.08)
   up(.493,2.226,-.128,.106,.164,shade,12)
   aerial(-.821,2.233,.812,1.538)
   if(fine){
     for(let i=0;i<6;i++)box(-1.005+i*.077,2.249,-.344,.064,.081,.395,shade)
     long(1.547,2.11,.418,.173,.31,shade,16)
     long(1.856,2.11,.418,.149,.042,deep,16)
     long(1.897,2.11,.418,.126,.019,'g.58',16)
     for(let k=-1;k<=1;k++)box(1.919,2.11+.057*k,.418,.009,.014,.215,steel)
     for(let k=-1;k<=1;k++)box(1.919,2.11,.418+.057*k,.009,.212,.014,steel)
     for(let s of sides)for(let j=0;j<3;j++)at([.451-j*.273,2.183,1.006*s],[s*-.288,0,0],()=>{
       box(0,0,0,.251,.056,.283,shade)
       box(0,.034,0,.222,.036,.244,paint)
     })
     for(let s of sides)handle(-.911,2.241,s*.577,.281)
     line([[-1.311,2.15,.43],[-1.12,2.476,.43],[-1.12,2.476,-.599],[-1.311,2.15,-.599]],.019,steel)
   }
   mg(-.119,2.529,.886,true,.102)
 }
 function west(){
   up(.16,1.375,0,1.288,.187,deep,28)
   // The Abrams cheek facets are deliberately asymmetric on either side of the narrow mantlet.
   const skirt=[[-2.143,-1.233],[.813,-1.453],[1.989,-.416],[1.989,.407],[.997,1.433],[-2.143,1.233]]
   const belt=[[-2.309,-1.32],[.857,-1.58],[2.161,-.435],[2.161,.421],[1.05,1.563],[-2.309,1.328]]
   const roof=[[-2.291,-1.27],[.673,-1.423],[1.799,-.415],[1.799,.41],[.877,1.407],[-2.291,1.266]]
   skin([layer(1.517,skirt),layer(1.716,belt),layer(2.342,roof)],paint)
   prism(roof,2.339,.035,light)
   // Enlarged overhang behind the ring.
   box(-1.82,2.01,0,1.535,.729,2.472,paint,.083)
   box(-2.603,2.013,0,.071,.631,2.411,shade)
   if(fine)for(let s of sides){
     let a=s>0?.762:.854
     at([s>0?1.445:1.335,2.069,s*.936],[0,s*a,.335],()=>{
        box(.015,0,0,.038,.192,.321,shade,.01)
        box(.041,0,0,.031,.137,.282,paint)
        for(let j of sides)long(.054,0,.098*j,.019,.013,light,6)
     })
   }
   for(let i of [-1,0,1]){
     let z=i*.763
     box(-1.843,2.399,z,1.302,.045,.747,deep,.02)
     box(-1.843,2.427,z,1.246,.043,.699,paint,.028)
     if(fine){
       for(let k of sides)for(let q of sides)up(-1.843+k*.512,2.448,z+q*.281,.022,.013,light,6)
       handle(-2.317,2.447,z,.172,PI/2)
     }
   }
   for(let s of sides){
     at([-.839,1.984,s*1.453],[0,.076*s],()=>{
       box(-.13,0,0,2.339,.471,.267,shade,.053)
       box(-.129,.236,0,2.377,.055,.308,light,.035)
       box(-.112,.005,.143*s,2.303,.394,.045,paint)
       if(fine)for(let j of [-1.15,-.602,.387,.915]){
         box(j,.19,s*.172,.063,.147,.043,shade)
         box(j,.154,s*.198,.048,.057,.018,light)
       }
       if(!a2){
         for(let u of sides)at([-.136+u*.117,.01,.175*s],[0,0,-u*.79],()=>box(0,0,0,.385,.056,.015,black))
       }else numbers(-.126,-.007,s*.174,'32',s,1.18,'w.81')
       if(fine){
         for(let i of [-1.22,1.02])tube([i,-.221,s*.121],[i,-.221,s*.238],.024,shade)
         long(-1.22,-.221,s*.238,.023,2.24,shade,8)
       }
     })

     for(let k of [0,1])smoke(.579+k*.088,1.964+.135*k,s*1.495,s,3)
     aerial(-1.038,2.332,s*1.192,s>0?1.812:1.439)
     if(fine){
       for(let j of [0,1,2])box(-.995-j*.115,2.299,1.34*s,.076,.135,.183,deep,.017)
       handle(.164,2.374,s*1.22,.321)
       // Tow cable, lifting eyes and side stowage.
       line([[-2.515,1.806,s*1.369],[-2.467,1.56,s*1.209],[-.857,1.56,s*1.347],[.466,1.666,s*1.495]],.024,steel)
       for(let i=0;i<3;i++){
         let x=-2.10+i*.244
         box(x,2.199,s*1.536,.222,.461,.237,cloth,.044)
         box(x,2.274,s*1.66,.216,.148,.042,'c1.24',.016)
         box(x,2.184,s*1.686,.037,.152,.031,deep)
       }
     }
   }
   // Open bustle rack, without modern TUSK fittings.
   box(-2.918,1.694,0,.742,.067,3.064,deep,.061)
   for(let h of [1.762,1.964,2.192]){
     if(h===1.964&&low)continue
     line([[-2.017,h,-1.53],[-3.285,h,-1.53],[-3.285,h,1.53],[-2.017,h,1.53]],.027,shade)
   }
   if(fine)for(let k=-6;k<=6;k++)box(-3.277,1.948,k*.253,.034,.498,.036,shade)
   for(let s of sides){
     box(-2.816,1.941,s*1.523,.062,.50,.042,shade)
     box(-2.887,1.918,s*.936,.462,.383,.659,cloth,.064)
     if(fine)for(let i of sides)box(-2.887,1.928,s*.936+i*.186,.484,.402,.051,deep)
   }
   roll(-2.971,1.898,0,1.042,.188,PI/2)
   if(fine)roll(-2.854,2.273,-.483,1.645,.154,PI/2)
   cupola(-.297,2.363,.655,.41,!a2)
   cupola(-.289,2.363,-.643,.374,false)
   scope(.659,2.37,.659,.531,.374,.56)
   if(a2){
     // Independent thermal viewer on the left front.
     rim(.687,2.37,-.692,.268,.144,deep)
     up(.687,2.514,-.692,.199,.416,paint,20)
     rim(.687,2.902,-.692,.217,.073,shade)
     scope(.819,2.57,-.756,.275,.263,.17,-.38)
     for(let j=-2;j<=2;j++)scope(.041,2.505,.654+j*.125,.112,.092,.103,j*.145)
   }else{
     rim(.667,2.376,-.685,.242,.053,shade)
     if(fine)seq(8,(_,t)=>up(.667+.203*cos(t),2.428,-.685+.203*sin(t),.017,.018,edge,6))
   }
   mg(-.016,a2?2.596:2.672,.879,true,.094)
   mg(-.083,2.508,-1.004,false,-.186)
   if(fine){
     scope(.297,2.374,-.245,.20,.106,.208)
     for(let s of sides)handle(1.387,2.372,s*.578,.137)
     for(let j=0;j<10;j++)box(-.958+j*.06,2.385,0,.023,.03,.468,deep)
   }
 }


 function gun(){
   const y=sov?1.925:1.984, x=sov?1.45:1.782, end=sov?6.29:5.99
   part('Gun',[x,y,0],'Turret')
   if(sov){
     axial(1.566,y,-.364,.304,.728,deep,16)
     long(1.564,y,0,.336,.613,cloth,12,.163)
     if(fine)for(let i=0;i<6;i++)long(1.677+i*.081,y,0,.312-i*.022,.06,'c.87',13,.289-i*.022)
   }else{
     axial(1.914,y,-.414,.364,.828,deep,14)
     box(2.04,y,0,.614,.59,.783,shade,.066)
     box(2.331,y,0,.106,.533,.705,paint,.032)
     long(2.37,y,0,.21,.208,deep,16,.142)
     long(2.355,y,.257,.051,.058,black)
     if(fine)for(let s of sides)for(let u of sides)long(2.38,y+.193*u,.289*s,.024,.016,light,6)
   }
   const start=sov?2.134:2.542, bore=sov?4.366:4.017, m=sov?shade:paint
   long(start,y,0,.112,end-start-.094,m,16,.089)
   for(let [a,b,r] of [[start,bore-.336,.126],[bore+.34,end-.29,.107]]){
     long(a,y,0,r,b-a,m,16,r-.012)
     if(fine){
       for(let f of [0,.49,.977])long(a+f*(b-a),y,0,r*(1.095-.093*f),.047,light,16)
       long(a,y+.104,0,.011,b-a,deep,5)
     }
   }
   let v=y+(sov?0:.034)
   long(bore-.394,v,0,.113,.101,m,16,.176)
   long(bore-.293,v,0,.176,.546,m,16)
   long(bore+.253,v,0,.176,.121,m,16,.111)
   if(fine)for(let i of [-.28,.216])long(bore+i,v,0,.179,.032,shade,16)
   long(end-.262,y,0,.114,.262,steel,16)
   long(end-.167,y,0,.119,.143,m,16)
   long(end,y,0,.077,.003,voids,16)
   if(!sov)box(end-.112,y+.132,0,.172,.081,.123,shade,.016)
 }
 hull()
 part('Turret',[.16,1.46,0],'Hull')
 sov?east():west()
 gun()
 return {id,parts,base,low}
}
module.exports={beltPath,model,seq,unit,sub,dot,mul,cross,add}
