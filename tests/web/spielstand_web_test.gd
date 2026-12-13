## Web-Testbau des Spielstands gegen den echten [IdbAdapter] (Spielstand-Story 029, GDD AC-38
## Teil ohne Kern, ADR-0002 §3, ADR-0008 §6). Die Szene treibt [PlatzSchreiber] und
## [LadePipeline] über IndexedDB und prüft in Chromium und Safari:
## - `ac16_bestaetigt`: oncomplete ergibt bestätigt; vor oncomplete kein `platz_bestaetigt`,
##   eine Transaktion je Platz auf genau einem Store.
## - `ac16_abbruch`: onabort ergibt gescheitert, „nicht gesichert“, kein bestätigter Platz.
## - `ac16_fehler`: onerror ergibt gescheitert, ebenso.
## - `ac37_abbruch`: ein abgebrochenes Platzschreiben (Platz B) lässt Platz A gelten.
## - `ac37_halb`: ein nur halb geschriebener Platz B fällt an der Datenprüfsumme durch, A gilt.
## - `block_st`: `ST` mit der Fake-Uhr `U` gleicht `platz_st.bin` byteweise, auch nach dem
##   Rundlauf durch IndexedDB.
## - `int64`: 2^62+1 kommt als Wert und Generation bitgleich zurück.
## - `datenbank`: die Datenbank heißt `linienwerk_spielstand`, nicht `/userfs`, und ist da.
## Die Störungen (Abbruch, Fehler) sitzen hier im Testskript als Umhüllung von
## `IDBObjectStore.put`, nicht in der Brücke. Erreichbar im Preset `testbau` über
## `?szene=spielstand`; Konsolenzeilen `SPIELSTAND_WEB: ...`.
extends Control

## 2^62 + 1.
const ZAHL_2_62_PLUS_1: int = 4611686018427387905
## Name der Datenbank des Spielstands.
const DB_NAME: String = "linienwerk_spielstand"
## Name der Emscripten-Datenbank des Dateisystems, die der Spielstand nie benutzt.
const DB_USERFS: String = "/userfs"
## Namen der Prüfungen in Reihenfolge der Konsolenausgabe.
const PRUEFUNGEN: Array[String] = ["ac16_bestaetigt", "ac16_abbruch", "ac16_fehler", "ac37_abbruch",
		"ac37_halb", "block_st", "int64", "datenbank"]
## Kopie von `platz_st.bin` im Testbau: der Export nimmt unter `tests/web/*` auch Nicht-Ressourcen
## auf, unter `tests/fixtures/` nicht. Ein Test hält sie gleich der goldenen Datei.
const GOLDEN_KOPIE_PFAD: String = "res://tests/web/platz_st.bin"
## Wartegrenze je Auftrag in Sekunden.
const WARTE_SEKUNDEN: float = 15.0
## Platzfrist in ms für den Schreiber der Prüfung.
const PLATZ_FRIST_MS: int = 10000
## Erste Auftrags-ID des Schreibers; Pipelines und Direktaufträge liegen in anderen Bereichen.
const ID_SCHREIBER: int = 1000
## Abstand der ID-Bereiche je Pipeline.
const ID_BEREICH: int = 100

@onready var _anzeige: Label = %Anzeige

var _adapter: IdbAdapter = null
var _auftrag: int = 0
var _pipelines: int = 0
## Auftrags-ID -> [ergebnis: String, daten: PackedByteArray].
var _antworten: Dictionary = {}
var _ergebnis: Dictionary = {}
var _zeilen: PackedStringArray = []


func _ready() -> void:
	_zeige("Web-Testbau Spielstand (Story 029)")
	if not OS.has_feature("web"):
		print("SPIELSTAND_WEB: NICHT GEMESSEN (kein Web-Build)")
		return
	await _lauf()


