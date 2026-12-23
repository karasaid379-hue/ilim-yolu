// 16 hazir figur: parcalardan kurulur, renkler yerlesik, tek SVG
import fs from 'fs';import {REG,f,fe,st,c,el,ln,mir,warp,at,circ,lens,r,W,kizWarp} from './lib.mjs';import {col,D} from './kur.mjs';import {RENK} from './renk.mjs';import {faceOf,G} from './yuz.mjs';
const B=id=>{const q=REG.find(q=>q.id==id);if(!q)throw Error('yok '+id);return q.body};
const HR=RENK.hair,SK=k=>({skin:RENK.skin['skin.'+k].base,detail:RENK.skin['skin.'+k].detail});
const g=(s,m)=>m?`<g transform="matrix(${m[0]} 0 0 ${m[0]} ${m[1]} ${m[2]})">${s}</g>`:s;
const KH=[1,0,12];
export const FG={};
const fig=(n,layers,cl)=>{const s=layers.filter(Boolean).map(l=>Array.isArray(l)?col(l[0],{eyeWhite:'#FFFFFF',...cl,...l[1]}):col(l,{eyeWhite:'#FFFFFF',...cl})).join('');
 FG[n]=`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 280 280"><defs><clipPath id="daire"><circle cx="140" cy="140" r="140"/></clipPath></defs><g clip-path="url(#daire)"><rect width="280" height="280" fill="${cl.backdrop}"/>${s}</g></svg>\n`};
const Z={sari:'#F7ECCB',seftali:'#F8E0D2',nane:'#DDEFE3',mavi:'#D9E8F5',lavanta:'#E6E0F2',turkuaz:'#D5ECEA'};
/* genc: cocukla yetiskin arasi yerlesim ve yuz */
const hG=(x,y)=>[x,y<100?y+6:106+(y-100)*.923],bG=(x,y)=>[140+(x-140)*.89,y*.9+19],oG=(x,y)=>[140+(x-140)*.91,y*.9+18];
const sG=(x,y)=>{const q=kizWarp(x,y);return [(x+q[0])/2,(y+q[1])/2]};
G.erkek_genc={ex:21.8,ey:120.5,rx:4.9,ry:6.6,my:151,ms:.93,by:-.4,bs:.92,lash:0,lip:0,cx:33.5,cy:140,ny:5};
G.kadin_genc={ex:21.3,ey:121,rx:4.9,ry:6.5,my:151.5,ms:.92,by:-.8,bs:.92,lash:.9,lip:1,cx:33,cy:141,ny:5};
G.erkek_dede={...G.erkek,bs:1.1,by:-.5};G.kadin_nine={...G.kadin};

/* dede */
const ince=(ps,w=1.5,o=.34)=>ln(ps,w,W,o);
const kaz=mir(ince([[104,111,100.500,109.500,98,107.500,96.500,105.500],[104,115,100.500,115.500,98,115.500,95.500,115]],1.300,.3));
const yanSac='M97 77C91 78 85.500 84 83.500 91.500C78.500 94.500 75.500 101 77 108C81.500 105.500 86 106 88.500 109C90 114 90.500 122 91.500 130C95.500 122 98 110 99 100C100 92 100 83 97 77Z';
const uz='M91 104C88 128 86.500 150 91 168C95 190 107 208 121 219C127 226 134 230 141 231C147 229 154 226 160 219C173 208 185 190 189 168C193.500 150 192 128 189 104C187 112 185 119 184 126C181.500 138 174 142 165 139.500C157 137 149 133.500 140 137.500C131 133.500 123 137 115 139.500C106 142 98.500 138 96 126C95 119 93 112 91 104Z';
const agz='M121.500 147C127.500 142.500 134.500 142 140 144.500C145.500 142 152.500 142.500 158.500 147C160.500 157 152 164 140 164C128 164 119.500 157 121.500 147Z';
const biy='M140 135C133 130.500 122 132.500 114 140C109.500 144.500 104.500 146 100 144.500C104 152 114 154 123 149.500C130 145.500 135.500 143.500 140 145.500Z';
const sakal=fe(uz+agz,'{hair}')+f('M91 168C95 190 107 208 121 219C127 226 134 230 141 231C147 229 154 226 160 219C173 208 185 190 189 168C182 190 164 214 140 220C116 214 98 190 91 168Z','#5B5148',.13)
 +ln([[100,146,99,162,106,182,118,198],[180,146,181,162,174,182,162,198],[113,154,114,172,121,190,130,206],[167,154,166,172,159,190,150,206],[128,168,129,184,133,200,137,216],[152,168,151,184,147,200,144,216],[140,170,141,184,140,200,140.500,210]],2.100,'#5B5148',.3)
 +mir(f(biy,'{hair}')+f(biy,'#FFF',.3)+ln([[136,137.500,126,136,116,142,106,146.500],[137,142,129,140,121,146,112,148.500]],1.500,'#5B5148',.3));
