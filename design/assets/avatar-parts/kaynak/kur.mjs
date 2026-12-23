import fs from 'fs';import {fileURLToPath} from 'url';import {REG,PL,HEADA,BODYA,FIG} from './lib.mjs';import {RENK} from './renk.mjs';
import './taban.mjs';import './yuz.mjs';
for(const m of ['sac','baslik','sakal','kiyafet','aksesuar','zemin','amblem'])if(fs.existsSync(new URL(m+'.mjs',import.meta.url)))await import('./'+m+'.mjs');
// Cikti klasoru: CIKTI ortam degiskeni, yoksa kaynak/cikti/ (depoya girmez).
export const D=(process.env.CIKTI||fileURLToPath(new URL('cikti/',import.meta.url))).replace(/\\/g,'/').replace(/\/?$/,'/');
fs.mkdirSync(D+'figures',{recursive:true});
const SENT={skin:'#FF00F1',primary:'#FF00F2',secondary:'#FF00F3',accent:'#FF00F4',hair:'#FF00F5',detail:'#FF00F6',backdrop:'#FF00F7',backdropAlt:'#FF00F8',eyeWhite:'#FF00F9'};
export const col=(s,c)=>s.replace(/\{(\w+)\}/g,(m,k)=>{if(!c[k])throw Error('renk '+k);return c[k]});
let uid=0;
export const colors=o=>{const s=RENK.skin['skin.'+(o.skin||'t2')],p=RENK.palette[o.pal||'lacivert'];return {skin:s.base,detail:s.detail,eyeWhite:'#FFFFFF',hair:RENK.hair[o.hairc||'koyu_kahve'],...p,...(o.over||{})}};
export const artsOf=(o)=>{const parts=['body','head',o.bg&&'bg.'+o.bg,o.hair&&'hair.'+o.hair,o.hw&&'headwear.'+o.hw,o.beard&&'beard.'+o.beard,o.face&&'face.'+o.face,o.outfit&&'outfit.'+o.outfit,...(o.acc?[].concat(o.acc).map(a=>'acc.'+a):[])].filter(Boolean);
 let a=REG.filter(q=>parts.includes(q.part)&&(!q.figures||q.figures.includes(o.fig)));for(const p of parts)if(!a.some(q=>q.part==p))throw Error(`yok: ${p} (${o.fig})`);
 const cov=new Set(a.flatMap(q=>q.covers||[]));const uh=cov.has('hair.front')&&!cov.has('hair.underhat');return a.filter(q=>q.when=='covered'?uh:!cov.has(q.layer)).sort((x,y)=>x.zIndex-y.zIndex)};
export const svgOf=(o)=>{const cl=colors(o),u='u'+(uid++);const b=artsOf(o).map(q=>{let t='';if(!q.suf){const p=PL[o.fig],m=HEADA.includes(q.anchor)?p.head:BODYA.includes(q.anchor)?p.body:null;if(m&&(m[0]!=1||m[1]||m[2]))t=` transform="matrix(${m[0]} 0 0 ${m[0]} ${m[1]} ${m[2]})"`}
  return `<g${t}>${col(q.body,cl)}</g>`}).join('').replace(/id="(\w+)"/g,`id="$1${u}"`).replace(/url\(#(\w+)\)/g,`url(#$1${u})`);
 return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 280 280"><defs><clipPath id="d${u}"><circle cx="140" cy="140" r="140"/></clipPath></defs><g clip-path="url(#d${u})">${o.bg?'':`<rect width="280" height="280" fill="${cl.backdrop}"/>`}${b}</g></svg>`};
export const raw=(id,cl={})=>{const q=REG.find(q=>q.id==id);const u='u'+(uid++);return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 280 280">${col(q.body,cl).replace(/id="(\w+)"/g,`id="$1${u}"`).replace(/url\(#(\w+)\)/g,`url(#$1${u})`)}</svg>`};
export const page=(name,items,w,cols,gap=10)=>{const lab=items.some(i=>i.l);fs.writeFileSync(D+name+'.html',`<!doctype html><body style="margin:0;background:#fff;font:11px sans-serif;color:#555"><div style="display:grid;grid-template-columns:repeat(${cols},${w}px);gap:${gap}px;padding:${gap}px">${items.map(i=>`<div><div style="width:${w}px;height:${w}px">${i.s||''}</div>${lab?`<div style="text-align:center;height:14px;overflow:hidden">${i.l||''}</div>`:''}</div>`).join('')}</div>`);
 const rows=Math.ceil(items.length/cols);console.log(name,cols*(w+gap)+gap,rows*(w+gap+(lab?14:0))+gap)};
export const emit=()=>{const seen={};for(const q of REG){const s=q.id=='body'?'':'';const pre=q.id.split('.')[0];const dir=['body','head'].includes(pre)?'base':pre;fs.mkdirSync(D+'svg/'+dir,{recursive:true});const t=`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 280 280">\n${col(q.body,SENT)}\n</svg>\n`;
  const n=(t.match(/<[a-zA-Z]/g)||[]).length,pc=Math.max(0,...[...t.matchAll(/ d="([^"]+)"/g)].map(m=>(m[1].match(/[A-Za-z]/g)||[]).length));
  if(t.length>64000||n>100||pc>2000||/NaN|undefined/.test(t)||/<(filter|text|image|style|use)/.test(t))console.log('SINIR',q.id,t.length,n,pc,/NaN|undefined/.test(t));
  fs.writeFileSync(`${D}svg/${dir}/${q.id}.svg`,t)}
 const man={viewBox:280,placements:Object.fromEntries(FIG.map(k=>['figure.'+k,PL[k]])),arts:REG.map(({id,part,layer,zIndex,anchor,figures,covers,when})=>({id,part,layer,zIndex,anchor,...(figures?{figures}:{}),...(covers?{covers}:{}),...(when?{when}:{})}))};
 fs.writeFileSync(D+'manifest.json',JSON.stringify(man,null,1));fs.writeFileSync(D+'renkler.json',JSON.stringify(RENK,null,2));console.log('cizim',REG.length)};

export const emblem=(o)=>{const cl=colors(o);const ids=['frame.'+o.frame,o.pat&&'pat.'+o.pat,'motif.'+o.motif].filter(Boolean);const u='u'+(uid++);return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 280 280">'+ids.map(i=>'<g>'+col(REG.find(q=>q.id==i).body,cl)+'</g>').join('').replace(/id="(\w+)"/g,(m,a)=>'id="'+a+u+'"').replace(/url\(#(\w+)\)/g,(m,a)=>'url(#'+a+u+')')+'</svg>'};
