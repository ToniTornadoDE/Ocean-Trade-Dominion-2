#!/usr/bin/env node
// Tipplauf durch einen fertigen Web-Bau. Aufruf und Teile: README.md in diesem Ordner.
'use strict';
const { spawn } = require('child_process');
const crypto = require('crypto');
const fs = require('fs');
const http = require('http');
const os = require('os');
const path = require('path');

const TEILE = path.join(__dirname, 'teile');
const ART = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm', '.png': 'image/png', '.json': 'application/json' };

function dienen(ordner) {
  const s = http.createServer((q, a) => {
    const name = decodeURIComponent(q.url.split('?')[0]).replace(/^\/$/, '/index.html');
    if (name === '/__leer') { a.writeHead(200, { 'content-type': 'text/html' }); a.end('<!doctype html><title>leer</title>'); return; }
    const datei = path.join(ordner, path.normalize(name));
    if (!datei.startsWith(ordner + path.sep) || !fs.existsSync(datei) || !fs.statSync(datei).isFile()) { a.writeHead(404); a.end(); return; }
    a.writeHead(200, { 'content-type': ART[path.extname(datei)] || 'application/octet-stream', 'cache-control': 'no-store' });
    fs.createReadStream(datei).pipe(a);
  });
  return new Promise((ok) => s.listen(0, '127.0.0.1', () => ok(s)));
}

function summe(ordner) {
  const h = crypto.createHash('sha256');
  fs.readdirSync(ordner).sort().forEach((f) => { const d = path.join(ordner, f); if (fs.statSync(d).isFile()) h.update(f).update(fs.readFileSync(d)); });
  return h.digest('hex').slice(0, 16);
}

