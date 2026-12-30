// Keeps a copy of the box on the phone. It opens at once from the copy, then looks for a newer one, and tells the page when there is one
const BOX = 'dado-d20', FILES = ['./', 'manifest.webmanifest', 'icon-180.png', 'icon-512.png', 'fx-a.jpg?v=6bd9de84', 'fx-b.jpg?v=9595917f', 'sounds.m4a?v=fe8d4ba9'], urls = FILES.map(f => new URL(f, location).href);
self.addEventListener('install', e => e.waitUntil(caches.open(BOX).then(c => c.addAll(urls.map(u => new Request(u, { cache: 'reload' })))).then(() => self.skipWaiting())));
self.addEventListener('activate', e => e.waitUntil(caches.open(BOX).then(async c => { for (const r of await c.keys()) if (!urls.includes(r.url)) await c.delete(r); }).then(() => self.clients.claim())));
let news = Promise.resolve(false);   // whether the page that was asked for last is newer than the copy
self.addEventListener('message', e => e.waitUntil(news.then(n => { if (n) e.source.postMessage('new'); })));
self.addEventListener('fetch', e => {
  if (e.request.method !== 'GET' || new URL(e.request.url).origin !== location.origin) return;
  e.respondWith(caches.open(BOX).then(async c => {
    const page = e.request.mode === 'navigate', key = page ? urls[0] : e.request, kept = await c.match(key);
    const fresh = fetch(e.request, { cache: 'no-cache' }).then(async r => { if (r.ok) await c.put(key, r.clone()); return r; });
    if (page) news = kept ? Promise.all([fresh.then(r => r.ok ? r.clone().text() : null), kept.clone().text()]).then(([a, b]) => a !== null && a !== b, () => false) : Promise.resolve(false);
    if (kept) { e.waitUntil(page ? news : fresh.catch(() => {})); return kept; }
    return fresh;
  }));
});
