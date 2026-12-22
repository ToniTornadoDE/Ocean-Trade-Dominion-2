// Neue Welt über das Kontor: Abbrechen ändert nichts, Gründen ersetzt die Welt.
'use strict';
module.exports = {
  phase: 1, frist: 150,
  async lauf(k) {
    const g = await k.geraet({ faktor: 3 });
    await g.legen(k.welt('jung')); await g.karte();
    await g.investieren('region'); await g.rechts(2500); await g.escape();
    const alt = await g.sichern();
    k.ist('Vorher: zwei Regionen', alt.regionen.length === 2, JSON.stringify(alt.regionen));
    await g.spielstand('welt'); await k.ansehen(g, 'blatt', 'Gründungsblatt mit „Abbrechen“');
    await g.tipp(70, g.u(40), 1500); await g.escape();
    k.ist('„Abbrechen“ führt zur Karte', await g.leisteDa());
    k.ist('„Abbrechen“ ändert die Welt nicht', (await g.sichern()).name === alt.name);
    await g.spielstand('welt');
    await g.tipp(160, g.u(267), 700); await g.p.keyboard.type('Zwei', { delay: 60 }); await g.w(400);
    await g.tipp(195, g.u(420), 1000); await k.ansehen(g, 'name', 'Name eingegeben, Knopf aktiv');
    await g.rechts(2500); await k.ansehen(g, 'rueckfrage', 'nach „Reederei gründen“');
    if (!(await g.leisteDa())) await g.rechts(3000);
    await g.karte();
    const l = await g.sichern();
    k.ist('Neuer Name im Platz', l.name === 'Zwei', l.name);
    k.ist('Alte Käufe sind weg', l.regionen.length === 1 && l.kasse > 9900000, JSON.stringify(l));
    k.ist('Gründungszeit ist neu', l.gruendung > alt.gruendung, `${alt.gruendung} -> ${l.gruendung}`);
    await g.neuLaden(); await g.karte();
    k.ist('Neue Welt nach dem Neuladen', (await g.sichern()).name === 'Zwei');
    await k.ansehen(g, 'karte', 'Karte der neuen Welt');
  },
};
