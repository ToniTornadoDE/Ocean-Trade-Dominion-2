// Kredit aufnehmen und bis zum Ende tilgen, Schuld und Kasse aus dem Platz.
'use strict';
module.exports = {
  phase: 1, frist: 120,
  async lauf(k) {
    const g = await k.geraet({ faktor: 2 });
    await g.legen(k.welt('jung')); await g.karte();
    const alt = await g.lage();
    await g.kontor('kredit'); await g.tipp(332, g.u(94), 800); await k.ansehen(g, 'kredit', 'Kredit 36 000 gewählt');
    await g.tipp(195, g.u(40), 2500); await g.escape();
    let l = await g.sichern();
    k.ist('Schuld 36 000', l.schuld === 3600000, l.schuld);
    k.ist('Kasse um 36 000 höher', Math.abs(l.kasse - alt.kasse - 3600000) < 100000, `${alt.kasse} -> ${l.kasse}`);
    const voll = l.kasse;
    await g.kontor('kredit'); await g.tipp(149, g.u(94), 800); await g.tipp(195, g.u(40), 2500); await g.escape();
    l = await g.sichern();
    k.ist('Hälfte getilgt: Schuld 18 000', l.schuld === 1800000, l.schuld);
    await g.kontor('kredit'); await g.tipp(332, g.u(94), 800); await k.ansehen(g, 'tilgen', 'Tilgen, Rest gewählt'); await g.tipp(195, g.u(40), 2500); await g.escape();
    l = await g.sichern();
    k.ist('Rest getilgt: Schuld 0', l.schuld === 0, l.schuld);
    k.ist('Kasse um 36 000 niedriger', Math.abs(voll - l.kasse - 3600000) < 100000, `${voll} -> ${l.kasse}`);
    await g.neuLaden(); await g.karte();
    k.ist('Nach dem Neuladen Schuld 0', (await g.sichern()).schuld === 0);
    await g.kontor('kredit'); await k.ansehen(g, 'danach', 'Kredit wieder mit vollem Rahmen');
  },
};