func _lauf() -> void:
	JavaScriptBridge.eval(_js_aufbau(), true)
	await _warte_js("SW.bereit")
	_adapter = IdbAdapter.new()
	_adapter.fertig.connect(_auf_fertig)
	var o: Array = await _auftrag_warten(func(id: int) -> void: _adapter.oeffnen(id))
	var b: Array = await _auftrag_warten(func(id: int) -> void: _adapter.beanspruchen(id, false))
	if o[0] != "ok" or b[0] != "ok":
		_zeige("Öffnen scheiterte: %s / %s" % [o[0], b[0]])
		_ende()
		return
	var generation: int = AdapterFormat.bytes_zu_int(b[1] as PackedByteArray)

	# AC-16 und AC-37 (Abbruch): Platz A bestätigt, Platz B abgebrochen, dann laden.
	var schreiber: PlatzSchreiber = PlatzSchreiber.new(_adapter, StFixture.uhr(), PLATZ_FRIST_MS, generation,
			SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG, ID_SCHREIBER)
	var vorfall: Dictionary = {"bestaetigt": [], "geschrieben": [], "vor_fertig": false}
	schreiber.platz_bestaetigt.connect(func(platz: int, _ende_log: int) -> void:
			vorfall["bestaetigt"].append(platz)
			if _antworten.get(ID_SCHREIBER, ["", null])[0] != "ok":
				vorfall["vor_fertig"] = true)
	schreiber.geschrieben.connect(func(id: int, ergebnis: StringName) -> void:
			vorfall["geschrieben"].append([id, String(ergebnis)]))

	JavaScriptBridge.eval("SW.log.length=0;SW.modus='keine';", true)
	var id_a: int = schreiber.schreiben(StFixture.abschnitte(false), _kopf(), -1)
	var gleich_nach_aufruf: int = (vorfall["bestaetigt"] as Array).size()
	var schreibt_nach_aufruf: bool = schreiber.schreibt()
	await _warte_auf(func() -> bool: return _antworten.has(id_a))
	var proto_a: Array = _protokoll()
	_melde("ac16_bestaetigt", befund_bestaetigt(String(_antworten.get(id_a, ["", null])[0]), gleich_nach_aufruf,
			schreibt_nach_aufruf, vorfall["bestaetigt"], bool(vorfall["vor_fertig"]), schreiber.nicht_gesichert(),
			proto_a), "Platz %s, %d Transaktion(en)" % [str(vorfall["bestaetigt"]), proto_a.size()])

	_melde("ac16_abbruch", await _gestoert(schreiber, vorfall, "abbruch"), "onabort")
	_melde("ac16_fehler", await _gestoert(schreiber, vorfall, "fehler"), "onerror (Anfragefehler)")

	JavaScriptBridge.eval("SW.modus='keine';", true)
	var p1: LadePipeline.Ergebnis = await _laden()
	_melde("ac37_abbruch", befund_platz(p1, &"A", 1), "A gilt nach abgebrochenem B; Status %d" % p1.status)

	# AC-37 (halb): Platz B nur halb geschrieben, ohne Störhaken.
	var ganz: PackedByteArray = StFixture.bauen().bytes
	var halb: PackedByteArray = ganz.slice(0, ganz.size() / 2)
	var h: Array = await _auftrag_warten(func(id: int) -> void:
			_adapter.schreiben(id, AdapterFormat.STORE_PLAETZE, "B".to_utf8_buffer(), halb, p1.generation))
	var p2: LadePipeline.Ergebnis = await _laden()
	var befund_h: String = _befund_ergebnis(h, "ok")
	if befund_h == "":
		befund_h = befund_platz(p2, &"A", 1)
	_melde("ac37_halb", befund_h, "B mit %d von %d Byte; Status %d" % [halb.size(), ganz.size(), p2.status])

	# Block von ST: Fake-Uhr U, Rundlauf durch IndexedDB.
	var golden: PackedByteArray = FileAccess.get_file_as_bytes(GOLDEN_KOPIE_PFAD)
	var gebaut: PlatzFormat.Ergebnis = StFixture.bauen()
	var w: Array = await _auftrag_warten(func(id: int) -> void:
			_adapter.schreiben(id, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(), gebaut.bytes, p2.generation))
	var l: Array = await _auftrag_warten(func(id: int) -> void:
			_adapter.lesen_alle(id, AdapterFormat.STORE_PLAETZE))
	var gelesen: AdapterFormat.LesenAntwort = AdapterFormat.antwort_lesen(l[1] as PackedByteArray)
	var zurueck: PackedByteArray = gelesen.texte.get("A", PackedByteArray()) if gelesen != null else PackedByteArray()
	var befund_blk: String = _befund_ergebnis(w, "ok")
	if befund_blk == "":
		befund_blk = befund_block(gebaut.ok, gebaut.bytes, golden, zurueck)
	_melde("block_st", befund_blk, "%d Byte, Uhr U = %d" % [gebaut.bytes.size(), StFixture.UHR_SEKUNDE])

	# 2^62+1 als Wert und Generation.
	var wert: PackedByteArray = AdapterFormat.int_zu_bytes(ZAHL_2_62_PLUS_1)
	var s: Array = await _auftrag_warten(func(id: int) -> void:
			_adapter.schreiben(id, AdapterFormat.STORE_PLAETZE, "Z".to_utf8_buffer(), wert, ZAHL_2_62_PLUS_1))
	var z: Array = await _auftrag_warten(func(id: int) -> void:
			_adapter.lesen_alle(id, AdapterFormat.STORE_PLAETZE))
	var z_antwort: AdapterFormat.LesenAntwort = AdapterFormat.antwort_lesen(z[1] as PackedByteArray)
	var befund_i: String = _befund_ergebnis(s, "ok")
	if befund_i == "":
		befund_i = befund_int64(z_antwort, ZAHL_2_62_PLUS_1)
	_melde("int64", befund_i, "Wert %s" % wert.hex_encode())

	# Datenbank: nicht /userfs.
	JavaScriptBridge.eval(_js_datenbank(), true)
	await _warte_js("SW.db_fertig")
	var namen: String = str(JavaScriptBridge.eval("SW.db_namen", true))
	var stores: String = str(JavaScriptBridge.eval("SW.db_stores", true))
	_melde("datenbank", befund_datenbank(DB_NAME, namen.split("|", false), stores.split("|", false)),
			"Datenbanken %s; Stores %s" % [namen, stores])
	_ende()


