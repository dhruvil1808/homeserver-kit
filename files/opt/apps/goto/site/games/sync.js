/* Sends a player's saves to the server. What couldn't be sent stays on this device and goes out the next time a games page is open. */
const Keep=(()=>{let d;let db=null;const open=()=>d||(d=new Promise((ok,no)=>{const r=indexedDB.open('home-games',1);r.onupgradeneeded=()=>r.result.createObjectStore('unsent');r.onsuccess=()=>ok(db=r.result);r.onerror=()=>no(r.error)}).catch(()=>null));
 const run=async(m,f)=>{const b=await open();if(!b)return null;return new Promise(ok=>{let v=null;try{const t=b.transaction('unsent',m),q=f(t.objectStore('unsent'));q.onsuccess=()=>{v=q.result};t.oncomplete=()=>ok(v);t.onerror=t.onabort=()=>ok(null)}catch{ok(null)}})};
 open();return{get:k=>run('readonly',s=>s.get(k)),all:()=>run('readonly',s=>s.getAll()),put:e=>run('readwrite',s=>s.put(e,e.p+'/'+e.g)),
 /* at once, for a page that is being closed: a browser doesn't wait for anything that takes a moment */
 now(e){try{if(!db)return this.put(e);const t=db.transaction('unsent','readwrite');t.objectStore('unsent').put(e,e.p+'/'+e.g);if(t.commit)t.commit()}catch{}},
 /* only when nothing newer took its place */
 async del(e){const b=await open();if(!b)return;return new Promise(ok=>{const t=b.transaction('unsent','readwrite'),s=t.objectStore('unsent'),k=e.p+'/'+e.g,q=s.get(k);q.onsuccess=()=>{if(q.result&&q.result.n===e.n)s.delete(k)};t.oncomplete=t.onerror=t.onabort=()=>ok()})}}})();
const putSave=async(e,what,q,body)=>{try{const r=await fetch(`/api/games/save/${e.p}/${e.g}/${what}?${new URLSearchParams(q)}`,{method:'PUT',headers:{'X-Home':'1','Content-Type':'application/octet-stream'},body,keepalive:body.length<6e4,signal:AbortSignal.timeout(45000)});return[r.status,await r.json().catch(()=>({}))]}catch{return[0,{}]}};
const zip=async(b,how)=>new Uint8Array(await new Response(new Blob([b]).stream().pipeThrough(how?new DecompressionStream('gzip'):new CompressionStream('gzip'))).arrayBuffer());
/* e: {p player, g game, n number, base (the save it was made from), sav (when changed), own (the save, changed or not), state (the exact moment), i (its mark), seen (the mark before it), v (emulator)}
   Answers: ok (h: the save now on the server), other (played elsewhere too), gone, away */
async function sendSave(e,force){let h=e.base;const f=force?{force:1}:{},b=e.sav||(force?e.own:null),lost=async j=>{await Keep.del(e);return{is:'gone',why:j.error}};
 if(b){const[c,j]=await putSave(e,'sav',{base:e.base,...f},b);if(c===409)return{is:'other',t:j.t};if(c===404||c===400||c===413)return lost(j);if(c!==200)return{is:'away',why:j.error};h=j.h}
 let kept=false;if(e.state){let z=e.state;if(z[0]!==31||z[1]!==139)z=await zip(z);const[c,j]=await putSave(e,'state',{sav:h,v:e.v,i:e.i,seen:e.seen||'',...f},z);if(c===409)return{is:'other',t:j.t};if(c===404)return lost(j);if(c!==200&&c!==413&&c!==400)return{is:'away',why:j.error,h};kept=c===200}
 await Keep.del(e);return{is:'ok',h,kept}}
