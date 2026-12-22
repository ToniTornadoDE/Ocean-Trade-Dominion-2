// 375 × 568 (kleinstes Telefon): Gründen, jedes Blatt öffnen und am Griff schließen, Grundsatz setzen, Rückkehr.
'use strict';
module.exports = {
  phase: 1, frist: 420,
  async lauf(k) {
    const g = await k.geraet({ W: 375, H: 568, oben: 20, unten: 0, faktor: 3 });
    await g.gruenden('Klein'); k.ist('Gegründet', (await g.sichern()).name === 'Klein'); await k.ansehen(g, 'karte', 'Karte und Leiste');
    const mitte = g.W / 2;
    const kontor = async (e) => { // die Liste zeigt hier nur drei Zeilen
      const oben = { abrechnung: 155, logbuch: 94, investieren: 35 }; const unten = { darstellung: 163, spielstand: 43 }; const mittig = { grundsaetze: 174, kredit: 114 };
      await g.tipp(mitte, g.u(36), 1200);
      if (!(e in oben)) await g.zieh(mitte, g.u(40), -400);
      if (e in mittig) await g.zieh(mitte, g.u(150), 57, 700); // die Liste rollt doppelt so weit wie der Finger
      await g.bild(`kontor-${e}`); await g.tipp(mitte, g.u(oben[e] || unten[e] || mittig[e]), 1500);
    };
    const wege = { Abrechnung: () => kontor('abrechnung'), Logbuch: () => kontor('logbuch'), Investieren: () => kontor('investieren'),
      Grundsätze: () => kontor('grundsaetze'), Kredit: () => kontor('kredit'), Darstellung: () => kontor('darstellung'), Spielstand: () => kontor('spielstand'),
      Brennpunkte: () => g.tipp(70, g.u(36), 1500) };
    for (const [name, weg] of Object.entries(wege)) {
      await weg(); await k.ansehen(g, `auf-${name}`, `${name} passt ins Bild`);
      let n = 0; for (; n < 4 && !(await g.leisteDa()); n++) { const y = await g.griff(); if (y < 0) break; await g.zieh(mitte, y + 2, 260); }
      k.ist(`${name}: am Griff zu`, n > 0 && await g.leisteDa(), `${n} Züge`);
      await g.zurKarte();
    }
    await kontor('grundsaetze'); await g.tipp(mitte, g.u(200), 900); await g.tipp(mitte, g.u(40), 2500); await k.ansehen(g, 'grundsatz', 'Grundsatz gesetzt'); await g.zurKarte();
    const l = await g.sichern(); k.ist('Grundsatz gesetzt', (l.grundsaetze || [])[0] === 'dichter_takt', JSON.stringify(l.grundsaetze));
    await g.plus(24 * 3600e3); await g.neuLaden(); await g.rueckkehr(120000); await k.ansehen(g, 'rueckkehr', 'Rückkehr-Blatt passt ins Bild');
    await g.weiter(); k.ist('Nach „Weiter“ wieder Karte', await g.leisteDa());
  },
};