## Eine gestörte Platzschreibung (Modus `abbruch` oder `fehler`): Der Schreiber meldet
## gescheitert, „nicht gesichert“, bestätigt keinen Platz, und das Protokoll zeigt eine
## Transaktion auf genau einem Store. "" bei Erfolg, sonst der Befund.
func _gestoert(schreiber: PlatzSchreiber, vorfall: Dictionary, modus: String) -> String:
	JavaScriptBridge.eval("SW.log.length=0;SW.modus='%s';" % modus, true)
	var vorher: int = (vorfall["bestaetigt"] as Array).size()
	var id: int = schreiber.schreiben(StFixture.abschnitte(false), _kopf(), -1)
	await _warte_auf(func() -> bool: return _antworten.has(id))
	JavaScriptBridge.eval("SW.modus='keine';", true)
	return befund_gestoert(String(_antworten.get(id, ["zeitueberschreitung", null])[0]),
			(vorfall["bestaetigt"] as Array).size() - vorher, schreiber.nicht_gesichert(), _protokoll())


## Lädt mit einer neuen [LadePipeline] (eigener ID-Bereich) und liefert ihr Ergebnis.
func _laden() -> LadePipeline.Ergebnis:
	_pipelines += 1
	var pipeline: LadePipeline = LadePipeline.new(_adapter, RegeldatenPruefer.new(), ID_SCHREIBER + _pipelines * ID_BEREICH)
	pipeline.starten()
	await pipeline.fertig
	return pipeline.ergebnis()


static func _kopf() -> PlatzKopf:
	var k: PlatzKopf = PlatzKopf.new()
	k.schema_version = 2
	k.regeldaten_version = 1
	k.journal_basis = 2
	k.spielzeit_s = 1200
	return k


## Das Transaktionsprotokoll der Umhüllung: Liste von {stores: Array, mode: String}.
func _protokoll() -> Array:
	var roh: Variant = JSON.parse_string(str(JavaScriptBridge.eval("JSON.stringify(SW.log)", true)))
	return roh as Array if roh is Array else []


# --- Befunde (rein, ohne Browser; ein Quelltext-Test prüft sie) ----------------------------

