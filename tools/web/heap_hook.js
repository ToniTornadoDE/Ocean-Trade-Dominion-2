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

  // Gerätemessung (Story 019, AC-2): zeigt den Höchststand als kleine Einblendung und meldet ihn
  // einmal nach 15 s an den Versuchsprotokoll-Server (POST /protokoll). Ohne Server bleibt die
  // Einblendung. Das ändert den Messweg nicht: gemeldet wird window.__lwHeapPeakBytes().
  if (typeof document === "undefined" || typeof setInterval === "undefined") { return; }
  var start = Date.now();
  var gemeldet = false;
  var feld = null;
  setInterval(function () {
    var byte = window.__lwHeapPeakBytes();
    if (!feld && document.body) {
      feld = document.createElement("div");
      feld.style.cssText = "position:fixed;left:0;top:0;z-index:99999;background:#000c;color:#0f0;" +
        "font:16px monospace;padding:6px;white-space:pre-wrap;max-width:100vw";
      document.body.appendChild(feld);
    }
    var text = "Heap-Höchststand: " + byte + " Byte (" + (byte / 1048576).toFixed(1) + " MiB)";
    var alter = (Date.now() - start) / 1000;
    if (!gemeldet && alter >= 15) {
      gemeldet = true;
      var zeile = {
        versuch: "heap-" + Math.floor(start / 1000),
        heap_bytes: byte,
        user_agent: navigator.userAgent
      };
      fetch("/protokoll", {method: "POST", headers: {"Content-Type": "application/json"}, body: JSON.stringify(zeile)})
        .then(function (r) { return r.json(); })
        .then(function (j) { window.__lwHeapUpload = "OK " + j.datei; })
        .catch(function (e) { window.__lwHeapUpload = "FEHLER " + e; });
    }
    if (feld) { feld.textContent = text + "\nUpload: " + (window.__lwHeapUpload || (gemeldet ? "läuft" : "in " + Math.max(0, Math.ceil(15 - alter)) + " s")); }
  }, 1000);
})();
