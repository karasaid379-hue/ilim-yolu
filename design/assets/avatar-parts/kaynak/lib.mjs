// Ortak yardimcilar. Butun yollar mutlak komutludur (M L H V C Q A Z).
export const r=n=>+(+n).toFixed(1);
export const lens=(p,w)=>{const [a,b,c,d,e,f,g,h]=p;const L=Math.hypot(g-a,h-b)||1;const nx=-(h-b)/L*w*.67,ny=(g-a)/L*w*.67;
 return `M${r(a)} ${r(b)}C${r(c+nx)} ${r(d+ny)} ${r(e+nx)} ${r(f+ny)} ${r(g)} ${r(h)}C${r(e-nx)} ${r(f-ny)} ${r(c-nx)} ${r(d-ny)} ${r(a)} ${r(b)}Z`};
export const W='#6E2612',N='#8A3414',R='#E2685C',LIP='#C24A48',MOUTH='#6B2320';
const op=(k,o)=>o==null||o===1?'':` ${k}="${r2(o)}"`;const r2=n=>+(+n).toFixed(2);
export const f=(d,c,o)=>`<path d="${d}" fill="${c}"${op('fill-opacity',o)}/>`;
export const fe=(d,c,o)=>`<path d="${d}" fill="${c}"${op('fill-opacity',o)} fill-rule="evenodd"/>`;
export const st=(d,c,w,o)=>`<path d="${d}" fill="none" stroke="${c}" stroke-width="${w}"${op('stroke-opacity',o)} stroke-linecap="round" stroke-linejoin="round"/>`;
export const ln=(ps,w,c='#000',o=.2)=>f(ps.map(p=>lens(p,w)).join(''),c,o);
export const mir=s=>`${s}<g transform="matrix(-1 0 0 1 280 0)">${s}</g>`;
export const c=(x,y,q,col,o)=>`<circle cx="${r(x)}" cy="${r(y)}" r="${r(q)}" fill="${col}"${op('fill-opacity',o)}/>`;
export const el=(x,y,a,b,col,o)=>`<ellipse cx="${r(x)}" cy="${r(y)}" rx="${r(a)}" ry="${r(b)}" fill="${col}"${op('fill-opacity',o)}/>`;
export const circ=(x,y,q)=>`M${r(x-q)} ${r(y)}A${r(q)} ${r(q)} 0 1 1 ${r(x+q)} ${r(y)}A${r(q)} ${r(q)} 0 1 1 ${r(x-q)} ${r(y)}Z`;
// yol noktalarini fn ile tasi
export const wd=(d,fn,rs=1)=>{const t=d.match(/[MLHVCQAZ]|-?(?:\d+\.?\d*|\.\d+)/g);let i=0,o='',cmd,x=0,y=0;const n=()=>+t[i++];const pt=()=>{x=n();y=n();const q=fn(x,y);return r(q[0])+' '+r(q[1])};
 while(i<t.length){if(/[A-Z]/.test(t[i]))cmd=t[i++];
  if(cmd=='Z'){o+='Z';continue}
  if(cmd=='M'){o+='M'+pt();cmd='L'}else if(cmd=='L')o+='L'+pt();
  else if(cmd=='H'){x=n();const q=fn(x,y);o+='L'+r(q[0])+' '+r(q[1])}
  else if(cmd=='V'){y=n();const q=fn(x,y);o+='L'+r(q[0])+' '+r(q[1])}
  else if(cmd=='C')o+='C'+pt()+' '+pt()+' '+pt();
  else if(cmd=='Q')o+='Q'+pt()+' '+pt();
  else if(cmd=='A'){const a=n(),b=n(),k=n(),l=n(),s=n();o+=`A${r(a*rs)} ${r(b*rs)} ${k} ${l} ${s} `+pt()}
  else throw Error('komut '+cmd+' '+d.slice(0,60))}
 return o};
// bir svg parcasindaki butun koordinatlari tasi (x=140'a gore simetrik fn; ayna gruplari bozulmaz)
export const warp=(s,fn,rs=1)=>s.replace(/ d="([^"]+)"/g,(m,d)=>` d="${wd(d,fn,rs)}"`)
 .replace(/cx="([^"]+)" cy="([^"]+)"/g,(m,x,y)=>{const q=fn(+x,+y);return `cx="${r(q[0])}" cy="${r(q[1])}"`})
 .replace(/ (r|rx|ry)="([^"]+)"/g,(m,k,v)=>` ${k}="${r(v*rs)}"`)
 .replace(/stroke-width="([^"]+)"/g,(m,v)=>`stroke-width="${r(v*Math.sqrt(rs))}"`);
export const at=(d,x,y,s=1,deg=0,fx=1)=>{const a=deg*Math.PI/180,C=Math.cos(a)*s,S=Math.sin(a)*s;return wd(d,(u,v)=>{const p=u*C-v*S,q=u*S+v*C;return [x+p*fx,y+q]},s)};
export const REG=[];
export const Z={background:0,'headwear.back':10,'hair.back':20,'outfit.back':25,body:30,outfit:40,'accessory.neck':45,head:50,face:60,facialHair:70,'accessory.face':75,'hair.front':80,'headwear.front':90,'accessory.head':95,'accessory.hand':100,'emblem.frame':0,'emblem.pattern':10,'emblem.motif':20};
export const FIG=['kiz','erkek_cocuk','kadin','erkek'];
export const add=(id,layer,anchor,body,o={})=>{if(REG.some(q=>q.id==id))throw Error('cift '+id);
 const suf=FIG.find(k=>id.endsWith('.'+k));const part=id.replace(suf?'.'+suf:'','').replace(/\.(back|front|underhat)$/,'');
 REG.push({id,part,layer,zIndex:Z[layer],anchor,figures:o.figures||(suf?[suf]:null),covers:o.covers||null,when:o.when||null,body,suf})};
// cocuk yerlesimleri
export const PL={kiz:{head:[1,0,12],body:[.8,28,38]},erkek_cocuk:{head:[1,0,12],body:[.8,28,38]},kadin:{head:[1,0,0],body:[1,0,0]},erkek:{head:[1,0,0],body:[1,0,0]}};
export const HEADA=['head_top','face_center'],BODYA=['body','neck','hand_front'];
// erkek kiyafet koordinatindan digerlerine
export const BODYMAP={erkek:(x,y)=>[x,y],kadin:(x,y)=>[140+(x-140)*.85,y+1],erkek_cocuk:(x,y)=>[140+(x-140)*.79,y*.8+38],kiz:(x,y)=>[140+(x-140)*.7,y*.8+38.6]};
const lerp=(P,v)=>{for(let i=1;i<P.length;i++)if(v<=P[i][0]||i==P.length-1){const [a,b]=P[i-1],[p,q]=P[i];return b+(v-a)*(q-b)/(p-a)}};
// kadin -> kiz: basortusu ve uzun sac icin dogrusal olmayan yerlesim
export const kizWarp=(x,y)=>[140+(x-140)*lerp([[0,1],[150,1],[215,.83],[400,.8]],y),lerp([[0,12],[112,124],[176,174.6],[225,217],[400,360]],y)];
export const kizHair=(x,y)=>[140+(x-140)*lerp([[0,1],[140,1],[215,.84],[400,.8]],y),lerp([[0,12],[140,152],[245,240],[400,390]],y)];
