// Neue Welt über das Kontor: Abbrechen ändert nichts, Gründen ersetzt die Welt. Die alte Welt ist 50 h alt, damit Fracht und
// Schiffe unterwegs auf der Karte stehen (nach 48 h lägen sie wieder im Hafen).
// Die Karte der neuen Welt muss der einer frisch gegründeten gleichen.
'use strict';
const { FARBE } = require('../hilfe.cjs');
/** Unter so vielen geänderten Bildpunkten gelten zwei Karten als gleich. Gemessen: frische Welten 2 bis 23, alte Welt rund 1600.
 *  Ein einzelnes verschobenes Schiff kann darunter bleiben; dafür steht das Bild zum Ansehen da. */
const GLEICH = 60;
module.exports = {
  phase: 1, frist: 300,
  async lauf(k) {
    const g = await k.geraet({ faktor: 3 });
    await g.legen(k.welt('jung')); await g.karte();
    const frisch = await g.kartenBild();
    await g.legen(k.welt('jung'), 50 * 3600e3); await g.rueckkehr(120000); await g.weiter();
    const gealtert = await g.kartenUnterschied(frisch, await g.kartenBild());
    k.ist('Vorher: Karte zeigt Fracht und Fahrt der alten Welt', gealtert > 5 * GLEICH, `${gealtert} Bildpunkte anders als frisch`);
    const wieFrisch = async (wann) => {
      if ((await g.farbe(24, g.u(120))) === FARBE.blatt) await g.tipp(113, g.u(120), 1500);
      const n = await g.kartenUnterschied(frisch, await g.kartenBild());
      k.ist(`${wann}: keine Fracht und keine Schiffsposition der alten Welt`, n < GLEICH, `${n} Bildpunkte anders als frisch`);
      await k.ansehen(g, `karte-${wann}`, `${wann}: Karte und Zeitzeile ohne Fracht und Fahrt der alten Welt`);
    };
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
    await wieFrisch('nach dem Gründen');
    const l = await g.sichern();
    k.ist('Neuer Name im Platz', l.name === 'Zwei', l.name);
    k.ist('Alte Käufe sind weg', l.regionen.length === 1 && l.kasse > 9900000, JSON.stringify(l));
    k.ist('Gründungszeit ist neu', l.gruendung > alt.gruendung, `${alt.gruendung} -> ${l.gruendung}`);
    await g.neuLaden(); await g.karte();
    k.ist('Neue Welt nach dem Neuladen', (await g.sichern()).name === 'Zwei');
    await wieFrisch('nach dem Neuladen');
  },
};