const kabas=ln([[104,72,112,58,126,52,140,52]],5,'#FFF',.34);
fig('dede',[B('body.erkek'),B('outfit.tisort.erkek'),
  // duz triko + acik gomlek yakasi
  [f('M105 200C109 212 124 219 140 219C156 219 171 212 175 200L183 203C178 222 159 231 140 231C121 231 102 222 97 203Z','#000',.12)+mir(f('M107.500 192C102 196 99 201 97 206C101 217 107 228 115 239C121 235 128 231 135.500 229C124 218 114 206 107.500 192Z','#EEF0F0')+ln([[97,206,101,217,107,228,115,239],[115,239,121,235,128,231,135.500,229]],1.900,'#000',.24))+st('M96 254V312M118 262V312M140 262V312M162 262V312M184 254V312','#000',1.600,.09)],
  B('head.erkek'),kabas+ince([[119,72,129,69,151,69,161,72],[115,81,127,77.500,153,77.500,165,81]],1.600,.3),mir(f(yanSac,'{hair}')+ln([[96,81,90,84,87,92,84,103],[97,89,93,93,91,100,91,110]],1.700,'#5B5148',.3)),
  faceOf('erkek_dede','gulumseyen'),kaz+mir(ince([[110,126.500,114,129.500,121,130,126,127.500]],1.400,.26)),sakal,[B('acc.gozluk_kose'),{detail:'#36424F'}]],{...SK('t2'),hair:'#E9E6E2',primary:'#7C858E',secondary:'#EEF0F0',accent:'#FFFFFF',backdrop:Z.sari});

/* nine */
fig('nine',[B('body.kadin'),B('outfit.tisort.kadin'),B('head.kadin'),faceOf('kadin_nine','kahkaha'),
  kaz.replaceAll(W,W)+ince([[122,84.500,131,82.500,149,82.500,158,84.500]],1.400,.22)+mir(ince([[127,134.500,121,137.500,116.500,142,115.500,149]],1.500,.24)+ince([[110,124.500,114,127.500,121,128,125.500,125.500]],1.300,.24)),
  [B('acc.gozluk'),{detail:'#36424F'}],[B('headwear.basortusu.front.kadin'),{primary:'#CFCDCB',secondary:'#F3F1EE'}]],{...SK('t3'),hair:'#B9B4AF',primary:'#D98F9B',secondary:'#F6DDE0',accent:'#FFFFFF',backdrop:Z.seftali});

/* cocuklar */
fig('erkek-cocuk',[B('body.erkek_cocuk'),B('outfit.tisort.erkek_cocuk'),B('head.erkek_cocuk'),B('face.kahkaha.erkek_cocuk'),g(B('hair.kisa.front'),KH)],{...SK('t4'),hair:'#33231C',primary:'#6BA6CF',backdrop:Z.sari});
fig('kiz-basortulu',[B('body.kiz'),B('outfit.tisort.kiz'),B('head.kiz'),B('face.kahkaha.kiz'),[B('headwear.basortusu.front.kiz'),{primary:'#3C9F9C',secondary:'#C4E6E2'}]],{...SK('t3'),hair:HR.koyu_kahve,primary:'#4B7FB4',backdrop:Z.turkuaz});
fig('kiz-sacli',[B('hair.uzun.back.kiz'),B('outfit.kapusonlu.back.kiz'),B('body.kiz'),B('outfit.kapusonlu.kiz'),B('head.kiz'),B('face.kahkaha.kiz'),B('hair.uzun.front.kiz')],{...SK('t2'),hair:'#4A3029',primary:'#7FBF9F',secondary:'#F4F7F2',accent:'#FFFFFF',backdrop:Z.seftali});

