// Laptop screen only: a Home button on every app, and back to the home page after 3 idle minutes.
const home='http://goto/home';
if(!(location.hostname==='goto'&&location.pathname==='/home')){
  if(location.hostname!=='goto'||/^\/(movies|photos|adblocker|kuma|speedtest)\//i.test(location.pathname)){
    const h=document.createElement('div');h.id='home-button';h.style.cssText='all:initial;position:fixed;left:20px;bottom:20px;z-index:2147483647';
    const b=document.createElement('button');b.textContent='Home';b.style.cssText='min-width:110px;height:56px;padding:0 26px;border:1px solid #ffffff40;border-radius:28px;background:#1d1e1e;color:#fff;font:600 20px Hub,sans-serif;cursor:pointer;box-shadow:0 4px 16px #0006';
    b.onclick=()=>location.href=home;h.attachShadow({mode:'open'}).append(b);document.documentElement.append(h);
  }
  let last=Date.now();for(const e of ['pointerdown','pointermove','keydown','wheel','touchstart'])addEventListener(e,()=>last=Date.now(),{capture:true,passive:true});
  setInterval(()=>{if([...document.querySelectorAll('video')].some(v=>!v.paused))last=Date.now();if(Date.now()-last>180000)location.href=home},5000);
}
