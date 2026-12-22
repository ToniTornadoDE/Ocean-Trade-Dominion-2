// Meldungen beim Laden: L6 (beide Plätze ungültig), L8 (Uhr unplausibel), L12 (Lesen scheitert).
'use strict';
const zerstoert = (a) => ({ ...a, speicher: a.speicher.map(([s, art, n, w]) => {
  if (s !== 'plaetze' || n === 'waechter') return [s, art, n, w];
  const b = Buffer.from(w, 'base64'); b.fill(7, 0, 4); return [s, art, n, b.toString('base64')];
}) });
const plaetze = (s) => JSON.stringify(s.filter(([n, , x]) => n === 'plaetze' && x !== 'waechter'));
module.exports = {
  phase: 1, frist: 240,
  async lauf(k) {
    const a = k.welt('jung');
    const g = await k.geraet({ tag: 'L6', faktor: 3 });
    const kaputt = zerstoert(a);
    await g.legen(kaputt); await g.bis('Meldung L6', () => g.sheetOffen(), 30000); await g.w(800);
    await k.ansehen(g, 'meldung', 'L6: „Beide Spielstandplätze ungültig.“');
    k.ist('L6: Plätze unverändert', plaetze(await g.speicher()) === plaetze(kaputt.speicher));
    await g.tipp(195, g.u(88), 1500); await k.ansehen(g, 'rohexport', 'L6: Rohexport');
    const [d] = await Promise.all([g.p.waitForEvent('download', { timeout: 8000 }).catch(() => null), g.tipp(195, g.u(77), 1500)]);
    k.ist('L6: Rohexport lädt eine Datei', d && /^otd-roh-/.test(d.suggestedFilename()), d && d.suggestedFilename());
    await g.escape(1); await g.bild('zurueck');
    const neu = g.p.waitForNavigation({ timeout: 8000 }).then(() => true, () => false);
    await g.rechts(100); k.ist('L6: „Neu laden“ lädt neu', await neu);
    await g.gestartet(); await g.bis('Meldung L6 wieder', () => g.sheetOffen(), 30000); await g.w(800);
    await g.tipp(105, g.u(40), 1500); await k.ansehen(g, 'neue-welt', 'L6: „Neue Welt“ öffnet das Gründungsblatt');

    const u = await k.geraet({ tag: 'L8', faktor: 3 });
    await u.legen(a, 101 * 24 * 3600e3); await u.bis('Rückfrage L8', () => u.sheetOffen(), 30000); await u.w(800);
    await k.ansehen(u, 'frage', 'L8: „Stimmt das Datum?“ mit Datum in 101 Tagen');
    const vorher = plaetze(await u.speicher());
    await u.tipp(105, u.u(40), 1500); await k.ansehen(u, 'nein', 'L8 „Nein“: „Geräteuhr prüfen“');
    k.ist('L8 „Nein“: Plätze unverändert', plaetze(await u.speicher()) === vorher);
    await u.neuLaden(); await u.bis('Rückfrage L8 wieder', () => u.sheetOffen(), 30000); await u.w(800);
    await u.rechts(4000);
    k.ist('L8 „Ja, stimmt“: Nachholen beginnt', !(await u.sheetOffen())); await k.ansehen(u, 'ja', 'L8 „Ja“: Zeitraffer läuft');
    await u.aus();

    const l = await k.geraet({ tag: 'L12', faktor: 3 });
    await l.ctx.addInitScript(() => { // bricht jede Lese-Transaktion ab, solange die Marke steht; Beanspruchen und Schreiben gehen
      const echt = IDBDatabase.prototype.transaction;
      IDBDatabase.prototype.transaction = function (...x) {
        const t = echt.apply(this, x);
        if (localStorage.getItem('pruef_lesen') && t.mode === 'readonly') setTimeout(() => { try { t.abort(); } catch (e) { /* schon zu Ende */ } }, 0);
        return t;
      };
      const zeiger = IDBObjectStore.prototype.openCursor;
      IDBObjectStore.prototype.openCursor = function (...x) { const r = zeiger.apply(this, x); if (localStorage.getItem('pruef_lesen')) this.transaction.abort(); return r; };
    });
    await l.legen(a, 0, false); await l.p.evaluate(() => localStorage.setItem('pruef_lesen', '1'));
    await l.oeffnen(); await l.w(8000);
    k.ist('L12: Meldung steht', await l.sheetOffen()); await k.ansehen(l, 'meldung', 'L12: „Spielstand gerade nicht lesbar“, nur „Neu laden“');
    await l.p.evaluate(() => localStorage.removeItem('pruef_lesen'));
    k.ist('L12: Plätze unverändert', plaetze(await l.speicher()) === plaetze(a.speicher));
    await l.neuLaden(); await l.karte();
    k.ist('L12: nach dem Neuladen ist die Welt da', (await l.sichern()).name === 'Nord');
  },
};
