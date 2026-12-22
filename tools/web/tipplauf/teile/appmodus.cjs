// App und Tab im ersten Start: „Probe im Browser“ nur im Tab.
'use strict';
module.exports = {
  phase: 1, frist: 150,
  async lauf(k) {
    for (const app of [true, false]) {
      const g = await k.geraet({ app, tag: app ? 'app' : 'tab', faktor: 3 });
      await g.gruenden();
      // Die Pille „Probe im Browser“ hat bei y 69 den Grund des Sheets; ohne sie steht dort Wasser oder Land der Karte.
      const zeile = await g.farben(Array.from({ length: 60 }, (_, i) => [130 + 2 * i, 54]));
      const pille = zeile.every((f) => f === zeile[0]);
      const [mitte] = await g.farben([[165, 40]]);
      k.wert(app ? 'App' : 'Tab', `Zeile 54: ${[...new Set(zeile)]}, Grund ${mitte}, gleichfarbig ${pille}`);
      await k.ansehen(g, 'karte', app ? 'App: kein „Probe im Browser“' : 'Tab: „Probe im Browser“ steht');
      await g.neuLaden(); await g.karte(); await k.ansehen(g, 'neu-geladen', app ? 'App: nach dem Neuladen kein Band' : 'Tab: Band steht wieder');
      await g.aus();
    }
  },
};
