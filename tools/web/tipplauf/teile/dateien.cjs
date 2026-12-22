// Export als Datei und Text, Alter der Welt, Import beider Wege in eine frische Welt, falscher Text.
'use strict';
const fs = require('fs');
const path = require('path');
module.exports = {
  phase: 1, frist: 300,
  async lauf(k) {
    const g = await k.geraet({ faktor: 3 });
    await g.legen(k.welt('jung'), 50 * 3600e3); await g.rueckkehr(); await g.weiter(); await g.karte();
    await g.investieren('region'); await g.rechts(2500); await g.escape();
    const alt = await g.sichern();
    const alter = Math.floor((alt.spielzeit - alt.gruendung) / 3600);
    k.ist('Alter der Welt im Platz rund 50 h', alter >= 49 && alter <= 51, `${alter} h`);
    await g.spielstand('export'); await k.ansehen(g, 'alter', `Export nennt „Spielzeit 2 Tage ${alter - 48} h“`);
    await g.tipp(195, g.u(50), 1500);
    const text = await g.p.evaluate(() => navigator.clipboard.readText());
    k.ist('Text in der Zwischenablage', text.length > 5000, `${text.length} Zeichen`);
    const datei = path.join(k.aus, 'dateien-export.otd');
    const [d] = await Promise.all([g.p.waitForEvent('download', { timeout: 8000 }), g.tipp(195, g.u(110), 1500)]);
    await d.saveAs(datei);
    k.ist('Datei gesichert', /^otd-\d{4}-\d\d-\d\d\.otd$/.test(d.suggestedFilename()) && fs.statSync(datei).size > 5000, d.suggestedFilename());
    await k.ansehen(g, 'gesichert', '„Gesichert als Datei“');

    const gleich = (l) => l.regionen.length === 2 && l.gruendung === alt.gruendung && Math.abs(l.kasse - alt.kasse) < 500000;
    for (const weg of ['datei', 'text']) {
      const z = await k.geraet({ faktor: 2, tag: weg });
      await z.p.goto(`${k.ursprung}/__leer`); await z.plus(50 * 3600e3); // dieselbe Uhr wie die exportierte Welt
      await z.gruenden('Frisch');
      await z.spielstand('import');
      if (weg === 'datei') {
        const [wahl] = await Promise.all([z.p.waitForEvent('filechooser', { timeout: 8000 }), z.tipp(195, z.u(108), 1000)]);
        await wahl.setFiles(datei); await z.w(2500);
      } else {
        await z.tipp(195, z.u(48), 1500); await z.tipp(195, z.u(190), 800);
        await z.p.evaluate((t) => navigator.clipboard.writeText(t), 'kein Spielstand');
        await z.p.keyboard.press('Control+V'); await z.w(800); await z.rechts(1500);
        await k.ansehen(z, 'falscher-text', '„Datei beschädigt.“'); await z.tipp(195, z.u(48), 1500); await z.tipp(195, z.u(190), 800);
        await z.p.evaluate((t) => navigator.clipboard.writeText(t), text);
        await z.p.keyboard.press('Control+V'); await z.w(1500); await z.bild('text'); await z.rechts(2500);
      }
      await k.ansehen(z, 'vergleich', `Import (${weg}): beide Stände mit Alter der Welt`);
      await z.rechts(3000); await z.escape(2); await z.bild('ersetzt');
      if (await z.rueckkehrBlatt()) await z.weiter();
      await z.karte(60000);
      const l = await z.sichern();
      k.ist(`Import (${weg}) ersetzt die Welt`, l.name === 'Nord' && gleich(l), JSON.stringify(l));
    }
  },
};
