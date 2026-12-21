/* =====================================================================
   DOMISOL VIRTUAL KEYBOARD v2.2 — Service Worker (PC & Android PWA)
   Pastikan CACHE_NAME selalu dinaikkan setiap rilis versi baru di GitHub.
   ===================================================================== */
const CACHE_NAME = "domisol-vk-v2.2";
const CACHE_PREFIX = "domisol-vk-";

const CORE_ASSETS = [
    "./",
    "./index.html",
    "./manifest.json",
    "./version.json",
    "./icon-192.png",
    "./icon-512.png",
    "./icon-maskable-192.png",
    "./icon-maskable-512.png",
    "./apple-touch-icon.png",
    "./favicon.png"
];

self.addEventListener("install", event => {
    event.waitUntil(
        caches.open(CACHE_NAME).then(async cache => {
            const results = await Promise.allSettled(
                CORE_ASSETS.map(async url => {
                    const res = await fetch(new Request(url, { cache: "reload" }));
                    if (!res.ok) {
                        throw new Error(`HTTP ${res.status}: ${url}`);
                    }
                    await cache.put(url, res);
                })
            );
            results.forEach((result, idx) => {
                if (result.status === "rejected") {
                    console.warn("[DOMISOL SW] Gagal precache:", CORE_ASSETS[idx], result.reason);
                }
            });
        }).then(() => self.skipWaiting())
    );
});

self.addEventListener("activate", event => {
    event.waitUntil(
        caches.keys().then(keys =>
            Promise.all(
                keys
                    .filter(key => key.startsWith(CACHE_PREFIX) && key !== CACHE_NAME)
                    .map(key => caches.delete(key))
            )
        ).then(() => self.clients.claim())
    );
});

self.addEventListener("message", event => {
    if (event.data && event.data.type === "SKIP_WAITING") {
        self.skipWaiting();
    }
});

self.addEventListener("fetch", event => {
    const req = event.request;
    if (req.method !== "GET") return;

    const url = new URL(req.url);
    if (url.origin !== self.location.origin) return;

    // 1. version.json selalu ambil dari jaringan dulu agar deteksi update akurat
    if (url.pathname.endsWith("/version.json")) {
        event.respondWith(
            fetch(req, { cache: "no-store" })
                .then(res => {
                    if (res && res.ok) {
                        const clone = res.clone();
                        caches.open(CACHE_NAME).then(cache => cache.put("./version.json", clone));
                    }
                    return res;
                })
                .catch(() => caches.match("./version.json"))
        );
        return;
    }

    // 2. Navigasi HTML (index.html): Network-first (no-cache), fallback cache saat offline
    if (req.mode === "navigate" || url.pathname.endsWith("/index.html") || url.pathname.endsWith("/")) {
        event.respondWith(
            fetch(req, { cache: "no-cache" })
                .then(res => {
                    if (res && res.ok) {
                        const clone = res.clone();
                        caches.open(CACHE_NAME).then(cache => cache.put("./index.html", clone));
                    }
                    return res;
                })
                .catch(() =>
                    caches.match("./index.html")
                        .then(cached => cached || caches.match("./"))
                )
        );
        return;
    }

    // 3. Aset statis (icon, manifest): Cache-first dengan pembaruan latar belakang
    event.respondWith(
        caches.match(req, { ignoreSearch: true }).then(cached => {
            const networkFetch = fetch(req)
                .then(res => {
                    if (res && res.ok) {
                        const clone = res.clone();
                        caches.open(CACHE_NAME).then(cache => cache.put(req, clone));
                    }
                    return res;
                })
                .catch(() => cached);

            return cached || networkFetch;
        })
    );
});
