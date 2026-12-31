// Laptop screen only: a clock screensaver when nobody is using it, then the System PIN. Settings: gear > Laptop screen.
(()=>{
const veil=document.createElement('style');veil.textContent='html{visibility:hidden!important}';document.documentElement.append(veil); // nothing shows until we know whether it is locked
document.documentElement.dataset.screenLock='ready'; // start.html waits for this before it opens the dashboard
try{const f=new FontFace('Hub','url(/fonts/inter.woff2)',{weight:'100 900'});document.fonts.add(f);f.load().catch(()=>{})}catch{}
const store=chrome.storage.local,MIN=6e4;
let touched=0,sent=0,cfg={saver:5,lock:5,dark:15},last=Date.now(),saved=0,open=false,locked=false,pin='',busy=false,padTimer,shownAt=0,start=null;
const box=document.createElement('dialog');box.id='screen-lock';
box.style.cssText='all:initial;position:fixed;inset:0;width:100vw;height:100vh;max-width:none;max-height:none;margin:0;padding:0;border:0;background:#000;overflow:hidden;visibility:visible;cursor:none;touch-action:none';
const host=document.createElement('div');host.style.cssText='all:initial;display:block;width:100%;height:100%';box.append(host);
const root=host.attachShadow({mode:'closed'}),css=new CSSStyleSheet();
css.replaceSync(`*{box-sizing:border-box;margin:0}
.w{position:absolute;inset:0;color:#f1f2f1;font:500 2.6vmin/1.3 Hub,system-ui,sans-serif;font-variant-numeric:tabular-nums;user-select:none;-webkit-user-select:none}
.c{position:absolute;left:50%;top:50%;translate:calc(-50% + var(--x,0vw)) calc(-50% + var(--y,0vh));transition:translate 6s ease-in-out,opacity .3s;text-align:center;white-space:nowrap}
.t{font-size:28vmin;font-weight:600;line-height:.95;letter-spacing:-.045em}
.d{margin-top:3vmin;font-size:3.6vmin;color:#a9aeab}
.p{position:absolute;inset:0;display:none;flex-direction:column;align-items:center;justify-content:center;gap:2.4vmin;background:linear-gradient(#1f2120,#0f1010)}
.on .p{display:flex}.on .c{opacity:0}
h1{font-size:4vmin;font-weight:660;letter-spacing:-.02em}
.dots{height:3vmin;display:flex;gap:1.6vmin;align-items:center}.dots i{width:1.9vmin;height:1.9vmin;border-radius:50%;background:#3fae78}
.m{min-height:1.4em;color:#ff8080;font-size:2.4vmin}
.k{display:grid;grid-template-columns:repeat(3,13vmin);gap:2vmin 3.2vmin}
button{all:unset;box-sizing:border-box;height:13vmin;display:grid;place-items:center;border-radius:50%;border:.16vmin solid #ffffff42;color:#f1f2f1;font-size:4.8vmin;font-weight:550;cursor:pointer;transition:background-color .2s}
@media(hover:hover){button:hover{background:#ffffff12}}button:active,button.a{background:#3fae78;border-color:#0000;color:#fff;transition:none}button.s{border-color:#0000;color:#c3c7c4;font-size:4vmin}button.go{background:#128a55;border-color:#0000;color:#fff;font-size:2.7vmin;font-weight:640}button.go.off{background:none;color:#ffffff6b}
.fs{position:absolute;inset:0;background:#000}.f{position:absolute;inset:0;width:100%;height:100%;object-fit:contain;opacity:0;transition:opacity 1s linear}.f.in{opacity:1}
.ph .c{transition:none;text-shadow:0 .2vmin 1.2vmin #000c,0 0 .5vmin #000a}.ph .t{font-size:10vmin;font-weight:400}.ph .d{margin-top:1vmin;font-size:2.8vmin;color:#f1f2f1}
@media (prefers-reduced-motion:reduce){.c,.f{transition:none}}`);root.adoptedStyleSheets=[css];
const w=document.createElement('div');w.className='w';w.innerHTML='<div class="fs"></div><div class="c"><div class="t"></div><div class="d"></div></div><div class="p"><h1>Enter the System PIN</h1><div class="dots" role="status"></div><p class="m" role="alert"></p><div class="k"></div></div>';root.append(w);
const $=s=>w.querySelector(s);
const still=new CSSStyleSheet();still.disabled=true; // stops the page behind the screensaver from drawing
still.replaceSync('html,html::before,html::after,body,body::before,body::after{animation-play-state:paused!important}body>*:not(#screen-lock){content-visibility:hidden!important;animation-play-state:paused!important}');
try{document.adoptedStyleSheets=[...document.adoptedStyleSheets,still]}catch{}
const put=(e,t)=>{if(e.textContent!==t)e.textContent=t};
for(const k of ['1','2','3','4','5','6','7','8','9','\u232b','0','Unlock']){const b=document.createElement('button');b.textContent=k;b.dataset.k=k;b.className=k==='Unlock'?'go off':k==='\u232b'?'s':'';if(k==='\u232b')b.setAttribute('aria-label','Delete');$('.k').append(b)}
const due=()=>cfg.saver>0&&cfg.lock>=0&&Date.now()-last>=(cfg.saver+cfg.lock)*MIN;
function clock(){const n=new Date();put($('.t'),n.toLocaleTimeString('en-GB',{hour:'2-digit',minute:'2-digit'}));put($('.d'),n.toLocaleDateString('en-GB',{weekday:'long',day:'numeric',month:'long'}))}
let place=-1;function drift(){const m=Math.floor(Date.now()/MIN);if(m===place)return;place=m;const r=n=>{const x=Math.sin(m*n)*43758.5453;return(x-Math.floor(x))*2-1};const ph=w.classList.contains('ph'),wide=innerWidth>innerHeight,side=(v,far,j)=>(v<0?-1:1)*(far-Math.abs(v)*j);
 $('.c').style.setProperty('--x',(ph?side(r(12.9),wide?38:30,4):r(12.9)*16)+'vw');$('.c').style.setProperty('--y',(ph?side(r(78.2),40,5):r(78.2)*26)+'vh')}
// photos chosen on goto/frame: a new one every 30 seconds, none while the PIN pad is up or the display is off
let pics=[],bag=[],nextAt=0,loading=false,pulled=0;
function plain(){$('.fs').replaceChildren();if(w.classList.contains('ph')){w.classList.remove('ph');place=-1}}
async function photo(){const n=Date.now();if(!open||loading||n<nextAt||w.classList.contains('on')||(sent>touched&&n-sent<65e3))return;loading=true;nextAt=n+3e4;
 try{if(n-pulled>3e5||!pics.length){pulled=n;const r=await fetch('/api/extras/frame/show',{cache:'no-store',signal:AbortSignal.timeout(8000)});pics=r.ok?(await r.json()).photos:[];bag=bag.filter(i=>pics.includes(i))}
  if(!pics.length)return plain();
  if(!bag.length){bag=[...pics];for(let i=bag.length-1;i>0;i--){const j=Math.floor(Math.random()*(i+1));[bag[i],bag[j]]=[bag[j],bag[i]]}}
  const m=new Image();m.className='f';m.alt='';m.src='/api/extras/frame/big/'+bag.pop();await m.decode();if(!open)return;
  $('.fs').append(m);m.getBoundingClientRect();m.classList.add('in');if(!w.classList.contains('ph')){w.classList.add('ph');place=-1;drift()}
  setTimeout(()=>{while(m.previousSibling)m.previousSibling.remove()},1300)
 }catch{pulled=0}finally{loading=false}} // moves every minute, so nothing burns in
function paint(){$('.dots').replaceChildren(...[...pin].map(()=>document.createElement('i')));$('.go').classList.toggle('off',pin.length<6||busy)}
function show(){if(open)return;open=true;shownAt=Date.now();nextAt=pulled=0;clock();drift();(document.body||document.documentElement).append(box);box.showModal();still.disabled=false}
function hide(){open=locked=forced=false;still.disabled=true;touched=sent=0;pin='';w.classList.remove('on');plain();box.style.cursor='none';box.close();box.remove();last=Date.now();keep(true)}
function keep(now){if(now||Date.now()-saved>5000){saved=Date.now();store.set({last,locked})}}
function pad(){if(!w.classList.contains('on')){w.classList.add('on');box.style.cursor='default';pin='';$('.m').textContent='';paint()}clearTimeout(padTimer);padTimer=setTimeout(()=>{w.classList.remove('on');box.style.cursor='none';pin='';place=-1},30000)}
function wake(){if(!open)return;if(locked)pad();else hide()}
async function unlock(){if(busy||pin.length<6)return;busy=true;paint();let msg='';
 try{const r=await fetch('/api/system/check-pin',{method:'POST',headers:{'X-Home':'1','Content-Type':'application/json'},body:JSON.stringify({pin}),signal:AbortSignal.timeout(15000)});
  if(r.ok||r.status===409){busy=false;return hide()} // 409: no PIN has been set yet, so there is nothing to ask for
  msg=(await r.json()).error||'Wrong PIN'}catch{msg='Can\u2019t reach the server. Try again in a moment.'}
 busy=false;pin='';$('.m').textContent=msg;paint();pad()}
function press(k){if(busy)return;pad();if(k==='Unlock')return unlock();$('.m').textContent='';if(k==='\u232b')pin=pin.slice(0,-1);else if(pin.length<12)pin+=k;paint()}
root.addEventListener('click',e=>{const b=e.target.closest('button');if(b)press(b.dataset.k);else wake()});
box.addEventListener('pointermove',e=>{if(!start){start=[e.screenX,e.screenY];return}if(Date.now()-shownAt>800&&Math.hypot(e.screenX-start[0],e.screenY-start[1])>12&&!w.classList.contains('on')){start=null;wake()}});
box.addEventListener('cancel',e=>e.preventDefault());
box.addEventListener('close',()=>{if(open){document.documentElement.append(box);box.showModal()}}); // closed by anything but the PIN: straight back
for(const t of ['keydown','keyup','keypress'])addEventListener(t,e=>{if(!open)return;e.stopImmediatePropagation();e.preventDefault();if(t!=='keydown'||e.repeat)return;
 if(!locked)return hide();const on=w.classList.contains('on');if(/^[0-9]$/.test(e.key))press(e.key);else if(e.key==='Backspace'&&on)press('\u232b');else if(e.key==='Enter'&&on)press('Unlock');else pad()},true);
for(const t of ['pointerdown','pointermove','wheel','touchstart','keydown'])addEventListener(t,()=>{if(open)touched=Date.now();else{last=Date.now();keep()}},{capture:true,passive:true});
const playing=()=>[...document.querySelectorAll('video')].some(v=>!v.paused&&!v.ended);
let forced=false; // locked with the Lock button, which also works when the screensaver is set to never
function tick(){if(document.hidden)return;if(!cfg.saver&&!forced){if(open)hide();return}
 if(!open&&playing()){last=Date.now();keep()}
 if(!open&&Date.now()-last>=cfg.saver*MIN)show();
 if(open){if(cfg.lock<0){if(locked){locked=false;w.classList.remove('on');keep(true)}}else if(!locked&&due()){locked=true;keep(true)}clock();drift();photo();if(!box.isConnected||!box.open){document.documentElement.append(box);if(!box.open)box.showModal()}}}
function dark(){const n=Date.now();if(document.hidden||!open||!(cfg.dark>=0)||n-shownAt<cfg.dark*MIN||n-touched<MIN||n-sent<MIN)return;sent=n; // home-system lights it again on any touch or key
 fetch('/api/system/display',{method:'POST',headers:{'X-Home':'1','Content-Type':'application/json'},body:'{"off":true}'}).catch(()=>{})}
// only the tab on screen runs the timers; one that comes to the front first catches up with what happened in the others
document.addEventListener('visibilitychange',()=>{if(document.hidden)return;store.get(['last','locked']).then(s=>{if(s.last>last)last=s.last;
 if(s.locked&&cfg.lock>=0){if(!locked){locked=forced=true;show()}}else if(open&&Date.now()-last<cfg.saver*MIN){const l=last;hide();last=l}tick()})});
// this screen has no tab bar, so the hub's own links never open a second tab
addEventListener('click',e=>{const a=e.composedPath().find(n=>n.tagName==='A'&&n.href);if(!a||a.origin!==location.origin)return;if(e.ctrlKey||e.metaKey||e.shiftKey){e.preventDefault();location.href=a.href}else if(a.target==='_blank')a.target='_self'},true);
addEventListener('auxclick',e=>{if(e.button===1)e.preventDefault()},true);
// the Lock button on the home page: screensaver at once, and the PIN to come back (no PIN if locking is set to never)
document.addEventListener('home-lock',()=>{if(open)return;forced=true;locked=cfg.lock>=0;start=null;show();keep(true)});
async function config(){try{const r=await fetch('/api/system/screen',{cache:'no-store',signal:AbortSignal.timeout(5000)});if(r.ok){cfg=await r.json();store.set({cfg})}}catch{}tick()}
store.get(['cfg','last','locked']).then(s=>{if(s.cfg)cfg=s.cfg;last=s.last||Date.now();if(cfg.lock>=0&&(s.locked||due())){locked=true;forced=!!s.locked;show();keep(true)}else if(Date.now()-last>=cfg.saver*MIN&&cfg.saver)show();else last=Date.now()}).finally(()=>{veil.remove();config();setInterval(()=>{tick();dark()},1000);setInterval(config,20000)});
})();
