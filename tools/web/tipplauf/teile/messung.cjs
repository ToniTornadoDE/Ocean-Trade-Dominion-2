// „Messung teilen“ (messung/011): Menüeintrag, Sheet, Text in der Zwischenablage, Datei mit demselben Inhalt.
'use strict';
const fs = require('fs');
const path = require('path');
module.exports = {
  phase: 1, frist: 240,
  async lauf(k) {
    for (const [W, H, oben, unten] of [[390, 844, 47, 34], [320, 568, 20, 0]]) {
      const g = await k.geraet({ tag: `${W}`, W, H, oben, unten, faktor: 3 });
      await g.legen(k.welt('jung')); await g.karte();
      await g.kontor('spielstand'); await k.ansehen(g, 'menue', '„Messung teilen“ mit Untertitel zwischen Importieren und Neue Welt');
      await g.escape();
      await g.spielstand('messung'); await k.ansehen(g, 'sheet', 'Satz, Vorschau, zwei Einträge; keine Zahl außerhalb von Vorschau und Dateiname');
      k.ist(`${W}: Das Sheet steht`, await g.sheetOffen());
      await g.p.evaluate(() => navigator.clipboard.writeText('leer'));
      await g.tipp(W / 2, g.u(110), 1500);
      const text = await g.p.evaluate(() => navigator.clipboard.readText());
      let d = {}; try { d = JSON.parse(text); } catch (e) { /* bleibt leer */ }
      k.ist(`${W}: Text in der Zwischenablage ist LWME 1 mit Besuchen`, d.fmt === 1 && Array.isArray(d.besuche) && d.besuche.length > 0, text.slice(0, 80));
      k.ist(`${W}: kein Log, keine Verwaltung`, !('log' in d) && !('verwaltung' in d));
      await k.ansehen(g, 'kopiert', '„Kopiert“ in der Unterzeile mit Kerbe');
      const datei = path.join(k.aus, `messung-${W}.json`);
      const [l] = await Promise.all([g.p.waitForEvent('download', { timeout: 8000 }), g.tipp(W / 2, g.u(50), 1500)]);
      await l.saveAs(datei);
      k.ist(`${W}: Datei trägt Namen und denselben Text`, /^otd-messung-\d{4}-\d\d-\d\d\.json$/.test(l.suggestedFilename())
        && fs.readFileSync(datei, 'utf8') === text, l.suggestedFilename());
      await k.ansehen(g, 'geteilt', '„Gesichert als Datei“');
      await g.aus();
    }
  },
};
