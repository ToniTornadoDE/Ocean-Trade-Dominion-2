// Legt die Welt an, die andere Teile zurücklegen: jung (nur gegründet).
'use strict';
module.exports = {
  phase: 0, frist: 180,
  async lauf(k) {
    const g = await k.geraet({ faktor: 1 });
    await g.gruenden();
    const l = await g.sichern();
    k.ist('Gegründet, Name im Platz', l.name === 'Nord', l.name);
    k.ist('Eine erste Linie', l.linien.length === 1, JSON.stringify(l.linien));
    k.wert('Startlage', JSON.stringify(l));
    k.weltAblegen('jung', await g.abbild());
  },
};
