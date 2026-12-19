const {unit,dot,cross}=require('./geometry.cjs')
// Bake hemispherical visibility into vertex colour by rasterising orthographic depth maps.
function visibility(tris,low){
 const points=[], N=low?384:576, S=N/13
 for(const f of tris){
   f.idx=points.length;points.push(...f.p)
   f.ao=[0,0,0];f.weight=0
 }
 let coords=new Float32Array(points.length*3), buffer=new Float32Array(N*N)
 const samples=low?18:36
 for(let i=0;i<samples;i++){
   let h=(i+.5)*2/samples-1, r=Math.sqrt(1-h*h),t=i*2.3999632
   let d=[r*Math.cos(t),h,r*Math.sin(t)],right=unit(cross([0,1,0],d)),up=cross(d,right)
   buffer.fill(-100)
   for(let j=0;j<points.length;j++){
     let p=points[j]
     coords[j*3]=dot(p,right)*S+N/2;coords[j*3+1]=dot(p,up)*S+N/2;coords[j*3+2]=dot(p,d)
   }
   for(let j=0;j<coords.length;j+=9){
     const x=coords[j],y=coords[j+1],z0=coords[j+2],a=coords[j+3],b=coords[j+4],c=coords[j+6],e=coords[j+7]
     let dx=a-x,dy=b-y,du=c-x,dv=e-y,det=dx*dv-dy*du
     if(det<.001)continue
     let dz=coords[j+5]-z0,dw=coords[j+8]-z0
     const endX=Math.floor(Math.max(a,c,x)),endY=Math.floor(Math.max(b,e,y)),x0=Math.ceil(Math.min(a,c,x))
     for(let v=Math.ceil(Math.min(b,e,y));v<=endY;v++)for(let u=x0;u<=endX;u++){
       let f=(u-x)*dv-(v-y)*du,g=(v-y)*dx-(u-x)*dy
       if(f<0||g<0||f+g>det)continue
       let depth=z0+(f*dz+g*dw)/det,k=v*N+u
       if(depth>buffer[k])buffer[k]=depth
     }
   }
   for(const f of tris){
     let w=dot(f.n,d)
     if(w<=.05)continue
     f.weight+=w
     for(let k=0;k<3;k++){
       let j=3*(f.idx+k)
       let depth=buffer[Math.round(coords[j])+N*Math.round(coords[j+1])]
       if(depth-coords[j+2]<.023/w)f.ao[k]+=w
     }
   }
 }
}
module.exports=visibility
