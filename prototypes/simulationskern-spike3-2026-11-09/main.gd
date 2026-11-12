# PROTOTYPE - NOT FOR PRODUCTION
# Spike 3: Uebersteht ein bestaetigtes Kommando das Schliessen des Tabs?
# Weg A: user:// mit FileAccess. Weg B: IndexedDB direkt (bruecke.gd).
# Das Versuchsprotokoll liegt auf dem Server, nicht im geprueften Speicher.
extends Control

const Bruecke := preload("res://bruecke.gd")
const BUILD := "s3-2"
const JOURNAL_A := "user://journal.log"
const N_SERIE := 30
const N_TAB := 10
const N_WISCH := 3
const ARTEN := [
	["neu_b", "Neu laden, bestätigt", N_SERIE],
	["neu_a", "Neu laden, sofort", N_SERIE],
	["tab", "Tab schließen", N_TAB],
	["wisch", "Weggewischt", N_WISCH],
]

var ist_web := false
var kurz := false
var n_serie := N_SERIE
var n_tab := N_TAB
var n_wisch := N_WISCH
var status: Label
var browser: Label
var zellen := {}
var knoepfe: Array[Button] = []
var z := {}
var zeilen: Array = []
var dauer_mittel := -1.0
var post_nr := 0


func _ready() -> void:
	ist_web = OS.has_feature("web")
	_baue_ui()
	if not ist_web:
		status.text = "NICHT GEMESSEN: IndexedDB gibt es nur im Web-Build."
		print("SPIKE3 headless: Oberflaeche geladen, Speicher NICHT GEMESSEN")
		await get_tree().process_frame
		get_tree().quit(0)
		return
	JavaScriptBridge.eval(Bruecke.JS.replace("__BUILD__", BUILD), true)
	# Kurztest nur fuer die Funktionspruefung in Chromium; er ergibt nie ein Urteil.
	kurz = str(_js("location.search")).contains("kurz")
	if kurz:
		n_serie = 2
		n_tab = 1
		n_wisch = 1
	await _laden()


func _js(code: String) -> Variant:
	return JavaScriptBridge.eval(code, true)


func _warte(bedingung: String, sekunden := 15.0) -> bool:
	var ende := Time.get_ticks_msec() + int(sekunden * 1000.0)
	while Time.get_ticks_msec() < ende:
		if _js("!!(%s)" % bedingung):
			return true
		await get_tree().process_frame
	return false


func _post(zeile: Dictionary) -> bool:
	post_nr += 1
	var k := "p%d" % post_nr
	_js("S3.post(%s,%s)" % [JSON.stringify(zeile), JSON.stringify(k)])
	if not await _warte("S3.S.ok[%s]!==undefined" % JSON.stringify(k)):
		return false
	var ok: bool = bool(_js("S3.S.ok[%s]===true" % JSON.stringify(k)))
	if ok:
		zeilen.append(zeile)
	return ok


func _fehlt_server() -> void:
	status.text = "Server nicht erreichbar. Versuch NICHT GEMESSEN."
	_sperre(false)


func _sperre(an: bool) -> void:
	for b in knoepfe:
		b.disabled = an


func _a_lesen() -> Dictionary:
	var menge := {}
	if FileAccess.file_exists(JOURNAL_A):
		for s in FileAccess.get_file_as_string(JOURNAL_A).split("\n", false):
			menge[s] = true
	return menge


func _a_anhaengen(id: String) -> bool:
	var modus: FileAccess.ModeFlags = FileAccess.READ_WRITE if FileAccess.file_exists(JOURNAL_A) else FileAccess.WRITE
	var f: FileAccess = FileAccess.open(JOURNAL_A, modus)
	if f == null:
		return false
	f.seek_end()
	var ok: bool = f.store_line(id)
	f.close()
	return ok


