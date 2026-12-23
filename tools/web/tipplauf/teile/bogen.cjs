'use strict';
// Abrechnungsbogen nach der Rückkehr (entscheidung/034) und „‹ Zurück“ auf Ebene 2 (entscheidung/035).
const BOGEN = '#ECE4D4';
module.exports = { phase: 1, frist: 420, async lauf(k) {
  for (const [W, H, oben, unten] of [[390, 844, 47, 34], [320, 568, 20, 0]]) {
    const g = await k.geraet({ tag: `${W}`, W, H, oben, unten, faktor: 2 });
    await g.legen(k.welt('jung')); await g.karte();
    // Der Bogen hat keinen Griff: Sein Kopf beginnt, wo am linken Rand die Kennung in Hausfarbe über dem Bogen endet.
    const bogenOben = async () => {
      const f = await g.farben([...Array(H - 40).keys()].map((y) => [3, y])); const unten = f.indexOf(BOGEN);
      if (unten < 1) return -1;
      let y = unten - 1; while (y > 0 && f[y - 1] === f[unten - 2]) y--;
      return y;
    };
    // „‹ Zurück“ steht links in der Titelzeile, direkt unter dem Griff, beim Bogen in dessen Kopf.
    const zurueck = async () => { const y = await g.griff(); await g.tipp(45, y < 0 ? await bogenOben() + 22 : y + 30, 1200); };
    // Das Kontor beginnt immer an derselben Oberkante, die Ebenen darüber an einer anderen. Einträge ab dieser Kante,
    // weil die Lagen in `kontor()` nur für 390 × 844 gelten.
    await g.tipp(W / 2, g.u(36), 1200); const kontor = await g.griff(); await g.zurKarte();
    for (const [e, ab] of [['investieren', 236], ['abrechnung', 116]]) {
      await g.tipp(W / 2, g.u(36), 1200); await g.tipp(W / 2, kontor + ab, 1500);
      await k.ansehen(g, `ebene2-${e}`, `„‹ Zurück“ und Titel über ${e}`);
      const y = e === 'abrechnung' ? await bogenOben() : await g.griff();
      k.ist(`${W}: ${e} steht über dem Kontor`, y > 0 && Math.abs(y - kontor) > 4, y);
      await zurueck(); await g.bild(`nach-zurueck-${e}`);
      k.ist(`${W}: Zurück aus ${e} führt zum Kontor`, Math.abs(await g.griff() - kontor) <= 1 && !(await g.leisteDa()));
      await g.zurKarte();
    }
    await g.sichern();
    await g.plus(24 * 3600e3); await g.neuLaden(); await g.rueckkehr(120000);
    await g.tipp(W / 2, H - 66, 4000); await k.ansehen(g, 'bogen', 'Bogen öffnet von selbst, mit Saldo und „Weiter“');
    k.ist(`${W}: Nach der Rückkehr steht der Bogen`, (await g.farbe(3, g.u(6))) === BOGEN);
    const y = await bogenOben(); const frei = y - oben;
    k.ist(`${W}: Über dem Bogen bleiben 160 dp Karte unter dem Rand der Karte`, [24, 44].some((r) => Math.abs(frei - r - 160) <= 1), y);
    await g.tipp(W / 2, g.u(40), 1500); await g.bild('nach-weiter');
    k.ist(`${W}: „Weiter“ schließt den Bogen`, (await g.farbe(3, g.u(6))) !== BOGEN);
    await g.aus();
  }
} };
