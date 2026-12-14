// Head-Include des Messbau-Presets (Host-Story 019; ADR-0008 §7): fängt WebAssembly.instantiate,
// instantiateStreaming und den Konstruktor WebAssembly.Memory ab und hält die Referenz auf den
// Speicher. Der Wasm-Speicher wächst nur, also ist byteLength der Höchststand. Godot liest
// window.__lwHeapPeakBytes() über JavaScriptBridge (SpeicherSonde.WEB_LESEPUNKT).
// Gehört nur ins Messbau-Preset (Feld "Head Include"); das Spieler-Preset lädt es nicht.
// Der Weg ist am Gerät noch nicht bestätigt (Gerätebericht host-speicher-sonde-evidence.md).
(function () {
  "use strict";
  var speicher = [];
  var spitze = 0;

  function merken(m) {
    if (m && typeof WebAssembly !== "undefined" && m instanceof WebAssembly.Memory && speicher.indexOf(m) < 0) {
      speicher.push(m);
    }
  }

  function aus_instanz(instanz, imports) {
    if (instanz && instanz.exports) {
      for (var k in instanz.exports) { merken(instanz.exports[k]); }
    }
    if (imports) {
      for (var modul in imports) {
        for (var name in imports[modul]) { merken(imports[modul][name]); }
      }
    }
  }

  if (typeof WebAssembly === "undefined") { return; }

  var Original = WebAssembly.Memory;
  WebAssembly.Memory = function (beschreibung) {
    var m = new Original(beschreibung);
    merken(m);
    return m;
  };
  WebAssembly.Memory.prototype = Original.prototype;

  var instantiate = WebAssembly.instantiate;
  WebAssembly.instantiate = function (quelle, imports) {
    return instantiate.apply(WebAssembly, arguments).then(function (ergebnis) {
      aus_instanz(ergebnis.instance || ergebnis, imports);
      return ergebnis;
    });
  };

  if (WebAssembly.instantiateStreaming) {
    var streaming = WebAssembly.instantiateStreaming;
    WebAssembly.instantiateStreaming = function (quelle, imports) {
      return streaming.apply(WebAssembly, arguments).then(function (ergebnis) {
        aus_instanz(ergebnis.instance, imports);
        return ergebnis;
      });
    };
  }

  // Höchststand in Byte; 0, solange kein Speicher bekannt ist.
  window.__lwHeapPeakBytes = function () {
    for (var i = 0; i < speicher.length; i++) {
      var b = speicher[i].buffer.byteLength;
      if (b > spitze) { spitze = b; }
    }
    return spitze;
  };
})();
