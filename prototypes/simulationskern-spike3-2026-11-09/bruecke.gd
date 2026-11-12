# PROTOTYPE - NOT FOR PRODUCTION
# Web-Seite von Weg B: IndexedDB direkt. Eigene Datenbank, getrennt von Godots /userfs.
extends RefCounted

const JS := """
(function(){
if(window.S3)return;
const BUILD="__BUILD__";
const S={bereit:false,fehler:"",keys:{},marken:{},fertig:{},persisted:null,persist:null,estimate:null,durability:"",
  dauer:null,ledger:null,ledgerFertig:false,ledgerOk:false,ok:{},sig:{}};
S.anzeige_standalone=window.matchMedia('(display-mode: standalone)').matches;
S.navigator_standalone=(window.navigator.standalone===undefined)?null:window.navigator.standalone;
const ctx=(S.anzeige_standalone||S.navigator_standalone===true)?"app":"tab";
S.ziel=BUILD+"|"+ctx+"|"+location.search+"|"+navigator.userAgent;
function tx(st){
  let t;
  try{t=S.db.transaction(st,'readwrite',{durability:'strict'});}catch(e){t=S.db.transaction(st,'readwrite');}
  S.durability=String(t.durability);
  return t;
}
function lsZahl(k){try{return parseInt(localStorage.getItem(k)||"0");}catch(e){return -1;}}
function signal(name){
  try{localStorage.setItem('s3.sig.'+name,String(lsZahl('s3.sig.'+name)+1));}catch(e){}
  try{const t=tx(['signale']);t.objectStore('signale').add({name:name,ts:Date.now()});}catch(e){}
}
function hoerer(){
  document.addEventListener('visibilitychange',()=>signal('visibility_'+document.visibilityState));
  window.addEventListener('pagehide',()=>signal('pagehide'));
  document.addEventListener('freeze',()=>signal('freeze'));
  document.addEventListener('resume',()=>signal('resume'));
}
const r=indexedDB.open('linienwerk_spike3',1);
r.onupgradeneeded=()=>{const d=r.result;
  d.createObjectStore('journal',{keyPath:'id'});
  d.createObjectStore('signale',{autoIncrement:true});
  d.createObjectStore('marken',{keyPath:'id'});
  d.createObjectStore('probe',{keyPath:'n'});
};
r.onerror=()=>{S.fehler="IndexedDB: "+r.error;};
r.onsuccess=()=>{S.db=r.result;
  const t=S.db.transaction(['journal','signale','marken'],'readonly');
  const j=t.objectStore('journal').getAllKeys();
  const si=t.objectStore('signale').getAll();
  const m=t.objectStore('marken').getAll();
  t.oncomplete=()=>{
    j.result.forEach(k=>{S.keys[k]=true;});
    m.result.forEach(x=>{S.marken[x.id]=x.ts;});
    const summe={};
    ['visibility_hidden','visibility_visible','pagehide','freeze','resume'].forEach(n=>{
      summe[n]={gefeuert:lsZahl('s3.sig.'+n),gespeichert:si.result.filter(x=>x.name===n).length};});
    S.sig=summe;
    hoerer();
    S.bereit=true;
  };
  t.onerror=()=>{S.fehler="Lesen: "+t.error;};
};
async function speicher(){
  try{S.persisted=await navigator.storage.persisted();}catch(e){S.persisted="Fehler: "+e;}
  try{S.estimate=await navigator.storage.estimate();}catch(e){S.estimate="Fehler: "+e;}
}
speicher();
window.S3={S:S,ctx:()=>ctx,
  schreibe:(id,neu)=>{
    const t=tx(['journal']);const t0=performance.now();
    t.objectStore('journal').put({id:id,ts:Date.now()});
    t.oncomplete=()=>{S.fertig[id]=performance.now()-t0;if(neu)location.reload();};
    t.onerror=t.onabort=()=>{S.fehler="Journal: "+(t.error||"abgebrochen");};
  },
  post:(zeile,k)=>{
    S.ok[k]=undefined;zeile.ziel=S.ziel;
    fetch('/ledger',{method:'POST',body:JSON.stringify(zeile)}).then(x=>{S.ok[k]=x.ok;}).catch(()=>{S.ok[k]=false;});
  },
  holeLedger:()=>{
    S.ledgerFertig=false;
    fetch('/ledger?ziel='+encodeURIComponent(S.ziel)).then(x=>x.json())
      .then(x=>{S.ledger=x;S.ledgerOk=true;S.ledgerFertig=true;})
      .catch(()=>{S.ledgerOk=false;S.ledgerFertig=true;});
  },
  dauertest:async()=>{
    S.dauer=null;const n=100;const t0=performance.now();
    for(let i=0;i<n;i++){
      await new Promise((ok,nein)=>{const t=tx(['probe']);t.objectStore('probe').put({n:i,d:'x'.repeat(200)});
        t.oncomplete=ok;t.onerror=t.onabort=()=>nein(t.error);});
    }
    S.dauer={n:n,gesamt_ms:performance.now()-t0};
  },
  marke:(id,ts)=>{const t=tx(['marken']);t.objectStore('marken').put({id:id,ts:ts});t.oncomplete=()=>{S.marken[id]=ts;};},
  fragePersist:()=>{navigator.storage.persist().then(x=>{S.persist=x;return speicher();}).catch(e=>{S.persist="Fehler: "+e;});}
};
})();
"""
