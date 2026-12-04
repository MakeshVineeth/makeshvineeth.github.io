// Compiles a dart2wasm-generated main module from `source` which can then
// be instantiated via the `instantiate` method.
//
// `source` needs to be a `Response` object (or promise thereof) e.g. created
// via the `fetch()` JS API.
export async function compileStreaming(source) {
  const builtins = {builtins: ['js-string'], importedStringConstants: ''};
  return new CompiledApp(
      await _compileStreaming(source, builtins), builtins);
}

// Compiles a dart2wasm-generated wasm module from `bytes` which is then
// instantiable via the `instantiate` method.
export async function compile(bytes) {
  const builtins = {builtins: ['js-string'], importedStringConstants: ''};
  return new CompiledApp(await WebAssembly.compile(bytes, builtins), builtins);
}

let _isCompileStreamingSupported;
async function _compileStreaming(source, builtins) {
  _isCompileStreamingSupported ??= WebAssembly.compileStreaming(
    new Response(
      new Uint8Array([0,97,115,109,1,0,0,0,1,4,1,96,0,0,2,23,1,14,119,97,115,109,58,106,115,45,115,116,114,105,110,103,4,99,97,115,116,0,0]),
      {headers: {'Content-Type': 'application/wasm'}},
    ),
    builtins,
  ).then(() => false, (e) => e instanceof WebAssembly.CompileError);
  if (await _isCompileStreamingSupported) {
    return WebAssembly.compileStreaming(source, builtins);
  }
  return WebAssembly.compile(await (await source).arrayBuffer(), builtins);
}

class CompiledApp {
  constructor(module, builtins) {
    this.module = module;
    this.builtins = builtins;
  }

