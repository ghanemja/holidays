/*! National What Day? Copyright (c) 2026 Janelle Ghanem (janelle.builds)
 *  https://www.instagram.com/janelle.builds/ | https://www.linkedin.com/in/janelle-ghanem/ | https://github.com/ghanemja
 *  SPDX-License-Identifier: MIT. Keep this notice in copies. Full text: LICENSE */
/* janelle-follow: creator credit chip (self-contained, Shadow DOM) */
(()=>{if(customElements.get('janelle-follow'))return;
const IG='<svg viewBox="0 0 24 24" width="15" height="15" fill="none" stroke="currentColor" stroke-width="1.9" aria-hidden="true"><rect x="3" y="3" width="18" height="18" rx="5.5"/><circle cx="12" cy="12" r="4.2"/><circle cx="17.4" cy="6.6" r="1.1" fill="currentColor" stroke="none"/></svg>';
const LI='<svg viewBox="0 0 24 24" width="15" height="15" aria-hidden="true"><rect x="2.5" y="2.5" width="19" height="19" rx="4" fill="currentColor"/><path d="M7.4 10.2V17M7.4 7.2v.05M11.2 17v-6.8M11.2 13.2c0-1.9 1.1-3.1 2.6-3.1 1.6 0 2.5 1.1 2.5 3.1V17" stroke="#141418" stroke-width="2.1" stroke-linecap="round" fill="none"/></svg>';
const GH='<svg viewBox="0 0 24 24" width="15" height="15" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="6.5" cy="5.5" r="2.5"/><circle cx="6.5" cy="18.5" r="2.5"/><circle cx="17.5" cy="8.5" r="2.5"/><path d="M6.5 8v8M17.500 11c0 3.500-4 3.500-11 4.500"/></svg>';
const CSS=`:host{all:initial;position:fixed;z-index:2147483000;font:500 12px/1.2 system-ui,-apple-system,"Segoe UI",Roboto,sans-serif;color:#fff;-webkit-font-smoothing:antialiased}
*{box-sizing:border-box}
:host,.w{pointer-events:none}.c,:host([open]) .p{pointer-events:auto}
.w{display:flex;flex-direction:column;gap:6px;align-items:flex-end}
:host([data-v=b]) .w{flex-direction:column-reverse}
:host([data-h=l]) .w{align-items:flex-start}
.c,.p{background:rgba(18,18,22,.62);-webkit-backdrop-filter:blur(8px);backdrop-filter:blur(8px);border:.5px solid rgba(255,255,255,.22)}
.c{position:relative;display:inline-flex;align-items:center;gap:6px;margin:0;padding:6px 11px;border-radius:999px;color:#fff;font:inherit;cursor:pointer;opacity:.6;transition:opacity .2s}
.c::before{content:"";position:absolute;inset:-8px}
.w:hover .c,.c:focus-visible,:host([open]) .c{opacity:1}
.c:focus-visible,a:focus-visible{outline:2px solid #fff;outline-offset:2px}
.p{display:flex;flex-direction:column;gap:2px;min-width:192px;padding:8px;border-radius:14px;opacity:0;visibility:hidden;transform:translateY(4px);transition:opacity .18s,transform .18s,visibility .18s}
:host([data-v=t]) .p{transform:translateY(-4px)}
:host([open]) .p{opacity:1;visibility:visible;transform:none}
.t{padding:2px 6px 6px;font-weight:400;color:rgba(255,255,255,.72)}
a{display:flex;align-items:center;gap:8px;padding:9px 6px;border-radius:8px;color:#fff;text-decoration:none}
a:hover{background:rgba(255,255,255,.12)}
@media(prefers-reduced-motion:reduce){.c,.p{transition:none}}`;
class JF extends HTMLElement{
connectedCallback(){if(this.shadowRoot)return;
const s=this.attachShadow({mode:'open'});
s.innerHTML=`<style>${CSS}</style><div class="w"><button class="c" type="button" aria-expanded="false" aria-label="More from Janelle: janelle.builds">${IG}<span>janelle.builds</span></button><div class="p" role="group" aria-label="Follow Janelle"><span class="t">More builds, follow along</span><a href="https://www.instagram.com/janelle.builds/" target="_blank" rel="noopener">${IG}<span>@janelle.builds</span></a><a href="https://www.linkedin.com/in/janelle-ghanem/" target="_blank" rel="noopener">${LI}<span>Janelle Ghanem</span></a><a href="https://github.com/ghanemja" target="_blank" rel="noopener" aria-label="GitHub, ghanemja">${GH}<span>GitHub: ghanemja</span></a></div></div>`;
const b=s.querySelector('.c'),w=s.querySelector('.w');let t,hv=false;
const set=o=>{this.toggleAttribute('open',o);b.setAttribute('aria-expanded',o)};
b.addEventListener('click',e=>{e.stopPropagation();if(hv){hv=false;set(true)}else set(!this.hasAttribute('open'))});
w.addEventListener('pointerenter',e=>{if(e.pointerType==='mouse'){clearTimeout(t);if(!this.hasAttribute('open'))hv=true;set(true)}});
w.addEventListener('pointerleave',e=>{if(e.pointerType==='mouse'){hv=false;t=setTimeout(()=>set(false),250)}});
document.addEventListener('pointerdown',e=>{if(!e.composedPath().includes(this))set(false)});
document.addEventListener('keydown',e=>{if(e.key==='Escape')set(false)});
const go=()=>{if(!this.hasAttribute('open'))this.pick()};
go();setTimeout(go,1500);let r;addEventListener('resize',()=>{clearTimeout(r);r=setTimeout(go,300)});}
pick(){ // this page keeps the top right corner free for the chip
const k=(this.dataset.corner||'br').split(',')[0],o=12,x=12,v=k[0],h=k[1],st=this.style;this.dataset.v=v;this.dataset.h=h;
st.top=st.bottom=st.left=st.right='auto';
st[v==='t'?'top':'bottom']=`max(${o}px,env(safe-area-inset-${v==='t'?'top':'bottom'}))`;
st[h==='l'?'left':'right']=`max(${x}px,env(safe-area-inset-${h==='l'?'left':'right'}))`;}}
customElements.define('janelle-follow',JF);})();
export {};