/* gencler */
const E=(id,s=1)=>warp(B(id),bG,.9),HH=id=>warp(B(id),hG);
fig('genc-erkek',[E('body.erkek'),[E('outfit.polo.erkek').replace(/<path[^>]*M(?:133|134)[^>]*>/g,''),{secondary:'#D3DADF'}],HH('head.erkek'),faceOf('erkek_genc','nese'),HH('hair.tarak.front')],{...SK('t3'),hair:'#33231C',primary:'#4C5D6A',secondary:'#D3DADF',backdrop:Z.lavanta});
fig('erkek-kivircik',[E('outfit.kapusonlu.back.erkek'),E('body.erkek'),E('outfit.kapusonlu.erkek'),HH('head.erkek'),faceOf('erkek_genc','kahkaha'),HH('hair.kivircik.front')],{...SK('t3'),hair:HR.kizil,primary:'#35577F',secondary:'#F2F4F6',backdrop:Z.nane});
fig('genc-kiz',[warp(B('body.kadin'),oG,.9),warp(B('outfit.tisort.kadin'),oG,.9),HH('head.kadin'),faceOf('kadin_genc','gulumseyen'),[warp(B('headwear.basortusu.front.kadin'),sG),{primary:'#33557C',secondary:'#AFBFCE'}]],{...SK('t1'),hair:HR.koyu_kahve,primary:'#8CC0E0',backdrop:Z.mavi});
/* yetiskinler */
fig('kadin-basortulu',[B('body.kadin'),B('outfit.tisort.kadin'),B('head.kadin'),B('face.gulumseyen.kadin'),[B('headwear.basortusu.front.kadin'),{primary:'#8CCBAB',secondary:'#E1F3E8'}]],{...SK('t4'),hair:HR.siyah,primary:'#4B7FB4',backdrop:Z.nane});
const rev='M103 201C92 212 86 226 86 238L101 242L95 251C106 276 122 294 140 308V286C126 262 112 232 103 201Z';
fig('erkek-sakalli',[B('body.erkek'),[B('outfit.tisort.erkek'),{primary:'#EEEFEF'}],
  mir(f('M103 201C88 207 66 210 51 222C37 235 32 262 29 312H140V300C124 280 112 240 103 201Z','{primary}')+f(rev,'{primary}')+f(rev,'#FFF',.14)+ln([[86,238,91,239,96,241,101,242],[101,242,99,245,97,248,95,251],[95,251,106,276,122,294,140,308],[103,201,92,212,86,226,86,238],[103,201,112,232,126,262,140,286]],1.900,'#000',.4)+st('M71 247C68.500 258 67 274 66.500 300','#000',2,.35))
  +f('M170 262.500L172 253L179 256L185.500 251.500L188 262.500Z','#EEEFEF')+st('M168 263H190','#000',1.800,.35),
  B('head.erkek'),B('face.nese.erkek'),B('beard.dolgun'),B('hair.kume.front')],{...SK('t3'),hair:HR.siyah,primary:'#39424B',backdrop:Z.mavi});

/* ---- amblemler ---- */
const rim=(b,h,o=.8)=>c(140,140,140,b)+c(140,140,140,'#000',.14)+c(140,140,131,b)+c(140,140,104,'#FFF',.06)+st(circ(140,140,122),h,2,o);
const yl=(R,k,x,y)=>'M'+[...Array(16)].map((_,i)=>{const a=(i*22.5-90)*Math.PI/180,q=i%2?R*k:R;return r(x+q*Math.cos(a))+' '+r(y+q*Math.sin(a))}).join('L')+'Z';
const par='M0 -25C2.500 -7.500 7.500 -2.500 25 0C7.500 2.500 2.500 7.500 0 25C-2.500 7.500 -7.500 2.500 -25 0C-7.500 -2.500 -2.500 -7.500 0 -25Z';
const yildiz=(ps,o=.7)=>f(ps.map(([x,y,s])=>s>3?at(par,x,y,s/25):circ(x,y,s)).join(''),'#F6E8C2',o);
const emb=(n,b,s)=>fig(n,[s],{backdrop:b});
const au='#E0B45A',auK='#B98534',auA='#F3D68F';
emb('amblem-hatem','#2A4A74',rim('#2A4A74',au)+yildiz([[60,74,1.800],[222,80,1.800],[52,176,1.500],[226,196,1.800],[86,226,1.500],[196,48,1.500]],.6)
 +f(yl(88,.765,140,140),au)+f(yl(88,.765,140,140).replace(/L/,'L'),'#FFF',0)+f('M140 52L165.800 77.800L202.200 77.800L202.200 114.200L228 140L202.200 165.800L202.200 202.200L165.800 202.200L140 228Z','#000',.07)
 +st(yl(77,.765,140,140),auK,1.800,.8)+f(yl(62,.765,140,140),auK,.75)+f(yl(55,.765,140,140),auA)+st(yl(44,.765,140,140),auK,1.500,.6)
 +c(140,140,29,'#2A4A74')+c(140,140,25,'#3FA29D')+f('M165 140A25 25 0 0 1 115.500 145C126 158 152 156 157 122C162 127 165 133 165 140Z','#0C4B4C',.3)+f(lens([124,138,124,127,132,121,142,121],6),'#FFF',.5));
