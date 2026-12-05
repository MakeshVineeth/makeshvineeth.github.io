const CACHE_NAME = 'makeshtech-hub-v9-2-0';

self.addEventListener('install', (event) => {
  event.waitUntil(self.skipWaiting());
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    (async () => {
      const cacheKeys = await caches.keys();
      await Promise.all(
        cacheKeys
          .filter((key) => key !== CACHE_NAME)
          .map((key) => caches.delete(key))
      );
      await self.clients.claim();
    })()
  );
});

function shouldBypassHttpCache(request, url) {
  if (request.mode === 'navigate') {
    return true;
  }
  const path = url.pathname;
  return (
    path.endsWith('/') ||
    path.endsWith('.html') ||
    path.endsWith('.js') ||
    path.endsWith('.mjs') ||
    path.endsWith('.json') ||
    path.endsWith('.wasm')
  );
}

function isStaticAsset(url) {
  const path = url.pathname;
  return (
    path.includes('/assets/') &&
    (path.endsWith('.webp') ||
      path.endsWith('.png') ||
      path.endsWith('.jpg') ||
      path.endsWith('.otf') ||
      path.endsWith('.ttf') ||
      path.endsWith('.svg'))
  );
}

async function cachePutSafely(request, response) {
  try {
    if (!response || !response.ok || response.type !== 'basic') {
      return;
    }
    const cache = await caches.open(CACHE_NAME);
    await cache.put(request, response);
  } catch (_) {
    // Ignore Cache Storage write or quota errors so valid responses always deliver.
  }
}

async function fetchAndCache(event, bypassHttpCache) {
  const networkResponse = bypassHttpCache
    ? await fetch(event.request, { cache: 'no-cache' })
    : await fetch(event.request);

  if (networkResponse && networkResponse.ok && networkResponse.type === 'basic') {
    event.waitUntil(cachePutSafely(event.request, networkResponse.clone()));
  }
  return networkResponse;
}

self.addEventListener('fetch', (event) => {
  if (event.request.method !== 'GET') {
    return;
  }

  const url = new URL(event.request.url);
  if (url.origin !== self.location.origin || url.pathname.endsWith('/sw.js')) {
    return;
  }

  if (isStaticAsset(url)) {
    event.respondWith(
      (async () => {
        try {
          const cached = await caches.match(event.request);
          if (cached) {
            event.waitUntil(fetchAndCache(event, false).catch(() => undefined));
            return cached;
          }
          return await fetchAndCache(event, false);
        } catch (_) {
          const fallback = await caches.match(event.request);
          return fallback || Response.error();
        }
      })()
    );
    return;
  }

  event.respondWith(
    (async () => {
      const bypassCache = shouldBypassHttpCache(event.request, url);
      try {
        return await fetchAndCache(event, bypassCache);
      } catch (_) {
        const cached = await caches.match(event.request);
        if (cached) {
          return cached;
        }
        if (event.request.mode === 'navigate') {
          return (
            (await caches.match('./index.html')) ||
            (await caches.match('./')) ||
            Response.error()
          );
        }
        return Response.error();
      }
    })()
  );
});
