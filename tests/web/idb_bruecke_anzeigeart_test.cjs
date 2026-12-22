// Prüft `anzeigeart` und `persist` aus idb_bruecke.js mit nachgestelltem Browser (ADR-0009 §6, GDD Spielstand Regel 18).
// Kein Browser und kein Godot nötig: node --test tests/web/idb_bruecke_anzeigeart_test.cjs
'use strict';
const test = require('node:test');
const assert = require('node:assert');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const BRUECKE = path.join(__dirname, '../../src/spielstand/adapter/idb_bruecke.js');
const quelle = fs.readFileSync(BRUECKE, 'utf8');

/** Antwort der Brücke auf `anzeigeart`: true für App, false für Tab. */
function istApp({ displayMode, standalone, speicherApi = true, matchMedia }) {
  const navigator = {};
  if (standalone !== undefined) navigator.standalone = standalone;
  if (speicherApi) navigator.storage = {};
  const window = {
    matchMedia: matchMedia || ((q) => ({ matches: q === '(display-mode: standalone)' && displayMode })),
  };
  vm.runInNewContext(quelle, { window, navigator, btoa, atob, TextEncoder, TextDecoder });
  const antworten = [];
  window.LWBruecke.antwortAn((a) => antworten.push(a));
  window.LWBruecke.anzeigeart(7);
  assert.strictEqual(antworten.length, 1);
  const [id, ergebnis, daten] = antworten[0];
  assert.strictEqual(id, 7);
  assert.strictEqual(ergebnis, 'ok');
  return atob(daten) === '\x01';
}

test('navigator.standalone ohne display-mode ist die App', () => {
  assert.strictEqual(istApp({ displayMode: false, standalone: true }), true);
});

test('navigator.standalone mit display-mode ist die App', () => {
  assert.strictEqual(istApp({ displayMode: true, standalone: true }), true);
});

test('display-mode ohne navigator.standalone ist die App (andere Systeme als iOS)', () => {
  assert.strictEqual(istApp({ displayMode: true }), true);
});

test('Safari-Tab: navigator.standalone false und kein display-mode ist ein Tab', () => {
  assert.strictEqual(istApp({ displayMode: false, standalone: false }), false);
});

test('ohne beide Merkmale ist es ein Tab', () => {
  assert.strictEqual(istApp({ displayMode: false }), false);
});

test('nur der Wert true zählt für navigator.standalone', () => {
  assert.strictEqual(istApp({ displayMode: false, standalone: 'false' }), false);
});

test('scheitert matchMedia, entscheidet navigator.standalone', () => {
  const matchMedia = () => { throw new Error('nicht da'); };
  assert.strictEqual(istApp({ standalone: true, matchMedia }), true);
  assert.strictEqual(istApp({ standalone: false, matchMedia }), false);
});

// GDD Spielstand, Dependencies: Fehlt die Browser-Speicher-API, gilt das Spiel als Tab, und das Band bleibt.
test('ohne navigator.storage bleibt es ein Tab', () => {
  assert.strictEqual(istApp({ displayMode: true, standalone: true, speicherApi: false }), false);
});
