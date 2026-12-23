'use strict';
// Takt-Feld im Linien-Panel (entscheidung/037) und „Ohne eigenen Nachweis“ (entscheidung/036). Bei 390 × 844 öffnet ein Tipp
// auf die Linie Hamburg – Rotterdam das Panel, bei 320 × 568 der Eintrag im Hafen-Panel von Hamburg.
module.exports = { phase: 1, frist: 420, async lauf(k) {
  for (const [W, H, oben, unten] of [[390, 844, 47, 34], [320, 568, 20, 0]]) {
    const g = await k.geraet({ tag: `${W}`, W, H, oben, unten, faktor: 3 });
    const kontorGrundsaetze = async () => {
      await g.tipp(W / 2, g.u(36), 1200);
      if (W === 390) { await g.tipp(W / 2, g.u(74), 1500); return; }
      await g.zieh(W / 2, g.u(40), -400); await g.zieh(W / 2, g.u(150), 109, 700); await g.bild('kontor'); await g.tipp(W / 2, g.u(138), 1500);
    };
    await g.legen(k.welt('jung')); await g.karte();
    if (W === 390) await g.tipp(186, 175, 1800);
    else { await g.tipp(158, 99, 1800); await g.tipp(W / 2, g.u(45), 1800); }
    await k.ansehen(g, 'panel', 'Linien-Panel mit vier Takt-Stufen, eine davon „gilt“');
    await g.tipp(W * 0.62, g.u(W === 390 ? 250 : 290), 1500); await k.ansehen(g, 'gewaehlt', '8 h gewählt, Prognose-Zeile, „Takt setzen“ frei');
    await g.tipp(W / 2, g.u(40), 2500); await k.ansehen(g, 'gesetzt', '„Maßnahme gesetzt“, 8 h trägt „gilt“');
    await g.tipp(40, g.u(156), 900); await g.tipp(W / 2, g.u(40), 2500); await g.bild('schiffszahl'); await g.zurKarte();
    await kontorGrundsaetze(); await g.bild('grundsaetze-ohne-hinweis');
    await g.tipp(W / 2, g.u(200), 900); await g.tipp(W / 2, g.u(40), 2500);
    await k.ansehen(g, 'hinweis', 'Grundsätze nach drei Maßnahmen');
    // Der Satz ist die unterste Lesezeile des Kopfs und kann weggerollt sein.
    for (let i = 0; i < 4; i++) await g.zieh(W / 2, W === 390 ? 385 : 168, W === 390 ? -80 : -40);
    await k.ansehen(g, 'hinweis-gerollt', 'Kopf ans Ende gerollt: „Ohne eigenen Nachweis …“'); await g.zurKarte();
    const l = await g.sichern(); k.wert(`${W}: Linien`, JSON.stringify(l.linien));
    await g.aus();
  }
} };
