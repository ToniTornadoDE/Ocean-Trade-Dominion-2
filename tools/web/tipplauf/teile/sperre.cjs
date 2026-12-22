// Sperre über der Karte: Welt in einem zweiten Fenster offen (zwei Größen), und Speicher bestätigt nicht.
'use strict';
module.exports = {
  phase: 1, frist: 240,
  async lauf(k) {
    const pruefen = async (g, was) => {
      await k.ansehen(g, 'sperre', `${was}: Titel, Satz, „Neu laden“, „Exportieren“`);
      k.ist(`${was}: Leiste nimmt keinen Tipp`, await g.gesperrt());
      await g.tipp(g.W / 2, g.u(40), 2000); await k.ansehen(g, 'export', `${was}: Export über der Sperre`);
      await g.escape(1); k.ist(`${was}: Escape führt zur Sperre zurück`, await g.gesperrt());
      const geladen = g.p.waitForNavigation({ timeout: 10000 }).then(() => true, () => false);
      await g.tipp(g.W / 2, g.u(104), 100);
      k.ist(`${was}: „Neu laden“ lädt neu`, await geladen);
      await g.gestartet(); await g.karte(60000);
      k.ist(`${was}: danach geht die Welt weiter`, (await g.sichern()).name === 'Nord');
    };
    for (const [tag, W, H, oben, unten, faktor] of [['844', 390, 844, 47, 34, 3], ['568', 375, 568, 20, 0, 2]]) {
      const g = await k.geraet({ tag, W, H, oben, unten, faktor });
      await g.legen(k.welt('jung')); await g.karte();
      const zwei = await g.seite(); await zwei.goto(k.url); await g.w(9000);
      await g.zeig(true); await g.w(1000); await g.zeig(false);
      await g.bis('Sperre „Woanders geöffnet“', () => g.gesperrt(), 15000); await zwei.close();
      await pruefen(g, `Zweites Fenster ${W} × ${H}`);
      await g.aus();
    }
    const h = await k.geraet({ tag: 'haengt', faktor: 2 });
    await h.ctx.addInitScript(() => { // hält die Bestätigung des Journals zurück, sobald __halten gesetzt ist
      const d = Object.getOwnPropertyDescriptor(IDBTransaction.prototype, 'oncomplete');
      Object.defineProperty(IDBTransaction.prototype, 'oncomplete', { configurable: true, get() { return d.get.call(this); },
        set(f) { const n = [...this.objectStoreNames].join(); d.set.call(this, this.mode !== 'readwrite' ? f : (e) => setTimeout(() => f.call(this, e), n === 'journal' && window.__halten ? 20000 : 0)); } });
    });
    await h.legen(k.welt('jung')); await h.karte();
    await h.p.evaluate(() => { window.__halten = true; });
    await h.kontor('grundsaetze'); await h.tipp(195, h.u(200), 900); await h.tipp(195, h.u(40), 1000);
    await h.bis('Sperre „Sichern hängt“', () => h.gesperrt(), 20000);
    await pruefen(h, 'Sichern hängt');
  },
};
