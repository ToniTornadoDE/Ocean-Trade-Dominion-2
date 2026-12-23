'use strict';
const path = require('path');
// Ein fahrendes Schiff rückt auf der Karte weiter (Schiffe AC-46, Karte Regel 9): dieselbe Reise bei drei Uhrzeiten.
// Die Uhr geht in Schritten unter 1800 s vor, sonst beginnt ein Lauf des Zeitraffers.
module.exports = { phase: 1, frist: 240, async lauf(k) {
  const g = await k.geraet({ tag: 'app', faktor: 3 });
  // Ausschnitt um Hamburg und Rotterdam in voller Auflösung: Rumpf und Heckwelle sind sonst nur wenige Punkte groß.
  const nah = (name) => g.p.screenshot({ path: path.join(k.aus, `fahrt-app-nah-${name}.png`), clip: { x: 140, y: 120, width: 130, height: 110 } });
  await g.gruenden(); await g.karte();
  await k.ansehen(g, 'start', 'Schiff liegt bei Hamburg, Bug nach Rotterdam'); await nah('start');
  for (const [name, schritte] of [['nach-67-min', 4], ['nach-133-min', 4]]) {
    for (let i = 0; i < schritte; i++) { await g.plus(1000 * 1000, true); await g.w(1500); }
    await g.w(1000);
    await k.ansehen(g, name, 'Dasselbe Schiff ist auf der Linie weitergerückt, Heckwelle hinter dem Heck'); await nah(name);
  }
  await g.aus();
} };
