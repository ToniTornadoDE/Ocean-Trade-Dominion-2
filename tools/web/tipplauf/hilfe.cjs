// Gemeinsame Griffe des Tipplaufs: Seite als Gerät einrichten, tippen, Speicher lesen, Welt zurücklegen.
// Alle Lagen in CSS-Pixel (= dp). Nachgestellt sind App-Modus, Safe Area, Verstecken und die Uhr; der Bau bleibt unverändert.
'use strict';
const fs = require('fs');
const os = require('os');
const path = require('path');
const { platz, lage } = require('./platz.cjs');

/** Playwright aus TIPPLAUF_PLAYWRIGHT, dem Suchpfad von Node oder dem npx-Zwischenspeicher (nichts wird geladen). */
function playwright() {
  const orte = [process.env.TIPPLAUF_PLAYWRIGHT, 'playwright'];
  const npx = path.join(os.homedir(), '.npm', '_npx');
  if (fs.existsSync(npx)) {
    fs.readdirSync(npx).map((d) => path.join(npx, d, 'node_modules', 'playwright')).filter((d) => fs.existsSync(d))
      .sort((a, b) => Number(/alpha|beta/.test(fassung(a))) - Number(/alpha|beta/.test(fassung(b)))).forEach((d) => orte.push(d));
  }
  for (const ort of orte.filter(Boolean)) {
    try { return require(ort); } catch (e) { /* nächster Ort */ }
  }
  throw new Error('Playwright fehlt. Einmal `npx playwright --version` ausführen oder TIPPLAUF_PLAYWRIGHT setzen.');
}
function fassung(ordner) { return JSON.parse(fs.readFileSync(path.join(ordner, 'package.json'), 'utf8')).version; }

const STUNDE = 3600e3;
const FARBE = { sheet: '#184C58', leiste: '#082C38', laden: '#0C3440', blatt: '#ECE4D4' };

/** Läuft in jeder Seite vor dem Spiel. */
function geraet([app, oben, unten, einstellung]) {
  // „Was ist neu“ gilt als gesehen, sonst steht es nach dem Zurücklegen einer Welt vor jedem Teil (einstieg/022).
  try { if (!localStorage.getItem('otd.geraet.v1')) localStorage.setItem('otd.geraet.v1', JSON.stringify(einstellung)); } catch (e) { /* leere Seite */ }
  const media = window.matchMedia.bind(window);
  if (app) {
    window.matchMedia = (q) => (q.includes('display-mode: standalone')
      ? { matches: true, media: q, addEventListener() {}, removeEventListener() {}, addListener() {}, removeListener() {} } : media(q));
  }
  const jetzt = Date.now.bind(Date);
  window.__plus = 0;
  try { window.__plus = Number(localStorage.getItem('pruef_plus') || 0); } catch (e) { /* leere Seite */ }
  Date.now = () => jetzt() + window.__plus;
  window.__versteckt = false;
  Object.defineProperty(document, 'hidden', { configurable: true, get: () => window.__versteckt });
  Object.defineProperty(document, 'visibilityState', { configurable: true, get: () => (window.__versteckt ? 'hidden' : 'visible') });
  // Die Shell misst env(safe-area-inset-*) an einem unsichtbaren, festen Element.
  const stil = window.getComputedStyle.bind(window);
  window.getComputedStyle = (e, p) => {
    const s = stil(e, p);
    if (!(e.getAttribute && e.getAttribute('aria-hidden') === 'true' && s.visibility === 'hidden' && s.position === 'fixed')) return s;
    return new Proxy(s, { get: (t, k) => (k === 'paddingTop' ? `${oben}px` : k === 'paddingBottom' ? `${unten}px`
      : typeof t[k] === 'function' ? t[k].bind(t) : t[k]) });
  };
}

/** Läuft in der Seite: alle Stores als Liste [Store, Schlüsselart, Schlüssel, Base64]. */
async function speicherLesen() {
  const b64 = (p) => { let s = ''; new Uint8Array(p).forEach((x) => { s += String.fromCharCode(x); }); return btoa(s); };
  if (!(await indexedDB.databases()).some((d) => d.name === 'otd_spielstand')) return [];
  const db = await new Promise((ok, nein) => { const a = indexedDB.open('otd_spielstand'); a.onsuccess = () => ok(a.result); a.onerror = () => nein(a.error); });
  const aus = [];
  if (db.objectStoreNames.length) {
    await new Promise((ok, nein) => {
      const tx = db.transaction([...db.objectStoreNames], 'readonly');
      for (const name of db.objectStoreNames) {
        tx.objectStore(name).openCursor().onsuccess = (ev) => {
          const c = ev.target.result; if (!c) return;
          const puffer = c.key instanceof ArrayBuffer;
          aus.push([name, puffer ? 'puffer' : 'text', puffer ? b64(c.key) : c.key, b64(c.value)]);
          c.continue();
        };
      }
      tx.oncomplete = ok; tx.onerror = () => nein(tx.error);
    });
  }
  db.close();
  return aus;
}

