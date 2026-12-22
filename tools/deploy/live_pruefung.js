#!/usr/bin/env node
// Prueft nach einem Deploy in etwa einer Minute, ob genau ein vorgegebener Bau live ist und spielt.
//
// Aufruf:
//   node tools/deploy/live_pruefung.js --bau <ordner> --url https://<domain> --bilder <zielordner>
//   node tools/deploy/live_pruefung.js --bau <ordner> --lokal           --bilder <zielordner>
//
//   --bau     Ordner des Baus (z. B. .../spieler); daneben liegt summen.txt (sha256sum-Format).
//             Ohne summen.txt gelten die Dateien des Ordners selbst.
//   --lokal   liefert den Ordner selbst auf 127.0.0.1 aus (Erprobung vor dem Upload, ohne Header).
//   --nur-auslieferung   nur Schritt 1 (Sekunden, ohne Browser).
//
// Schritte: 1. Summen der ausgelieferten Dateien und Header (br, no-cache, ETag mit 304, MIME, kein
// COOP/COEP). 2. Start im Browser-Tab. 3. Als App (display-mode standalone, sonst sichert der Tab nicht):
// gruenden, Nordamerika erschliessen, Linie Hamburg - New York kaufen. 4. Browser-Uhr 26 h vor, neu laden,
// Rueckkehr-Blatt (mehr als 24 h, damit immer ein Stichtag 18:00 UTC darin liegt; ohne Eintraege kommt kein Blatt).
// Vier Bilder bei 390 x 844, Faktor 3. Alles bleibt im weggeworfenen Browser-Profil.
//
// Die Oberflaeche ist ein Canvas: Tipps gehen auf feste Stellen (TIPP), Erfolg zeigt eine Farbe in
// einer kleinen Flaeche (FLAECHE). Aendert ein Bau das Layout, bricht der Lauf mit fehler.png ab; dann diese Tabellen anpassen.
// Playwright: PLAYWRIGHT_CORE=<pfad> oder die Bibliothek des Playwright-Plugins im npx-Cache; Chrome lokal.
'use strict';
const crypto = require('crypto');
const fs = require('fs');
const http = require('http');
const os = require('os');
const path = require('path');

