// Jedes Blatt öffnen und am Griff zuziehen, 390 × 844, dazu das Kontor auf 375 × 568.
'use strict';
module.exports = {
  phase: 1, frist: 1200,
  async lauf(k) {
    const g = await k.geraet({ faktor: 3 });
    await g.legen(k.welt('jung')); await g.karte();
    const wege = {
      Kontor: () => g.tipp(195, g.u(36), 1500), Abrechnung: () => g.kontor('abrechnung'), Logbuch: () => g.kontor('logbuch'),
      Investieren: () => g.kontor('investieren'), Grundsätze: () => g.kontor('grundsaetze'), Kredit: () => g.kontor('kredit'),
      Darstellung: () => g.kontor('darstellung'), Spielstand: () => g.kontor('spielstand'), Exportieren: () => g.spielstand('export'),
      Importieren: () => g.spielstand('import'), 'Neue Linie': () => g.investieren('linie'), 'Kai kaufen': () => g.investieren('kai'),
      Region: () => g.investieren('region'), Brennpunkte: () => g.tipp(73, g.u(36), 1500), Hafen: () => g.tipp(193, 151, 1800), Linie: () => g.tipp(186, 175, 1800),
    };
    for (const [name, weg] of Object.entries(wege)) {
      await weg(); const lage = () => (name === 'Abrechnung' ? g.bogenKopf() : g.griff()); const y = await lage(); await g.bild(`auf-${name}`);
      if (y < 0) { k.ist(`${name}: Griff gefunden`, false); await g.zurKarte(); continue; }
      let n = 0;
      for (let gy = y; n < 4 && !(await g.leisteDa()) && gy > 0; n++) { await g.zieh(195, gy + 2, 260); gy = (await g.leisteDa()) ? 0 : await lage(); }
      k.ist(`${name}: am Griff zu`, await g.leisteDa(), `Griff bei ${y}, ${n} Züge bis zur Karte`);
      if (!(await g.leisteDa())) await g.bild(`offen-${name}`);
      await g.zurKarte();
    }
    const s = await k.geraet({ tag: '568', W: 375, H: 568, oben: 20, unten: 0, faktor: 3 });
    await s.legen(k.welt('jung')); await s.karte();
    await s.tipp(187, s.u(36), 1500); await k.ansehen(s, 'kontor', 'Kontor 375 × 568 passt ins Bild');
    await s.zieh(187, s.u(70), -400); await k.ansehen(s, 'kontor-unten', 'Kontor bis „Spielstand“ gewischt');
    const y = await s.griff(); await s.zieh(187, y + 2, 260); k.ist('Kontor 375 × 568: am Griff zu', y > 0 && await s.leisteDa(), `Griff bei ${y}`);
  },
};
