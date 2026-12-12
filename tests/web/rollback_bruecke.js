// Spike-Brücke für den Abbruchtest am iPhone (Spielstand-Story 001, ADR-0002).
// Nur für den Testbau unter tests/web/; wird nicht ins Spiel übernommen.
// Eigene IndexedDB "linienwerk_rollback_spike", nicht Godots /userfs.
// GDScript lädt dieses Skript aus res:// und wertet es einmal mit eval aus.
(function () {
  if (window.RB) return;
  const DB_NAME = "linienwerk_rollback_spike";
  const S = {
    bereit: false, fehler: "", durability: "", zaehler: null, zaehlerFertig: false,
    abgelegt: false, gelesen: false, neuBlock: null, fallAFertig: false, fallAAbbruch: false, fallAFehler: "", waechterVorher: null, marker: null, markerGelesen: false, markerGeschrieben: false, fallBFertig: false, fallBAbbruch: false, fallBFehler: "", t2Fertig: false, t2Dauer: -1, platzA: null, waechter: null, ok: {}, datei: {}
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
    // Fall B, Marke (JSON-Text) im Store "klein": sagt nach dem Neustart, welcher Versuch lief
    // und ob die Seite das Schreiben noch bestätigt hat. S.marker bleibt null, wenn keine da ist.
    leseMarker: function () {
      S.markerGelesen = false;
      const t = tx(["klein"], "readonly");
      const g = t.objectStore("klein").get("fallB");
      t.oncomplete = function () { S.marker = (typeof g.result === "string") ? g.result : null; S.markerGelesen = true; };
      t.onerror = t.onabort = function () { S.fehler = "Marke lesen: " + (t.error || "abgebrochen"); S.markerGelesen = true; };
    },
    schreibeMarker: function (json) {
      S.markerGeschrieben = false;
      const t = tx(["klein"], "readwrite");
      t.objectStore("klein").put(json, "fallB");
      t.oncomplete = function () { S.markerGeschrieben = true; };
      t.onerror = t.onabort = function () { S.fehler = "Marke schreiben: " + (t.error || "abgebrochen"); S.markerGeschrieben = true; };
    },
    // Setzt die Marke auf "fertig", wenn die Seite das Schreiben bestätigt hat (nur dann,
    // sonst gilt der Versuch nach dem Neustart als unterbrochen).
    markeFertig: function () {
      const t = tx(["klein"], "readwrite");
      const st = t.objectStore("klein");
      const g = st.get("fallB");
      g.onsuccess = function () {
        if (typeof g.result !== "string") return;
        const m = JSON.parse(g.result);
        m.zustand = "fertig";
        st.put(JSON.stringify(m), "fallB");
      };
    },
    // Fall B, ein Versuch: eine Transaktion auf "plaetze" schreibt den Wächter (2) und den neuen
    // Block (rund 5 MB, aus setzeNeuenBlock) zweimal, hält sich dann mit billigen Lesezugriffen
    // für `halten` ms offen (Zeit zum Wegwischen) und endet danach regulär. Wird die Seite vorher
    // beendet, muss WebKit zurückrollen. `ersatz`: lädt die Seite nach 300 ms neu (Chromium-Ersatz
    // für das Wegwischen, beweist nichts über WebKit).
    fallBStart: function (halten, ersatz) {
      S.fallBFertig = false; S.fallBAbbruch = false; S.fallBFehler = "";
      const t = tx(["plaetze"], "readwrite");
      const st = t.objectStore("plaetze");
      const ende = performance.now() + halten;
      t.oncomplete = function () { S.fallBFertig = true; window.RB.markeFertig(); };
      t.onabort = function () { S.fallBAbbruch = true; S.fallBFehler = "Transaktion abgebrochen: " + (t.error || "ohne Fehler"); };
      try {
        st.put(2, "waechter");
        st.put(S.neuBlock.buffer.slice(0), "A");
        st.put(S.neuBlock.buffer.slice(0), "A");
        (function halteOffen() {
          const g = st.get("waechter");
          g.onsuccess = function () { if (performance.now() < ende) halteOffen(); };
        })();
        if (ersatz) setTimeout(function () { location.reload(); }, 300);
      } catch (e) { S.fallBFehler = "Fall B: " + e; }
    },
    // Fall B, zweiter Tab: beansprucht wie der Spielstand über "klein" und "plaetze" (ADR-0002 §4,
    // §17) und misst, wie lange die Transaktion bis zum Ende braucht. Rührt Platz A nicht an.
    beanspruchen: function () {
      S.t2Fertig = false; S.t2Dauer = -1;
      const t0 = performance.now();
      const t = tx(["klein", "plaetze"], "readwrite");
      t.objectStore("klein").put(Date.now(), "tab2");
      t.objectStore("plaetze").get("waechter");
      t.oncomplete = function () { S.t2Dauer = Math.round(performance.now() - t0); S.t2Fertig = true; };
      t.onerror = t.onabort = function () { S.fehler = "Beanspruchen: " + (t.error || "abgebrochen"); S.t2Fertig = true; };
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
