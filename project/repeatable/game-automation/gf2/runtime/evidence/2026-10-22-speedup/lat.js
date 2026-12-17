// latency (gap since previous detail line) of Found vs Not Found for chosen templates
const fs=require('fs'),path=require('path');
const D='//192.168.14.14/OldData/00 Old Game Log/Record/Detail';
const ids=process.argv.slice(2);
const res={};ids.forEach(i=>res[i]={F:[],N:[]});
for(const f of fs.readdirSync(D).filter(f=>/^GF2_\d{4}-\d\d-\d\d_Log\.txt$/.test(f))){
  const L=fs.readFileSync(path.join(D,f),'utf8').split(/\r?\n/).reverse();
  let prev=null;
  for(const l of L){const m=/^(\d\d):(\d\d):(\d\d)_(.*)$/.exec(l);if(!m)continue;const s=+m[1]*3600+ +m[2]*60+ +m[3];
    for(const id of ids){ if(m[4].indexOf('exist] ')>0&&m[4].indexOf(id)>0){const g=prev===null?0:s-prev; if(g<0)continue; (m[4].indexOf('Not Found')>0?res[id].N:res[id].F).push(g);} }
    prev=s;}
}
const q=(a,p)=>{if(!a.length)return '-';a=a.slice().sort((x,y)=>x-y);return a[Math.min(a.length-1,Math.floor(p*a.length))]};
for(const id of ids){const r=res[id];console.log(id,'Found n='+r.F.length,'gap p50='+q(r.F,.5),'p90='+q(r.F,.9),'p99='+q(r.F,.99),'max='+q(r.F,1),'| NotFound n='+r.N.length,'gap p50='+q(r.N,.5),'p90='+q(r.N,.9));}
