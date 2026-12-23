'use strict';
// „Was ist neu“ (einstieg/022): einmal nach einem Update, erst nach der Rückkehr, danach nur aus dem Kontor.
const { FARBE, STUNDE } = require('../hilfe.cjs');
const gemerkt = (g) => g.p.evaluate(() => JSON.parse(localStorage.getItem('otd.geraet.v1') || '{}').neu_gesehen || '');
/** Sheet mit hellem „Weiter“ über die ganze Breite, dessen Mitte `rand_unten` + 24 dp über der Safe Area liegt. */
const steht = async (g) => { const [a, b] = await g.farben([[3, g.u(40)], [60, g.u(40)]]); return a === FARBE.sheet && b === FARBE.blatt; };

module.exports = { phase: 1, frist: 420, async lauf(k) {
  for (const [tag, W, H, oben, unten, einstellung] of [['390', 390, 844, 47, 34, { v: 1 }], ['320', 320, 568, 20, 0, { v: 1, neu_gesehen: '0.0.1' }],
    ['320-200', 320, 568, 20, 0, { v: 1, textgroesse: 200 }]]) {
    const g = await k.geraet({ tag, W, H, oben, unten, einstellung, faktor: 2 });
    await g.legen(k.welt('jung'));
    await g.bis('Was ist neu', () => steht(g), 40000); await g.w(1500);
    k.ist(`${tag}: Version ist beim Öffnen gemerkt`, /^\d+\.\d+\.\d+$/.test(await gemerkt(g)) && (await gemerkt(g)) !== '0.0.1', await gemerkt(g));
    await k.ansehen(g, 'oben', `Was ist neu ${tag}: Titel, Version, „Weiter“ ganz im Bild`);
    for (let i = 0; i < (tag === '320-200' ? 12 : 3); i++) await g.zieh(W / 2, g.u(110), -220);
    await k.ansehen(g, 'unten', `Was ist neu ${tag}: letzter Punkt lesbar`);
    await g.tipp(W / 2, g.u(40), 1500);
    k.ist(`${tag}: „Weiter“ führt zur Karte`, await g.leisteDa());
    await g.neuLaden(); await g.karte(); await g.w(4000);
    k.ist(`${tag}: nach dem Neuladen kommt es nicht wieder`, await g.leisteDa());
    await g.tipp(W / 2, g.u(36), 1200); await g.zieh(W / 2, g.u(70), -400);
    await k.ansehen(g, 'kontor', `Kontor ${tag}: „Was ist neu“ mit Version über „Spielstand“`);
    if (tag !== '320-200') {
      await g.tipp(W / 2, g.u(95), 1500);
      await k.ansehen(g, 'aus-kontor', `Aus dem Kontor ${tag}: mit „‹ Zurück“, ohne „Weiter“`);
    }
    await g.aus();
  }
  const r = await k.geraet({ tag: 'rueckkehr', einstellung: { v: 1 }, faktor: 2 });
  await r.legen(k.welt('jung'), 48 * STUNDE); await r.rueckkehr();
  k.ist('Während der Rückkehr ist nichts gemerkt', (await gemerkt(r)) === '');
  await k.ansehen(r, 'blatt', 'Rückkehr-Blatt steht zuerst');
  await r.tipp(195, r.H - 66, 1800);
  // Danach öffnen oft Bogen und Brennpunktliste; „Was ist neu“ folgt erst, wenn sie zu sind.
  for (let i = 0; i < 6 && (await gemerkt(r)) === ''; i++) { await r.bild(`folge-${i}`); await r.escape(1); await r.w(1500); }
  k.ist('Nach der Folge steht Was ist neu', (await gemerkt(r)) !== '' && await steht(r));
  await k.ansehen(r, 'danach', 'Was ist neu nach der Rückkehr');
  await r.aus();
} };
