// Platzsicherung nach 120 s ohne Verstecken, danach stürzt der Renderer ab (kein pagehide, kein letztes Sichern).
'use strict';
module.exports = {
  phase: 1, frist: 260,
  async lauf(k) {
    const g = await k.geraet({ faktor: 1 });
    await g.legen(k.welt('jung')); await g.karte();
    await g.investieren('region'); await g.rechts(2500); await g.escape();
    const start = Date.now(); const n = await g.nummer(); const davor = await g.lage();
    k.ist('Kauf steht vorerst nur im Journal', davor.regionen.length === 1, JSON.stringify(davor.regionen));
    await g.bis('Platz nach 120 s', async () => (await g.nummer()) > n, 140000, 2000);
    k.wert('Platz geschrieben nach', `${Math.round((Date.now() - start) / 1000)} s ab dem Kauf`);
    k.ist('Platz enthält den Kauf', (await g.lage()).regionen.length === 2);
    await g.kontor('kredit'); await g.tipp(332, g.u(94), 800); await g.tipp(195, g.u(40), 2500);
    const weg = g.p.waitForEvent('crash', { timeout: 10000 }).then(() => true, () => false);
    g.p.cdp.send('Page.crash').catch(() => {});
    k.ist('Renderer abgestürzt', await weg);
    g.p = await g.seite(); await g.oeffnen(); await g.karte();
    const l = await g.sichern();
    k.ist('Kauf aus dem Platz da', l.regionen.length === 2, JSON.stringify(l.regionen));
    k.ist('Kredit nach der Sicherung aus dem Journal da', l.schuld === 3600000, l.schuld);
    await k.ansehen(g, 'danach', 'Karte nach dem Absturz');
  },
};
