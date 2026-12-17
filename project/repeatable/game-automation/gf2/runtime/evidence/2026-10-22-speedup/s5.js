// pass duration: OpenRemote-already-open line -> next FinishMission probe (1753838850004, last probe of a BackTitle pass)
const fs=require('fs'),path=require('path');
const D='//192.168.14.14/OldData/00 Old Game Log/Record/Detail';
const durs=[];let files=0;
for(const f of fs.readdirSync(D).filter(f=>/^GF2_\d{4}-\d\d-\d\d_Log\.txt$/.test(f))){
  files++;const L=fs.readFileSync(path.join(D,f),'utf8').split(/\r?\n/).reverse();
  let t0=null;
  for(const l of L){const m=/^(\d\d):(\d\d):(\d\d)_(.*)$/.exec(l);if(!m)continue;const s=+m[1]*3600+ +m[2]*60+ +m[3];const t=m[4];
    if(t.indexOf('OpenRemote already open')===0){t0=s;}
    else if(t0!==null&&t.indexOf('1753838850004.png')>0){const d=s-t0;if(d>=0&&d<300)durs.push(d);t0=null;}
  }
}
durs.sort((a,b)=>a-b);const q=p=>durs[Math.min(durs.length-1,Math.floor(p*durs.length))];
const sum=durs.reduce((a,b)=>a+b,0);
const out=['files='+files+' passes='+durs.length+' p10='+q(.1)+' p50='+q(.5)+' p90='+q(.9)+' max='+q(1)+' mean='+(sum/durs.length).toFixed(1)+'s total='+(sum/60).toFixed(0)+'min'];
fs.writeFileSync('s5-result.txt',out.join('\n')+'\n');console.log(out.join('\n'));