  // The second argument is an options object containing:
  // `loadDeferredModules` is a JS function that takes an array of module names
  //   matching wasm files produced by the dart2wasm compiler. It also takes a
  //   callback that should be invoked for each loaded module with 2 arguments:
  //   (1) the module name, (2) the loaded module in a format supported by
  //   `WebAssembly.compile` or `WebAssembly.compileStreaming`. The callback
  //   returns a Promise that resolves when the module is instantiated.
  //   loadDeferredModules should return a Promise that resolves when all the
  //   modules have been loaded and the callback promises have resolved.
  // `loadDeferredId` is a JS function that takes load ID produced by the
  //   compiler when the `use-load-ids` option is passed. Each load ID maps to
  //   one or more wasm files as specified in the emitted JSON file. It also
  //   takes a callback that should be invoked for each loaded module with 2
  //   arguments: (1) the module name, (2) the loaded module in a format
  //   supported by `WebAssembly.compile` or `WebAssembly.compileStreaming`.
  //   The callback returns a Promise that resolves when the module is
  //   instantiated.
  //   loadDeferredId should return a Promise that resolves when all the
  //   modules have been loaded and the callback promises have resolved.
  async instantiate(additionalImports, {loadDeferredModules, loadDeferredId} = {}) {
    let dartInstance;

    // Prints to the console
    function printToConsole(value) {
      if (typeof dartPrint == "function") {
        dartPrint(value);
        return;
      }
      if (typeof console == "object" && typeof console.log != "undefined") {
        console.log(value);
        return;
      }
      if (typeof print == "function") {
        print(value);
        return;
      }

      throw "Unable to print message: " + value;
    }

    // A special symbol attached to functions that wrap Dart functions.
    const jsWrappedDartFunctionSymbol = Symbol("JSWrappedDartFunction");

    function finalizeWrapper(dartFunction, wrapped) {
      wrapped.dartFunction = dartFunction;
      wrapped[jsWrappedDartFunctionSymbol] = true;
      return wrapped;
    }

    // Imports
    const dart2wasm = {
            AB: o => o,
      AC: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint32Array) return 1;
        return 2;
      },
      AD: (ms, c) =>
      setTimeout(() => dartInstance.exports.$invokeCallback(c),ms),
      AE: (x0,x1) => x0.contains(x1),
      AF: x0 => x0.click(),
      AG: x0 => x0.matches,
      AH: x0 => x0.hostElement,
      AI: (x0,x1) => { x0.spellcheck = x1 },
      B: s => printToConsole(s),
      BB: o => {
        if (o === undefined || o === null) return 0;
        if (typeof o === 'boolean') return 1;
        return 2;
      },
      BC: Function.prototype.call.bind(DataView.prototype.getInt32),
      BD: x0 => x0.parentElement,
      BE: (x0,x1) => x0.focus(x1),
      BF: (x0,x1) => x0.getElementsByClassName(x1),
      BG: (x0,x1) => x0.matchMedia(x1),
      BH: x0 => ({runApp: x0}),
      BI: (x0,x1) => { x0.disabled = x1 },
      C: Function.prototype.call.bind(Number.prototype.toString),
      CB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const setValue = dartInstance.exports.$wasmI8ArraySet;
        for (let i = 0; i < length; i++) {
          setValue(wasmArray, wasmArrayOffset + i, jsArray[jsArrayOffset + i]);
        }
      },
      CC: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int32Array) return 1;
        return 2;
      },
      CD: (x0,x1) => x0.querySelectorAll(x1),
      CE: (x0,x1) => x0.closest(x1),
      CF: (x0,x1) => x0.contains(x1),
      CG: x0 => x0.matches,
      CH: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      CI: x0 => x0.debugSkipFontRetryDelay,
      D: Function.prototype.call.bind(BigInt.prototype.toString),
      DB: Function.prototype.call.bind(String.prototype.toLowerCase),
      DC: Function.prototype.call.bind(DataView.prototype.getUint16),
      DD: (x0,x1) => x0.item(x1),
      DE: (x0,x1) => x0.getAttribute(x1),
      DF: (s) => +s,
      DG: x0 => x0.timeStamp,
      DH: Function.prototype.call.bind(DataView.prototype.getBigInt64),
      DI: (x0,x1,x2) => x0.set(x1,x2),
      E: (exn) => {
        let stackString = exn.toString();
        let frames = stackString.split('\n');
        let drop = 4;
        if (frames[0].startsWith('Error')) {
            drop += 1;
        }
        return frames.slice(drop).join('\n');
      },
      EB: (o, p, r) => o.replaceAll(p, () => r),
      EC: o => o instanceof Uint16Array,
      ED: x0 => x0.length,
      EE: x0 => x0.activeElement,
      EF: x0 => x0.target,
      EG: (x0,x1) => x0.hasAttribute(x1),
      EH: (o, start, length) => new BigInt64Array(o.buffer, o.byteOffset + start, length),
      EI: x0 => x0.fontFallbackBaseUrl,
      F: o => String(o),
      FB: (x0,x1) => x0[x1],
      FC: Function.prototype.call.bind(DataView.prototype.getInt16),
      FD: x0 => x0.userAgent,
      FE: (x0,x1) => x0.add(x1),
      FF: (x0,x1) => x0.dispatchEvent(x1),
      FG: x0 => x0.type,
      FH: () => typeof dartUseDateNowForTicks !== "undefined",
      FI: x0 => x0.language,
      G: () => new Error().stack,
      GB: x0 => x0.length,
      GC: o => o instanceof Int16Array,
      GD: x0 => x0.maxTouchPoints,
      GE: x0 => x0.classList,
      GF: (x0,x1) => x0.createEvent(x1),
      GG: (x0,x1) => x0.getModifierState(x1),
      GH: () => Date.now(),
      GI: (x0,x1,x2,x3,x4,x5,x6,x7,x8,x9) => x0.drawImage(x1,x2,x3,x4,x5,x6,x7,x8,x9),
      H: s => JSON.stringify(s),
      HB: (x0,x1) => x0.exec(x1),
      HC: o => o instanceof Uint8ClampedArray,
      HD: x0 => x0.platform,
      HE: x0 => x0.data,
      HF: (x0,x1,x2,x3) => x0.initEvent(x1,x2,x3),
      HG: x0 => x0.buttons,
      HH: () => 1000 * performance.now(),
      HI: (x0,x1) => x0.getContext(x1),
      I: Function.prototype.call.bind(Number.prototype.toString),
      IB: x0 => x0.flags,
      IC: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint8Array) return 1;
        return 2;
      },
      ID: x0 => x0.navigator,
      IE: x0 => x0.scrollTop,
      IF: x0 => x0.readText(),
      IG: x0 => x0.ctrlKey,
      IH: (x0,x1) => x0.decode(x1),
      II: (x0,x1) => { x0.height = x1 },
      J: Function.prototype.call.bind(String.prototype.indexOf),
      JB: (s, m) => {
        try {
          return new RegExp(s, m);
        } catch (e) {
          return String(e);
        }
      },
      JC: Function.prototype.call.bind(DataView.prototype.setInt32),
      JD: s => new Date(s * 1000).getTimezoneOffset() * 60,
      JE: (handle) => clearTimeout(handle),
      JF: x0 => x0.clipboard,
      JG: x0 => x0.getBoundingClientRect(),
      JH: (x0,x1,x2) => x0.slice(x1,x2),
      JI: (x0,x1) => { x0.width = x1 },
      K: (s, p, i) => s.lastIndexOf(p, i),
      KB: o => o instanceof RegExp,
      KC: Function.prototype.call.bind(DataView.prototype.setUint32),
      KD: Date.now,
      KE: (x0,x1) => x0.removeAttribute(x1),
      KF: (x0,x1) => x0.writeText(x1),
      KG: x0 => x0.y,
      KH: x0 => new Uint8Array(x0),
      KI: (x0,x1) => x0.transferFromImageBitmap(x1),
      L: (exn) => {
        if (exn instanceof Error) {
          return exn.stack;
        } else {
          return null;
        }
      },
      LB: s => s.trim(),
      LC: Function.prototype.call.bind(DataView.prototype.setInt16),
      LD: (x0,x1,x2) => x0.setAttribute(x1,x2),
      LE: (x0,x1) => { x0.tabIndex = x1 },
      LF: x0 => x0.unlock(),
      LG: x0 => x0.x,
      LH: (x0,x1) => x0.adoptText(x1),
      LI: x0 => x0.height,
      M: o => o === undefined,
      MB: (x0,x1) => x0.error(x1),
      MC: Function.prototype.call.bind(DataView.prototype.setUint16),
      MD: (x0,x1,x2,x3) => x0.setProperty(x1,x2,x3),
      ME: (x0,x1) => { x0.value = x1 },
      MF: (x0,x1) => x0.lock(x1),
      MG: x0 => x0.top,
      MH: x0 => x0.first(),
      MI: x0 => x0.width,
      N: (c) =>
      queueMicrotask(() => dartInstance.exports.$invokeCallback(c)),
      NB: () => globalThis.console,
      NC: Function.prototype.call.bind(DataView.prototype.setUint8),
      ND: x0 => x0.style,
      NE: (x0,x1) => { x0.value = x1 },
      NF: x0 => x0.orientation,
      NG: x0 => x0.left,
      NH: x0 => x0.next(),
      NI: x0 => x0.rasterEndMilliseconds,
      O: (x0,x1) => x0.didCreateEngineInitializer(x1),
      OB: s => s.trimRight(),
      OC: Function.prototype.call.bind(DataView.prototype.setInt8),
      OD: (x0,x1) => x0.createElement(x1),
      OE: x0 => x0.value,
      OF: (x0,x1) => x0.querySelector(x1),
      OG: x0 => x0.offsetTop,
      OH: x0 => x0.current(),
      OI: x0 => x0.rasterStartMilliseconds,
      P: (x0,x1) => ({initializeEngine: x0,autoStart: x1}),
      PB: (x0,x1,x2,x3) => x0.pushState(x1,x2,x3),
      PC: Function.prototype.call.bind(DataView.prototype.getInt8),
      PD: x0 => x0.body,
      PE: x0 => x0.selectionDirection,
      PF: (x0,x1) => { x0.content = x1 },
      PG: x0 => x0.scrollLeft,
      PH: (x0,x1) => new Intl.v8BreakIterator(x0,x1),
      PI: x0 => x0.imageBitmaps,
      Q: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      QB: () => ({}),
      QC: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int8Array) return 1;
        return 2;
      },
      QD: x0 => x0.remove(),
      QE: x0 => x0.selectionStart,
      QF: x0 => x0.head,
      QG: x0 => x0.offsetLeft,
      QH: x0 => x0.v8BreakIterator,
      QI: x0 => x0.canvasKitMaximumSurfaces,
      R: (wasmFunction,f) => finalizeWrapper(f, function() { return wasmFunction(f,arguments.length) }),
      RB: (o, p, v) => o[p] = v,
      RC: (o, start, length) => new Float64Array(o.buffer, o.byteOffset + start, length),
      RD: (x0,x1) => x0.getPropertyValue(x1),
      RE: x0 => x0.selectionEnd,
      RF: (x0,x1) => { x0.name = x1 },
      RG: x0 => x0.offsetParent,
      RH: () => globalThis.Intl,
      RI: x0 => x0.hostElement,
      S: x0 => new Promise(x0),
      SB: () => [],
      SC: (o, start, length) => new Float32Array(o.buffer, o.byteOffset + start, length),
      SD: (x0,x1) => x0.warn(x1),
      SE: x0 => x0.value,
      SF: (x0,x1) => { x0.title = x1 },
      SG: x0 => x0.offsetY,
      SH: (x0,x1) => x0.segment(x1),
      SI: x0 => x0.location,
      T: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      TB: (a, i) => a.push(i),
      TC: (o, start, length) => new Uint32Array(o.buffer, o.byteOffset + start, length),
      TD: x0 => x0.console,
      TE: x0 => x0.selectionDirection,
      TF: () => globalThis.document,
      TG: x0 => x0.offsetX,
      TH: x0 => x0.index,
      TI: (x0,x1) => x0.getModifierState(x1),
      U: (x0,x1,x2) => x0.call(x1,x2),
      UB: x0 => new Int8Array(x0),
      UC: (o, start, length) => new Int32Array(o.buffer, o.byteOffset + start, length),
      UD: (x0,x1) => { x0.id = x1 },
      UE: x0 => x0.selectionStart,
      UF: (x0,x1) => x0.vibrate(x1),
      UG: x0 => x0.deltaMode,
      UH: x0 => x0.next(),
      UI: x0 => x0.metaKey,
      V: (constructor, args) => {
        const factoryFunction = constructor.bind.apply(
            constructor, [null, ...args]);
        return new factoryFunction();
      },
      VB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmI8ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      VC: (o, start, length) => new Uint16Array(o.buffer, o.byteOffset + start, length),
      VD: (x0,x1) => x0.requestAnimationFrame(x1),
      VE: x0 => x0.selectionEnd,
      VF: (o, p) => p in o,
      VG: x0 => x0.deltaY,
      VH: x0 => x0.value,
      VI: x0 => x0.altKey,
      W: x0 => new Array(x0),
      WB: x0 => new Uint8Array(x0),
      WC: (o, start, length) => new Int16Array(o.buffer, o.byteOffset + start, length),
      WD: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      WE: (x0,x1) => { x0.name = x1 },
      WF: x0 => x0.arrayBuffer(),
      WG: x0 => x0.deltaX,
      WH: x0 => x0.done,
      WI: x0 => x0.ctrlKey,
      X: o => [o],
      XB: x0 => new Uint8ClampedArray(x0),
      XC: (o, start, length) => new Uint8ClampedArray(o.buffer, o.byteOffset + start, length),
      XD: x0 => x0.now(),
      XE: (x0,x1) => { x0.placeholder = x1 },
      XF: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof ArrayBuffer) return 1;
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
          return 2;
        }
        return 3;
      },
      XG: x0 => x0.wheelDeltaY,
      XH: (o, m, a) => o[m].apply(o, a),
      XI: x0 => x0.isComposing,
      Y: (o0, o1) => [o0, o1],
      YB: x0 => new Int16Array(x0),
      YC: (o, start, length) => new Int8Array(o.buffer, o.byteOffset + start, length),
      YD: x0 => x0.performance,
      YE: (x0,x1) => { x0.autocomplete = x1 },
      YF: x0 => x0.status,
      YG: x0 => x0.wheelDeltaX,
      YH: x0 => x0.iterator,
      YI: x0 => x0.code,
      Z: (o0, o1, o2) => [o0, o1, o2],
      ZB: x0 => new Uint16Array(x0),
      ZC: b => !!b,
      ZD: (x0,x1) => x0.unregister(x1),
      ZE: (x0,x1) => { x0.type = x1 },
      ZF: (x0,x1) => x0.fetch(x1),
      ZG: x0 => x0.bottom,
      ZH: () => globalThis.Symbol,
      ZI: x0 => x0.repeat,
      a: (o0, o1, o2, o3) => [o0, o1, o2, o3],
      aB: x0 => new Int32Array(x0),
      aC: x0 => x0.history,
      aD: () => globalThis.window.FinalizationRegistry,
      aE: (x0,x1) => { x0.name = x1 },
      aF: x0 => x0.content,
      aG: x0 => x0.right,
      aH: (x0,x1) => new Intl.Segmenter(x0,x1),
      aI: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      b: (x0,x1,x2) => { x0[x1] = x2 },
      bB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmI32ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      bC: () => globalThis.window,
      bD: x0 => new window.FinalizationRegistry(x0),
      bE: (x0,x1) => { x0.placeholder = x1 },
      bF: x0 => x0.document,
      bG: x0 => x0.clientY,
      bH: x0 => x0.Segmenter,
      bI: x0 => x0.userAgent,
      c: o => o,
      cB: x0 => new Uint32Array(x0),
      cC: x0 => x0.search,
      cD: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      cE: (x0,x1) => { x0.scrollTop = x1 },
      cF: (x0,x1,x2,x3) => x0.register(x1,x2,x3),
      cG: x0 => x0.clientX,
      cH: x0 => x0.buffer,
      cI: x0 => x0.navigator,
      d: (o, p) => o[p],
      dB: x0 => new Float32Array(x0),
      dC: o => {
        if (o === null || o === undefined) return 0;
        if (typeof(o) === 'string') return 1;
        return 2;
      },
      dD: x0 => x0.scale,
      dE: x0 => x0.tagName,
      dF: (x0,x1,x2,x3) => x0.addEventListener(x1,x2,x3),
      dG: x0 => x0.changedTouches,
      dH: x0 => x0.wasmMemory,
      dI: (x0,x1,x2,x3) => x0.open(x1,x2,x3),
      e: () => globalThis,
      eB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmF32ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      eC: x0 => x0.location,
      eD: x0 => x0.visualViewport,
      eE: (x0,x1,x2) => x0.setSelectionRange(x1,x2),
      eF: (x0,x1) => x0.querySelector(x1),
      eG: x0 => x0.key,
      eH: () => globalThis.window._flutter_skwasmInstance,
      eI: () => globalThis.window,
      f: (x0,x1) => ({addView: x0,removeView: x1}),
      fB: x0 => new Float64Array(x0),
      fC: x0 => x0.pathname,
      fD: x0 => x0.devicePixelRatio,
      fE: (x0,x1,x2) => x0.setSelectionRange(x1,x2),
      fF: (x0,x1) => x0.querySelectorAll(x1),
      fG: x0 => x0.identifier,
      fH: () => new TextDecoder(),
      fI: x0 => x0.extraAssets,
      g: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      gB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmF64ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      gC: (x0,x1,x2,x3) => x0.replaceState(x1,x2,x3),
      gD: (d, digits) => d.toFixed(digits),
      gE: x0 => x0.visibilityState,
      gF: x0 => x0.tabIndex,
      gG: x0 => x0.touches,
      gH: (a, i) => a.splice(i, 1),
      gI: x0 => x0.fontManifest,
      h: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      hB: x0 => new ArrayBuffer(x0),
      hC: o => Object.keys(o),
      hD: x0 => x0.maxHeight,
      hE: x0 => x0.hasFocus(),
      hF: x0 => x0.parentNode,
      hG: x0 => x0.pressure,
      hH: a => a.pop(),
      hI: x0 => x0.assetManifest,
      i: (l, r) => l === r,
      iB: (x0,x1,x2) => new Uint8Array(x0,x1,x2),
      iC: f => f.dartFunction,
      iD: x0 => x0.maxWidth,
      iE: x0 => x0.relatedTarget,
      iF: x0 => x0.clientY,
      iG: x0 => x0.tiltY,
      iH: (map, o, v) => map.set(o, v),
      iI: x0 => x0.buildConfig,
      j: x0 => x0.random(),
      jB: (x0,x1,x2) => new DataView(x0,x1,x2),
      jC: o => typeof o === 'function' && o[jsWrappedDartFunctionSymbol] === true,
      jD: x0 => x0.minHeight,
      jE: x0 => x0.index,
      jF: x0 => x0.clientX,
      jG: x0 => x0.tiltX,
      jH: (map, o) => map.get(o),
      jI: x0 => x0.getReader(),
      k: o => o,
      kB: (o, p) => o[p],
      kC: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      kD: x0 => x0.minWidth,
      kE: x0 => x0.unicode,
      kF: x0 => x0.shiftKey,
      kG: x0 => x0.pointerType,
      kH: () => new WeakMap(),
      kI: x0 => x0.value,
      l: o => {
        if (o === undefined || o === null) return 0;
        if (typeof o === 'number') return 1;
        return 2;
      },
      lB: (o) => new DataView(o.buffer, o.byteOffset, o.byteLength),
      lC: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      lD: x0 => x0.height,
      lE: (x0,x1) => { x0.lastIndex = x1 },
      lF: x0 => x0.disconnect(),
      lG: x0 => x0.pointerId,
      lH: x0 => new WeakRef(x0),
      lI: x0 => x0.done,
      m: () => globalThis.Math,
      mB: Function.prototype.call.bind(Object.getOwnPropertyDescriptor(DataView.prototype, 'byteLength').get),
      mC: (p, s, f) => p.then(s, (e) => f(e, e === undefined)),
      mD: x0 => x0.width,
      mE: x0 => x0.dotAll,
      mF: x0 => new Intl.Locale(x0),
      mG: x0 => x0.getCoalescedEvents(),
      mH: x0 => x0.deref(),
      mI: x0 => x0.read(),
      n: (string, token) => string.split(token),
      nB: o => o.byteOffset,
      nC: (o, i) => o[i],
      nD: x0 => x0.screen,
      nE: x0 => x0.ignoreCase,
      nF: x0 => x0.region,
      nG: x0 => x0.blur(),
      nH: () => globalThis.WeakRef,
      nI: x0 => x0.body,
      o: (a, i) => a[i],
      oB: o => o.buffer,
      oC: o => o.length,
      oD: s => {
        if (!/^\s*[+-]?(?:Infinity|NaN|(?:\.\d+|\d+(?:\.\d*)?)(?:[eE][+-]?\d+)?)\s*$/.test(s)) {
          return NaN;
        }
        return parseFloat(s);
      },
      oE: x0 => x0.multiline,
      oF: x0 => x0.script,
      oG: (x0,x1) => x0.setPointerCapture(x1),
      oH: (o, offsetInBytes, lengthInBytes) => {
        var dst = new ArrayBuffer(lengthInBytes);
        new Uint8Array(dst).set(new Uint8Array(o, offsetInBytes, lengthInBytes));
        return new DataView(dst);
      },
      oI: (x0,x1) => new OffscreenCanvas(x0,x1),
      p: a => a.length,
      pB: (b, o) => new DataView(b, o),
      pC: o => {
        const proto = Object.getPrototypeOf(o);
        return proto === Object.prototype || proto === null;
      },
      pD: (x0,x1) => x0.removeProperty(x1),
      pE: s => {
        if (/[[\]{}()*+?.\\^$|]/.test(s)) {
            s = s.replace(/[[\]{}()*+?.\\^$|]/g, '\\$&');
        }
        return s;
      },
      pF: x0 => x0.language,
      pG: x0 => x0.button,
      pH: (a, s, e) => a.slice(s, e),
      pI: x0 => x0.assetBase,
      q: o => o instanceof Array,
      qB: (b, o, l) => new DataView(b, o, l),
      qC: o => {
        if (o === undefined) return 1;
        var type = typeof o;
        if (type === 'boolean') return 2;
        if (type === 'number') return 3;
        if (type === 'string') return 4;
        if (o instanceof Array) return 5;
        if (ArrayBuffer.isView(o)) {
          if (o instanceof Int8Array) return 6;
          if (o instanceof Uint8Array) return 7;
          if (o instanceof Uint8ClampedArray) return 8;
          if (o instanceof Int16Array) return 9;
          if (o instanceof Uint16Array) return 10;
          if (o instanceof Int32Array) return 11;
          if (o instanceof Uint32Array) return 12;
          if (o instanceof Float32Array) return 13;
          if (o instanceof Float64Array) return 14;
          if (o instanceof DataView) return 15;
        }
        if (o instanceof ArrayBuffer) return 16;
        // Feature check for `SharedArrayBuffer` before doing a type-check.
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
            return 17;
        }
        if (o instanceof Promise) return 18;
        return 19;
      },
      qD: (x0,x1) => x0.appendChild(x1),
      qE: x0 => x0.keyCode,
      qF: x0 => x0.languages,
      qG: (x0,x1) => x0.prepend(x1),
      qH: (x0,x1,x2) => x0.insertBefore(x1,x2),
      qI: x0 => x0.loader,
      r: (string, times) => string.repeat(times),
      rB: Function.prototype.call.bind(DataView.prototype.getUint8),
      rC: x0 => x0.state,
      rD: x0 => x0.debugShowSemanticsNodes,
      rE: (x0,x1) => x0.scrollIntoView(x1),
      rF: (x0,x1) => x0.observe(x1),
      rG: x0 => x0.innerHeight,
      rH: x0 => x0.id,
      rI: () => globalThis._flutter,
      s: (decoder, codeUnits) => decoder.decode(codeUnits),
      sB: Function.prototype.call.bind(DataView.prototype.getFloat64),
      sC: x0 => x0.hash,
      sD: (o, c) => o instanceof c,
      sE: x0 => x0.multiViewEnabled,
      sF: x0 => new ResizeObserver(x0),
      sG: x0 => x0.height,
      sH: x0 => x0.offsetHeight,
      t: (o, start, length) => new Uint8Array(o.buffer, o.byteOffset + start, length),
      tB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float64Array) return 1;
        return 2;
      },
      tC: (x0,x1,x2) => x0.removeEventListener(x1,x2),
      tD: x0 => x0.vendor,
      tE: x0 => x0.parent,
      tF: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      tG: x0 => x0.width,
      tH: x0 => x0.offsetWidth,
      u: () => new TextDecoder("utf-8", {fatal: true}),
      uB: Function.prototype.call.bind(DataView.prototype.setFloat64),
      uC: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      uD: (x0,x1) => x0.createTextNode(x1),
      uE: (x0,x1) => x0.replaceWith(x1),
      uF: x0 => globalThis.parseFloat(x0),
      uG: x0 => x0.clientHeight,
      uH: x0 => x0.stopPropagation(),
      v: () => new TextDecoder("utf-8", {fatal: false}),
      vB: (t, s) => t.set(s),
      vC: x0 => x0.state,
      vD: (x0,x1) => { x0.nonce = x1 },
      vE: (x0,x1) => { x0.className = x1 },
      vF: (x0,x1) => x0.getComputedStyle(x1),
      vG: x0 => x0.clientWidth,
      vH: x0 => x0.disabled,
      w: s => s.trimLeft(),
      wB: Function.prototype.call.bind(DataView.prototype.setFloat32),
      wC: (x0,x1,x2) => x0.addEventListener(x1,x2),
      wD: x0 => x0.nonce,
      wE: (x0,x1) => { x0.action = x1 },
      wF: x0 => x0.documentElement,
      wG: x0 => x0.innerWidth,
      wH: (x0,x1) => { x0.min = x1 },
      x: s => s.toUpperCase(),
      xB: Function.prototype.call.bind(DataView.prototype.getFloat32),
      xC: (x0,x1) => x0.go(x1),
      xD: () => globalThis.window.flutterConfiguration,
      xE: (x0,x1) => { x0.method = x1 },
      xF: (x0,x1) => x0.get(x1),
      xG: (x0,x1) => x0.removeChild(x1),
      xH: (x0,x1) => { x0.max = x1 },
      y: Object.is,
      yB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float32Array) return 1;
        return 2;
      },
      yC: (x0,x1) => x0.append(x1),
      yD: (x0,x1) => x0.attachShadow(x1),
      yE: (x0,x1) => { x0.noValidate = x1 },
      yF: x0 => x0.computedStyleMap(),
      yG: x0 => x0.firstChild,
      yH: (x0,x1) => { x0.disabled = x1 },
      z: (x0,x1) => x0.test(x1),
      zB: Function.prototype.call.bind(DataView.prototype.getUint32),
      zC: (x0,x1) => { x0.textContent = x1 },
      zD: x0 => x0.preventDefault(),
      zE: x0 => x0.isConnected,
      zF: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      zG: x0 => x0.viewConstraints,
      zH: (x0,x1) => { x0.scrollLeft = x1 },

    };

    const baseImports = {
      _: dart2wasm,
      Math: Math,
      Date: Date,
      Object: Object,
      Array: Array,
      Reflect: Reflect,
      WebAssembly: {
        JSTag: WebAssembly.JSTag,
      },
      "": new Proxy({}, { get(_, prop) { return prop; } }),

    };

    

    dartInstance = await WebAssembly.instantiate(this.module, {
      ...baseImports,
      ...additionalImports,
      
    });

    return new InstantiatedApp(this, dartInstance);
  }
}

class InstantiatedApp {
  constructor(compiledApp, instantiatedModule) {
    this.compiledApp = compiledApp;
    this.instantiatedModule = instantiatedModule;
  }

  // Call the main function with the given arguments.
  invokeMain(...args) {
    this.instantiatedModule.exports.$invokeMain(args);
  }
}
