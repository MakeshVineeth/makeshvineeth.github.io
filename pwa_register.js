const RELOAD_COOLDOWN_KEY = 'makeshtech_sw_reloaded_at';
const RELOAD_COOLDOWN_MS = 10000;

function canSafelyReload() {
  if (document.visibilityState !== 'visible') {
    return false;
  }
  try {
    const raw = window.sessionStorage.getItem(RELOAD_COOLDOWN_KEY);
    const now = Date.now();
    if (raw) {
      const last = Number.parseInt(raw, 10);
      if (Number.isFinite(last) && now - last < RELOAD_COOLDOWN_MS) {
        return false;
      }
    }
    window.sessionStorage.setItem(RELOAD_COOLDOWN_KEY, String(now));
  } catch (_) {
    // Allow reload if sessionStorage is restricted in private browsing.
  }
  return true;
}

if ('serviceWorker' in navigator) {
  window.addEventListener('load', async () => {
    try {
      const registrations = await navigator.serviceWorker.getRegistrations();
      await Promise.all(
        registrations
          .filter((registration) => {
            const scriptUrl =
              registration.active?.scriptURL ||
              registration.waiting?.scriptURL ||
              registration.installing?.scriptURL ||
              '';
            return scriptUrl.includes('flutter_service_worker.js');
          })
          .map((registration) => registration.unregister())
      );

      const hadController = Boolean(navigator.serviceWorker.controller);
      let refreshing = false;

      navigator.serviceWorker.addEventListener('controllerchange', () => {
        if (hadController && !refreshing && canSafelyReload()) {
          refreshing = true;
          window.location.reload();
        }
      });

      const registration = await navigator.serviceWorker.register('./sw.js', {
        updateViaCache: 'none',
      });
      await registration.update();
    } catch (_) {
      // Keep the application functional even if service workers are restricted.
    }
  });
}
