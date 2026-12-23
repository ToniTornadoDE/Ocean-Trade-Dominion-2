'use strict';
// Systemgeste Zurück im Spiel: Ebene 2, Ebene 1 und Ruhe (entscheidung/019, AC-30) und im Bogen der Folge mit offenen
// Brennpunkten, wo sie wie „Weiter“ wirkt (entscheidung/010, AC-47). `history.back()` steht für die Geste.
const BOGEN = '#ECE4D4';
const SHEET = '#184C58';
module.exports = { phase: 1, frist: 240, async lauf(k) {
  const g = await k.geraet({ faktor: 2 });
  await g.legen(k.welt('jung')); await g.karte();
  // Eine Marke im Fenster übersteht kein Neuladen, die Adresse kein Verlassen.
  const merken = () => g.p.evaluate(() => { window.__marke = 'steht'; });
  const zurueck = async () => { await g.p.evaluate(() => history.back()); await g.w(1800); };
  const adresse = g.p.url();
  const steht = async () => g.p.url() === adresse && (await g.p.evaluate(() => window.__marke)) === 'steht';
  await merken();

  await g.tipp(195, g.u(36), 1200); const kontor = await g.griff();
  await g.tipp(195, g.u(107), 1500); await g.bild('1-ebene2');
  k.ist('AC-30: Investieren steht als Ebene 2', Math.abs(await g.griff() - kontor) > 4);
  await zurueck(); await g.bild('2-nach-zurueck');
  k.ist('AC-30: Ebene 2, Zurück führt zum Kontor', Math.abs(await g.griff() - kontor) <= 1 && !(await g.leisteDa()));
  k.ist('AC-30: Ebene 2, Seite steht', await steht());
  await zurueck(); await g.bild('3-geschlossen');
  k.ist('AC-30: Ebene 1, Zurück schließt', await g.leisteDa());
  k.ist('AC-30: Ebene 1, Seite steht', await steht());
  await zurueck(); await g.bild('4-ruhe');
  k.ist('AC-30: Ruhe, nichts öffnet', await g.leisteDa());
  k.ist('AC-30: Ruhe, Seite steht', await steht());

  await g.sichern(); await g.plus(49 * 3600e3); await g.neuLaden(); await g.rueckkehr(120000); await merken();
  await g.tipp(195, g.H - 66, 4000); await g.bild('5-bogen');
  k.ist('AC-47: Bogen der Folge steht', (await g.farbe(3, g.u(6))) === BOGEN);
  await zurueck(); await k.ansehen(g, '6-liste', 'Brennpunktliste mit zwei Einträgen');
  k.ist('AC-47: Ein Sheet statt des Bogens', (await g.farbe(3, g.u(6))) === SHEET && !(await g.leisteDa()));
  k.ist('AC-47: Seite steht', await steht());
  await g.aus();
} };