/** Läuft in der Seite: ersetzt den ganzen Speicher durch [liste] aus speicherLesen. */
async function speicherLegen(liste) {
  const aus = (t) => Uint8Array.from(atob(t), (z) => z.charCodeAt(0)).buffer;
  const db = await new Promise((ok, nein) => {
    const a = indexedDB.open('otd_spielstand', 1);
    a.onupgradeneeded = () => ['klein', 'journal', 'plaetze'].forEach((n) => a.result.createObjectStore(n));
    a.onsuccess = () => ok(a.result); a.onerror = () => nein(a.error);
  });
  await new Promise((ok, nein) => {
    const tx = db.transaction(['klein', 'journal', 'plaetze'], 'readwrite');
    ['klein', 'journal', 'plaetze'].forEach((n) => tx.objectStore(n).clear());
    liste.forEach(([n, art, k, w]) => tx.objectStore(n).put(aus(w), art === 'puffer' ? aus(k) : k));
    tx.oncomplete = ok; tx.onerror = () => nein(tx.error);
  });
  db.close();
}

class Geraet {
  constructor(browser, k, o) {
    Object.assign(this, { browser, k, W: 390, H: 844, faktor: 3, oben: 47, unten: 34, app: true, tag: '',
      einstellung: { v: 1, neu_gesehen: '999.0.0' } }, o);
    this.konsole = [];
  }

  async an() {
    this.ctx = await this.browser.newContext({ viewport: { width: this.W, height: this.H }, hasTouch: true, isMobile: true,
      deviceScaleFactor: this.faktor, acceptDownloads: true, permissions: ['clipboard-read', 'clipboard-write'] });
    await this.ctx.addInitScript(geraet, [this.app, this.oben, this.unten, this.einstellung]);
    this.p = await this.seite();
    return this;
  }

  async seite() {
    const p = await this.ctx.newPage();
    p.on('console', (m) => { if (m.type() === 'error' || m.type() === 'warning') this.konsole.push(m.text().slice(0, 220)); });
    p.on('pageerror', (e) => this.konsole.push(`SEITENFEHLER ${e}`));
    p.cdp = await this.ctx.newCDPSession(p);
    return p;
  }

  w(ms) { return new Promise((ok) => setTimeout(ok, ms)); }

  /** Wiederholt [frage], bis sie etwas Wahres liefert; sonst Fehler mit [was]. */
  async bis(was, frage, ms = 30000, takt = 300) {
    const ende = Date.now() + ms;
    for (;;) {
      const r = await frage();
      if (r) return r;
      if (Date.now() > ende) { await this.bild(`fehlt-${was}`).catch(() => {}); throw new Error(`Nach ${ms / 1000} s nicht eingetreten: ${was}`); }
      await this.w(takt);
    }
  }

  te(type, x, y) { return this.p.cdp.send('Input.dispatchTouchEvent', { type, touchPoints: type === 'touchEnd' ? [] : [{ x, y }] }); }
  async tipp(x, y, danach = 1200) { await this.te('touchStart', x, y); await this.w(120); await this.te('touchEnd'); await this.w(danach); }
  /** Zieht von (x, y) um dy; die Pause am Ende verhindert Schwung. */
  async zieh(x, y, dy, halten = 150) {
    await this.te('touchStart', x, y); await this.w(60);
    for (let i = 1; i <= 12; i++) { await this.te('touchMove', x, y + (dy * i) / 12); await this.w(30); }
    await this.w(halten); await this.te('touchEnd'); await this.w(900);
  }
  /** Lage von unten gemessen, über der Safe Area: so gelten Tipps auf jeder Bildhöhe. */
  u(abstand) { return this.H - this.unten - abstand; }
  async escape(n = 3) { for (let i = 0; i < n; i++) { await this.p.keyboard.press('Escape'); await this.w(600); } }

