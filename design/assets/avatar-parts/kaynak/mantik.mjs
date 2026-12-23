import {artsOf} from './kur.mjs';import {REG} from './lib.mjs';import {HK,HE} from './sac.mjs';import {BO,SAP,TAK} from './baslik.mjs';
let n=0,bad=[];for(const k of ['kadin','kiz','erkek','erkek_cocuk']){const K=k[0]=='k';for(const q of K?HK:HE)for(const b of [null,...SAP,...(K?BO:TAK)]){n++;const a=artsOf({fig:k,hair:q,hw:b||undefined}).filter(z=>z.part=='hair.'+q),u=a.filter(z=>z.when).length,fr=a.filter(z=>!z.when&&z.layer=='hair.front').length;
 const exp=!b||b=='bandana'?[0,1]:BO.includes(b)?[0,0]:q=='dazlak'?[0,0]:[1,0];if(u!=exp[0]||fr!=exp[1]||(BO.includes(b)&&a.length))bad.push([k,q,b,u,fr])}}
console.log('mantik',n,'hatali',bad.length,bad.slice(0,5));console.log(REG.filter(q=>q.when).map(q=>q.id+(q.suf?'':' ['+q.figures+']')).join('\n'));