const TIPP = {
	imBrowser: [195, 804], nameFeld: [160, 541], gruenden: [195, 768], kontor: [195, 808],
	investieren: [190, 710], naechsteRegion: [195, 804], ueberspringen: [113, 724], kaufen: [285, 804], neueLinie: [195, 700],
	hamburg: [192, 47], newYork: [82, 124], weiter: [285, 804], takt12: [149, 722],
};
// [x, y, Breite, Hoehe, Farbe]: Der Zustand gilt, wenn die Farbe irgendwo in der Flaeche vorkommt.
const FLAECHE = {
	hinweis: [30, 520, 1, 1, [26, 77, 88]], gruendungsblatt: [8, 830, 1, 1, [236, 228, 212]],
	eigeneLinie: [178, 125, 14, 40, [64, 208, 176]], neueLinie: [120, 130, 40, 60, [64, 208, 176]],
	einfuehrung: [24, 750, 1, 1, [236, 228, 212]], rueckkehrWeiter: [60, 778, 1, 1, [236, 228, 212]],
};
const TYPEN = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm', '.png': 'image/png', '.json': 'application/json' };
const CF_EINSCHUB = /<script>\(function\(\)\{(?:(?!<\/script>)[\s\S])*__CF\$cv\$params(?:(?!<\/script>)[\s\S])*<\/script>/;
const BROWSER_KODIERUNG = 'gzip, deflate, br, zstd';
const ABWESEND_H = 26;

const arg = (name) => { const i = process.argv.indexOf('--' + name); return i < 0 ? '' : process.argv[i + 1] || ''; };
const lokal = process.argv.includes('--lokal');
const nurAuslieferung = process.argv.includes('--nur-auslieferung');
const bau = arg('bau') && path.resolve(arg('bau'));
const bilder = arg('bilder') && path.resolve(arg('bilder'));
if (!bau || (!bilder && !nurAuslieferung) || (!lokal && !arg('url'))) {
	console.error('Aufruf: live_pruefung.js --bau <ordner> (--url https://<domain> | --lokal) --bilder <zielordner>');
	process.exit(2);
}

let fehler = 0;
const melde = (ok, text) => { if (!ok) { fehler++; } console.log(`  ${ok ? 'ok    ' : 'FEHLT '} ${text}`); };
const sha = (daten) => crypto.createHash('sha256').update(daten).digest('hex');
const warte = (ms) => new Promise((r) => setTimeout(r, ms));

function playwright() {
	const npx = path.join(os.homedir(), '.npm/_npx');
	const orte = [process.env.PLAYWRIGHT_CORE, ...(fs.existsSync(npx) ? fs.readdirSync(npx) : [])
		.map((d) => path.join(npx, d, 'node_modules/playwright-core'))];
	const ort = orte.find((o) => o && fs.existsSync(o));
	if (!ort) { throw new Error('playwright-core nicht gefunden; PLAYWRIGHT_CORE setzen'); }
	return require(ort);
}

/** Erwartete SHA-256 je Datei: aus summen.txt neben dem Ordner, sonst aus dem Ordner selbst. */
function erwartet() {
	const liste = path.join(path.dirname(bau), 'summen.txt');
	if (!fs.existsSync(liste)) {
		console.log('Hinweis: keine summen.txt neben dem Bau; Vergleich gegen die Dateien im Ordner.');
		return new Map(fs.readdirSync(bau).map((f) => [f, sha(fs.readFileSync(path.join(bau, f)))]));
	}
	return new Map(fs.readFileSync(liste, 'utf8').trim().split('\n')
		.map((z) => z.split(/\s+\*?/)).map(([s, f]) => [path.basename(f), s]));
}

function lokalerServer() {
	const server = http.createServer((q, r) => {
		const name = q.url.split('?')[0] === '/' ? 'index.html' : path.basename(q.url.split('?')[0]);
		const datei = path.join(bau, name);
		if (!fs.existsSync(datei)) { r.writeHead(404); r.end(); return; }
		r.writeHead(200, { 'content-type': TYPEN[path.extname(name)] || 'application/octet-stream', 'cache-control': 'no-cache' });
		fs.createReadStream(datei).pipe(r);
	});
	return new Promise((ok) => server.listen(0, '127.0.0.1', () => ok(server)));
}

async function auslieferungPruefen(basis) {
	const dateien = [...erwartet()].filter(([f]) => !/\.(br|gz)$/.test(f));
	await Promise.all(dateien.map(async ([name, summe]) => {
		const kopf = { 'accept-encoding': BROWSER_KODIERUNG };
		const a = await fetch(basis + name, { headers: kopf });
		let inhalt = Buffer.from(await a.arrayBuffer());
		if (name.endsWith('.html') && CF_EINSCHUB.test(inhalt.toString('utf8'))) {
			// Cloudflare fuegt je Abruf ein Skript vor </body> ein (Bot-Erkennung); verglichen wird ohne dieses Stueck.
			inhalt = Buffer.from(inhalt.toString('utf8').replace(CF_EINSCHUB, ''));
			console.log(`  HINWEIS ${name}: Cloudflare fuegt ein eigenes Skript ein; Vergleich ohne diesen Einschub`);
		}
		melde(a.status === 200 && sha(inhalt) === summe, `${name}: Inhalt gleich summen.txt`);
		if (lokal) { return; }
		const h = a.headers;
		melde(h.get('cache-control') === 'no-cache', `${name}: Cache-Control no-cache (${h.get('cache-control')})`);
		melde(!h.get('cross-origin-opener-policy') && !h.get('cross-origin-embedder-policy'), `${name}: kein COOP/COEP`);
		if (/\.(wasm|pck)$/.test(name) || name === 'index.js') {
			melde(h.get('content-encoding') === 'br', `${name}: Brotli (${h.get('content-encoding')})`);
			const b = await fetch(basis + name, { headers: { ...kopf, 'if-none-match': h.get('etag') || '""' }, cache: 'no-store' });
			await b.arrayBuffer();
			melde(b.status === 304, `${name}: unveraendert liefert 304 (${b.status})`);
		}
		if (name.endsWith('.wasm')) { melde(h.get('content-type') === 'application/wasm', `${name}: application/wasm`); }
	}));
}

/** Seite mit Touch, Bildschirmpunkten und Mitschrift von Konsole, Seitenfehlern und CSP. */
async function seiteOeffnen(browser, mitschrift, app) {
	const kontext = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 3, isMobile: true, hasTouch: true });
	await kontext.exposeFunction('pruefCsp', (t) => mitschrift.push(['csp', t]));
	await kontext.addInitScript((alsApp) => {
		document.addEventListener('securitypolicyviolation', (e) => window.pruefCsp(`${e.violatedDirective} ${e.blockedURI}`));
		if (!alsApp) { return; }
		const mm = window.matchMedia.bind(window);
		window.matchMedia = (q) => (/display-mode:\s*standalone/.test(q) ? { matches: true, media: q, addEventListener() {}, removeEventListener() {} } : mm(q));
		const vor = Number(localStorage.getItem('pruef_stunden') || 0) * 3600000;
		const jetzt = Date.now.bind(Date);
		if (vor) { Date.now = () => jetzt() + vor; }
	}, app);
	const seite = await kontext.newPage();
	seite.on('console', (m) => { if (['error', 'warning'].includes(m.type())) { mitschrift.push([m.type(), m.text()]); } });
	seite.on('pageerror', (e) => mitschrift.push(['seitenfehler', (e.stack || e.message).split('\n').slice(0, 3).join(' | ')]));
	const cdp = await kontext.newCDPSession(seite);
	const s = {
		seite,
		bild: (name) => seite.screenshot({ path: path.join(bilder, name + '.png'), scale: 'device' }),
		// Haltezeit 150 ms wie ein Finger; die Karte nimmt nur Touch an (ADR-0007 §7).
		tipp: async ([x, y], danach = 700) => {
			await cdp.send('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [{ x, y }] });
			await warte(150);
			await cdp.send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
			await warte(danach);
		},
		ist: async ([x, y, width, height, farbe]) => {
			const png = (await seite.screenshot({ clip: { x, y, width, height }, scale: 'css' })).toString('base64');
			return seite.evaluate(async ([b64, soll]) => {
				const roh = Uint8Array.from(atob(b64), (c) => c.charCodeAt(0));
				const bitmap = await createImageBitmap(new Blob([roh], { type: 'image/png' }));
				const c = new OffscreenCanvas(bitmap.width, bitmap.height).getContext('2d');
				c.drawImage(bitmap, 0, 0);
				const d = c.getImageData(0, 0, bitmap.width, bitmap.height).data;
				for (let i = 0; i < d.length; i += 4) {
					if (soll.every((w, k) => Math.abs(w - d[i + k]) <= 14)) { return true; }
				}
				return false;
			}, [png, farbe]);
		},
		bis: async (name, frist) => {
			const ende = Date.now() + frist;
			while (!(await s.ist(FLAECHE[name]))) {
				if (Date.now() > ende) {
					await s.bild('fehler');
					throw new Error(`Zustand "${name}" nicht erreicht; siehe fehler.png`);
				}
				await warte(250);
			}
		},
	};
	return s;
}

async function startPruefen(browser, basis, mitschrift) {
	const tab = await seiteOeffnen(browser, mitschrift, false);
	await tab.seite.goto(basis);
	await tab.bis('hinweis', 40000);
	await warte(500);
	await tab.bild('1-start');
	melde(true, 'Start im Tab: Installationshinweis steht');
	await tab.seite.context().close();
}

async function spielPruefen(browser, basis, mitschrift) {
	const app = await seiteOeffnen(browser, mitschrift, true);
	await app.seite.goto(basis);
	const ende = Date.now() + 40000;
	while (!(await app.ist(FLAECHE.gruendungsblatt))) {
		// Baue vor 9aef9c93 zeigen den Hinweis auch in der App.
		if (await app.ist(FLAECHE.hinweis)) { await app.tipp(TIPP.imBrowser); }
		if (Date.now() > ende) { await app.bis('gruendungsblatt', 0); }
		await warte(250);
	}
	await warte(500);
	await app.tipp(TIPP.nameFeld);
	await app.seite.keyboard.type('Nordlicht');
	await app.seite.keyboard.press('Enter');
	await warte(700);
	await app.tipp(TIPP.gruenden);
	// Baue ab 64890803 zeigen nach der Gruendung die Einfuehrung (Karte dunkel, Textkarte unten); aeltere nicht.
	const fristKarte = Date.now() + 20000;
	while (Date.now() < fristKarte && !(await app.ist(FLAECHE.einfuehrung)) && !(await app.ist(FLAECHE.eigeneLinie))) { await warte(250); }
	await warte(1500);
	if (await app.ist(FLAECHE.einfuehrung)) { await app.tipp(TIPP.ueberspringen, 1500); }
	await app.bis('eigeneLinie', 5000);
	await app.bild('2-karte');
	melde(true, 'Reederei gegruendet, Karte mit Hafennamen');

	for (const t of ['kontor', 'investieren', 'naechsteRegion']) { await app.tipp(TIPP[t], 900); }
	await app.tipp(TIPP.kaufen, 2000);
	await app.tipp(TIPP.neueLinie, 900);
	for (const t of ['hamburg', 'newYork', 'weiter', 'takt12', 'weiter']) { await app.tipp(TIPP[t]); }
	await app.tipp(TIPP.kaufen, 500);
	await app.bis('neueLinie', 8000);
	await warte(500);
	await app.bild('3-linie-gekauft');
	melde(true, 'Linie Hamburg - New York gekauft');

	await warte(1500);
	await app.seite.evaluate((h) => localStorage.setItem('pruef_stunden', h), String(ABWESEND_H));
	await app.seite.reload();
	await app.bis('rueckkehrWeiter', 40000);
	await warte(1000);
	await app.bild('4-rueckkehr');
	melde(true, `Spielstand geladen, Rueckkehr-Blatt nach ${ABWESEND_H} h`);
	await app.seite.context().close();
}

(async () => {
	const start = Date.now();
	if (nurAuslieferung) {
		const server = lokal ? await lokalerServer() : null;
		await auslieferungPruefen(server ? `http://127.0.0.1:${server.address().port}/` : arg('url').replace(/\/*$/, '/'));
		console.log(fehler ? `${fehler} Pruefung(en) gescheitert: NICHT dieser Bau oder falsche Header` : 'Genau dieser Bau ist live.');
		process.exit(fehler ? 1 : 0);
	}
	fs.mkdirSync(bilder, { recursive: true });
	const server = lokal ? await lokalerServer() : null;
	const basis = lokal ? `http://127.0.0.1:${server.address().port}/` : arg('url').replace(/\/*$/, '/');
	// SwiftShader: headless gibt es ohne Grafikkarte sonst kein WebGL2.
	const browser = await playwright().chromium.launch({ channel: 'chrome', headless: true,
		args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
	const mitschrift = [];
	try {
		const laeufe = await Promise.allSettled([auslieferungPruefen(basis), startPruefen(browser, basis, mitschrift),
			spielPruefen(browser, basis, mitschrift)]);
		laeufe.filter((l) => l.status === 'rejected').forEach((l) => melde(false, l.reason.message));
	} finally {
		await browser.close();
		if (server) { server.close(); }
	}
	console.log('Konsole:');
	const schwer = mitschrift.filter(([art, t]) => art === 'csp' || art === 'seitenfehler' || /^(SCRIPT |USER )?ERROR:/.test(t));
	melde(schwer.length === 0, 'keine Fehler, keine Seitenfehler, keine CSP-Verstoesse');
	for (const [zeile, zahl] of [...mitschrift.reduce((m, [a, t]) => m.set(`[${a}] ${t.trim()}`, (m.get(`[${a}] ${t.trim()}`) || 0) + 1), new Map())]) {
		console.log(`         ${zahl}x ${zeile.slice(0, 220)}`);
	}
	console.log(`${fehler ? fehler + ' Pruefung(en) gescheitert' : 'Alles in Ordnung'} nach ${Math.round((Date.now() - start) / 1000)} s; Bilder: ${bilder}`);
	process.exit(fehler ? 1 : 0);
})();
