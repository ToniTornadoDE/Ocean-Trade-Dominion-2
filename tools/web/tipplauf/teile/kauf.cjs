// Region, Linie, Kai, Grundsatz, Schiffszahl bis zum Ende; nach dem Neuladen dasselbe; danach Linie auflösen. Zuletzt in einer
// zweiten Welt: Schiff kaufen und der Linie geben.
'use strict';
module.exports = {
  phase: 1, frist: 330,
  async lauf(k) {
    const g = await k.geraet({ faktor: 3 });
    await g.legen(k.welt('jung')); await g.karte();
    const alt = await g.lage();
    await g.kontor('kredit'); await g.tipp(332, g.u(94), 800); await g.tipp(195, g.u(40), 2500); await g.escape();
    await g.investieren('kai'); await k.ansehen(g, 'kai-ohne-wahl', 'Kai kaufen vor der Hafenwahl');
    await g.tipp(192, 79, 1500); await g.rechts(1500); await k.ansehen(g, 'kai-streifen', 'Kai in Hamburg kaufen? mit Preis');
    await g.rechts(2500); await g.escape();
    let l = await g.sichern();
    k.ist('Kai gekauft: Hamburg hat 2 Kais', l.kais[1] === 2, JSON.stringify(l.kais));
    k.ist('Kai kostet 30 000', Math.abs(alt.kasse + 3600000 - 3000000 - l.kasse) < 100000, `${alt.kasse} + 36 000,00 -> ${l.kasse}`);
    await g.investieren('region'); await g.rechts(2500); await g.escape();
    await g.linieKaufen([193, 79], [93, 145]);
    await g.kontor('grundsaetze'); await g.tipp(195, g.u(200), 900); await g.tipp(195, g.u(40), 2500); await g.escape();
    await g.schiffszahlNull(); await k.ansehen(g, 'schiffszahl', 'Linien-Panel nach Schiffszahl 0'); await g.escape();
    l = await g.sichern();
    k.ist('Region Nordamerika erschlossen', l.regionen.length === alt.regionen.length + 1, JSON.stringify(l.regionen));
    k.ist('Linie Hamburg – New York gekauft', l.linien.some((x) => x.haefen.join() === '1,3'), JSON.stringify(l.linien));
    k.ist('Grundsatz „Dichter Takt zuerst“ gilt', l.grundsaetze && l.grundsaetze[0] === 'dichter_takt', JSON.stringify(l.grundsaetze));
    await g.neuLaden(); await g.karte(60000);
    const n = await g.sichern();
    k.ist('Nach dem Neuladen gleich (Linien, Kais, Regionen, Grundsatz)',
      ['linien', 'kais', 'regionen', 'grundsaetze'].every((f) => JSON.stringify(n[f]) === JSON.stringify(l[f])), JSON.stringify(n));
    k.ist('Nach dem Neuladen nichts doppelt gebucht', Math.abs(n.kasse - l.kasse) < 100000, `${l.kasse} -> ${n.kasse}`);
    await k.ansehen(g, 'nach-neuladen', 'Karte mit zwei Linien');
    await g.tipp(140, 185, 1800); await g.bild('linie-ny');
    await g.tipp(195, g.u(305), 1800); await k.ansehen(g, 'aufloesen', 'Rückfrage Hamburg – New York auflösen');
    await g.rechts(2500); await g.escape();
    const a = await g.sichern();
    k.ist('Linie aufgelöst', !a.linien.some((x) => x.haefen.join() === '1,3' && x.status === 0), JSON.stringify(a.linien));
    await schiffKaufen(k);
  },
};

/** Kredit, Küstenfrachter in Hamburg, „Nach dem Schiffskauf“ bis zum Schiff auf der Linie Hamburg – Rotterdam. */
async function schiffKaufen(k) {
  const g = await k.geraet({ faktor: 3, tag: 'schiff' });
  await g.legen(k.welt('jung')); await g.karte();
  const alt = await g.lage();
  await g.kontor('investieren'); await k.ansehen(g, 'liste', 'Küstenfrachter und Hochseefrachter mit Preis und „fehlen“'); await g.escape();
  await g.kontor('kredit'); await g.tipp(332, g.u(94), 800); await g.tipp(195, g.u(40), 2500); await g.escape();
  await g.investieren('kuestenfrachter'); await g.tipp(192, 79, 1500); await g.rechts(1500);
  await k.ansehen(g, 'streifen', 'Küstenfrachter kaufen? mit Preis und Hafen Hamburg');
  await g.rechts(3500); await k.ansehen(g, 'nach-dem-kauf', 'Neuer Küstenfrachter, Linienliste, leeres Feld');
  await g.tipp(195, g.u(165), 2500); await k.ansehen(g, 'linie-gewaehlt', 'Feld „1 → 2 Schiffe“ mit Prognose-Zeile');
  await g.rechts(3000); await k.ansehen(g, 'gesetzt', '„Maßnahme gesetzt“ und „Fertig“'); await g.escape();
  const l = await g.sichern();
  const start = (x) => x.schiffe.filter((s) => s.linie > 0).length;
  k.ist('Schiff gekauft und auf der Linie', start(l) === start(alt) + 1, `${JSON.stringify(alt.schiffe)} -> ${JSON.stringify(l.schiffe)}`);
}