  async bild(name) {
    const datei = path.join(this.k.aus, `${this.k.teil}${this.tag ? `-${this.tag}` : ''}-${name.replace(/[^\wäöüß-]+/gi, '-')}.png`);
    await this.p.screenshot({ path: datei, scale: 'css' });
    return datei;
  }

  /** Farben der Punkte [[x, y], …] als #RRGGBB, aus einem Bildschirmfoto. */
  async farben(punkte) {
    const roh = (await this.p.screenshot({ scale: 'css' })).toString('base64');
    if (!this.werkbank) this.werkbank = await this.browser.newPage();
    return this.werkbank.evaluate(async ([b, pp]) => {
      const bild = await createImageBitmap(await (await fetch(`data:image/png;base64,${b}`)).blob());
      const c = new OffscreenCanvas(bild.width, bild.height).getContext('2d'); c.drawImage(bild, 0, 0);
      return pp.map(([x, y]) => `#${[...c.getImageData(x, y, 1, 1).data].slice(0, 3).map((v) => v.toString(16).padStart(2, '0')).join('')}`.toUpperCase());
    }, [roh, punkte]);
  }
  async farbe(x, y) { return (await this.farben([[x, y]]))[0]; }
  /** Bild der Karte ohne Zeitzeile und Leiste, für [kartenUnterschied]. */
  async kartenBild() {
    const y = this.oben + 26;
    return (await this.p.screenshot({ scale: 'css', clip: { x: 0, y, width: this.W, height: this.u(74) - y } })).toString('base64');
  }
  /** Zahl der Bildpunkte, in denen sich zwei Bilder aus [kartenBild] deutlich unterscheiden. */
  async kartenUnterschied(a, b) {
    if (!this.werkbank) this.werkbank = await this.browser.newPage();
    return this.werkbank.evaluate(async (bilder) => {
      const [p, q] = await Promise.all(bilder.map(async (roh) => {
        const bild = await createImageBitmap(await (await fetch(`data:image/png;base64,${roh}`)).blob());
        const c = new OffscreenCanvas(bild.width, bild.height).getContext('2d'); c.drawImage(bild, 0, 0);
        return c.getImageData(0, 0, bild.width, bild.height).data;
      }));
      let n = 0;
      for (let i = 0; i < p.length; i += 4) if ([0, 1, 2].some((d) => Math.abs(p[i + d] - q[i + d]) > 40)) n++;
      return n;
    }, [a, b]);
  }
  /** Steht unten ein Sheet? Gemessen am linken Rand knapp über der Safe Area. */
  async sheetOffen(abstand = 40) { return (await this.farbe(3, this.u(abstand))) === FARBE.sheet; }
  /** Steht die Sperre? Zwei Knöpfe übereinander auf einem durchgehenden Grund, der kein Sheet und keine Leiste ist. */
  async gesperrt() {
    const [oben, unten, ...grund] = await this.farben([[40, this.u(104)], [40, this.u(40)], [3, this.u(104)], [3, this.u(40)], [40, this.u(72)]]);
    return grund.every((f) => f === grund[0]) && oben !== grund[0] && unten !== grund[0] && ![FARBE.sheet, FARBE.leiste, FARBE.blatt].includes(grund[0]);
  }
  async leisteDa() { return (await this.farbe(3, this.H - 4)) === FARBE.leiste; }

  async oeffnen() {
    await this.p.goto(this.k.url);
    await this.gestartet();
  }
  async neuLaden() { await this.p.reload(); await this.gestartet(); }
  /** Wartet, bis die Shell ihren Ladebalken entfernt hat. */
  async gestartet() { await this.p.waitForFunction(() => { const s = document.getElementById('status'); return !s || getComputedStyle(s).display === 'none' || getComputedStyle(s).visibility === 'hidden'; }, null, { timeout: 60000 }); }

  zeig(versteckt) { return this.p.evaluate((v) => { window.__versteckt = v; document.dispatchEvent(new Event('visibilitychange')); }, versteckt); }
  /** Stellt die Uhr der Seite vor; mit [sofort] auch in der laufenden Seite, sonst ab dem nächsten Laden. */
  plus(ms, sofort = false) {
    return this.p.evaluate(([d, s]) => { const n = Number(localStorage.getItem('pruef_plus') || 0) + d; localStorage.setItem('pruef_plus', String(n)); if (s) window.__plus = n; }, [ms, sofort]);
  }

