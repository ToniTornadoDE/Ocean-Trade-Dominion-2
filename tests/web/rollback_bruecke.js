// Spike-Brücke für den Abbruchtest am iPhone (Spielstand-Story 001, ADR-0002).
// Nur für den Testbau unter tests/web/; wird nicht ins Spiel übernommen.
// Eigene IndexedDB "linienwerk_rollback_spike", nicht Godots /userfs.
// GDScript lädt dieses Skript aus res:// und wertet es einmal mit eval aus.
(function () {
  if (window.RB) return;
  const DB_NAME = "linienwerk_rollback_spike";
  const S = {
    bereit: false, fehler: "", durability: "", zaehler: null, zaehlerFertig: false,
    abgelegt: false, gelesen: false, platzA: null, waechter: null, ok: {}, datei: {}
  };

  function bytesAusBase64(b64) {
    const s = atob(b64);
    const u = new Uint8Array(s.length);
    for (let i = 0; i < s.length; i++) u[i] = s.charCodeAt(i);
    return u;
  }

  function tx(stores, modus) {
    let t;
    try { t = S.db.transaction(stores, modus, { durability: "strict" }); }
    catch (e) { t = S.db.transaction(stores, modus); }
    S.durability = String(t.durability);
    return t;
  }

  const r = indexedDB.open(DB_NAME, 1);
  r.onupgradeneeded = function () {
    r.result.createObjectStore("klein");
    r.result.createObjectStore("plaetze");
  };
  r.onerror = function () { S.fehler = "IndexedDB: " + r.error; };
  r.onsuccess = function () { S.db = r.result; S.bereit = true; };

  window.RB = {
    S: S,
    // Erhöht den Lauf-Zähler in der eigenen Datenbank; S.zaehler gilt erst nach oncomplete.
    zaehlerErhoehen: function () {
      S.zaehlerFertig = false;
      const t = tx(["klein"], "readwrite");
      const st = t.objectStore("klein");
      const g = st.get("zaehler");
      g.onsuccess = function () {
        const neu = (typeof g.result === "number" ? g.result : 0) + 1;
        st.put(neu, "zaehler");
        t.oncomplete = function () { S.zaehler = neu; S.zaehlerFertig = true; };
      };
      t.onerror = t.onabort = function () { S.fehler = "Zähler: " + (t.error || "abgebrochen"); S.zaehlerFertig = true; };
    },
    // Legt den alten Block (Base64, damit kein PackedByteArray-Weg nötig ist) in Platz A
    // und setzt den Wächter auf 1. Eine Transaktion, bestätigt bei oncomplete.
    legeAltenBlockAb: function (b64) {
      S.abgelegt = false;
      const u = bytesAusBase64(b64);
      const t = tx(["plaetze"], "readwrite");
      const st = t.objectStore("plaetze");
      st.put(u.buffer, "A");
      st.put(1, "waechter");
      t.oncomplete = function () { S.abgelegt = true; };
      t.onerror = t.onabort = function () { S.fehler = "Ablegen: " + (t.error || "abgebrochen"); S.abgelegt = true; };
    },
    // Liest Platz A und den Wächter in einer neuen Transaktion zurück.
    lesePlatzA: function () {
      S.gelesen = false;
      const t = tx(["plaetze"], "readonly");
      const st = t.objectStore("plaetze");
      const a = st.get("A");
      const w = st.get("waechter");
      t.oncomplete = function () { S.platzA = a.result || null; S.waechter = (w.result === undefined) ? null : w.result; S.gelesen = true; };
      t.onerror = t.onabort = function () { S.fehler = "Lesen: " + (t.error || "abgebrochen"); S.gelesen = true; };
    },
    // Schickt eine Protokollzeile an den Server; S.ok[k] und S.datei[k] melden das Ergebnis.
    post: function (zeile, k) {
      S.ok[k] = undefined;
      fetch("/protokoll", { method: "POST", body: JSON.stringify(zeile) })
        .then(function (x) { S.ok[k] = x.ok; return x.ok ? x.json() : null; })
        .then(function (j) { S.datei[k] = j && j.datei ? j.datei : ""; })
        .catch(function () { S.ok[k] = false; });
    },
    umgebung: function () {
      return JSON.stringify({
        user_agent: navigator.userAgent,
        suche: location.search,
        sicherer_kontext: window.isSecureContext,
        durability: S.durability
      });
    }
  };
})();
