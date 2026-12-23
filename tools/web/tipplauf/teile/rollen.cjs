// Eine Liste rollt so weit wie der Finger: Kontor bei 375 × 568 und 390 × 844, Faktor 1, 2 und 3. Gemessen an der Lage der Lücken zwischen
// den Einträgen (je 52 dp) bei gehaltenem Finger; der Hinweis „scrollt · N weitere“ am unteren Rand rollt nicht mit und bleibt außen vor.
'use strict';
const WEG = 48;
module.exports = {
  phase: 1, frist: 300,
  async lauf(k) {
    const bilder = [{ W: 375, H: 568, oben: 20, unten: 0 }, { W: 390, H: 844, oben: 47, unten: 34 }];
    for (const [bild, faktor] of bilder.flatMap((b) => [1, 2, 3].map((f) => [b, f]))) {
      const wo = `${bild.W} × ${bild.H}, Faktor ${faktor}`;
      const g = await k.geraet({ tag: `${bild.W}-f${faktor}`, ...bild, faktor });
      await g.legen(k.welt('jung')); await g.karte(); await g.tipp(187, g.u(36), 1500);
      const spalte = async () => { const p = []; for (let y = g.u(176); y < g.u(36); y++) p.push([30, y]); return (await g.farben(p)).map((f) => f === '#184C58'); };
      const vorher = await spalte();
      const y = g.u(50); await g.te('touchStart', 187, y); await g.w(200);
      // Schritte über 8 dp (`zug_ab`), sonst zählt die Liste den Weg bis zur Schwelle nicht mit.
      for (let i = 1; i <= 4; i++) { await g.te('touchMove', 187, y - (WEG * i) / 4); await g.w(90); }
      await g.w(800); const nachher = await spalte(); await g.bild('gehalten'); await g.te('touchEnd');
      // Gleiches Muster aus Eintrag und Lücke: die erste Verschiebung ohne Abweichung ist der Rollweg.
      const fehler = (d) => { let n = 0; for (let i = 0; i + d < vorher.length; i++) if (vorher[i + d] !== nachher[i]) n++; return n; };
      k.wert(`${wo}: Kanten der Lücken vorher und nachher`, `${kanten(vorher)} / ${kanten(nachher)}`);
      k.ist(`${wo}: Liste rollt ${WEG} dp wie der Finger`, [WEG - 1, WEG, WEG + 1].some((d) => fehler(d) <= 3), `Abweichungen ${fehler(WEG)}`);
      await g.aus();
    }
  },
};
function kanten(s) { return s.map((f, i) => (i && f !== s[i - 1] ? i : 0)).filter(Boolean).join(','); }
