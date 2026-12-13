// Spike-Brücke für den Abbruchtest am iPhone (Spielstand-Story 001, ADR-0002).
// Nur für den Testbau unter tests/web/; wird nicht ins Spiel übernommen.
// Eigene IndexedDB "linienwerk_rollback_spike", nicht Godots /userfs.
// GDScript lädt dieses Skript aus res:// und wertet es einmal mit eval aus.
(function () {
  if (window.RB) return;
  const DB_NAME = "linienwerk_rollback_spike";
  const S = {
    bereit: false, fehler: "", durability: "", zaehler: null, zaehlerFertig: false,
    abgelegt: false, gelesen: false, neuBlock: null, fallAFertig: false, fallAAbbruch: false, fallAFehler: "", waechterVorher: null, marker: null, markerGelesen: false, markerGeschrieben: false, fallBFertig: false, fallBAbbruch: false, fallBFehler: "", t2Fertig: false, t2Dauer: -1, platzA: null, waechter: null, pTyp: "", pLaenge: -1, pBytes: null, pAbgelegt: false, pGelesen: false, pGelesenBytes: null, sBereit: false, sFehler: "", sAbgelegt: false, sGelesen: false, sKeysJson: "", bigJson: "", ok: {}, datei: {}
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
    // Prüftest Brücke A (Spielstand-Story 023, ADR-0002 §5): int64 nur als Byte-Puffer. Schlüssel
    // "puffer_puffer" und "puffer_base64" im Store "plaetze"; Platz A und Wächter bleiben unberührt.
    pufferZuruecksetzen: function () {
      S.pTyp = ""; S.pLaenge = -1; S.pBytes = null; S.pAbgelegt = false; S.pGelesen = false; S.pGelesenBytes = null;
    },
    // Pufferweg: GDScript ruft dies mit einem PackedByteArray auf. S.pTyp hält fest, was wirklich
    // ankam (ArrayBuffer, Uint8Array oder etwas anderes, auch "undefined"); nur Puffer werden kopiert.
    pufferAnnehmen: function (puffer) {
      S.pTyp = (puffer === undefined || puffer === null) ? String(puffer)
        : (puffer instanceof ArrayBuffer ? "ArrayBuffer"
          : (ArrayBuffer.isView(puffer) ? "Uint8Array" : "Objekt:" + Object.prototype.toString.call(puffer)));
      if (puffer instanceof ArrayBuffer) S.pBytes = new Uint8Array(puffer.slice(0));
      else if (ArrayBuffer.isView(puffer)) S.pBytes = new Uint8Array(puffer.buffer.slice(puffer.byteOffset, puffer.byteOffset + puffer.byteLength));
      else S.pBytes = null;
      S.pLaenge = S.pBytes ? S.pBytes.length : -1;
    },
    // Base64-Weg: der Block kommt als Text und wird mit atob zum Uint8Array.
    base64Annehmen: function (b64) {
      S.pTyp = "Base64";
      S.pBytes = bytesAusBase64(b64);
      S.pLaenge = S.pBytes.length;
    },
    // Legt die angenommenen Bytes unter dem Schlüssel des Wegs ab; S.pAbgelegt gilt erst bei oncomplete.
    pufferAblegen: function (weg) {
      S.pAbgelegt = false;
      const t = tx(["plaetze"], "readwrite");
      t.objectStore("plaetze").put(S.pBytes.buffer.slice(0), "puffer_" + weg);
      t.oncomplete = function () { S.pAbgelegt = true; };
      t.onerror = t.onabort = function () { S.fehler = "Puffer ablegen: " + (t.error || "abgebrochen"); S.pAbgelegt = true; };
    },
    // Liest den Schlüssel des Wegs in einer neuen Transaktion; S.pGelesenBytes bleibt null, wenn nichts da ist.
    pufferLesen: function (weg) {
      S.pGelesen = false; S.pGelesenBytes = null;
      const t = tx(["plaetze"], "readonly");
      const g = t.objectStore("plaetze").get("puffer_" + weg);
      t.oncomplete = function () { S.pGelesenBytes = (g.result instanceof ArrayBuffer) ? g.result : null; S.pGelesen = true; };
      t.onerror = t.onabort = function () { S.fehler = "Puffer lesen: " + (t.error || "abgebrochen"); S.pGelesen = true; };
    },
    // Prüftest Brücke B (Spielstand-Story 024, ADR-0002 §3 und Verification Required 3 bis 5):
    // eigene Datenbank "linienwerk_bruecke_schluessel", Store "journal"; die Rollback-Datenbank bleibt unberührt.
    // Öffnet die Datenbank und leert den Store; S.sBereit gilt erst nach oncomplete des Leerens.
    schluesselOeffnen: function () {
      S.sBereit = false; S.sFehler = "";
      const o = indexedDB.open("linienwerk_bruecke_schluessel", 1);
      o.onupgradeneeded = function () { o.result.createObjectStore("journal"); };
      o.onerror = function () { S.sFehler = "Schlüssel-DB: " + o.error; S.sBereit = true; };
      o.onsuccess = function () {
        S.sDb = o.result;
        const t = S.sDb.transaction(["journal"], "readwrite");
        t.objectStore("journal").clear();
        t.oncomplete = function () { S.sBereit = true; };
        t.onerror = t.onabort = function () { S.sFehler = "Leeren: " + (t.error || "abgebrochen"); S.sBereit = true; };
      };
    },
    // Legt die Text-Schlüssel "waechter" und "ersetzen_offen" sowie je Eintrag der Liste (JSON, Base64
    // eines 16-Byte-Schlüssels) einen Eintrag mit binärem ArrayBuffer-Schlüssel ab, in Listenreihenfolge.
    schluesselAblegen: function (jsonListe) {
      S.sAbgelegt = false;
      const liste = JSON.parse(jsonListe);
      const t = S.sDb.transaction(["journal"], "readwrite");
      const st = t.objectStore("journal");
      st.put(bytesAusBase64("AAAAAAAAAAE=").buffer.slice(0), "waechter");
      st.put(bytesAusBase64("AAAAAAAAAAE=").buffer.slice(0), "ersetzen_offen");
      liste.forEach(function (b64) {
        const u = bytesAusBase64(b64);
        st.put(u.buffer.slice(0), u.buffer.slice(0));
      });
      t.oncomplete = function () { S.sAbgelegt = true; };
      t.onerror = t.onabort = function () { S.sFehler = "Schlüssel ablegen: " + (t.error || "abgebrochen"); S.sAbgelegt = true; };
    },
    // Liest die Schlüssel in der Reihenfolge der Datenbank (Cursor, aufsteigend). Text: "T:<name>".
    // Binär (16 Byte): "B:<Log-Index>:<Generation>", beide mit DataView.getBigInt64 (Big Endian) gelesen
    // und als Dezimaltext, nie als Number. Ergebnis als JSON-Text in S.sKeysJson.
    schluesselLesen: function () {
      S.sGelesen = false; S.sKeysJson = "";
      const out = [];
      const t = S.sDb.transaction(["journal"], "readonly");
      const c = t.objectStore("journal").openKeyCursor();
      c.onsuccess = function () {
        const cur = c.result;
        if (!cur) return;
        const k = cur.key;
        if (typeof k === "string") out.push("T:" + k);
        else if (k instanceof ArrayBuffer && k.byteLength === 16) {
          const dv = new DataView(k);
          out.push("B:" + dv.getBigInt64(0, false).toString() + ":" + dv.getBigInt64(8, false).toString());
        } else out.push("?:" + Object.prototype.toString.call(k));
        cur.continue();
      };
      t.oncomplete = function () { S.sKeysJson = JSON.stringify(out); S.sGelesen = true; };
      t.onerror = t.onabort = function () { S.sFehler = "Schlüssel lesen: " + (t.error || "abgebrochen"); S.sGelesen = true; };
    },
    // Liest jeden Wert der Liste (JSON, Base64 von je 8 Byte Big Endian) mit DataView.getBigInt64 und
    // vergleicht benachbarte Werte als BigInt. S.bigJson: {"werte": [Dezimaltext], "vergleich": ["<", "=", ">"]}.
    bigintPruefen: function (jsonListe) {
      const werte = JSON.parse(jsonListe).map(function (b64) {
        const u = bytesAusBase64(b64);
        return new DataView(u.buffer).getBigInt64(0, false);
      });
      const vergleich = [];
      for (let i = 1; i < werte.length; i++) vergleich.push(werte[i - 1] < werte[i] ? "<" : (werte[i - 1] === werte[i] ? "=" : ">"));
      S.bigJson = JSON.stringify({ werte: werte.map(function (w) { return w.toString(); }), vergleich: vergleich });
    },
    // Länge des Base64-Texts nach dem Dekodieren mit atob, in Byte.
    base64Laenge: function (b64) { return bytesAusBase64(b64).length; },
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
