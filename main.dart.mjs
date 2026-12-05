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
            AB: x0 => new Int16Array(x0),
      AC: (o, start, length) => new Uint8Array(o.buffer, o.byteOffset + start, length),
      AD: x0 => x0.tabIndex,
      AE: x0 => x0.matches,
      AF: x0 => x0.pointerId,
      AG: x0 => x0.maxHeight,
      AH: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof ArrayBuffer) return 1;
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
          return 2;
        }
        return 3;
      },
      AI: x0 => x0.width,
      AJ: (x0,x1) => { x0.disabled = x1 },
      B: s => printToConsole(s),
      BB: x0 => new Uint16Array(x0),
      BC: (o, start, length) => new Int8Array(o.buffer, o.byteOffset + start, length),
      BD: (x0,x1) => x0.contains(x1),
      BE: f => f.dartFunction,
      BF: x0 => x0.getCoalescedEvents(),
      BG: x0 => x0.maxWidth,
      BH: x0 => x0.status,
      BI: (x0,x1,x2,x3,x4,x5) => x0.createImageBitmap(x1,x2,x3,x4,x5),
      BJ: (x0,x1) => { x0.scrollLeft = x1 },
      C: Function.prototype.call.bind(Number.prototype.toString),
      CB: x0 => new Int32Array(x0),
      CC: (x0,x1) => x0.querySelector(x1),
      CD: x0 => x0.activeElement,
      CE: o => typeof o === 'function' && o[jsWrappedDartFunctionSymbol] === true,
      CF: s => s.trimLeft(),
      CG: x0 => x0.minHeight,
      CH: (x0,x1) => x0.fetch(x1),
      CI: (x0,x1) => x0.createImageBitmap(x1),
      CJ: (x0,x1) => { x0.spellcheck = x1 },
      D: Function.prototype.call.bind(BigInt.prototype.toString),
      DB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmI32ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      DC: (x0,x1) => x0.item(x1),
      DD: x0 => x0.parentNode,
      DE: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      DF: s => s.toUpperCase(),
      DG: x0 => x0.minWidth,
      DH: x0 => x0.content,
      DI: x0 => new Blob(x0),
      DJ: (x0,x1) => { x0.disabled = x1 },
      E: (exn) => {
        let stackString = exn.toString();
        let frames = stackString.split('\n');
        let drop = 4;
        if (frames[0].startsWith('Error')) {
            drop += 1;
        }
        return frames.slice(drop).join('\n');
      },
      EB: x0 => new Uint32Array(x0),
      EC: x0 => x0.length,
      ED: x0 => x0.tagName,
      EE: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      EF: (x0,x1) => x0.test(x1),
      EG: (x0,x1) => x0.removeProperty(x1),
      EH: x0 => x0.document,
      EI: x0 => x0.close(),
      EJ: (x0,x1,x2,x3,x4,x5,x6,x7,x8,x9) => x0.drawImage(x1,x2,x3,x4,x5,x6,x7,x8,x9),
      F: o => String(o),
      FB: x0 => new Float32Array(x0),
      FC: (x0,x1) => x0.querySelectorAll(x1),
      FD: x0 => x0.target,
      FE: (p, s, f) => p.then(s, (e) => f(e, e === undefined)),
      FF: (x0,x1) => x0[x1],
      FG: (x0,x1) => x0.add(x1),
      FH: () => typeof dartUseDateNowForTicks !== "undefined",
      FI: x0 => x0.naturalHeight,
      FJ: (x0,x1) => x0.getContext(x1),
      G: () => new Error().stack,
      GB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmF32ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      GC: (x0,x1) => x0.getAttribute(x1),
      GD: x0 => x0.clientY,
      GE: (o, i) => o[i],
      GF: x0 => x0.index,
      GG: x0 => x0.data,
      GH: () => Date.now(),
      GI: x0 => x0.naturalWidth,
      GJ: (x0,x1) => { x0.height = x1 },
      H: s => JSON.stringify(s),
      HB: x0 => new Float64Array(x0),
      HC: x0 => x0.remove(),
      HD: x0 => x0.clientX,
      HE: o => o.length,
      HF: x0 => x0.flags,
      HG: (x0,x1) => x0.removeAttribute(x1),
      HH: () => 1000 * performance.now(),
      HI: (x0,x1) => { x0.src = x1 },
      HJ: (x0,x1) => { x0.width = x1 },
      I: Function.prototype.call.bind(Number.prototype.toString),
      IB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmF64ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      IC: (x0,x1) => x0.appendChild(x1),
      ID: (x0,x1,x2) => x0.addEventListener(x1,x2),
      IE: o => {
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
      IF: (x0,x1) => x0.error(x1),
      IG: (x0,x1) => { x0.tabIndex = x1 },
      IH: (x0,x1) => x0.decode(x1),
      II: x0 => x0.displayHeight,
      IJ: (x0,x1) => x0.transferFromImageBitmap(x1),
      J: Function.prototype.call.bind(String.prototype.indexOf),
      JB: x0 => new ArrayBuffer(x0),
      JC: (x0,x1) => x0.append(x1),
      JD: (x0,x1,x2) => x0.setAttribute(x1,x2),
      JE: (x0,x1,x2,x3) => x0.register(x1,x2,x3),
      JF: () => globalThis.console,
      JG: (x0,x1) => { x0.value = x1 },
      JH: (x0,x1,x2) => x0.slice(x1,x2),
      JI: x0 => x0.displayWidth,
      JJ: x0 => x0.rasterEndMilliseconds,
      K: (s, p, i) => s.lastIndexOf(p, i),
      KB: (x0,x1,x2) => new Uint8Array(x0,x1,x2),
      KC: (x0,x1,x2,x3) => x0.setProperty(x1,x2,x3),
      KD: (x0,x1) => x0.closest(x1),
      KE: () => globalThis.window.FinalizationRegistry,
      KF: s => s.trimRight(),
      KG: (x0,x1) => { x0.value = x1 },
      KH: x0 => new Uint8Array(x0),
      KI: x0 => x0.duration,
      KJ: x0 => x0.rasterStartMilliseconds,
      L: (exn) => {
        if (exn instanceof Error) {
          return exn.stack;
        } else {
          return null;
        }
      },
      LB: (x0,x1,x2) => new DataView(x0,x1,x2),
      LC: x0 => x0.style,
      LD: (ms, c) =>
      setTimeout(() => dartInstance.exports.$invokeCallback(c),ms),
      LE: x0 => new window.FinalizationRegistry(x0),
      LF: x0 => x0.blur(),
      LG: x0 => x0.value,
      LH: (x0,x1) => x0.adoptText(x1),
      LI: (x0,x1) => x0.decode(x1),
      LJ: x0 => x0.imageBitmaps,
      M: o => o === undefined,
      MB: (o, p) => o[p],
      MC: x0 => x0.debugShowSemanticsNodes,
      MD: (handle) => clearTimeout(handle),
      ME: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      MF: (x0,x1) => x0.setPointerCapture(x1),
      MG: x0 => x0.selectionDirection,
      MH: x0 => x0.first(),
      MI: (x0,x1) => ({frameIndex: x0,completeFramesOnly: x1}),
      MJ: x0 => x0.canvasKitMaximumSurfaces,
      N: (c) =>
      queueMicrotask(() => dartInstance.exports.$invokeCallback(c)),
      NB: (o) => new DataView(o.buffer, o.byteOffset, o.byteLength),
      NC: o => o,
      ND: x0 => x0.maxTouchPoints,
      NE: (x0,x1) => x0.unregister(x1),
      NF: x0 => x0.button,
      NG: x0 => x0.selectionStart,
      NH: x0 => x0.next(),
      NI: x0 => x0.image,
      NJ: x0 => x0.hostElement,
      O: (x0,x1) => x0.didCreateEngineInitializer(x1),
      OB: Function.prototype.call.bind(Object.getOwnPropertyDescriptor(DataView.prototype, 'byteLength').get),
      OC: o => {
        if (o === undefined || o === null) return 0;
        if (typeof o === 'boolean') return 1;
        return 2;
      },
      OD: x0 => x0.platform,
      OE: x0 => x0.preventDefault(),
      OF: (x0,x1) => x0.prepend(x1),
      OG: x0 => x0.selectionEnd,
      OH: x0 => x0.current(),
      OI: x0 => x0.close(),
      OJ: x0 => x0.location,
      P: (x0,x1) => ({initializeEngine: x0,autoStart: x1}),
      PB: o => o.byteOffset,
      PC: (x0,x1) => x0.warn(x1),
      PD: s => new Date(s * 1000).getTimezoneOffset() * 60,
      PE: x0 => x0.parent,
      PF: x0 => x0.parentElement,
      PG: x0 => x0.value,
      PH: (x0,x1) => new Intl.v8BreakIterator(x0,x1),
      PI: x0 => new window.ImageDecoder(x0),
      PJ: (x0,x1) => x0.getModifierState(x1),
      Q: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      QB: o => o.buffer,
      QC: x0 => x0.console,
      QD: Date.now,
      QE: x0 => x0.timeStamp,
      QF: x0 => x0.innerHeight,
      QG: x0 => x0.selectionDirection,
      QH: x0 => x0.v8BreakIterator,
      QI: (x0,x1,x2,x3,x4) => ({type: x0,data: x1,premultiplyAlpha: x2,colorSpaceConversion: x3,preferAnimation: x4}),
      QJ: x0 => x0.metaKey,
      R: (wasmFunction,f) => finalizeWrapper(f, function() { return wasmFunction(f,arguments.length) }),
      RB: Function.prototype.call.bind(DataView.prototype.getUint8),
      RC: () => globalThis.window,
      RD: (x0,x1) => x0.contains(x1),
      RE: (x0,x1) => x0.hasAttribute(x1),
      RF: x0 => x0.innerWidth,
      RG: x0 => x0.selectionStart,
      RH: () => globalThis.Intl,
      RI: x0 => x0.name,
      RJ: x0 => x0.altKey,
      S: x0 => new Promise(x0),
      SB: (b, o) => new DataView(b, o),
      SC: (o, c) => o instanceof c,
      SD: (decoder, codeUnits) => decoder.decode(codeUnits),
      SE: x0 => x0.type,
      SF: x0 => x0.height,
      SG: x0 => x0.selectionEnd,
      SH: (x0,x1) => x0.segment(x1),
      SI: x0 => x0.repetitionCount,
      SJ: x0 => x0.ctrlKey,
      T: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      TB: (b, o, l) => new DataView(b, o, l),
      TC: (x0,x1) => x0.exec(x1),
      TD: () => new TextDecoder("utf-8", {fatal: true}),
      TE: (x0,x1) => x0.getModifierState(x1),
      TF: x0 => x0.width,
      TG: (x0,x1) => { x0.name = x1 },
      TH: x0 => x0.index,
      TI: x0 => x0.frameCount,
      TJ: x0 => x0.isComposing,
      U: (x0,x1,x2) => x0.call(x1,x2),
      UB: Function.prototype.call.bind(DataView.prototype.getFloat64),
      UC: x0 => x0.length,
      UD: () => new TextDecoder("utf-8", {fatal: false}),
      UE: x0 => x0.buttons,
      UF: x0 => x0.clientHeight,
      UG: (x0,x1) => { x0.placeholder = x1 },
      UH: x0 => x0.next(),
      UI: x0 => x0.selectedTrack,
      UJ: x0 => x0.code,
      V: (constructor, args) => {
        const factoryFunction = constructor.bind.apply(
            constructor, [null, ...args]);
        return new factoryFunction();
      },
      VB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float64Array) return 1;
        return 2;
      },
      VC: (x0,x1) => { x0.lastIndex = x1 },
      VD: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const setValue = dartInstance.exports.$wasmI8ArraySet;
        for (let i = 0; i < length; i++) {
          setValue(wasmArray, wasmArrayOffset + i, jsArray[jsArrayOffset + i]);
        }
      },
      VE: x0 => x0.ctrlKey,
      VF: x0 => x0.clientWidth,
      VG: (x0,x1) => { x0.autocomplete = x1 },
      VH: x0 => x0.value,
      VI: x0 => x0.completed,
      VJ: x0 => x0.repeat,
      W: x0 => new Array(x0),
      WB: Function.prototype.call.bind(DataView.prototype.setFloat64),
      WC: (s, m) => {
        try {
          return new RegExp(s, m);
        } catch (e) {
          return String(e);
        }
      },
      WD: (s) => +s,
      WE: x0 => x0.getBoundingClientRect(),
      WF: x0 => x0.isConnected,
      WG: (x0,x1) => { x0.type = x1 },
      WH: x0 => x0.done,
      WI: x0 => x0.ready,
      WJ: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      X: o => [o],
      XB: (t, s) => t.set(s),
      XC: (string, times) => string.repeat(times),
      XD: s => {
        if (!/^\s*[+-]?(?:Infinity|NaN|(?:\.\d+|\d+(?:\.\d*)?)(?:[eE][+-]?\d+)?)\s*$/.test(s)) {
          return NaN;
        }
        return parseFloat(s);
      },
      XE: x0 => x0.y,
      XF: x0 => x0.head,
      XG: (x0,x1) => { x0.name = x1 },
      XH: (o, m, a) => o[m].apply(o, a),
      XI: x0 => x0.tracks,
      XJ: (x0,x1) => x0.canShare(x1),
      Y: (o0, o1) => [o0, o1],
      YB: Function.prototype.call.bind(DataView.prototype.setFloat32),
      YC: o => o instanceof RegExp,
      YD: s => s.trim(),
      YE: x0 => x0.x,
      YF: (x0,x1) => { x0.content = x1 },
      YG: (x0,x1) => { x0.placeholder = x1 },
      YH: x0 => x0.iterator,
      YI: () => globalThis.window.ImageDecoder,
      YJ: (x0,x1) => x0.share(x1),
      Z: (o0, o1, o2) => [o0, o1, o2],
      ZB: Function.prototype.call.bind(DataView.prototype.getFloat32),
      ZC: x0 => x0.dotAll,
      ZD: x0 => x0.classList,
      ZE: x0 => x0.top,
      ZF: (x0,x1) => { x0.name = x1 },
      ZG: (x0,x1) => { x0.scrollTop = x1 },
      ZH: () => globalThis.Symbol,
      ZI: x0 => x0.pop(),
      ZJ: x0 => x0.message,
      a: (o0, o1, o2, o3) => [o0, o1, o2, o3],
      aB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float32Array) return 1;
        return 2;
      },
      aC: x0 => x0.unicode,
      aD: x0 => x0.relatedTarget,
      aE: x0 => x0.left,
      aF: (x0,x1) => x0.removeChild(x1),
      aG: (x0,x1,x2) => x0.setSelectionRange(x1,x2),
      aH: (x0,x1) => new Intl.Segmenter(x0,x1),
      aI: () => new AbortController(),
      aJ: (x0,x1,x2,x3) => x0.open(x1,x2,x3),
      b: (x0,x1,x2) => { x0[x1] = x2 },
      bB: Function.prototype.call.bind(DataView.prototype.getUint32),
      bC: x0 => x0.ignoreCase,
      bD: x0 => x0.hasFocus(),
      bE: x0 => x0.scrollTop,
      bF: x0 => x0.firstChild,
      bG: (x0,x1,x2) => x0.setSelectionRange(x1,x2),
      bH: x0 => x0.Segmenter,
      bI: (x0,x1) => globalThis.fetch(x0,x1),
      bJ: (x0,x1,x2) => ({files: x0,title: x1,text: x2}),
      c: o => o,
      cB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint32Array) return 1;
        return 2;
      },
      cC: x0 => x0.multiline,
      cD: x0 => x0.shiftKey,
      cE: x0 => x0.offsetTop,
      cF: x0 => x0.viewConstraints,
      cG: s => {
        if (/[[\]{}()*+?.\\^$|]/.test(s)) {
            s = s.replace(/[[\]{}()*+?.\\^$|]/g, '\\$&');
        }
        return s;
      },
      cH: x0 => x0.buffer,
      cI: (x0,x1,x2,x3,x4,x5) => ({method: x0,headers: x1,body: x2,credentials: x3,redirect: x4,signal: x5}),
      cJ: (x0,x1) => ({files: x0,text: x1}),
      d: (o, p) => o[p],
      dB: Function.prototype.call.bind(DataView.prototype.getInt32),
      dC: (string, token) => string.split(token),
      dD: x0 => x0.body,
      dE: x0 => x0.scrollLeft,
      dF: x0 => x0.hostElement,
      dG: x0 => x0.keyCode,
      dH: x0 => x0.wasmMemory,
      dI: (x0,x1) => x0.get(x1),
      dJ: (x0,x1) => ({files: x0,title: x1}),
      e: () => globalThis,
      eB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int32Array) return 1;
        return 2;
      },
      eC: (a, i) => a[i],
      eD: x0 => x0.visibilityState,
      eE: x0 => x0.offsetLeft,
      eF: x0 => ({runApp: x0}),
      eG: (x0,x1) => x0.scrollIntoView(x1),
      eH: () => globalThis.window._flutter_skwasmInstance,
      eI: (x0,x1) => x0.forEach(x1),
      eJ: x0 => ({files: x0}),
      f: (x0,x1) => ({addView: x0,removeView: x1}),
      fB: Function.prototype.call.bind(DataView.prototype.getUint16),
      fC: a => a.length,
      fD: (x0,x1,x2) => x0.removeEventListener(x1,x2),
      fE: x0 => x0.offsetParent,
      fF: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      fG: x0 => x0.multiViewEnabled,
      fH: () => new TextDecoder(),
      fI: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1,x2) { return wasmFunction(f,arguments.length,x0,x1,x2) }),
      fJ: (x0,x1) => ({title: x0,text: x1}),
      g: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      gB: o => o instanceof Uint16Array,
      gC: o => o instanceof Array,
      gD: x0 => x0.disconnect(),
      gE: x0 => x0.offsetY,
      gF: Function.prototype.call.bind(DataView.prototype.getBigInt64),
      gG: (x0,x1) => x0.replaceWith(x1),
      gH: (map, o, v) => map.set(o, v),
      gI: x0 => x0.name,
      gJ: x0 => x0.navigator,
      h: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      hB: Function.prototype.call.bind(DataView.prototype.getInt16),
      hC: x0 => x0.userAgent,
      hD: x0 => new Intl.Locale(x0),
      hE: x0 => x0.offsetX,
      hF: (o, start, length) => new BigInt64Array(o.buffer, o.byteOffset + start, length),
      hG: (x0,x1) => { x0.className = x1 },
      hH: (map, o) => map.get(o),
      hI: x0 => x0.statusText,
      hJ: () => globalThis.window,
      i: (l, r) => l === r,
      iB: o => o instanceof Int16Array,
      iC: x0 => x0.navigator,
      iD: x0 => x0.region,
      iE: (o, p, r) => o.replaceAll(p, () => r),
      iF: (x0,x1,x2,x3) => x0.pushState(x1,x2,x3),
      iG: (x0,x1) => { x0.action = x1 },
      iH: () => new WeakMap(),
      iI: x0 => x0.url,
      iJ: x0 => x0.userAgent,
      j: x0 => x0.random(),
      jB: o => o instanceof Uint8ClampedArray,
      jC: Function.prototype.call.bind(String.prototype.toLowerCase),
      jD: x0 => x0.script,
      jE: x0 => x0.deltaMode,
      jF: x0 => x0.history,
      jG: (x0,x1) => { x0.method = x1 },
      jH: x0 => x0.debugSkipFontRetryDelay,
      jI: x0 => x0.status,
      jJ: x0 => x0.extraAssets,
      k: o => o,
      kB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint8Array) return 1;
        return 2;
      },
      kC: Object.is,
      kD: x0 => x0.language,
      kE: x0 => x0.deltaY,
      kF: x0 => x0.search,
      kG: (x0,x1) => { x0.noValidate = x1 },
      kH: (x0,x1,x2) => x0.set(x1,x2),
      kI: x0 => x0.cancel(),
      kJ: x0 => x0.fontManifest,
      l: o => {
        if (o === undefined || o === null) return 0;
        if (typeof o === 'number') return 1;
        return 2;
      },
      lB: Function.prototype.call.bind(DataView.prototype.setInt32),
      lC: x0 => x0.vendor,
      lD: x0 => x0.languages,
      lE: x0 => x0.deltaX,
      lF: x0 => x0.location,
      lG: x0 => x0.click(),
      lH: x0 => x0.fontFallbackBaseUrl,
      lI: x0 => x0.getReader(),
      lJ: x0 => x0.assetManifest,
      m: () => globalThis.Math,
      mB: Function.prototype.call.bind(DataView.prototype.setUint32),
      mC: (x0,x1) => x0.createTextNode(x1),
      mD: (x0,x1) => x0.observe(x1),
      mE: x0 => x0.wheelDeltaY,
      mF: x0 => x0.pathname,
      mG: (x0,x1) => x0.getElementsByClassName(x1),
      mH: x0 => x0.language,
      mI: x0 => x0.read(),
      mJ: x0 => x0.buildConfig,
      n: (x0,x1,x2,x3) => x0.addEventListener(x1,x2,x3),
      nB: Function.prototype.call.bind(DataView.prototype.setInt16),
      nC: (x0,x1) => { x0.id = x1 },
      nD: x0 => new ResizeObserver(x0),
      nE: x0 => x0.wheelDeltaX,
      nF: (x0,x1,x2,x3) => x0.replaceState(x1,x2,x3),
      nG: (x0,x1) => x0.dispatchEvent(x1),
      nH: (handle) => clearInterval(handle),
      nI: x0 => x0.value,
      nJ: x0 => x0.getReader(),
      o: b => !!b,
      oB: Function.prototype.call.bind(DataView.prototype.setUint16),
      oC: (x0,x1) => { x0.nonce = x1 },
      oD: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      oE: x0 => x0.bottom,
      oF: o => Object.keys(o),
      oG: (x0,x1) => x0.createEvent(x1),
      oH: (ms, c) =>
      setInterval(() => dartInstance.exports.$invokeCallback(c), ms),
      oI: x0 => x0.done,
      oJ: x0 => x0.value,
      p: () => globalThis.document,
      pB: Function.prototype.call.bind(DataView.prototype.setUint8),
      pC: x0 => x0.nonce,
      pD: (x0,x1) => x0.getPropertyValue(x1),
      pE: x0 => x0.right,
      pF: o => {
        const proto = Object.getPrototypeOf(o);
        return proto === Object.prototype || proto === null;
      },
      pG: (x0,x1,x2,x3) => x0.initEvent(x1,x2,x3),
      pH: () => Date.now(),
      pI: x0 => x0.body,
      pJ: x0 => x0.done,
      q: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      qB: Function.prototype.call.bind(DataView.prototype.setInt8),
      qC: () => globalThis.window.flutterConfiguration,
      qD: x0 => globalThis.parseFloat(x0),
      qE: x0 => x0.clientY,
      qF: x0 => x0.state,
      qG: x0 => x0.readText(),
      qH: (a, i) => a.splice(i, 1),
      qI: x0 => x0.headers,
      qJ: x0 => x0.read(),
      r: (x0,x1) => x0.focus(x1),
      rB: Function.prototype.call.bind(DataView.prototype.getInt8),
      rC: (x0,x1) => x0.attachShadow(x1),
      rD: (x0,x1) => x0.getComputedStyle(x1),
      rE: x0 => x0.clientX,
      rF: x0 => x0.hash,
      rG: x0 => x0.clipboard,
      rH: a => a.pop(),
      rI: x0 => x0.signal,
      rJ: x0 => x0.body,
      s: () => ({}),
      sB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int8Array) return 1;
        return 2;
      },
      sC: (x0,x1) => x0.createElement(x1),
      sD: x0 => x0.documentElement,
      sE: x0 => x0.changedTouches,
      sF: x0 => x0.state,
      sG: (x0,x1) => x0.writeText(x1),
      sH: x0 => new WeakRef(x0),
      sI: (x0,x1,x2) => x0.insertBefore(x1,x2),
      sJ: (x0,x1) => new OffscreenCanvas(x0,x1),
      t: (o, p, v) => o[p] = v,
      tB: (o, start, length) => new Float64Array(o.buffer, o.byteOffset + start, length),
      tC: x0 => x0.scale,
      tD: (x0,x1) => x0.get(x1),
      tE: x0 => x0.key,
      tF: (x0,x1) => x0.go(x1),
      tG: x0 => x0.unlock(),
      tH: x0 => x0.deref(),
      tI: x0 => x0.id,
      tJ: x0 => x0.assetBase,
      u: () => [],
      uB: (o, start, length) => new Float32Array(o.buffer, o.byteOffset + start, length),
      uC: x0 => x0.visualViewport,
      uD: x0 => x0.computedStyleMap(),
      uE: x0 => x0.identifier,
      uF: (x0,x1) => x0.querySelectorAll(x1),
      uG: (x0,x1) => x0.lock(x1),
      uH: () => globalThis.WeakRef,
      uI: x0 => x0.offsetHeight,
      uJ: x0 => x0.loader,
      v: (a, i) => a.push(i),
      vB: (o, start, length) => new Uint32Array(o.buffer, o.byteOffset + start, length),
      vC: x0 => x0.devicePixelRatio,
      vD: (o, p) => p in o,
      vE: x0 => x0.touches,
      vF: (x0,x1) => x0.requestAnimationFrame(x1),
      vG: x0 => x0.orientation,
      vH: (o, offsetInBytes, lengthInBytes) => {
        var dst = new ArrayBuffer(lengthInBytes);
        new Uint8Array(dst).set(new Uint8Array(o, offsetInBytes, lengthInBytes));
        return new DataView(dst);
      },
      vI: x0 => x0.offsetWidth,
      vJ: () => globalThis._flutter,
      w: x0 => new Int8Array(x0),
      wB: (o, start, length) => new Int32Array(o.buffer, o.byteOffset + start, length),
      wC: x0 => x0.height,
      wD: (x0,x1) => { x0.textContent = x1 },
      wE: x0 => x0.pressure,
      wF: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      wG: (x0,x1) => x0.querySelector(x1),
      wH: (a, s, e) => a.slice(s, e),
      wI: x0 => x0.stopPropagation(),
      x: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmI8ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      xB: (o, start, length) => new Uint16Array(o.buffer, o.byteOffset + start, length),
      xC: x0 => x0.width,
      xD: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      xE: x0 => x0.tiltY,
      xF: x0 => x0.now(),
      xG: (x0,x1) => { x0.title = x1 },
      xH: () => globalThis.window.location.reload(),
      xI: x0 => x0.disabled,
      y: x0 => new Uint8Array(x0),
      yB: (o, start, length) => new Int16Array(o.buffer, o.byteOffset + start, length),
      yC: x0 => x0.screen,
      yD: x0 => x0.matches,
      yE: x0 => x0.tiltX,
      yF: x0 => x0.performance,
      yG: (x0,x1) => x0.vibrate(x1),
      yH: x0 => x0.close(),
      yI: (x0,x1) => { x0.min = x1 },
      z: x0 => new Uint8ClampedArray(x0),
      zB: (o, start, length) => new Uint8ClampedArray(o.buffer, o.byteOffset + start, length),
      zC: o => {
        if (o === null || o === undefined) return 0;
        if (typeof(o) === 'string') return 1;
        return 2;
      },
      zD: (x0,x1) => x0.matchMedia(x1),
      zE: x0 => x0.pointerType,
      zF: (d, digits) => d.toFixed(digits),
      zG: x0 => x0.arrayBuffer(),
      zH: x0 => x0.height,
      zI: (x0,x1) => { x0.max = x1 },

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