func _laden() -> void:
	_sperre(true)
	status.text = "Lade Speicher ..."
	if not await _warte("S3.S.bereit||S3.S.fehler"):
		status.text = "IndexedDB antwortet nicht. NICHT GEMESSEN."
		return
	var fehler: String = str(_js("S3.S.fehler"))
	if fehler != "":
		status.text = "NICHT GEMESSEN: " + fehler
		return
	_js("S3.holeLedger()")
	if not await _warte("S3.S.ledgerFertig") or not bool(_js("S3.S.ledgerOk")):
		_fehlt_server()
		return
	var geparst: Variant = JSON.parse_string(str(_js("JSON.stringify(S3.S.ledger)")))
	zeilen = geparst if geparst is Array else []
	# Offene Versuche gegen beide Speicher pruefen.
	var a := _a_lesen()
	var erledigt := {}
	for r in zeilen:
		if r.get("k") == "befund":
			erledigt[r["id"]] = true
	var offen: Array = []
	for r in zeilen:
		if r.get("k") == "versuch" and not erledigt.has(r["id"]):
			offen.append(r)
	for r in offen:
		var id: String = r["id"]
		var b_da: bool = bool(_js("S3.S.keys[%s]===true" % JSON.stringify(id)))
		if not await _post({"k": "befund", "id": id, "art": r["art"], "a": a.has(id), "b": b_da}):
			_fehlt_server()
			return
	_zaehle()
	_zeige()
	status.text = "Bereit. " + _naechster_hinweis()
	_sperre(false)
	if str(_js("location.hash")) == "#serie":
		_serie_weiter()


func _zaehle() -> void:
	z = {}
	for art in ARTEN:
		z[art[0]] = {"n": 0, "a": 0, "b": 0}
	dauer_mittel = -1.0
	for r in zeilen:
		if r.get("k") == "befund" and z.has(r["art"]):
			var e: Dictionary = z[r["art"]]
			e["n"] += 1
			e["a"] += 1 if r["a"] else 0
			e["b"] += 1 if r["b"] else 0
		elif r.get("k") == "dauer":
			dauer_mittel = float(r["gesamt_ms"]) / float(r["n"])


func _anzahl_marken() -> String:
	var teile: PackedStringArray = []
	for c in ["tab", "app"]:
		var a_da := FileAccess.file_exists("user://marke_%s.txt" % c)
		var b_da: bool = bool(_js("S3.S.marken['marke_%s']!==undefined" % c))
		teile.append("%s A %s B %s" % [c, "ja" if a_da else "nein", "ja" if b_da else "nein"])
	return " · ".join(teile)


func _zeige() -> void:
	for art in ARTEN:
		var e: Dictionary = z[art[0]]
		zellen[art[0]][0].text = "%d / %d" % [e["a"], e["n"]]
		zellen[art[0]][1].text = "%d / %d" % [e["b"], e["n"]]
	var sig: Dictionary = JSON.parse_string(str(_js("JSON.stringify(S3.S.sig)")))
	var ms := "%.2f ms" % dauer_mittel if dauer_mittel >= 0.0 else "nicht gemessen"
	var zeilen_text := [
		"Bis „gespeichert“, Mittel aus 100: " + ms,
		"durability: " + str(_js("S3.S.durability||'noch keine'")),
		"persisted: %s · persist(): %s" % [str(_js("String(S3.S.persisted)")), str(_js("String(S3.S.persist)"))],
		"standalone: %s · navigator: %s" % [str(_js("String(S3.S.anzeige_standalone)")), str(_js("String(S3.S.navigator_standalone)"))],
		"hidden %d/%d · pagehide %d/%d (gefeuert/gespeichert)" % [int(sig["visibility_hidden"]["gefeuert"]), int(sig["visibility_hidden"]["gespeichert"]), int(sig["pagehide"]["gefeuert"]), int(sig["pagehide"]["gespeichert"])],
		"Marken: " + _anzahl_marken(),
	]
	browser.text = "\n".join(zeilen_text)


func _naechster_hinweis() -> String:
	if z["tab"]["n"] < n_tab:
		return "Handversuch %d von %d: Tab schließen." % [z["tab"]["n"] + 1, n_tab]
	if z["wisch"]["n"] < n_wisch:
		return "Handversuch %d von %d: Safari wegwischen." % [z["wisch"]["n"] + 1, n_wisch]
	return "Alle Handversuche fertig."


