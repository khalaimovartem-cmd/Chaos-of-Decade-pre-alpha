// Binary Clausewitz @@b@ files. Repeated child names represent submeshes.
const assert=require('node:assert/strict')
const raw=v=>Buffer.from(v,'ascii')
const ints=a=>Buffer.from(new Int32Array(a).buffer)
class Writer {
  pieces=[raw('@@b@')]
  node(depth,name){
    this.pieces.push(raw('['.repeat(depth)+name+'\0'));return this
  }
  field(k,t,data){
    this.pieces.push(raw('!'+String.fromCharCode(k.length)+k+t),data)
    return this
  }
  i(k,v){return this.field(k,'i',ints([v.length,...v]))}
  f(k,v){
    assert(v.every(Number.isFinite),k)
    return this.field(k,'f',Buffer.concat([ints([v.length]),Buffer.from(new Float32Array(v).buffer)]))
  }
  s(k,v){return this.field(k,'s',Buffer.concat([ints([1,v.length+1]),raw(v+'\0')]))}
  bytes(){return Buffer.concat(this.pieces)}
}
function parse(b){
  assert.equal(b.toString('ascii',0,4),'@@b@')
  const stack=[{name:'',data:{},children:[]}]
  let p=4
  function int(){const v=b.readInt32LE(p);p+=4;return v}
  function str(n){assert(n>=0&&p+n<=b.length);const s=b.toString('latin1',p,p+n);p+=n;return s.replace(/\0$/,'')}
  while(p<b.length){
    if(b[p]===91){
      let d=0
      while(b[p]===91){p++;d++}
      const name=str(b.indexOf(0,p)+1-p)
      assert(d<=stack.length&&name)
      const child={name,data:{},children:[]}
      stack.length=d;stack[d-1].children.push(child);stack.push(child)
    }else{
      assert.equal(b[p++],33,'Property at '+(p-1))
      const k=str(b[p++]),t=str(1),n=int(),a=[]
      assert('ifs'.includes(t)&&n>=0&&n<=b.length)
      for(let j=0;j<n;j++){
        if(t==='s')a.push(str(int()))
        else if(t==='i')a.push(int())
        else{a.push(b.readFloatLE(p));p+=4}
      }
      stack.at(-1).data[k]=a
    }
  }
  assert.equal(p,b.length)
  return stack[0]
}
module.exports={Writer,parse}
