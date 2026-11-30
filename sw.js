const CACHE='hb-2e62ac1f27';
  const ASSETS=['./','index.html','manifest.webmanifest','icon-192.png','icon-512.png'];
  self.addEventListener('install',e=>{e.waitUntil(caches.open(CACHE).then(c=>Promise.all(ASSETS.map(a=>fetch(new Request(a,{cache:'reload'})).then(r=>{if(r.ok)return c.put(a,r);}).catch(()=>{})))).then(()=>self.skipWaiting()));});
  self.addEventListener('activate',e=>{e.waitUntil(caches.keys().then(ks=>Promise.all(ks.filter(k=>k!==CACHE).map(k=>caches.delete(k)))).then(()=>self.clients.claim()));});
  self.addEventListener('fetch',e=>{
    const u=new URL(e.request.url);
    if(e.request.method!=='GET'||u.origin!==location.origin||u.pathname.endsWith('version.json'))return;
    const nav=e.request.mode==='navigate'||u.pathname.endsWith('/')||u.pathname.endsWith('index.html');
    if(nav){
      // Netværk først (altid nyeste version, når der er net), cache hvis nettet er væk eller langsomt
      e.respondWith((async()=>{
        const c=await caches.open(CACHE);
        const net=fetch(e.request,{cache:'no-store'}).then(r=>{if(r.ok)c.put('index.html',r.clone());return r;});
        const timeout=new Promise(res=>setTimeout(res,4000));
        const r=await Promise.race([net.catch(()=>null),timeout]);
        return r||await c.match('index.html')||await net;
      })());
      return;
    }
    e.respondWith(caches.match(e.request,{ignoreSearch:true}).then(r=>r||fetch(e.request)));
  });
  