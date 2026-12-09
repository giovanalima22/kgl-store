/* KGL Gestão · service worker
   Deixa o app abrir rápido e instalável. Dados (Supabase) NUNCA ficam
   guardados aqui: sempre vêm da internet, para não mostrar nada velho. */
const CACHE = 'kgl-gestao-v1';
const BASE = ['./', './index.html', './manifest.json', './icone-192.png', './icone-512.png'];

self.addEventListener('install', e => {
  e.waitUntil(caches.open(CACHE).then(c => c.addAll(BASE)).then(() => self.skipWaiting()));
});
self.addEventListener('activate', e => {
  e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k !== CACHE).map(k => caches.delete(k)))).then(() => self.clients.claim()));
});
self.addEventListener('fetch', e => {
  const req = e.request, url = new URL(req.url);
  if (req.method !== 'GET' || url.origin !== location.origin) return;   // Supabase e CDN: direto da rede
  // Sempre tenta a versão nova primeiro; sem internet, abre a última salva.
  e.respondWith(fetch(req).then(r => {
    if (r.ok) { const copia = r.clone(); caches.open(CACHE).then(c => c.put(req, copia)); }
    return r;
  }).catch(() => caches.match(req).then(r => r || caches.match('./index.html'))));
});