## "" wenn ein bestätigtes Platzschreiben stimmt: oncomplete ("ok"), vor oncomplete weder
## bestätigter Platz noch „gesichert“, nachher gesichert, genau eine Transaktion auf genau
## dem Store `plaetze`.
static func befund_bestaetigt(ergebnis: String, bestaetigt_nach_aufruf: int, schreibt_nach_aufruf: bool,
		bestaetigte_plaetze: Array, bestaetigt_vor_fertig: bool, nicht_gesichert: bool, protokoll: Array) -> String:
	if ergebnis != "ok":
		return "Ergebnis %s statt ok" % ergebnis
	if bestaetigt_nach_aufruf != 0 or not schreibt_nach_aufruf:
		return "vor oncomplete schon bestätigt oder Schreiben nicht offen"
	if bestaetigt_vor_fertig:
		return "platz_bestaetigt vor der ok-Meldung des Adapters"
	if bestaetigte_plaetze != [0]:
		return "bestätigte Plätze %s statt [0]" % str(bestaetigte_plaetze)
	if nicht_gesichert:
		return "nach oncomplete weiter nicht gesichert"
	return befund_transaktion(protokoll)


## "" wenn ein gestörtes Platzschreiben stimmt: gescheitert, kein Platz bestätigt, „nicht
## gesichert“, eine Transaktion auf genau einem Store.
static func befund_gestoert(ergebnis: String, neu_bestaetigt: int, nicht_gesichert: bool, protokoll: Array) -> String:
	if ergebnis != "gescheitert":
		return "Ergebnis %s statt gescheitert" % ergebnis
	if neu_bestaetigt != 0:
		return "Platz trotz Störung bestätigt"
	if not nicht_gesichert:
		return "nach Scheitern nicht „nicht gesichert“"
	return befund_transaktion(protokoll)


## "" wenn das Protokoll genau eine Transaktion auf genau dem Store `plaetze` zeigt.
static func befund_transaktion(protokoll: Array) -> String:
	if protokoll.size() != 1:
		return "%d Transaktionen statt 1" % protokoll.size()
	var stores: Array = (protokoll[0] as Dictionary).get("stores", [])
	if stores != [String(AdapterFormat.STORE_PLAETZE)]:
		return "Stores %s statt [plaetze]" % str(stores)
	return ""


## "" wenn die Pipeline den Platz [param name] mit [param nummer] gewählt hat.
static func befund_platz(ergebnis: LadePipeline.Ergebnis, name: StringName, nummer: int) -> String:
	if ergebnis.status != LadePipeline.Status.GEWAEHLT or ergebnis.platz == null:
		return "Status %d statt GEWAEHLT" % ergebnis.status
	if ergebnis.platz.name != name or ergebnis.platz.sicherungsnummer != nummer:
		return "Platz %s Nummer %d statt %s Nummer %d" % [ergebnis.platz.name,
				ergebnis.platz.sicherungsnummer, name, nummer]
	return ""


## "" wenn `ST` fehlerfrei gebaut ist, gleich [param golden] und der Rundlauf bytegleich zurückkam.
static func befund_block(gebaut_ok: bool, gebaut: PackedByteArray, golden: PackedByteArray,
		zurueck: PackedByteArray) -> String:
	if not gebaut_ok:
		return "ST ließ sich nicht bauen"
	if golden.is_empty():
		return "platz_st.bin fehlt im Build"
	if gebaut != golden:
		return "gebauter Block (%d Byte) ungleich platz_st.bin (%d Byte)" % [gebaut.size(), golden.size()]
	if zurueck != golden:
		return "gelesener Block (%d Byte) ungleich platz_st.bin" % zurueck.size()
	return ""


## "" wenn der Wert unter `Z` bitgleich zu [param soll] zurückkam.
static func befund_int64(antwort: AdapterFormat.LesenAntwort, soll: int) -> String:
	if antwort == null or not antwort.texte.has("Z"):
		return "Eintrag Z fehlt"
	var ist: int = AdapterFormat.bytes_zu_int(antwort.texte["Z"] as PackedByteArray)
	return "" if ist == soll else "Wert %d statt %d" % [ist, soll]


