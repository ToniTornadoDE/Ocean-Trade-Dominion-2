'use strict';
// Zeitzeile oben (entscheidung/033): in der App ohne Band, in der Nahsicht, über dem Kontor und im Tab mit Band.
const GRUND = '#082C38';

module.exports = { phase: 1, frist: 240, async lauf(k) {
  for (const [W, H, oben, unten] of [[390, 844, 47, 34], [320, 568, 20, 0]]) {
    const g = await k.geraet({ tag: `${W}`, W, H, oben, unten, faktor: 2 });
    await g.legen(k.welt('jung')); await g.karte(); await k.ansehen(g, 'karte', `Zeitzeile ${W} × ${H}`);
    k.ist(`Grund der Zeile deckt Safe Area und Rand (${W})`, (await g.farben([[3, 2], [3, oben + 12], [W - 3, oben + 21]])).every((f) => f === GRUND));
    await g.tipp(W - 60, g.u(36), 1500); await g.bild('nah');
    await g.tipp(W - 60, g.u(36), 1500);
    await g.tipp(W / 2, g.u(36), 1500); await g.bild('kontor');
    // 40 Minuten später fährt das Schiff: Die Zeile muss den Zielhafen nennen.
    await g.sichern(); await g.plus(40 * 60e3); await g.neuLaden(); await g.w(9000); await g.zurKarte();
    await k.ansehen(g, 'ankunft', 'Ankunft mit Hafenname, z. B. „Küstenfrachter in Rotterdam um 04:00“');
    await g.aus();
  }
  const t = await k.geraet({ tag: 'tab', app: false, faktor: 2 });
  await t.legen(k.welt('jung')); await t.karte(); await k.ansehen(t, 'band', 'Band statt Zeitzeile');
  k.ist('Mit Band steht keine Zeile', (await t.farbe(3, 2)) !== GRUND);
  await t.aus();
} };