  speicher(p = this.p) { return p.evaluate(speicherLesen); }
  /** Beide Plätze, neuester zuerst. */
  async plaetze(p = this.p) {
    return (await this.speicher(p)).filter(([s, , k]) => s === 'plaetze' && k !== 'waechter')
      .map(([, , , b]) => platz(Buffer.from(b, 'base64'))).filter(Boolean).sort((a, b) => b.kopf.nummer - a.kopf.nummer);
  }
  async nummer() { const p = await this.plaetze(); return p.length ? p[0].kopf.nummer : -1; }
  /** Verstecken, auf den neuen Platz warten, zeigen. Liefert die Lage aus dem Platz. */
  async sichern() {
    const vorher = await this.nummer();
    await this.zeig(true);
    await this.bis('Platz nach dem Verstecken', async () => (await this.nummer()) > vorher, 15000);
    const p = (await this.plaetze())[0];
    await this.zeig(false); await this.w(1500);
    return lage(p);
  }
  async lage() { return lage((await this.plaetze())[0]); }

  /** Erster Start bis zur Karte, ohne die Einführung. Im App-Modus kommt das Gründungsblatt ohne Anleitung davor. */
  async gruenden(name = 'Nord') {
    await this.oeffnen();
    await this.bis('erstes Blatt', async () => [FARBE.sheet, FARBE.blatt].includes(await this.farbe(3, this.u(40))), 40000); await this.w(1000);
    if (!this.app) { await this.bild('anleitung'); await this.tipp(this.W / 2, this.u(40), 1500); }
    await this.nameUndGruenden(name);
    await this.bis('erster Platz', async () => (await this.nummer()) >= 0, 20000);
    await this.bis('Karte', () => this.leisteDa(), 20000);
    // Die Einführung beginnt mit ihrer hellen Textkarte über der Leiste: „Überspringen“ links.
    await this.bis('Textkarte der Einführung', async () => (await this.farbe(24, this.u(120))) === FARBE.blatt, 20000);
    await this.w(1000); await this.tipp(113, this.u(120), 1500);
  }

  /** Öffnet einen Eintrag des Kontors, von der Karte aus. Die unteren fünf stehen erst nach dem Wischen da. */
  async kontor(eintrag) {
    // Einträge 48 dp mit 4 dp Lücke; oben ab `daumen_oben` (unteres Drittel), nach dem Wischen von unten gezählt.
    const oben = { abrechnung: 230, logbuch: 178, investieren: 126, grundsaetze: 74 };
    const unten = { kredit: 254, darstellung: 202, einstieg: 150, neuigkeiten: 95, spielstand: 40 };
    await this.tipp(this.W / 2, this.u(36), 1200);
    if (eintrag in unten) await this.zieh(this.W / 2, this.u(70), -400);
    await this.tipp(this.W / 2, this.u(oben[eintrag] || unten[eintrag]), 1500);
  }
  /** Öffnet einen Eintrag unter Investieren: kuestenfrachter, hochseefrachter, linie, kai oder region. Die Schiffe stehen
   *  oben ab `daumen_oben` (unteres Drittel), die übrigen nach dem Wischen unten. */
  async investieren(eintrag) {
    await this.kontor('investieren');
    const unten = { linie: 144, kai: 92, region: 40 };
    const schiff = ['kuestenfrachter', 'hochseefrachter'].indexOf(eintrag);
    if (eintrag in unten) await this.zieh(this.W / 2, this.u(70), -400);
    await this.tipp(this.W / 2, eintrag in unten ? this.u(unten[eintrag]) : this.u((this.H - this.oben - this.unten) / 3 - 24 - 52 * schiff), 1500);
  }
  /** Öffnet einen Eintrag unter Spielstand: export, import, messung oder welt. Die Lagen gelten bei `messung_aktiv`. */
  async spielstand(eintrag) { await this.kontor('spielstand'); await this.tipp(this.W / 2, this.u({ export: 232, import: 168, messung: 104, welt: 40 }[eintrag]), 1500); }