func _runde(art: String) -> void:
	_sperre(true)
	var id: String = str(_js("'v'+Date.now()+'_'+Math.floor(Math.random()*1e9)"))
	if not await _post({"k": "versuch", "id": id, "art": art}):
		_fehlt_server()
		return
	var a_ok := _a_anhaengen(id)
	match art:
		"neu_b":
			_js("S3.schreibe(%s,true)" % JSON.stringify(id))
		"neu_a":
			_js("S3.schreibe(%s,false);location.reload()" % JSON.stringify(id))
		_:
			_js("S3.schreibe(%s,false)" % JSON.stringify(id))
			var ks := "S3.S.fertig[%s]" % JSON.stringify(id)
			if not await _warte("%s!==undefined||S3.S.fehler" % ks):
				status.text = "Keine Bestätigung nach 15 s. Kommando nicht gesichert."
				return
			var fehler: String = str(_js("S3.S.fehler"))
			if fehler != "":
				status.text = "nicht_gesichert: " + fehler
				return
			var aktion := "Tab schließen" if art == "tab" else "Safari im App-Umschalter wegwischen"
			status.text = "Weg B: gespeichert nach %.0f ms%s.\nJetzt %s, dann neu öffnen." % [float(_js(ks)), "" if a_ok else " (Weg A: Schreibfehler)", aktion]


func _serie_weiter() -> void:
	_sperre(true)
	if dauer_mittel < 0.0:
		status.text = "Messe 100 Schreibvorgänge ..."
		_js("S3.dauertest().catch(e=>{S3.S.fehler='Dauertest: '+e;})")
		if not await _warte("S3.S.dauer||S3.S.fehler", 60.0):
			status.text = "Dauertest ohne Ergebnis. NICHT GEMESSEN."
			_sperre(false)
			return
		var fehler: String = str(_js("S3.S.fehler"))
		if fehler != "":
			status.text = "NICHT GEMESSEN: " + fehler
			_sperre(false)
			return
		var d: Dictionary = JSON.parse_string(str(_js("JSON.stringify(S3.S.dauer)")))
		if not await _post({"k": "dauer", "n": d["n"], "gesamt_ms": d["gesamt_ms"], "durability": str(_js("S3.S.durability"))}):
			_fehlt_server()
			return
		_zaehle()
		_zeige()
	for art in ["neu_b", "neu_a"]:
		if z[art]["n"] < n_serie:
			status.text = "Serie %s: Versuch %d von %d" % [art, z[art]["n"] + 1, n_serie]
			await get_tree().create_timer(0.15).timeout
			await _runde(art)
			return
	_js("history.replaceState(null,'',location.pathname+location.search)")
	status.text = "Serie fertig. " + _naechster_hinweis()
	_sperre(false)


func _serie_start() -> void:
	_js("location.hash='serie'")
	_serie_weiter()


func _kommando() -> void:
	if z["tab"]["n"] < n_tab:
		await _runde("tab")
	elif z["wisch"]["n"] < n_wisch:
		await _runde("wisch")
	else:
		status.text = "Alle Handversuche fertig."


func _marke() -> void:
	_sperre(true)
	var c: String = str(_js("S3.ctx()"))
	var ts: String = str(_js("String(Date.now())"))
	var f: FileAccess = FileAccess.open("user://marke_%s.txt" % c, FileAccess.WRITE)
	var a_ok := f != null and f.store_string(ts)
	if f != null:
		f.close()
	_js("S3.marke('marke_%s',%s)" % [c, JSON.stringify(ts)])
	_js("S3.fragePersist()")
	if not await _post({"k": "marke", "ctx": c, "ts": ts, "a_ok": a_ok}):
		_fehlt_server()
		return
	await get_tree().create_timer(1.0).timeout
	_zeige()
	status.text = "Marke „%s“ gesetzt. %s" % [c, "" if a_ok else "Weg A: Schreibfehler."]
	_sperre(false)


func _urteil(art: String, weg: String, soll: int) -> String:
	var e: Dictionary = z[art]
	if kurz:
		return "NICHT GEMESSEN (Kurztest)"
	if e["n"] < soll:
		return "NICHT GEMESSEN (%d von %d)" % [e["n"], soll]
	return "JA" if e[weg] == e["n"] else "NEIN"


