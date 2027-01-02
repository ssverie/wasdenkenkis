/* Brett, Bewertungsverlauf und Knopfleiste wie auf der Seite der Astra-Partie (sven-gpt-2027-01-01), die nach der Vorlage
   opus56-sven-2026-12-29 gebaut ist. Daten aus Noras Lieferung (input\Schach-2027-01-02: Stellungen.json, Partie.pgn).
   Ergänzt von CC am 2027-01-02 (Sven: „kannst du es auch so machen, dass bei klick auf untervarianten diese auch im brett
   erscheinen?“): Ein Klick auf einen Zug einer Variante zeigt die Stellung nach diesem Zug. ◀ und ▶ laufen dann in der
   Variante, ◀ am Anfang der Variante führt zurück zur Partie; ⏮, ⏭, Partiezüge und Verlauf führen in die Partie. */
(function(){

const D=__D__,XV=__XV__,P=__P__,PGN=__PGN__;let i=0,dreh=false,vr=null;const $=x=>document.getElementById(x),N=D.length-1;
function lies(fen){const B=[...Array(8)].map(()=>Array(8).fill(''));fen.split('/').forEach((z,k)=>{let f=0;for(const c of z){if(/\d/.test(c))f+=+c;else B[7-k][f++]=c}});return B}
function feld(q){return [q.charCodeAt(0)-97,+q[1]-1]}
function zieh(B,u){const [f1,r1]=feld(u.slice(0,2)),[f2,r2]=feld(u.slice(2,4));let c=B[r1][f1];
if(/[Kk]/.test(c)&&Math.abs(f2-f1)===2){const rf=f2>f1?7:0,rt=f2>f1?5:3;B[r1][rt]=B[r1][rf];B[r1][rf]=''}
if(/[Pp]/.test(c)&&f1!==f2&&!B[r2][f2])B[r1][f2]='';
if(u[4])c=c===c.toUpperCase()?u[4].toUpperCase():u[4];
B[r2][f2]=c;B[r1][f1]=''}
function brett(B,m){let s='';const X=(f,r)=>[(dreh?7-f:f)*45,(dreh?r:7-r)*45];
for(let r=0;r<8;r++)for(let f=0;f<8;f++){const [x,y]=X(f,r),q='abcdefgh'[f]+(r+1);s+=`<rect x="${x}" y="${y}" width="45" height="45" fill="var(--sq${(f+r)%2?1:2})"/>`;if(m.includes(q))s+=`<rect x="${x}" y="${y}" width="45" height="45" fill="var(--hl)" opacity=".65"/>`;
if(y===315)s+=`<text x="${x+41}" y="357" font-size="9" text-anchor="end" fill="#333" font-family="sans-serif">${'abcdefgh'[f]}</text>`;if(x===0)s+=`<text x="2" y="${y+10}" font-size="9" fill="#333" font-family="sans-serif">${r+1}</text>`}
for(let r=0;r<8;r++)for(let f=0;f<8;f++){const c=B[r][f];if(c){const [x,y]=X(f,r);s+=`<g transform="translate(${x},${y})">${P[c].replace(/id="[^"]*"/,'')}</g>`}}
$('brett').innerHTML=s}
function zuege(b,s){return s.map((z,k)=>{const w=/^\d+\./.test(z),san=z.replace(/^\d+[.…]/,''),a=t=>`<a href="#nachspielen" data-b="${b}" data-k="${k}">${t}</a>`;return w?z.match(/^\d+\./)[0]+' '+a(san):a(k?san:z)}).join(' ')}
function aktiv(){document.querySelectorAll('.opus56 a.an').forEach(a=>a.classList.remove('an'));if(!vr)return;
const sel=vr.x?`[data-x="${vr.x}"][data-k="${vr.k}"]`:`[data-b="${vr.b}"][data-k="${vr.k}"]:not([data-x])`;document.querySelectorAll('.opus56 '+sel).forEach(a=>a.classList.add('an'))}
function zeig(n){vr=null;i=Math.max(0,Math.min(N,n));const p=D[i];brett(lies(p.f),p.m);
$('zug').textContent=p.s||'Grundstellung';$('wert').textContent=p.w;$('wq').textContent='Stockfish';const eig=p.s.replace(/^\d+[.…]/,'');$('besser').textContent=p.s?(p.b===eig?'Auch der erste Zug der Engine':'Engine: '+p.b):'';
$('pv').innerHTML='Weiter nach Stockfish: '+zuege(i,p.vs);mark();aktiv()}
function vz(v,k){k=Math.max(0,Math.min(v.u.length-1,k));const B=lies(D[v.b].f);for(let j=0;j<=k;j++)zieh(B,v.u[j]);i=v.b;vr={...v,k};
brett(B,[v.u[k].slice(0,2),v.u[k].slice(2,4)]);$('zug').textContent=v.s[k];$('wert').textContent='Variante';$('wq').textContent='';
$('besser').textContent=v.t||'Variante nach '+(D[v.b].s||'der Grundstellung')+', nicht gespielt';
$('pv').innerHTML=(v.x?'Variante: ':'Weiter nach Stockfish: ')+(v.x?v.h:zuege(v.b,D[v.b].vs));mark();aktiv()}
function zurueck(){if(vr){if(vr.k)vz(vr,vr.k-1);else zeig(vr.b)}else zeig(i-1)}
function vor(){if(vr)vz(vr,vr.k+1);else zeig(i+1)}
const W=780,L=34,O=16,H=220,bx=k=>L+(k-1)*((W-L-6)/N),y=v=>O+H/2-v/600*H/2;
function kurve(){let s='';for(const v of[600,300,0,-300,-600])s+=`<line x1="${L}" x2="${W-6}" y1="${y(v)}" y2="${y(v)}" stroke="var(${v?'--line':'--mut'})"/><text x="${L-6}" y="${y(v)+4}" text-anchor="end">${v>0?'+':v<0?'−':''}${Math.abs(v)/100}</text>`;
for(let k=1;k<=N;k++){const v=D[k].v,b=(W-L-6)/N;s+=`<rect x="${bx(k)+.6}" y="${Math.min(y(v),y(0))}" width="${b-1.8}" height="${Math.max(1,Math.abs(y(v)-y(0)))}" fill="var(${v>=0?'--w':'--s'})"/>`}
for(const n of[1,10,20,30,36])s+=`<text x="${bx(n*2-1)+4}" y="${O+H+26}" text-anchor="middle">${n}</text>`;
for(const [k,t,dx,a,dy] of __MARKEN__){const yy=dy===1?y(0)-10:dy===2?y(-560)+4:y(D[k].v)+2;s+=`<text x="${bx(k)+dx+3}" y="${yy}" text-anchor="${a}" style="fill:var(--ink);font-weight:600">${t}</text>`}
s+=`<line id="m" y1="${O}" y2="${O+H}" stroke="var(--ink)" stroke-width="1.5"/><g id="tip"></g><rect id="hit" x="${L}" y="${O}" width="${W-L-6}" height="${H}" fill="transparent"/>`;$('kurve').innerHTML=s;
const pos=e=>{const r=$('kurve').getBoundingClientRect();return Math.max(1,Math.min(N,Math.floor(((e.clientX-r.left)/r.width*W-L)/((W-L-6)/N))+1))};
$('hit').onclick=e=>zeig(pos(e));$('hit').onpointermove=e=>{const k=pos(e),x=Math.min(W-150,Math.max(L,bx(k)-70));$('tip').innerHTML=`<rect x="${x}" y="0" width="144" height="22" rx="4" fill="var(--card)" stroke="var(--line)"/><text x="${x+72}" y="15" text-anchor="middle" style="fill:var(--ink)">${D[k].s}  ${D[k].w}</text>`};$('hit').onpointerleave=()=>$('tip').innerHTML=''}
function mark(){const m=$('m');if(m){const x=i?bx(i)+3:L;m.setAttribute('x1',x);m.setAttribute('x2',x)}}
kurve();zeig(0);$('a').onclick=()=>zeig(0);$('z').onclick=zurueck;$('v').onclick=vor;$('e').onclick=()=>zeig(N);$('d').onclick=()=>{dreh=!dreh;if(vr)vz(vr,vr.k);else zeig(i)};
addEventListener('keydown',e=>{if(e.key==='ArrowLeft')zurueck();if(e.key==='ArrowRight')vor()});
const hin=()=>$('nachspielen').scrollIntoView({behavior:matchMedia('(prefers-reduced-motion:reduce)').matches?'auto':'smooth'});
document.querySelectorAll('[data-i]').forEach(a=>a.onclick=e=>{e.preventDefault();zeig(+a.dataset.i);hin()});
document.querySelector('.opus56').addEventListener('click',e=>{const a=e.target.closest('a[data-k]');if(!a)return;e.preventDefault();
const v=a.dataset.x?XV[a.dataset.x]:{b:+a.dataset.b,u:D[+a.dataset.b].vu,s:D[+a.dataset.b].vs};vz(v,+a.dataset.k);if(!a.closest('#pv'))hin()});
$('pgnbtn').onclick=()=>{const u=URL.createObjectURL(new Blob([PGN],{type:'application/x-chess-pgn'})),a=document.createElement('a');a.href=u;a.download='Nora-Sven-Analyse.pgn';a.click();setTimeout(()=>URL.revokeObjectURL(u),2000)};

/* Ergänzt von CC am 2026-12-30 (Sven: „das, mach erstmal in klein“): Knopfleiste wie bei unserem Nachspiel-Brett.
   ⏩/⏸ spielt ab der Stellung auf dem Brett weiter (am Ende von vorn) und hält am Schluss an; Tempo wie in
   assets/js/schach-nachspielen.js, gemerkt unter demselben Schlüssel „np-tempo“. Jeder andere Klick ins Brett, in den
   Verlauf oder auf einen Zug im Text und die Pfeiltasten halten das Abspielen an. PGN ⬇ nimmt denselben Text wie der
   Knopf bei der Notation, ⇅ zeigt gedrückt an. */
const TEMPI=[['sehr langsam',5000],['langsam',2500],['mittel',1500],['schnell',700],['sehr schnell',350]];
let tempo=1500,uhr=null;
try{const g=Number(localStorage.getItem('np-tempo'));if(TEMPI.some(t=>t[1]===g))tempo=g}catch(e){}
const wahl=$('tempo');
for(const [n,ms] of TEMPI){const o=document.createElement('option');o.value=ms;o.textContent=n;if(ms===tempo)o.selected=true;wahl.appendChild(o)}
wahl.onchange=()=>{tempo=Number(wahl.value);try{localStorage.setItem('np-tempo',String(tempo))}catch(e){}if(uhr){stoppe();starte()}};
function knopf(){const t=uhr?'Abspielen anhalten':'Partie abspielen';$('spiel').textContent=uhr?'⏸︎':'⏩︎';$('spiel').title=t;$('spiel').setAttribute('aria-label',t);$('spiel').classList.toggle('np-laeuft',!!uhr)}
function stoppe(){if(uhr){clearInterval(uhr);uhr=null;knopf()}}
function starte(){if(i>=N&&!vr)zeig(0);uhr=setInterval(()=>{zeig(i+1);if(i>=N)stoppe()},tempo);knopf()}
$('spiel').onclick=()=>{if(uhr)stoppe();else starte()};
document.querySelector('.opus56').addEventListener('click',e=>{if(uhr&&!e.target.closest('#spiel,#tempo'))stoppe()},true);
addEventListener('keydown',e=>{if(e.key==='ArrowLeft'||e.key==='ArrowRight')stoppe()},true);
$('pgnleiste').onclick=()=>$('pgnbtn').click();
$('d').addEventListener('click',()=>{const t=dreh?'Brett aus Sicht von Weiß':'Brett aus Sicht von Schwarz';$('d').title=t;$('d').setAttribute('aria-label',t);$('d').setAttribute('aria-pressed',String(dreh))});
knopf();

})();
