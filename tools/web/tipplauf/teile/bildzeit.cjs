// Bildzeit, allein und zuletzt. Software-Grafik: nur mit anderen Läufen auf demselben Rechner vergleichbar.
'use strict';
const os = require('os');
const messen = (g) => g.p.evaluate(() => new Promise((ok) => {
  const t = []; const f = (z) => { t.push(z); if (t.length < 91) requestAnimationFrame(f); else {
    const d = t.slice(1).map((x, i) => x - t[i]).sort((a, b) => a - b);
    ok(`${(d.reduce((a, b) => a + b) / d.length).toFixed(0)} / ${d[Math.floor(d.length * 0.95)].toFixed(0)} / ${d[d.length - 1].toFixed(0)} ms`); } };
  requestAnimationFrame(f);
}));
module.exports = {
  phase: 3, frist: 300,
  async lauf(k) {
    for (const faktor of [3, 1]) {
      const g = await k.geraet({ faktor, tag: `f${faktor}` });
      await g.legen(k.welt('jung')); await g.karte(); await g.w(3000);
      const zeile = async (was) => k.wert(`Faktor ${faktor}, ${was} (Mittel / 95 % / Maximum)`, `${await messen(g)}, Last ${os.loadavg()[0].toFixed(1)}`);
      await zeile('junge Welt');
      await g.tipp(195, g.u(36), 2000); await zeile('Kontor offen'); await g.escape();
      await g.plus(48 * 3600e3); await g.neuLaden(); await g.rueckkehr(120000); await g.weiter(); await g.karte(); await g.w(3000);
      await zeile('nach 48 h');
      const lauf = zeile('Karte ziehen, nach 48 h'); for (let i = 0; i < 2; i++) { await g.zieh(195, 420, -120); await g.zieh(195, 300, 120); } await lauf;
      await g.aus();
    }
  },
};
