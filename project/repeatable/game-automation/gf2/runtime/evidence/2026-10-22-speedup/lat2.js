// Found-gap distribution of a probe, grouped by the previous detail line (id)
const fs=require('fs'),path=require('path');
const D='//192.168.14.14/OldData/00 Old Game Log/Record/Detail';
const target=process.argv[2];const by={};
for(const f of fs.readdirSync(D).filter(f=>/^GF2_\d{4}-\d\d-\d\d_Log\.txt$/.test(f))){
  const L=fs.readFileSync(path.join(D,f),'utf8').split(/\r?\n/).reverse();let prev=null,pt='';
  for(const l of L){const m=/^(\d\d):(\d\d):(\d\d)_(.*)$/.exec(l);if(!m)continue;const s=+m[1]*3600+ +m[2]*60+ +m[3];
    if(prev!==null&&m[4].indexOf(target)>0&&m[4].indexOf('[pic_click]')===0){
      const g=s-prev;if(g>=0){const pm=/([0-9]{10,}(?:-1)?)\.png|^([A-Za-z ]+)/.exec(pt.replace(/^\[pic_click\]\[\w+\] (Found|Not Found): /,''));
        const key=(m[4].indexOf('Not Found')>0?'NF ':'F  ')+(pm?(pm[1]||pm[2]):'?')+' '+(pt.indexOf('Not Found')>0?'(prevNF)':'(prevF)');(by[key]=by[key]||[]).push(g);}}
    prev=s;pt=m[4];}
}
const q=(a,p)=>{a=a.slice().sort((x,y)=>x-y);return a[Math.min(a.length-1,Math.floor(p*a.length))]};
for(const k of Object.keys(by).sort((a,b)=>by[b].length-by[a].length).slice(0,10)){const a=by[k];console.log(k,'n='+a.length,'min='+q(a,0),'p50='+q(a,.5),'p90='+q(a,.9),'max='+q(a,1));}