## "" wenn die Datenbank [param name] unter den [param namen] steht, `/userfs` ein anderer
## Name ist und die Datenbank den Store `plaetze` hat.
static func befund_datenbank(name: String, namen: PackedStringArray, stores: PackedStringArray) -> String:
	if name == DB_USERFS:
		return "Datenbank heißt /userfs"
	if not namen.has(name):
		return "Datenbank %s fehlt unter %s" % [name, str(namen)]
	if not stores.has(String(AdapterFormat.STORE_PLAETZE)):
		return "Store plaetze fehlt in %s" % name
	return ""


static func _befund_ergebnis(antwort: Array, soll: String) -> String:
	return "" if antwort[0] == soll else "Ergebnis %s statt %s" % [antwort[0], soll]


# --- Browser-Hilfen ------------------------------------------------------------------------

## JS: löscht die Datenbank, setzt `SW` und umhüllt `IDBDatabase.transaction` (Protokoll) und
## `IDBObjectStore.put` (Störung nur im Store `plaetze`: `abbruch` bricht ab, `fehler` löst
## einen Anfragefehler aus).
static func _js_aufbau() -> String:
	return ("window.SW={bereit:false,log:[],modus:'keine'};" +
			"var r=indexedDB.deleteDatabase('%s');" % DB_NAME +
			"r.onsuccess=r.onerror=r.onblocked=function(){SW.bereit=true;};" +
			"var t0=IDBDatabase.prototype.transaction;" +
			"IDBDatabase.prototype.transaction=function(s,m,o){SW.log.push({stores:Array.isArray(s)?s.slice():[s],mode:m||'readonly'});return t0.call(this,s,m,o);};" +
			"var p0=IDBObjectStore.prototype.put;" +
			"IDBObjectStore.prototype.put=function(v,k){var q=p0.call(this,v,k);" +
			"if(this.name==='plaetze'&&SW.modus==='abbruch'){this.transaction.abort();}" +
			"else if(this.name==='plaetze'&&SW.modus==='fehler'){this.add(v,k);}return q;};")


## JS: sammelt die Datenbanknamen und die Stores von `linienwerk_spielstand`.
static func _js_datenbank() -> String:
	return ("SW.db_fertig=false;SW.db_namen='';SW.db_stores='';" +
			"indexedDB.databases().then(function(l){SW.db_namen=l.map(function(d){return d.name;}).join('|');" +
			"var o=indexedDB.open('%s');" % DB_NAME +
			"o.onsuccess=function(){SW.db_stores=Array.from(o.result.objectStoreNames).join('|');o.result.close();SW.db_fertig=true;};" +
			"o.onerror=function(){SW.db_fertig=true;};}).catch(function(){SW.db_fertig=true;});")


func _auf_fertig(auftrag_id: int, ergebnis: StringName, daten: PackedByteArray) -> void:
	_antworten[auftrag_id] = [String(ergebnis), daten]


func _auftrag_warten(aufruf: Callable) -> Array:
	_auftrag += 1
	var id: int = _auftrag
	aufruf.call(id)
	await _warte_auf(func() -> bool: return _antworten.has(id))
	return _antworten.get(id, ["zeitueberschreitung", PackedByteArray()])


func _warte_auf(bedingung: Callable) -> void:
	var ende: int = Time.get_ticks_msec() + int(WARTE_SEKUNDEN * 1000.0)
	while not bool(bedingung.call()) and Time.get_ticks_msec() < ende:
		await get_tree().process_frame


func _warte_js(bedingung: String) -> void:
	await _warte_auf(func() -> bool: return bool(JavaScriptBridge.eval("!!(%s)" % bedingung, true)))


func _melde(name: String, befund: String, detail: String) -> void:
	_ergebnis[name] = befund == ""
	var urteil: String = "BESTANDEN" if befund == "" else "BEFUND, " + befund
	_zeige("%s: %s" % [name, urteil])
	print("SPIELSTAND_WEB: PRUEFUNG %s - %s | %s" % [name, urteil, detail])


func _ende() -> void:
	var gesamt: bool = PRUEFUNGEN.all(func(n: String) -> bool: return _ergebnis.get(n, false))
	var urteil: String = "BESTANDEN" if gesamt else "BEFUND"
	_zeige("Urteil: %s" % urteil)
	print("SPIELSTAND_WEB: ENDE urteil=%s" % urteil)


func _zeige(text: String) -> void:
	_zeilen.append(text)
	_anzeige.text = "\n".join(_zeilen)
