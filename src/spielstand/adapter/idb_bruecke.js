// Brücken-Skript des IdbAdapters (Spielstand-Story 025, ADR-0002 §2, §3, §4, §17, §18).
// Nur Übersetzung zwischen GDScript und IndexedDB: keine Platzwahl, keine Migration,
// keine Prüfsumme. GDScript lädt dieses Skript zur Laufzeit aus res:// und wertet es einmal mit
// JavaScriptBridge.eval aus. Bytes gehen als Base64-Text über die Brücke (Beleg:
// production/qa/evidence/spielstand-pruefbruecke-puffer.md). Generationen sind int64 und werden
// ausschließlich mit DataView.getBigInt64 / setBigInt64 als BigInt gelesen und geschrieben.
// Antworten gehen an den Callback aus `LWBruecke.antwortAn`: genau ein Array-Argument
// [auftragId, ergebnis, datenBase64] (ADR-0002 §3). Der Callback gehört dem Adapter.
(function () {
  if (window.LWBruecke) return;
  const DB_NAME = "linienwerk_spielstand";
  const DB_VERSION = 1;
  const STORES = ["klein", "journal", "plaetze"];
  const INT64_MAX = 9223372036854775807n;
  const S = { db: null, antwort: null, durability: "", fehler: "" };

  function nachBase64(bytes) {
    let s = "";
    for (let i = 0; i < bytes.length; i++) s += String.fromCharCode(bytes[i]);
    return btoa(s);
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

  function melde(auftragId, ergebnis, datenBase64) {
    if (S.antwort) S.antwort([auftragId, ergebnis, datenBase64 || ""]);
  }

  function ergebnisZuFehler(fehler) {
    return fehler && fehler.name === "QuotaExceededError" ? "speicher_voll" : "gescheitert";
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
    // Daten = neue Generation (8 Byte BE), danach der Wert der gelesenen Marke (8 Byte) oder nichts.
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
          const roh = g.result;
          if (roh !== undefined && !(roh instanceof ArrayBuffer && roh.byteLength === 8)) { t.abort(); return; }
          if (m.result !== undefined && !(m.result instanceof ArrayBuffer && m.result.byteLength === 8)) { t.abort(); return; }
          const alt = roh === undefined ? 0n : new DataView(roh).getBigInt64(0, false);
          if (alt < 0n || alt >= INT64_MAX) { t.abort(); return; }
          const neu = alt + 1n;
          klein.put(int64Puffer(neu), "generation");
          journal.put(int64Puffer(neu), "waechter");
          plaetze.put(int64Puffer(neu), "waechter");
          journal.delete("ersetzen_offen");
          if (ersetzenMarke) journal.put(int64Puffer(neu), "ersetzen_offen");
          const bytes = new Uint8Array(m.result === undefined ? 8 : 16);
          bytes.set(new Uint8Array(int64Puffer(neu)), 0);
          if (m.result !== undefined) bytes.set(new Uint8Array(m.result), 8);
          antwort = nachBase64(bytes);
        };
      };
    }
  };
})();