/** Ein Teil in diesem Prozess (Kindprozess des Laufs). */
async function einTeil(name, url, aus) {
  const { playwright, Geraet } = require('./hilfe.cjs');
  const teil = require(path.join(TEILE, `${name}.cjs`));
  const browser = await playwright().chromium.launch({ channel: process.env.TIPPLAUF_BROWSER || 'chrome', headless: true,
    args: ['--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
  const geraete = [];
  // Nach jedem Punkt auf die Platte, damit auch ein Teil über der Frist zeigt, wie weit er kam.
  const schreiben = (fehler, konsole) => fs.writeFileSync(path.join(aus, `${name}.json`), JSON.stringify({ name, punkte, fehler, konsole }, null, 1));
  const punkte = [];
  const dazu = (was, ok, zusatz) => { punkte.push({ was, ok, zusatz }); schreiben('', []); };
  const k = { url, ursprung: new URL(url).origin, aus, teil: name, welten: path.join(aus, 'welten'),
    geraet: async (o) => { const g = await new Geraet(browser, k, o).an(); geraete.push(g); return g; },
    /** Ein geprüfter Punkt. Ein falscher Punkt beendet den Teil nicht. */
    ist: (was, ok, zusatz = '') => dazu(was, !!ok, String(zusatz)),
    /** Nur ein Bild; ein Mensch muss es ansehen. */
    ansehen: async (g, bild, was) => dazu(was, null, path.basename(await g.bild(bild))),
    wert: (was, zusatz) => dazu(was, null, `WERT ${zusatz}`),
    welt: (n) => JSON.parse(fs.readFileSync(path.join(aus, 'welten', `${n}.json`), 'utf8')),
    weltAblegen: (n, a) => { fs.mkdirSync(path.join(aus, 'welten'), { recursive: true }); fs.writeFileSync(path.join(aus, 'welten', `${n}.json`), JSON.stringify(a)); } };
  let fehler = '';
  try { await teil.lauf(k); } catch (e) {
    fehler = e.stack || String(e);
    for (const g of geraete) await g.bild('abbruch').catch(() => {});
  }
  const konsole = [...new Set(geraete.flatMap((g) => g.konsole))].filter((z) => !/GL Driver Message|AudioContext/.test(z));
  await browser.close();
  schreiben(fehler, konsole);
  return fehler || punkte.some((p) => p.ok === false) || konsole.some((z) => z.startsWith('SEITENFEHLER')) ? 1 : 0;
}

function kind(name, url, aus, frist) {
  return new Promise((ok) => {
    const start = Date.now();
    fs.rmSync(path.join(aus, `${name}.json`), { force: true });
    const p = spawn(process.execPath, [__filename, '--einzeln', name, url, aus], { stdio: ['ignore', 'inherit', 'inherit'] });
    let abgelaufen = false;
    const uhr = setTimeout(() => { abgelaufen = true; p.kill('SIGTERM'); }, frist * 1000);
    p.on('exit', (code) => {
      clearTimeout(uhr);
      const s = Math.round((Date.now() - start) / 1000);
      const datei = path.join(aus, `${name}.json`);
      const r = fs.existsSync(datei) ? JSON.parse(fs.readFileSync(datei, 'utf8')) : { name, punkte: [], konsole: [], fehler: `Prozess endete mit ${code}` };
      if (abgelaufen) r.fehler = `Frist von ${frist} s abgelaufen`;
      Object.assign(r, { s, rot: code !== 0 || abgelaufen });
      const n = (w) => r.punkte.filter((x) => x.ok === w).length;
      console.log(`${r.rot ? 'ROT ' : 'grün'} ${name.padEnd(18)} ${String(s).padStart(4)} s  ${n(true)} ok, ${n(false)} falsch, ${n(null)} ansehen`);
      r.punkte.filter((x) => x.ok === false).forEach((x) => console.log(`       falsch: ${x.was}${x.zusatz ? ` (${x.zusatz})` : ''}`));
      if (r.fehler) console.log(`       Abbruch: ${r.fehler.split('\n')[0]}`);
      ok(r);
    });
  });
}

async function alle(argumente) {
  const wahl = (n) => { const i = argumente.indexOf(n); return i < 0 ? null : argumente.splice(i, 2)[1]; };
  const nur = wahl('--teil'); const zielwahl = wahl('--aus');
  const ordner = argumente[0] && path.resolve(argumente[0]);
  if (!ordner || !fs.existsSync(path.join(ordner, 'index.html'))) { console.error('Aufruf: node tools/web/tipplauf/lauf.cjs <Ordner des Web-Baus> [--teil a,b] [--aus <Ordner>]'); return 2; }
  const aus = path.resolve(zielwahl || fs.mkdtempSync(path.join(os.tmpdir(), 'tipplauf-')));
  fs.mkdirSync(aus, { recursive: true });
  const plan = fs.readdirSync(TEILE).filter((f) => f.endsWith('.cjs')).map((f) => ({ name: f.slice(0, -4), ...require(path.join(TEILE, f)) }));
  const gewollt = nur ? nur.split(',') : plan.map((t) => t.name);
  const fremd = gewollt.filter((n) => !plan.some((t) => t.name === n));
  if (fremd.length) { console.error(`Unbekannter Teil: ${fremd}. Es gibt: ${plan.map((t) => t.name).join(', ')}`); return 2; }
  const server = await dienen(ordner);
  const url = `http://127.0.0.1:${server.address().port}/index.html`;
  const vorher = summe(ordner);
  console.log(`Bau ${ordner}, Prüfsumme ${vorher}\nErgebnisse in ${aus}`);
  const ergebnisse = [];
  // Phase 0 legt die Welten an, die andere Teile zurücklegen; 1 läuft zu zweit; 2 allein; 3 (Bildzeit) allein am Schluss.
  for (const phase of [0, 1, 2, 3]) {
    let warten = plan.filter((t) => t.phase === phase && gewollt.includes(t.name));
    if (phase === 0 && !warten.length && plan.some((t) => gewollt.includes(t.name) && t.phase > 0) && !fs.existsSync(path.join(aus, 'welten', summeDatei(vorher)))) warten = plan.filter((t) => t.phase === 0);
    const bahn = async () => { while (warten.length) { const t = warten.shift(); ergebnisse.push(await kind(t.name, url, aus, t.frist || 300)); } };
    await Promise.all(phase === 1 ? [bahn(), bahn()] : [bahn()]);
    if (phase === 0 && ergebnisse.some((r) => r.rot)) { console.log('Ohne Welten geht es nicht weiter.'); break; }
    if (phase === 0 && ergebnisse.length) fs.writeFileSync(path.join(aus, 'welten', summeDatei(vorher)), '');
  }
  server.close();
  const nachher = summe(ordner);
  if (nachher !== vorher) console.log(`ROT  Prüfsumme des Baus hat sich geändert: ${nachher}`);
  bericht(aus, ordner, vorher, ergebnisse);
  return ergebnisse.some((r) => r.rot) || nachher !== vorher ? 1 : 0;
}
function summeDatei(s) { return `bau-${s}`; }

function bericht(aus, ordner, sum, ergebnisse) {
  const z = [`# Tipplauf`, '', `Bau-Prüfsumme \`${sum}\`, ${new Date().toISOString()}`, ''];
  for (const r of ergebnisse) {
    z.push(`## ${r.name}: ${r.rot ? 'ROT' : 'grün'} (${r.s} s)`, '', '| Punkt | Ergebnis | Zusatz |', '|---|---|---|');
    r.punkte.forEach((p) => z.push(`| ${p.was} | ${p.ok === null ? (p.zusatz.startsWith('WERT') ? 'gemessen' : 'nur Bild, ansehen') : p.ok ? 'ok' : '**falsch**'} | ${p.zusatz.replace(/^WERT /, '').replace(/\|/g, '/')} |`));
    if (r.fehler) z.push('', '```', r.fehler, '```');
    if (r.konsole.length) z.push('', 'Konsole:', '', ...r.konsole.map((k) => `- \`${k.replace(/`/g, "'").replace(/\n/g, ' ')}\``));
    z.push('');
  }
  fs.writeFileSync(path.join(aus, 'bericht.md'), z.join('\n'));
  console.log(`Bericht: ${path.join(aus, 'bericht.md')}`);
}

const a = process.argv.slice(2);
(a[0] === '--einzeln' ? einTeil(a[1], a[2], a[3]) : alle(a)).then((c) => process.exit(c), (e) => { console.error(e); process.exit(1); });
