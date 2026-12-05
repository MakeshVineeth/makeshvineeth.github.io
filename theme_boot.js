(function () {
  var storageKey = 'makeshtech_hub_prefs_v1';
  var themeMode = 'system';
  try {
    var raw = window.localStorage.getItem(storageKey);
    if (raw) {
      var parsed = JSON.parse(raw);
      if (
        parsed &&
        (parsed.themeMode === 'dark' ||
          parsed.themeMode === 'light' ||
          parsed.themeMode === 'system')
      ) {
        themeMode = parsed.themeMode;
      }
    }
  } catch (_) {
    themeMode = 'system';
  }

  var resolved = themeMode;
  if (resolved === 'system') {
    var prefersDark =
      typeof window.matchMedia === 'function' &&
      window.matchMedia('(prefers-color-scheme: dark)').matches;
    resolved = prefersDark ? 'dark' : 'light';
  }

  var root = document.documentElement;
  root.dataset.theme = resolved;
  root.style.colorScheme = resolved;
})();
