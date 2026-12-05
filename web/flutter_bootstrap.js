{{flutter_js}}
{{flutter_build_config}}

(function () {
  var statusEl = document.getElementById('boot-status');
  var progressEl = document.getElementById('boot-progress-fill');
  var splashEl = document.getElementById('boot-splash');

  function setBootStage(label, percent) {
    if (statusEl) {
      statusEl.textContent = label;
    }
    if (progressEl) {
      progressEl.style.width = percent + '%';
    }
  }

  function dismissBootSplash() {
    if (!splashEl) {
      return;
    }
    splashEl.classList.add('boot-fade-out');
    var reduceMotion =
      typeof window.matchMedia === 'function' &&
      window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    window.setTimeout(
      function () {
        if (splashEl && splashEl.parentNode) {
          splashEl.parentNode.removeChild(splashEl);
        }
      },
      reduceMotion ? 0 : 240
    );
  }

  setBootStage('Opening MakeshTech Hub\u2026', 28);

  _flutter.loader.load({
    onEntrypointLoaded: async function (engineInitializer) {
      setBootStage('Preparing portfolio workspace\u2026', 68);
      var appRunner = await engineInitializer.initializeEngine();
      setBootStage('Rendering interface\u2026', 92);
      await appRunner.runApp();
      setBootStage('Ready', 100);
      dismissBootSplash();
    },
  });
})();
