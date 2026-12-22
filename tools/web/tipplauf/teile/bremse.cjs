// Rückkehr nach 48 h bei 6-fach gebremster CPU und Faktor 3. Läuft allein, weil fremde Last die Bilder verlängert.
'use strict';
module.exports = {
  phase: 2, frist: 420,
  async lauf(k) {
    const g = await k.geraet({ faktor: 3 });
    await g.legen(k.welt('jung'), 48 * 3600e3, false);
    await g.p.cdp.send('Emulation.setCPUThrottlingRate', { rate: 6 });
    await g.oeffnen(); await g.w(25000); await k.ansehen(g, '25s', 'nach 25 s: Nachholen läuft, keine Sperre');
    k.ist('Keine Sperre nach 25 s', !(await g.gesperrt()));
    k.wert('Nachholen von 48 h', `${25 + await g.rueckkehr(330000)} s`);
    await k.ansehen(g, 'blatt', 'Rückkehr-Blatt');
    await g.p.cdp.send('Emulation.setCPUThrottlingRate', { rate: 1 }); await g.weiter(); await g.karte();
    const l = await g.sichern(); const h = Math.round((l.spielzeit - l.gruendung) / 3600);
    k.ist('Spielzeit nachgeholt', h >= 48, `${h} h`);
  },
};