emb('amblem-hilal','#22395C',rim('#22395C','#F1DFA9')+yildiz([[206,72,8],[72,60,1.800],[60,84,1.400],[222,166,1.800],[204,206,6],[108,232,1.600],[172,44,1.600],[232,122,1.400]],.75)
 +f('M150 62A80 80 0 1 0 206 170A65 65 0 1 1 150 62Z','#F4E2AE')+f('M150 62A80 80 0 1 0 206 170A76 76 0 0 1 76 104A80 80 0 0 1 150 62Z','#A87B2E',.16)+f(yl(25,.62,184,118),'#F4E2AE')+f(yl(12,.62,184,118),'#22395C',.4)+c(184,118,3.500,'#F4E2AE'));
const gov='M70 146C88 134 150 132 170 143C184 147 196 134 203 114L218 119C214 150 192 180 162 188C144 193 106 193 90 184C76 176 69 162 70 146Z';
emb('amblem-kandil','#28486F',rim('#28486F',au)+yildiz([[78,78,7],[112,58,1.800],[60,112,1.600],[150,76,1.600],[92,96,1.300],[222,178,1.600],[204,206,1.800],[64,196,1.500]],.65)
 +c(211,88,40,'#F6C56B',.13)+c(211,88,26,'#F6C56B',.2)+el(128,212,52,6,'#0F2440',.4)
 +st('M80 154C58 142 42 154 48 170C52 182 70 184 86 176',au,9)+st('M80 154C58 142 42 154 48 170',auA,2.500,.6)+f('M108 184H146C147 194 152 202 160 206C162 210 158 212 154 212H100C96 212 92 210 94 206C102 202 107 194 108 184Z',auK)
 +f(gov,au)+f('M218 119C214 150 192 180 162 188C144 193 106 193 90 184C82 179 76 172 73 164C100 182 150 180 176 162C194 150 206 134 210.500 116.500Z',auK,.55)+f(lens([82,150,96,143,116,141,134,141.500],5.500),'#FFF',.5)
 +f('M96 138C99 118 148 118 152 138C136 143 112 143 96 138Z',auA)+f('M152 138C136 143 112 143 96 138C95 141 95.500 143 97 144C112 149 136 149 151 144C152.500 143 153 141 152 138Z',auK)+c(124,118,7,au)+c(122,116,2.300,'#FFF',.5)
 +f('M200 113C204 110 216 113 220 118C220 122 216 123 212 121.500C208 120.500 202 118 200 113Z',auK)
 +f('M212 58C225 76 228 90 224 102C220 113 203 113 199 102C195.500 90 200 76 212 58Z','#E98A3C')+f('M212 78C219 88 220 96 218 103C215 110 208 110 205.500 103C203.500 96 206 88 212 78Z','#FCE3A2'));
