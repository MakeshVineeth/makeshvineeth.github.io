const CACHE_NAME = 'makeshtech-hub-v9-9-3';
const NAVIGATE_TIMEOUT_MS = 1800;
const APP_SHELL_URLS = [
  './',
  './index.html',
  './manifest.json',
  './theme_boot.js',
  './flutter_bootstrap.js',
  './pwa_register.js',
  './icons/Icon-192.png',
];

self.addEventListener('install', (event) => {
  event.waitUntil(
    (async () => {
      try {
        const cache = await caches.open(CACHE_NAME);
        await Promise.allSettled(
          APP_SHELL_URLS.map(async (shellUrl) => {
            const response = await fetch(shellUrl, { cache: 'no-cache' });
            if (response && response.ok && response.type === 'basic') {
              await cache.put(shellUrl, response);
            }
          })
        );
      } catch (_) {
        // Ignore transient offline pre-cache failures; skipWaiting proceeds.
      }
      await self.skipWaiting();
    })()
  );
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

function isNavigationRequest(request, url) {
  if (request.mode === 'navigate') {
    return true;
  }
  const path = url.pathname;
  return path.endsWith('/') || path.endsWith('.html');
}

async function fetchWithTimeout(request, options, timeoutMs) {
  const controller = new AbortController();
  const timerId = setTimeout(() => controller.abort(), timeoutMs);
  try {
    return await fetch(request, {
      ...options,
      signal: controller.signal,
    });
  } finally {
    clearTimeout(timerId);
  }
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

async function matchAppShell(cache, request) {
  return (
    (await cache.match(request)) ||
    (await cache.match('./index.html')) ||
    (await cache.match('./')) ||
    (await caches.match(request)) ||
    (await caches.match('./index.html')) ||
    (await caches.match('./'))
  );
}

self.addEventListener('fetch', (event) => {
  if (event.request.method !== 'GET') {
    return;
  }

  const url = new URL(event.request.url);
  if (url.origin !== self.location.origin || url.pathname.endsWith('/sw.js')) {
    return;
  }

  if (isNavigationRequest(event.request, url)) {
    event.respondWith(
      (async () => {
        const cache = await caches.open(CACHE_NAME);
        try {
          const networkResponse = await fetchWithTimeout(
            event.request,
            { cache: 'no-cache' },
            NAVIGATE_TIMEOUT_MS
          );
          if (
            networkResponse &&
            networkResponse.ok &&
            networkResponse.type === 'basic'
          ) {
            event.waitUntil(
              cachePutSafely(event.request, networkResponse.clone())
            );
            return networkResponse;
          }
          const shellFallback = await matchAppShell(cache, event.request);
          return shellFallback || networkResponse;
        } catch (_) {
          const shellFallback = await matchAppShell(cache, event.request);
          return shellFallback || Response.error();
        }
      })()
    );
    return;
  }

  event.respondWith(
    (async () => {
      const cache = await caches.open(CACHE_NAME);
      const cached = await cache.match(event.request);
      if (cached) {
        return cached;
      }
      try {
        const networkResponse = await fetch(event.request);
        if (
          networkResponse &&
          networkResponse.ok &&
          networkResponse.type === 'basic'
        ) {
          event.waitUntil(
            cachePutSafely(event.request, networkResponse.clone())
          );
        }
        return networkResponse;
      } catch (_) {
        const fallback =
          (await cache.match(event.request)) ||
          (await caches.match(event.request));
        return fallback || Response.error();
      }
    })()
  );
});
