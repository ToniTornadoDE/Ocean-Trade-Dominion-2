// Liest die Plätze eines Spielstands (Format LWSS, src/spielstand/platz_format.gd) ohne das Spiel.
// Nur lesen: Kopf und die Abschnitte, die der Tipplauf vergleicht. Reihenfolge der Felder wie in
// `abschnitt_schreiben` des jeweiligen Systems.
'use strict';

const KOPF = ['formatversion', 'schema', 'regeldaten', 'generation', 'journal_basis', 'nummer', 'spielzeit',
  'sicherungszeit', 'gruendungszeit', 'laenge', 'pruefsumme', 'anzahl'];

/** Wertbaum ab `lage.o` (src/gemeinsam/wertbaum/wertbaum_kodierer.gd). */
function wert(b, lage) {
  const zahl = () => { const w = Number(b.readBigInt64LE(lage.o)); lage.o += 8; return w; };
  const typ = b[lage.o++];
  if (typ === 0) return zahl();
  if (typ === 1 || typ === 2) {
    const n = zahl(); const roh = b.subarray(lage.o, lage.o + n); lage.o += n;
    return typ === 1 ? roh.toString('utf8') : roh;
  }
  if (typ === 3) return Array.from({ length: zahl() }, () => wert(b, lage));
  if (typ === 4) {
    const t = {};
    for (let n = zahl(); n > 0; n--) { const k = wert(b, lage); t[k] = wert(b, lage); }
    return t;
  }
  throw new Error(`Typmarke ${typ} bei Byte ${lage.o - 1}`);
}

/** Kopffelder und Abschnitte (Schlüssel -> Inhalt) eines Platzes; null, wenn die Kennung nicht stimmt. */
function platz(b) {
  if (b.length < 100 || b.toString('latin1', 0, 4) !== 'LWSS') return null;
  const kopf = {};
  KOPF.forEach((k, i) => { kopf[k] = Number(b.readBigInt64LE(4 + 8 * i)); });
  if (kopf.formatversion !== 2) throw new Error(`Platzformat ${kopf.formatversion}, der Leser kennt nur 2`);
  const lage = { o: 100 };
  const teile = {};
  for (let i = 0; i < kopf.anzahl; i++) {
    const name = wert(b, lage);
    lage.o += 16; // Version und Länge des Inhalts
    teile[name] = wert(b, lage);
  }
  return { kopf, teile };
}

/** Liest eine flache Werteliste der Reihe nach. */
function reihe(liste) { let i = 0; return (n = 1) => { const w = liste[i]; i += n; return w; }; }

/** Was der Tipplauf vergleicht, für den Spieler (Besitzer 1). */
function lage(p, besitzer = 1) {
  const aus = { nummer: p.kopf.nummer, spielzeit: p.kopf.spielzeit, gruendung: p.kopf.gruendungszeit };
  let n = reihe(p.teile.wirtschaft);
  for (let k = n(); k > 0; k--) {
    const b = n(), kasse = n(), schuld = n();
    n(8);
    for (let m = n(); m > 0; m--) n(2);
    for (let z = n(); z > 0; z--) n(4);
    n(7);
    if (b === besitzer) Object.assign(aus, { kasse, schuld });
  }
  n = reihe(p.teile.liniennetz);
  aus.linien = [];
  for (let k = n(); k > 0; k--) {
    n(); const b = n(), haefen = n(), takt = n(); n(); const status = n();
    n(6); n();
    if (b === besitzer) aus.linien.push({ haefen, takt, status });
  }
  n = reihe(p.teile.schiffe);
  aus.schiffe = [];
  for (let k = n(); k > 0; k--) {
    n(); const b = n(), klasse = n(), linie = n(), hafen = n(); n(8);
    for (let m = n(); m > 0; m--) n(3);
    n();
    if (b === besitzer) aus.schiffe.push({ klasse, linie, hafen });
  }
  n = reihe(p.teile.engpass);
  aus.grundsaetze = null;
  for (let k = n(); k > 0; k--) { const b = n(), g = [n(), n(), n()]; if (b === besitzer) aus.grundsaetze = g; }
  aus.kais = {};
  for (let k = n(); k > 0; k--) {
    const b = n(), hafen = n(), kais = n(); n(2);
    for (let w = n(); w > 0; w--) n(3);
    if (b === besitzer && kais >= 0) aus.kais[hafen] = kais;
  }
  n = reihe(p.teile.investitionen);
  aus.regionen = [];
  for (let k = n(); k > 0; k--) { const b = n(); for (let r = n(); r > 0; r--) { const x = n(); if (b === besitzer) aus.regionen.push(x); } }
  aus.name = p.teile.identitaet[0];
  return aus;
}

module.exports = { platz, lage };
