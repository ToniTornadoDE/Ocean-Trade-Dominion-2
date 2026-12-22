// Erste Spielerhandlung nach einer Rückkehr, dann sofort weg (Neuladen oder Absturz): Sie muss aus dem Journal wiederkommen.
'use strict';
module.exports = {
  phase: 1, frist: 420,
  async lauf(k) {
    const g = await k.geraet({ faktor: 3 });
    await g.legen(k.welt('jung'), 48 * 3600e3);
    const runden = [
      ['Region nach 48 h, neu laden', async () => { await g.investieren('region'); await g.rechts(700); }, (l) => l.regionen.length === 2, false, 13],
      ['Kai nach 13 h, Absturz', async () => { await g.investieren('kai'); await g.tipp(192, 79, 1500); await g.rechts(1500); await g.rechts(700); }, (l) => l.kais[1] === 2, true, 7],
      ['Kredit nach 7 h, neu laden', async () => { await g.kontor('kredit'); await g.tipp(332, g.u(94), 800); await g.tipp(195, g.u(40), 700); }, (l) => l.schuld > 0, false, 0],
    ];
    for (const [was, kaufen, da, absturz, naechste] of runden) {
      await g.rueckkehr(120000); await g.weiter();
      const vorher = await g.lage();
      k.ist(`${was}: vorher nicht im Platz`, !da(vorher));
      await kaufen(); await g.bild(`kauf-${was}`);
      const eintraege = (await g.speicher()).filter(([s, art]) => s === 'journal' && art === 'puffer').length;
      k.wert(`${was}: Einträge im Journal vor dem Weggehen`, eintraege);
      if (absturz) {
        const weg = g.p.waitForEvent('crash', { timeout: 10000 }).then(() => true, () => false);
        g.p.cdp.send('Page.crash').catch(() => {}); k.ist(`${was}: Renderer abgestürzt`, await weg);
        g.p = await g.seite(); await g.oeffnen();
      } else await g.neuLaden();
      await g.karte(60000);
      const l = await g.sichern();
      k.ist(`${was}: Kauf ist noch da`, da(l), JSON.stringify({ regionen: l.regionen, kais: l.kais, schuld: l.schuld, kasse: l.kasse }));
      if (naechste) { await g.plus(naechste * 3600e3); await g.neuLaden(); }
    }
    k.ist('Keine Warnung zur Wiedergabe in der Konsole', !g.konsole.some((z) => /Wiedergabe/i.test(z)), g.konsole.filter((z) => /Wiedergabe/i.test(z)).join(' '));
  },
};
