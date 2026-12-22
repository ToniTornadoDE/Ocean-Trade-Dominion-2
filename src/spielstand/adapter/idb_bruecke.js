// Brücken-Skript des IdbAdapters (Spielstand-Story 025 und 026, ADR-0002 §2, §3, §4, §5, §17, §18).
// Nur Übersetzung zwischen GDScript und IndexedDB: keine Platzwahl, keine Migration,
// keine Prüfsumme. GDScript lädt dieses Skript zur Laufzeit aus res:// und wertet es einmal mit
// JavaScriptBridge.eval aus. Bytes gehen als Base64-Text über die Brücke (Beleg:
// production/qa/evidence/spielstand-pruefbruecke-puffer.md). Generationen sind int64 und werden
// ausschließlich mit DataView.getBigInt64 / setBigInt64 als BigInt gelesen und geschrieben.
// Antworten gehen an den Callback aus `LWBruecke.antwortAn`: genau ein Array-Argument
// [auftragId, ergebnis, datenBase64] (ADR-0002 §3). Der Callback gehört dem Adapter.
(function () {
  if (window.LWBruecke) return;
  const DB_NAME = "otd_spielstand";
  const DB_VERSION = 1;
  const STORES = ["klein", "journal", "plaetze"];
  const INT64_MAX = 9223372036854775807n;
  // Wächter je Store (§4): in klein der Generationseintrag, sonst die Wächterkopie.
  const WAECHTER = { klein: "generation", journal: "waechter", plaetze: "waechter" };
  // Im Store journal ist jeder Schlüssel mit 16 Byte ein Eintrag, jeder andere ein Text-Schlüssel (§2).
  const JOURNAL_SCHLUESSEL_LAENGE = 16;
  const S = { db: null, antwort: null, durability: "", fehler: "" };

  function nachBase64(bytes) {
    let s = "";
    for (let i = 0; i < bytes.length; i++) s += String.fromCharCode(bytes[i]);
    return btoa(s);
  }

  // Base64-Text als Uint8Array; der leere Text ergibt null Bytes. Ungültiger Text wirft.
  function ausBase64(text) {
    const s = atob(text || "");
    const bytes = new Uint8Array(s.length);
    for (let i = 0; i < s.length; i++) bytes[i] = s.charCodeAt(i);
    return bytes;
  }

  // Kopie der Bytes als eigener ArrayBuffer (alle Werte und Journal-Schlüssel sind ArrayBuffer, §2).
  function alsPuffer(bytes) {
    return bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.byteLength);
  }

  // IndexedDB-Schlüssel aus Schlüsselbytes: im Store journal 16 Byte als ArrayBuffer, sonst UTF-8-Text.
  function schluesselAus(store, bytes) {
    if (store === "journal" && bytes.length === JOURNAL_SCHLUESSEL_LAENGE) return alsPuffer(bytes);
    return new TextDecoder().decode(bytes);
  }

  // 8 Byte Big Endian als BigInt; null bei anderer Länge.
  function int64Aus(bytes) {
    if (bytes.length !== 8) return null;
    return new DataView(alsPuffer(bytes)).getBigInt64(0, false);
  }

  // Öffnet eine Transaktion mit durability "strict"; fehlt die Option, ohne sie (ADR-0002 §2).
  function tx(stores, modus) {
    let t;
    try { t = S.db.transaction(stores, modus, { durability: "strict" }); }
    catch (e) { t = S.db.transaction(stores, modus); }
    S.durability = String(t.durability);
    return t;
  }

  function int64Puffer(wert) {
    const puffer = new ArrayBuffer(8);
    new DataView(puffer).setBigInt64(0, wert, false);
    return puffer;
  }

  // Ergebnis ok für Antworten ohne IndexedDB-Transaktion (Story 028: anzeigeart, persist, schaetzen).
  const OK_OHNE_TX = "ok";

  function melde(auftragId, ergebnis, datenBase64) {
    if (S.antwort) S.antwort([auftragId, ergebnis, datenBase64 || ""]);
  }

  function ergebnisZuFehler(fehler) {
    return fehler && fehler.name === "QuotaExceededError" ? "speicher_voll" : "gescheitert";
  }

  // Lese-Schreib-Transaktion auf genau einem Store mit Wächterprüfung (§3, §4). Liest den Wächter
  // des Stores, vergleicht ihn mit getBigInt64 als BigInt und ruft schreibe(objectStore) im
  // onsuccess derselben Leseanfrage, ohne Rundweg nach GDScript. Ist der Wächter höher als die
  // eigene Generation: abort() ohne Schreiben, Ergebnis woanders_geoeffnet. Ein beschädigter
  // Wächter bricht mit gescheitert ab. "ok" kommt nur aus oncomplete. onerror einer Anfrage führt
  // immer zum Abbruch der Transaktion (kein preventDefault); gemeldet wird in onabort, nach dem
  // Rollback: QuotaExceededError ergibt speicher_voll, alles andere gescheitert. Jeder Auftrag
  // wird genau einmal beantwortet.
  function mitWaechter(auftragId, store, generationBase64, schreibe) {
    let eigene = null;
    try { eigene = Object.prototype.hasOwnProperty.call(WAECHTER, store) ? int64Aus(ausBase64(generationBase64)) : null; }
    catch (e) { S.fehler = String(e); }
    if (eigene === null || !S.db) { melde(auftragId, "gescheitert"); return; }
    let t;
    try { t = tx([store], "readwrite"); }
    catch (e) { S.fehler = String(e); melde(auftragId, "gescheitert"); return; }
    const lauf = { grund: "", wurf: null, gemeldet: false };
    function einmal(ergebnis) {
      if (lauf.gemeldet) return;
      lauf.gemeldet = true;
      melde(auftragId, ergebnis);
    }
    function abbrechen(grund) {
      lauf.grund = grund;
      try { t.abort(); } catch (e) { S.fehler = String(e); }
    }
    t.oncomplete = function () { einmal("ok"); };
    t.onerror = function (ev) { S.fehler = String(ev.target && ev.target.error); };
    t.onabort = function () {
      const fehler = t.error || lauf.wurf;
      S.fehler = String(fehler);
      einmal(lauf.grund || ergebnisZuFehler(fehler));
    };
    const os = t.objectStore(store);
    const w = os.get(WAECHTER[store]);
    w.onsuccess = function () {
      const roh = w.result;
      if (roh !== undefined && !(roh instanceof ArrayBuffer && roh.byteLength === 8)) { abbrechen("gescheitert"); return; }
      const waechter = roh === undefined ? 0n : new DataView(roh).getBigInt64(0, false);
      if (waechter > eigene) { abbrechen("woanders_geoeffnet"); return; }
      try { schreibe(os); }
      catch (e) { lauf.wurf = e; abbrechen(ergebnisZuFehler(e)); }
    };
  }

  // Hängt einen Satz nach AdapterFormat an: [Art u8][Schlüssellänge u32 BE][Schlüssel][Wertlänge u32 BE][Wert].
  function satz(teile, art, schluessel, wert) {
    const kopf = new Uint8Array(5);
    kopf[0] = art;
    new DataView(kopf.buffer).setUint32(1, schluessel.length, false);
    const laenge = new Uint8Array(4);
    new DataView(laenge.buffer).setUint32(0, wert.length, false);
    teile.push(kopf, schluessel, laenge, wert);
  }

  function verbinde(teile) {
    let n = 0;
    teile.forEach(function (t) { n += t.length; });
    const aus = new Uint8Array(n);
    let pos = 0;
    teile.forEach(function (t) { aus.set(t, pos); pos += t.length; });
    return aus;
  }

  window.LWBruecke = {
    S: S,
    // Setzt den Callback für Antworten (genau ein Array-Argument).
    antwortAn: function (cb) { S.antwort = cb; },
    // Öffnet die Datenbank mit den drei Stores und meldet [auftragId, "ok"|"keine_datenbank", ""].
    // Fehlende oder scheiternde Datenbank ergibt "keine_datenbank". onblocked ist kein Fehler (§17):
    // das Öffnen wartet dann weiter.
    oeffnen: function (auftragId) {
      S.fehler = "";
      let anfrage;
      try { anfrage = window.indexedDB.open(DB_NAME, DB_VERSION); }
      catch (e) { S.fehler = String(e); melde(auftragId, "keine_datenbank"); return; }
      anfrage.onupgradeneeded = function () {
        const db = anfrage.result;
        STORES.forEach(function (name) {
          if (!db.objectStoreNames.contains(name)) db.createObjectStore(name);
        });
      };
      anfrage.onerror = function () { S.fehler = String(anfrage.error); melde(auftragId, "keine_datenbank"); };
      anfrage.onsuccess = function () { S.db = anfrage.result; melde(auftragId, "ok"); };
    },
    // Story 028: App nach ADR-0009 §6 (display-mode standalone oder navigator.standalone, das nur iOS kennt;
    // Regel 18); Antwort ok mit einem Byte, 1 App, 0 Tab.
    // Fehlt die Browser-Speicher-API (navigator.storage), gilt das Spiel als Tab.
    anzeigeart: function (auftragId) {
      let app = false;
      try { app = !!navigator.storage && (navigator.standalone === true || window.matchMedia("(display-mode: standalone)").matches); }
      catch (e) { S.fehler = String(e); }
      melde(auftragId, OK_OHNE_TX, nachBase64(new Uint8Array([app ? 1 : 0])));
    },
    // Story 028: navigator.storage.persist(); Antwort ok mit einem Byte, 1 gewährt, sonst 0.
    persist: function (auftragId) {
      const antwort = function (ja) { melde(auftragId, OK_OHNE_TX, nachBase64(new Uint8Array([ja ? 1 : 0]))); };
      if (!navigator.storage || typeof navigator.storage.persist !== "function") { antwort(false); return; }
      try { navigator.storage.persist().then(antwort, function (e) { S.fehler = String(e); antwort(false); }); }
      catch (e) { S.fehler = String(e); antwort(false); }
    },
    // Story 028: navigator.storage.estimate(); Antwort ok mit 16 Byte (Quota, belegt, je int64 BE),
    // gescheitert ohne die API oder bei Fehler.
    schaetzen: function (auftragId) {
      if (!navigator.storage || typeof navigator.storage.estimate !== "function") { melde(auftragId, "gescheitert"); return; }
      const scheitern = function (e) { S.fehler = String(e); melde(auftragId, "gescheitert"); };
      try {
        navigator.storage.estimate().then(function (e) {
          try {
            const bytes = new Uint8Array(16);
            const dv = new DataView(bytes.buffer);
            dv.setBigInt64(0, BigInt(Math.floor(e.quota || 0)), false);
            dv.setBigInt64(8, BigInt(Math.floor(e.usage || 0)), false);
            melde(auftragId, OK_OHNE_TX, nachBase64(bytes));
          } catch (f) { scheitern(f); }
        }, scheitern);
      } catch (e) { scheitern(e); }
    },
    // Schließt die Verbindung (Wiederöffnen nach gescheitertem Beanspruchen, §17).
    schliessen: function () {
      if (S.db) S.db.close();
      S.db = null;
    },
    // Beansprucht die nächste Generation (§4, §17, §18) in einer Transaktion über alle drei Stores:
    // liest den Generationseintrag (klein) und die Marke ersetzen_offen (journal), schreibt
    // Generation + 1 in klein sowie die Wächterkopien in journal und plaetze, löscht die Marke und
    // schreibt sie bei ersetzenMarke mit der neuen Generation. Lesen und Schreiben stehen im
    // onsuccess der Leseanfragen, ohne Rundweg nach GDScript. Antwort erst bei oncomplete:
    // Daten = neue Generation (8 Byte BE), danach der Wert der gelesenen Marke (8 Byte) oder nichts. Besteht die Marke
    // import_geladen (§19), liest und löscht der Auftrag sie mit: 24 Byte (Generation, ersetzen_offen oder −1, import_geladen).
    beanspruchen: function (auftragId, ersetzenMarke) {
      let t;
      try { t = tx(STORES, "readwrite"); }
      catch (e) { S.fehler = String(e); melde(auftragId, "gescheitert"); return; }
      let antwort = null;
      const klein = t.objectStore("klein");
      const journal = t.objectStore("journal");
      const plaetze = t.objectStore("plaetze");
      t.oncomplete = function () { melde(auftragId, "ok", antwort); };
      t.onabort = function () {
        S.fehler = String(t.error);
        melde(auftragId, ergebnisZuFehler(t.error));
      };
      const g = klein.get("generation");
      g.onsuccess = function () {
        const m = journal.get("ersetzen_offen");
        m.onsuccess = function () {
          const im = journal.get("import_geladen");
          im.onsuccess = function () {
            const roh = g.result;
            if (roh !== undefined && !(roh instanceof ArrayBuffer && roh.byteLength === 8)) { t.abort(); return; }
            if (m.result !== undefined && !(m.result instanceof ArrayBuffer && m.result.byteLength === 8)) { t.abort(); return; }
            if (im.result !== undefined && !(im.result instanceof ArrayBuffer && im.result.byteLength === 8)) { t.abort(); return; }
            const alt = roh === undefined ? 0n : new DataView(roh).getBigInt64(0, false);
            if (alt < 0n || alt >= INT64_MAX) { t.abort(); return; }
            const neu = alt + 1n;
            klein.put(int64Puffer(neu), "generation");
            journal.put(int64Puffer(neu), "waechter");
            plaetze.put(int64Puffer(neu), "waechter");
            journal.delete("ersetzen_offen");
            if (ersetzenMarke) journal.put(int64Puffer(neu), "ersetzen_offen");
            journal.delete("import_geladen");
            // §19: 24 Byte mit import_geladen (ersetzen_offen −1, wenn sie fehlt), sonst 8 oder 16 Byte wie bisher.
            const laenge = im.result !== undefined ? 24 : (m.result === undefined ? 8 : 16);
            const bytes = new Uint8Array(laenge);
            bytes.set(new Uint8Array(int64Puffer(neu)), 0);
            if (m.result !== undefined) bytes.set(new Uint8Array(m.result), 8);
            else if (laenge === 24) bytes.set(new Uint8Array(int64Puffer(-1n)), 8);
            if (im.result !== undefined) bytes.set(new Uint8Array(im.result), 16);
            antwort = nachBase64(bytes);
          };
        };
      };
    },
    // Schreibt einen Wert in einen Store (§3, §4); alle Bytes als Base64-Text (§5). Schlüssel:
    // im Store journal 16 Byte als binärer Eintragsschlüssel, sonst UTF-8-Text. Meldet ok (bei
    // oncomplete), woanders_geoeffnet, speicher_voll oder gescheitert, nie Daten.
    schreiben: function (auftragId, store, schluesselBase64, datenBase64, generationBase64) {
      let schluessel, daten;
      try { schluessel = ausBase64(schluesselBase64); daten = ausBase64(datenBase64); }
      catch (e) { S.fehler = String(e); melde(auftragId, "gescheitert"); return; }
      mitWaechter(auftragId, store, generationBase64, function (os) {
        os.put(alsPuffer(daten), schluesselAus(store, schluessel));
      });
    },
    // Löscht einen Schlüssel (ADR-0015, Zwischenstand-Datensatz im Store plaetze) mit Wächterprüfung in derselben
    // Transaktion. Ohne den Schlüssel gelingt der Auftrag ohne Wirkung. Journal-Einträge (16 Byte) löscht der Weg nicht.
    loeschen: function (auftragId, store, schluesselBase64, generationBase64) {
      let schluessel;
      try { schluessel = ausBase64(schluesselBase64); }
      catch (e) { S.fehler = String(e); melde(auftragId, "gescheitert"); return; }
      if (store === "journal" && schluessel.length === JOURNAL_SCHLUESSEL_LAENGE) { melde(auftragId, "gescheitert"); return; }
      mitWaechter(auftragId, store, generationBase64, function (os) {
        os.delete(schluesselAus(store, schluessel));
      });
    },
    // Löscht im Store journal alle Einträge bis einschließlich schluesselBis (16 Byte, §2, Regel 9).
    // Der Bereich beginnt beim leeren ArrayBuffer, dem kleinsten binären Schlüssel; die
    // Text-Schlüssel waechter und ersetzen_offen liegen davor und bleiben. Andere Stores und
    // Schlüssel anderer Länge melden gescheitert.
    loeschen_bis: function (auftragId, store, schluesselBisBase64, generationBase64) {
      let bis;
      try { bis = ausBase64(schluesselBisBase64); }
      catch (e) { S.fehler = String(e); melde(auftragId, "gescheitert"); return; }
      if (store !== "journal" || bis.length !== JOURNAL_SCHLUESSEL_LAENGE) { melde(auftragId, "gescheitert"); return; }
      mitWaechter(auftragId, store, generationBase64, function (os) {
        os.delete(IDBKeyRange.bound(new ArrayBuffer(0), alsPuffer(bis)));
      });
    },
    // Ersetzt im Store journal alle Einträge durch die gebündelten Paare (u32 Anzahl, je Paar u32
    // Länge + Schlüssel, u32 Länge + Wert, Big Endian; Schlüssel 16 Byte) und löscht die Marke
    // ersetzen_offen, alles in einer Transaktion mit Wächterprüfung. Bei Fehler rollt alles zurück.
    journal_ersetzen: function (auftragId, paareBase64, generationBase64) {
      const paare = [];
      try {
        const b = ausBase64(paareBase64);
        const u32 = function (p) {
          if (p + 4 > b.length) throw new Error("Ende");
          return ((b[p] << 24) | (b[p + 1] << 16) | (b[p + 2] << 8) | b[p + 3]) >>> 0;
        };
        const n = u32(0);
        let pos = 4;
        for (let i = 0; i < n; i++) {
          const kl = u32(pos); pos += 4;
          if (kl !== JOURNAL_SCHLUESSEL_LAENGE || pos + kl > b.length) throw new Error("Schlüssel");
          const k = b.slice(pos, pos + kl); pos += kl;
          const vl = u32(pos); pos += 4;
          if (pos + vl > b.length) throw new Error("Wert");
          const v = b.slice(pos, pos + vl); pos += vl;
          paare.push([k, v]);
        }
        if (pos !== b.length) throw new Error("Rest");
      } catch (e) { S.fehler = String(e); melde(auftragId, "gescheitert"); return; }
      mitWaechter(auftragId, "journal", generationBase64, function (os) {
        os.delete(IDBKeyRange.bound(new ArrayBuffer(0), new Uint8Array(JOURNAL_SCHLUESSEL_LAENGE).fill(255).buffer));
        os.delete("ersetzen_offen");
        for (const p of paare) os.put(alsPuffer(p[1]), alsPuffer(p[0]));
        // §19: Marke des geladenen Imports mit der Generation des Ersetzens, in derselben Transaktion.
        os.put(alsPuffer(ausBase64(generationBase64)), "import_geladen");
      });
    },
    // Liest alle Einträge eines Stores in einer Nur-Lese-Transaktion und antwortet bei oncomplete
    // mit einem Base64-Text im Format AdapterFormat (Key Interfaces): erst alle Text-Sätze (Art 0,
    // darunter waechter und ersetzen_offen), dann die Journal-Einträge (Art 1, 16 Byte) in
    // Schlüsselreihenfolge. Ein leerer Store ergibt den leeren Text. Lesen meldet nie speicher_voll.
    lesen_alle: function (auftragId, store) {
      if (!Object.prototype.hasOwnProperty.call(WAECHTER, store) || !S.db) { melde(auftragId, "gescheitert"); return; }
      let t;
      try { t = S.db.transaction([store], "readonly"); }
      catch (e) { S.fehler = String(e); melde(auftragId, "gescheitert"); return; }
      const texte = [], eintraege = [];
      const lauf = { gemeldet: false };
      function einmal(ergebnis, daten) {
        if (lauf.gemeldet) return;
        lauf.gemeldet = true;
        melde(auftragId, ergebnis, daten);
      }
      t.oncomplete = function () { const b = verbinde(texte.concat(eintraege)); einmal("ok", b.length === 0 ? "" : nachBase64(b)); };
      t.onabort = function () { S.fehler = String(t.error); einmal("gescheitert"); };
      const c = t.objectStore(store).openCursor();
      c.onsuccess = function () {
        const cursor = c.result;
        if (!cursor) return;
        const wert = cursor.value;
        let wertBytes = null;
        if (wert instanceof ArrayBuffer) wertBytes = new Uint8Array(wert);
        else if (ArrayBuffer.isView(wert)) wertBytes = new Uint8Array(wert.buffer, wert.byteOffset, wert.byteLength);
        if (wertBytes === null) { try { t.abort(); } catch (e) { S.fehler = String(e); } return; }
        const key = cursor.key;
        if (typeof key === "string") satz(texte, 0, new TextEncoder().encode(key), wertBytes);
        else if (key instanceof ArrayBuffer && store === "journal" && key.byteLength === JOURNAL_SCHLUESSEL_LAENGE) satz(eintraege, 1, new Uint8Array(key), wertBytes);
        else if (key instanceof ArrayBuffer) satz(texte, 0, new Uint8Array(key), wertBytes);
        else { try { t.abort(); } catch (e) { S.fehler = String(e); } return; }
        cursor.continue();
      };
    }
  };
})();
