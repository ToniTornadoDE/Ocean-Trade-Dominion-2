// Spike-Brücke für den Abbruchtest am iPhone (Spielstand-Story 001, ADR-0002).
// Nur für den Testbau unter tests/web/; wird nicht ins Spiel übernommen.
// Eigene IndexedDB "linienwerk_rollback_spike", nicht Godots /userfs.
// GDScript lädt dieses Skript aus res:// und wertet es einmal mit eval aus.
(function () {
  if (window.RB) return;
  const DB_NAME = "linienwerk_rollback_spike";
  const S = {
    bereit: false, fehler: "", durability: "", zaehler: null, zaehlerFertig: false,
    abgelegt: false, gelesen: false, neuBlock: null, fallAFertig: false, fallAAbbruch: false, fallAFehler: "", waechterVorher: null, platzA: null, waechter: null, ok: {}, datei: {}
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
    // Fall A, Vorbereitung: merkt den neuen Block (rund 1 MB, Base64) für alle Versuche.
    setzeNeuenBlock: function (b64) { S.neuBlock = bytesAusBase64(b64); },
    // Fall A, ein Versuch (ADR-0002, Testskizze): eine Transaktion auf "plaetze" schreibt den
    // Wächter (2) und den neuen Block in mehreren put-Aufrufen (Wächter, Platz A, Platz A als
    // Kopie) und ruft vor dem Ende tx.abort(). S.fallAAbbruch wird nur bei onabort wahr;
    // kommt oncomplete, ist der Abbruch gescheitert und S.fallAFehler sagt es.
    fallAVersuch: function () {
      S.fallAFertig = false; S.fallAAbbruch = false; S.fallAFehler = "";
      const t = tx(["plaetze"], "readwrite");
      const st = t.objectStore("plaetze");
      t.onabort = function () { S.fallAAbbruch = true; S.fallAFertig = true; };
      t.oncomplete = function () { S.fallAFehler = "Transaktion wurde trotz abort() bestätigt"; S.fallAFertig = true; };
      try {
        const r1 = st.put(2, "waechter");
        const r2 = st.put(S.neuBlock.buffer.slice(0), "A");
        const r3 = st.put(S.neuBlock.buffer.slice(0), "A");
        [r1, r2, r3].forEach(function (r) { r.onerror = function (e) { e.preventDefault(); }; });
        t.abort();
      } catch (e) { S.fallAFehler = "Fall A: " + e; S.fallAFertig = true; }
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
