'use strict';
// Link „Spielstand importieren“ auf dem Gründungsblatt (entscheidung/038): Abbrechen, dann ein Stand aus einer anderen Welt.
module.exports = { phase: 1, frist: 300, async lauf(k) {
  const BLATT = '#ECE4D4';
  const q = await k.geraet({ tag: 'quelle' });
  await q.legen(k.welt('jung')); await q.karte();
  await q.spielstand('export'); await q.tipp(195, q.u(50), 1500);
  const text = await q.p.evaluate(() => navigator.clipboard.readText());
  k.ist('Text exportiert', text.length > 5000, `${text.length} Zeichen`);
  await q.aus();
  for (const [W, H, oben, unten] of [[390, 844, 47, 34], [320, 568, 20, 0]]) {
    const g = await k.geraet({ tag: `${W}`, W, H, oben, unten, app: true, faktor: 3 });
    await g.oeffnen();
    const blatt = async () => (await g.farbe(3, g.u(40))) === BLATT;
    await g.bis('Gründungsblatt', blatt, 40000); await g.w(1000);
    await k.ansehen(g, 'blatt', 'Link „Spielstand importieren“ unter „Reederei gründen“');
    await g.tipp(W / 2, g.u(22), 1500); await k.ansehen(g, 'import', 'Import-Sheet statt des Blatts');
    k.ist(`${W}: Der Link öffnet das Import-Sheet`, await g.sheetOffen());
    await g.escape(1); await g.bild('zurueck');
    k.ist(`${W}: Abbrechen führt zum Blatt`, await blatt());
    if (W === 390) {
      await g.tipp(W / 2, g.u(22), 1500); await g.tipp(195, g.u(48), 1500); await g.tipp(195, g.u(190), 800);
      await g.p.evaluate((t) => navigator.clipboard.writeText(t), text);
      await g.p.keyboard.press('Control+V'); await g.w(1500); await g.bild('text'); await g.rechts(4000); await g.bild('danach');
      // Ist die Welt älter als ein paar Minuten, läuft erst der Zeitraffer; danach steht das Rückkehr-Blatt.
      await g.bis('Karte oder Rückkehr-Blatt', async () => (await g.leisteDa()) || (await g.rueckkehrBlatt()), 60000);
      if (await g.rueckkehrBlatt()) await g.weiter();
      await g.karte(60000); await k.ansehen(g, 'karte', 'Karte der importierten Welt');
      k.ist('Die Welt ist importiert', (await g.sichern()).name === 'Nord');
    }
    await g.aus();
  }
} };