func _senden() -> void:
	_sperre(true)
	var c: String = str(_js("S3.ctx()"))
	var ergebnis := {
		"build": BUILD,
		"ziel": "web",
		"ua": str(_js("navigator.userAgent")),
		"kontext": c,
		"kurztest": kurz,
		"aufloesung_hinweis": "Einzelwerte unter 10 ms gelten als nicht gemessen; Mittel aus 100",
		"userfs_persistent": OS.is_userfs_persistent(),
		"anzeige_standalone": _js("S3.S.anzeige_standalone"),
		"navigator_standalone": str(_js("String(S3.S.navigator_standalone)")),
		"durability": str(_js("S3.S.durability")),
		"persisted": str(_js("String(S3.S.persisted)")),
		"persist": str(_js("String(S3.S.persist)")),
		"estimate": str(_js("JSON.stringify(S3.S.estimate)")),
		"zaehlung": z,
		"dauer_mittel_ms": dauer_mittel,
		"signale": JSON.parse_string(str(_js("JSON.stringify(S3.S.sig)"))),
		"marken_b": JSON.parse_string(str(_js("JSON.stringify(S3.S.marken)"))),
		"marken_a_tab": FileAccess.file_exists("user://marke_tab.txt"),
		"marken_a_app": FileAccess.file_exists("user://marke_app.txt"),
		"ac53_weg_b": _urteil("tab", "b", n_tab),
		"weg_a_tab": _urteil("tab", "a", n_tab),
		"weg_b_wisch": _urteil("wisch", "b", n_wisch),
		"weg_a_wisch": _urteil("wisch", "a", n_wisch),
		"weg_b_neu_bestaetigt": _urteil("neu_b", "b", n_serie),
		"weg_a_neu_bestaetigt": _urteil("neu_b", "a", n_serie),
		"weg_a_neu_sofort": _urteil("neu_a", "a", n_serie),
	}
	_js("window.spikeOk=null;fetch('/ergebnis',{method:'POST',body:%s}).then(r=>{window.spikeOk=r.ok}).catch(()=>{window.spikeOk=false});" % JSON.stringify(JSON.stringify(ergebnis)))
	if await _warte("window.spikeOk!==null") and bool(_js("window.spikeOk===true")):
		status.text = "Ergebnis gesendet (%s, Build %s)." % [c, BUILD]
	else:
		status.text = "Senden fehlgeschlagen."
	_sperre(false)


func _text(t: String, groesse: int, eltern: Control) -> Label:
	var l := Label.new()
	l.text = t
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", groesse)
	eltern.add_child(l)
	return l


func _knopf(t: String, wenn: Callable, eltern: Control) -> void:
	var b := Button.new()
	b.text = t
	b.custom_minimum_size.y = 56
	b.add_theme_font_size_override("font_size", 17)
	b.pressed.connect(wenn)
	eltern.add_child(b)
	knoepfe.append(b)


func _baue_ui() -> void:
	var rand := MarginContainer.new()
	rand.set_anchors_preset(Control.PRESET_FULL_RECT)
	for seite in ["left", "right", "top", "bottom"]:
		rand.add_theme_constant_override("margin_" + seite, 16 if seite != "top" else 44)
	add_child(rand)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	rand.add_child(v)
	_text("Spike 3: Spielstand", 22, v)
	_text("Build %s" % BUILD, 13, v)
	status = _text("Starte ...", 16, v)
	status.custom_minimum_size.y = 62
	_knopf("Kommando", _kommando, v)
	_knopf("Neulade-Serie starten", _serie_start, v)
	_knopf("Marke setzen", _marke, v)
	var g := GridContainer.new()
	g.columns = 3
	g.add_theme_constant_override("h_separation", 12)
	v.add_child(g)
	for t in ["Prüfung", "Weg A", "Weg B"]:
		_text(t, 14, g).autowrap_mode = TextServer.AUTOWRAP_OFF
	for art in ARTEN:
		var l := _text(art[1], 14, g)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var ca := _text("–", 14, g)
		var cb := _text("–", 14, g)
		ca.autowrap_mode = TextServer.AUTOWRAP_OFF
		cb.autowrap_mode = TextServer.AUTOWRAP_OFF
		zellen[art[0]] = [ca, cb]
	browser = _text("", 13, v)
	_knopf("Ergebnis senden", _senden, v)
