// Maßnahme mit Prognose bestätigen, die Prognose zu Ende rechnen lassen, 49 h weg: Die Ergebniskarte vergleicht beide.
'use strict';
module.exports = {
  phase: 1, frist: 420,
  async lauf(k) {
    const g = await k.geraet({ faktor: 3 });
    await g.legen(k.welt('jung')); await g.karte();
    await g.schiffszahlNull(); await k.ansehen(g, 'bestaetigt', 'Schiffszahl 0 bestätigt'); await g.escape();
    await g.w(180000); await g.sichern();
    await g.plus(49 * 3600e3); await g.neuLaden(); await g.rueckkehr(120000);
    for (const s of [10, 20, 40, 60]) { await g.w(s === 10 ? 10000 : s === 20 ? 10000 : 20000); await g.bild(`nach-${s}s`); }
    await k.ansehen(g, 'karte', 'Ergebniskarte: „wie prognostiziert“ (nicht „ohne Prognose“)');
    await g.weiter(); await g.kontor('logbuch'); await g.zieh(195, 250, 500);
    await k.ansehen(g, 'logbuch', 'Logbuch: derselbe Vergleich');
  },
};
