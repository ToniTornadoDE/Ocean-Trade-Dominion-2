// Ein berechneter Vergleich bleibt nach zwei Rückkehren stehen.
'use strict';
module.exports = {
  phase: 1, frist: 300,
  async lauf(k) {
    const g = await k.geraet({ faktor: 2 });
    await g.legen(k.welt('jung')); await g.karte();
    await g.schiffszahlNull(); await g.escape(); await g.sichern();
    for (const n of [1, 2, 3]) {
      await g.plus(48 * 3600e3); await g.neuLaden();
      k.wert(`Rückkehr ${n}, Dauer`, `${await g.rueckkehr(120000)} s`);
      await g.w(6000); await k.ansehen(g, `rueckkehr-${n}`, n === 1 ? 'Ergebnis „Minus“ mit Zahlen' : '„Seit …“ zeigt den letzten Besuch, das alte Fenster fehlt');
      await g.weiter(); await g.karte();
      await g.kontor('logbuch'); await g.w(1000);
      await g.zieh(195, 250, 500);
      await k.ansehen(g, `logbuch-${n}`, 'Logbuch: Schiffszahl mit Ergebnis, kein „Ausgangsstand … fehlt“'); await g.escape();
      await g.sichern(); // wie am Telefon: Die App wird vor der Abwesenheit versteckt
    }
  },
};
