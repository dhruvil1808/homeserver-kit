// Laptop screen only: an on-screen keyboard that opens when a text field is tapped by finger or pen.
(()=>{
const TEXT=/^(text|password|search|url|email|tel|number|)$/,isField=e=>e&&((e.tagName==='INPUT'&&TEXT.test(e.getAttribute('type')||''))||e.tagName==='TEXTAREA'||e.isContentEditable)&&!e.readOnly&&!e.disabled;
const field=()=>{let a=document.activeElement;while(a&&a.shadowRoot&&a.shadowRoot.activeElement)a=a.shadowRoot.activeElement;return isField(a)?a:null};
const ROWS={abc:['1234567890','qwertyuiop','asdfghjkl','^zxcvbnm<'],sym:['1234567890','@#$%&*-+=/','_()[]{}|\\~','^!?\'":;,.<'],more:['1234567890','`^<>€£₹°§·','_()[]{}|\\~','^!?\'":;,.<'],num:['123','456','789','<0>']};
const host=document.createElement('div');host.id='screen-keyboard';host.popover='manual';
host.style.cssText='all:initial;position:fixed;inset:auto 0 0 0;width:100%;margin:0;padding:0;border:0;background:none;overflow:visible';
const root=host.attachShadow({mode:'closed'}),css=new CSSStyleSheet();
css.replaceSync(`*{box-sizing:border-box}
.kb{display:flex;flex-direction:column;gap:8px;padding:12px max(12px,calc(50vw - 640px)) 16px;background:#0b111df7;border-top:1px solid #ffffff2e;box-shadow:0 -12px 40px #000a;user-select:none;-webkit-user-select:none;touch-action:none;font:600 26px Anek,system-ui,sans-serif}
.kb.num{padding-inline:max(12px,calc(50vw - 230px))}
.r{display:flex;gap:8px;justify-content:center}
button{all:unset;box-sizing:border-box;flex:1 1 0;min-width:0;height:clamp(52px,6.4vh,76px);display:grid;place-items:center;border-radius:12px;background:#1b2739;color:#eaf0fa;cursor:pointer}
button.w{flex-grow:1.6;background:#131d2c;color:#b9c6db;font-size:20px}button.sp{flex-grow:6}button.go{flex-grow:2;background:#5fa0ff;color:#06121f;font-size:20px}
button.on{background:#eaf0fa;color:#0b111d}button.down{background:#5fa0ff;color:#06121f}
.pad{flex:.5 1 0}`);root.adoptedStyleSheets=[css];
const kb=document.createElement('div');kb.className='kb';kb.setAttribute('role','group');kb.setAttribute('aria-label','On-screen keyboard');root.append(kb);
let page='abc',shift=0,target=null,moved=null,touched=false,rep;
const NAMES={back:'\u232b',shift:'\u21e7',hide:'Hide',enter:'Enter',space:'',abc:'ABC',sym:'?123'};
function key(k,cls=''){const b=document.createElement('button');b.dataset.k=k;b.tabIndex=-1;b.className=cls;b.textContent=k.length>1?NAMES[k]:shift&&page==='abc'?k.toUpperCase():k;b.setAttribute('aria-label',k.length>1?k:b.textContent);if(k==='shift'&&shift)b.classList.add('on');if(shift===2&&k==='shift')b.textContent='\u21ea';return b}
function draw(){kb.classList.toggle('num',page==='num');kb.replaceChildren(...ROWS[page].map((r,i)=>{const d=document.createElement('div');d.className='r';
  const last=i===3,cs=[...r];
  if(page==='abc'&&i===2)d.append(Object.assign(document.createElement('span'),{className:'pad'}));
  cs.forEach((c,n)=>{if(last&&n===0&&page!=='num')d.append(page==='abc'?key('shift','w'):key('abc','w'));else if(last&&c==='<'&&(n===cs.length-1||page==='num'))d.append(key('back','w'));else if(last&&page==='num'&&c==='>')d.append(key('enter','go'));else d.append(key(c))});
  if(page==='abc'&&i===2)d.append(Object.assign(document.createElement('span'),{className:'pad'}));return d}));
 const b=document.createElement('div');b.className='r';
 if(page==='num')b.append(key('hide','w'));
 else{const u=target&&/^(url|email)$/.test(target.type)||target&&target.inputMode==='url';b.append(key(page==='abc'?'sym':'abc','w'),key(u&&target.type!=='email'?'/':'@'),key('space','sp'),key('.'),key('hide','w'),key('enter','go'))}
 kb.append(b)}
function room(){ // slide the page (or the open dialog) up when the field would be covered
 if(!target||!target.isConnected)return;const box=target.closest('dialog[open]')||document.body;
 if(moved&&moved!==box){moved.style.translate='';moved=null}
 const now=moved?parseFloat((box.style.translate||'0 0').split(' ')[1])||0:0,r=target.getBoundingClientRect(),limit=innerHeight-kb.offsetHeight-24,by=Math.min(0,limit-(r.bottom-now));
 if(by<0){box.style.translate='0 '+Math.round(by)+'px';moved=box}else if(moved){moved.style.translate='';moved=null}}
function show(t){target=t;page=/^(numeric|decimal|tel)$/.test(t.inputMode)||/^(number|tel)$/.test(t.type)?'num':'abc';shift=0;draw();
 const home=t.closest('dialog[open]')||document.documentElement;if(host.parentNode!==home){if(host.isConnected&&host.matches(':popover-open'))host.hidePopover();home.append(host)}
 host.style.display='block';if(!host.matches(':popover-open'))host.showPopover();const b=document.getElementById('home-button');if(b)b.style.visibility='hidden';t.scrollIntoView({block:'nearest'});room()}
function hide(){clearInterval(rep);host.style.display='none';if(host.isConnected&&host.matches(':popover-open'))host.hidePopover();if(moved)moved.style.translate='';moved=target=null;const b=document.getElementById('home-button');if(b)b.style.visibility=''}
function send(t,type,k){return t.dispatchEvent(new KeyboardEvent(type,{key:k,code:k,keyCode:k==='Enter'?13:k==='Backspace'?8:0,which:k==='Enter'?13:k==='Backspace'?8:0,bubbles:true,composed:true,cancelable:true}))}
function press(k){const t=field()||target;if(!t||!t.isConnected)return hide();if(field()!==t)t.focus();
 if(k==='hide'){hide();return}
 if(k==='shift'){shift=(shift+1)%3;return draw()}
 if(k==='abc'||k==='sym'){page=k;shift=0;return draw()}
 if(k==='back'){document.execCommand('delete');return}
 if(k==='enter'){if(t.tagName==='TEXTAREA'||t.isContentEditable){document.execCommand('insertText',false,'\n');return}
  const go=send(t,'keydown','Enter');send(t,'keyup','Enter');if(go&&t.form)t.form.requestSubmit();return}
 document.execCommand('insertText',false,k==='space'?' ':shift&&page==='abc'?k.toUpperCase():k);if(shift===1){shift=0;draw()}}
kb.addEventListener('pointerdown',e=>{e.preventDefault();const b=e.target.closest('button');if(!b)return;b.classList.add('down');setTimeout(()=>b.classList.remove('down'),110);press(b.dataset.k);
 clearInterval(rep);if(b.dataset.k==='back'){const s=Date.now();rep=setInterval(()=>{if(Date.now()-s>450)press('back')},70)}});
for(const e of ['pointerup','pointercancel','pointerleave'])kb.addEventListener(e,()=>clearInterval(rep));
for(const e of ['mousedown','touchstart','contextmenu'])kb.addEventListener(e,x=>x.preventDefault(),{passive:false});
addEventListener('pointerdown',e=>{touched=e.pointerType!=='mouse'},true);
addEventListener('click',e=>{if(touched&&!e.composedPath().includes(host)){const f=field();if(f&&e.composedPath().includes(f))show(f)}},true);
addEventListener('focusin',()=>{const f=field();if(touched&&f&&f!==target)show(f)},true);
addEventListener('focusout',()=>setTimeout(()=>{if(target&&!field())hide()},150),true);
addEventListener('keydown',e=>{if(e.isTrusted&&target&&e.key.length===1)hide()},true); // a real key was used
addEventListener('resize',()=>{if(target)room()});
})();
