// Grundsatz „Am Kai“ nacheinander auf alle drei Werte stellen; jeder gilt auch nach dem Neuladen.
'use strict';
// Der Platz führt nur Grundsätze, die vom Anfangswert abweichen.
const gilt = (l) => (l.grundsaetze ? l.grundsaetze[0] : 'zuerst_da');
module.exports = {
  phase: 1, frist: 240,
  async lauf(k) {
    const g = await k.geraet({ faktor: 3 });
    await g.legen(k.welt('jung')); await g.karte();
    k.ist('Anfangs kein eigener Grundsatz (es gilt „Wer zuerst kommt“)', !(await g.sichern()).grundsaetze);
    for (const [name, wert, y] of [['Dichter Takt zuerst', 'dichter_takt', 200], ['Wenig Arbeit zuerst', 'wenig_arbeit', 114], ['Wer zuerst kommt', 'zuerst_da', 286]]) {
      await g.kontor('grundsaetze'); await g.tipp(195, g.u(y), 900); await g.bild(`wahl-${wert}`);
      await g.tipp(195, g.u(40), 2500); await k.ansehen(g, `gesetzt-${wert}`, `„${name}“ trägt „gilt jetzt“`); await g.escape();
      const l = await g.sichern(); k.ist(`„${name}“ gilt`, gilt(l) === wert, JSON.stringify(l.grundsaetze));
      await g.neuLaden(); await g.karte(60000);
      const n = await g.sichern(); k.ist(`„${name}“ gilt nach dem Neuladen`, gilt(n) === wert, JSON.stringify(n.grundsaetze));
    }
  },
};