emb('amblem-kitap','#3E918C',rim('#3E918C','#F1DDA6')+f('M140 176L70 60L98 48ZM140 176L118 40H162ZM140 176L182 48L210 60Z','#FFF',.09)
 +f('M140 112C118 98 86 94 54 100V200C86 194 118 196 140 210C162 196 194 194 226 200V100C194 94 162 98 140 112Z','#1E5553')
 +f('M140 112C122 98 94 92 64 95V186C94 182 122 187 140 200Z','#FDFBF5')+f('M140 112C158 98 186 92 216 95V186C186 182 158 187 140 200Z','#FDFBF5')
 +f('M140 112C152 102 168 96.500 184 94.500C164 104 150 118 146 195.500L140 200Z','#7C5A32',.13)+f('M140 112C133 107 126 103 118 100C130 112 134 132 135.500 196.500L140 200Z','#7C5A32',.1)
 +st('M78 115C96 113 112 116 126 123M78 131C96 129 112 132 126 139M78 147C96 145 112 148 126 155M78 163C92 161.500 106 163.500 118 168M202 115C190 113.500 180 114.500 172 117M202 131C190 129.500 180 130.500 172 133M202 147C190 145.500 180 146.500 172 149M202 163C190 161.500 180 162.500 172 165','#5E8F8C',2.800,.6)
 +f('M150 105.500C154 103 158.500 101 163 99.300V206L156.500 199L150 208Z','#C8505E')+f('M150 105.500C152 104.300 154 103.200 156 102.200V199.600L150 208Z','#000',.1)+f(at(par,140,72,.84),'#F5D07C'));
{const y='#4E9468',w='#FCFAF4',go='#DDAA4A';emb('amblem-kubbe','#A8D3EC',rim('#A8D3EC','#FFFFFF',.7)+c(140,134,80,'#FFF',.22)+el(70,84,17,6,'#FFF',.75)+el(82,79,11,6,'#FFF',.75)+el(206,66,15,5.500,'#FFF',.75)+el(196,61,9,5.500,'#FFF',.75)
 +'<defs><clipPath id="ic"><circle cx="140" cy="140" r="131"/></clipPath></defs><g clip-path="url(#ic)">'+f('M0 214C60 200 220 200 280 214V290H0Z','#7DB685')+f('M0 227C70 214 210 214 280 227V290H0Z','#5F9E70')+'</g>'+st(circ(140,140,122),'#FFF',2,.35)
 +mir(f('M72 212V112H92V212Z',w)+f('M85 212V112H92V212Z','#5F7F98',.16)+f('M68.500 136H95.500V142H68.500Z','#DCE5EA')+f('M71 142H93V145H71Z','#5F7F98',.25)+f('M70 112C72 100 78 90 82 78C86 90 92 100 94 112Z',y)+c(82,76,2.800,go))
 +f('M96 212V170H102C102 134 118 112 140 100C162 112 178 134 178 170H184V212Z',w)+f('M140 100C162 112 178 134 178 170H156C157 140 152 116 140 100Z','#5F7F98',.15)+f('M94 168H186V175H94Z','#DCE5EA')+f('M96 175H184V178H96Z','#5F7F98',.2)
 +st('M140 100V88',go,2.800)+f('M144 71.500A8.500 8.500 0 1 0 144 86.500A6.800 6.800 0 1 1 144 71.500Z',go)
 +f('M125 212V194C125 185 132 179 140 174.500C148 179 155 185 155 194V212Z','#6FA6CC')+f('M130 212V195.500C130 189 135 184.500 140 181.500C145 184.500 150 189 150 195.500V212Z','#4D86AF')+mir(f('M104 204V193C104 188.500 107 186 110.500 184C114 186 117 188.500 117 193V204Z','#6FA6CC'))
 +[116,128,140,152,164].map(x=>f(`M${x-2.800} 162V155C${x-2.800} 152.500 ${x-1.300} 151 ${x} 150C${x+1.300} 151 ${x+2.800} 152.500 ${x+2.800} 155V162Z`,'#6FA6CC')).join(''))}
emb('amblem-lale','#D7EEE0',rim('#D7EEE0','#8CC3A3',.9)+c(140,120,74,'#FFF',.35)+col(B('motif.lale'),{accent:'#CE5877',secondary:'#EE9FB2',primary:'#CE5877'}).replaceAll('#8FB58A','#5FA878').replaceAll('#7DA67C','#4C9166'));

/* yaz + tablo */
export const N='amblem-hatem,amblem-hilal,amblem-kandil,amblem-kitap,amblem-kubbe,amblem-lale,dede,nine,erkek-cocuk,erkek-kivircik,erkek-sakalli,genc-erkek,genc-kiz,kadin-basortulu,kiz-basortulu,kiz-sacli'.split(',');
for(const n of N){const s=FG[n];if(/[{}]|NaN|undefined/.test(s))console.log('HATA yer tutucu',n);fs.writeFileSync(D+'figures/'+n+'.svg',s)}
const im=(p,n,w)=>`<img width=${w} height=${w} src="${p}${n}.svg">`,O=new URL('../../avatars/',import.meta.url).href,Y='figures/';
const blok=a=>`<tr>${a.map(n=>`<td>${im(O,n,205)}</td>`).join('')}</tr><tr>${a.map(n=>`<td>${im(Y,n,205)}<br>${n}</td>`).join('')}</tr>`;
fs.writeFileSync(D+'tablo-figurler.html',`<body style="margin:0;background:#fff;font:12px sans-serif;color:#555;text-align:center"><table style="border-spacing:8px 6px">${blok(N.slice(0,8))}<tr><td colspan=8 style="height:10px"></td></tr>${blok(N.slice(8))}</table><div style="display:flex;gap:14px;padding:10px">${N.map(n=>im(O,n,48)).join('')}</div><div style="display:flex;gap:14px;padding:4px 10px">${N.map(n=>im(Y,n,48)).join('')}</div>`);
console.log('tablo-figurler 1730 1060');
fs.writeFileSync(D+'fig-yakin.html',`<body style="margin:0;background:#fff"><div style="display:grid;grid-template-columns:repeat(4,480px);gap:8px">${(process.argv[2]?process.argv[2].split(','):N.slice(6)).map(n=>im(Y,n,480)).join('')}</div>`);console.log('fig-yakin 1950',Math.ceil((process.argv[2]?process.argv[2].split(',').length:10)/4)*488);