  async karte(ms = 30000) { await this.bis('Karte', () => this.leisteDa(), ms); await this.w(1200); }
  /** Knopf rechts unten im Sheet: Weiter, Kaufen, Auflösen, Ja. */
  rechts(danach = 2000) { return this.tipp(this.W * 0.73, this.u(40), danach); }
  /** Kauft eine Linie zwischen zwei Häfen; Lagen gelten für 390 × 844, die Karte liegt in der Hafenwahl höher. */
  async linieKaufen(a, b) {
    await this.investieren('linie'); await this.tipp(...a, 900); await this.tipp(...b, 900);
    await this.rechts(1500); await this.tipp(60, this.u(122), 900); await this.rechts(1500); await this.rechts(2500); await this.escape();
  }
  /** Setzt die Schiffe von Hamburg – Rotterdam von 1 auf 0 und lässt das Panel offen. */
  async schiffszahlNull() { await this.tipp(186, 175, 1800); await this.tipp(40, this.u(156), 900); await this.tipp(this.W / 2, this.u(40), 2500); }

  /** Steht das Rückkehr-Blatt mit dem hellen Knopf „Weiter“? */
  async rueckkehrBlatt() { const [a, b] = await this.farben([[3, this.u(40)], [60, this.H - 66]]); return a === FARBE.sheet && b === FARBE.blatt; }
  /** Wartet das Nachholen ab, liefert die Dauer in Sekunden. Nach [ms] scheitert es. */
  async rueckkehr(ms = 90000) { const t = Date.now(); await this.bis('Rückkehr-Blatt', () => this.rueckkehrBlatt(), ms, 700); await this.w(1000); return Math.round((Date.now() - t) / 1000); }
  /** „Weiter“ im Rückkehr-Blatt und zurück zur Karte; danach öffnet das Spiel oft von selbst Bogen und Brennpunktliste. Nach
   *  der ersten Rückkehr mit Brennpunkt folgt die Textkarte „Dein erster Brennpunkt“: „Überspringen“ links. */
  async weiter() {
    await this.tipp(this.W / 2, this.H - 66, 1800); await this.zurKarte(); await this.w(1000);
    if ((await this.farbe(24, this.u(120))) === FARBE.blatt) await this.tipp(113, this.u(120), 1500);
  }
  async zurKarte() { for (let i = 0; i < 5 && !(await this.leisteDa()); i++) await this.escape(1); await this.w(300); }

  /** Griffzone des Abrechnungsbogens: sein Kopf ab `bogen_oben`, ohne Strich. -1, wenn der Bogen nicht steht. */
  async bogenKopf() { return (await this.farbe(3, this.u(40))) === FARBE.blatt ? this.oben + 24 + 160 + 10 : -1; }
  /** y des Griffs am offenen Sheet: der oberste Balken von 36 px Breite in einer Farbe, in der Bildmitte. */
  async griff() {
    const m = this.W / 2; const spalten = [m - 14, m, m + 14, m - 26, m + 26];
    const punkte = []; for (let y = 3; y < this.H - 30; y++) spalten.forEach((x) => punkte.push([x, y]));
    const f = await this.farben(punkte);
    const balken = (i) => f[i] === f[i + 1] && f[i] === f[i + 2] && f[i] !== f[i + 3] && f[i + 3] === f[i + 4] && [FARBE.sheet, FARBE.blatt].includes(f[i + 3]);
    for (let y = 0; y < f.length / 5 - 3; y++) if ([0, 1, 2].every((d) => balken((y + d) * 5))) return y + 4;
    return -1;
  }

  /** Füllt das offene Gründungsblatt aus und gründet. */
  async nameUndGruenden(name) {
    await this.tipp(160, this.u(303), 700);
    await this.p.keyboard.type(name, { delay: 60 }); await this.w(400);
    await this.tipp(this.W / 2, this.u(404), 1000);
    await this.tipp(this.W / 2, this.u(76), 500);
  }

  /** Abbild von Speicher und Uhr, zum Zurücklegen in einem anderen Teil. */
  async abbild() { return { jetzt: await this.p.evaluate(() => Date.now()), speicher: await this.speicher() }; }
  /** Legt ein Abbild in einen frischen Kontext und öffnet das Spiel nach [weg] ms Abwesenheit. */
  async legen(a, weg = 0, oeffnen = true) {
    await this.p.goto(`${this.k.ursprung}/__leer`);
    await this.p.evaluate(speicherLegen, a.speicher);
    await this.p.evaluate((d) => localStorage.setItem('pruef_plus', String(d)), a.jetzt - Date.now() + weg);
    if (oeffnen) await this.oeffnen();
  }

  async aus() { if (this.werkbank) await this.werkbank.close(); await this.ctx.close(); }
}

module.exports = { playwright, Geraet, FARBE, STUNDE, speicherLegen, platz, lage };
