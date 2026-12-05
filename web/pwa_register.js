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
        if (hadController && !refreshing) {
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
