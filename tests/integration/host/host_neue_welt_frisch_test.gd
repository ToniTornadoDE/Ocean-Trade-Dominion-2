## „Neue Welt“ über einer laufenden Welt (ADR-0001 Entscheidung 7: der Kern verwirft die alte Welt; ADR-0005 §1:
## `startzustand_anlegen` beginnt mit einem leeren Abschnitt). Eine Welt läuft einige Tage mit Spielerkommando und KI, dann
## gründet derselbe Host neu. Der Stand muss dem einer Gründung in einem frischen Host zur selben Zeit gleichen: alle
## Abschnitte samt Warteschlange, Besitz und Zufall, das Log, die Lesesichten und der innere Stand der Fachsysteme, auch
## was in keinem Abschnitt steht (Caches, Termine). Danach laufen beide Welten gleich weiter, auch nach dem Neuladen.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const UHR_START_S: int = 1_700_000_000
const VERZUG_MS: int = 1000
const TAG_S: int = 86_400
## Alter der alten Welt: genug für Fracht, fahrende Schiffe, KI-Züge und Ereignisse. Kein ganzer Tag, damit Termine auffallen.
const ALTER_S: int = 5 * TAG_S + 12_345
const UHR_SCHRITT_US: int = 1000
const MAX_SCHRITTE: int = 3000
const LOG_MAX: int = 100_000
const SEED_BYTES: PackedByteArray = [1, 2, 3, 4]
const VIEWPORT: Vector2i = Vector2i(390, 844)
## Zählt, wie oft der Wegplan rechnete (Test-Naht, ADR-0008); kein Stand der Welt.
const KEIN_WELTSTAND: Array[String] = ["_rechnungen"]

var _adapter: FakeAdapter = null
var _uhr_s: int = UHR_START_S
var _uhr_us: int = 0
var _max_fps_vorher: int = 0
var _groesse_vorher: Vector2i = Vector2i.ZERO


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_groesse_vorher = get_tree().root.size
	get_tree().root.size = VIEWPORT
	_uhr_s = UHR_START_S
	_uhr_us = 0


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher
	get_tree().root.size = _groesse_vorher


func _hauptszene(adapter: FakeAdapter) -> Host:
	_adapter = adapter
	_adapter.ist_app = true
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return _uhr_s
		# Fester Welt-Seed: Zwei Gründungen zur selben Zeit ergeben dieselbe Welt.
		e.zufall_quelle = func() -> PackedByteArray: return SEED_BYTES
		e.scheiben_zeit = func() -> int:
			_uhr_us += UHR_SCHRITT_US
			return _uhr_us
		e.scheibe_uhr = e.scheiben_zeit
		e.sichtbar_uhr_ms = func() -> int: return 0
		e.tag_quelle = func(_name: StringName) -> bool: return false
		e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
		e.adapter_fabrik = func() -> SpeicherAdapter: return adapter
		(e.einstieg_quelle as EinstiegFortschritt).teil1_setzen(true)
	add_child(host)
	return auto_free(host)


func _bild() -> void:
	_adapter.vorruecken(VERZUG_MS)
	await get_tree().process_frame


func _kern(host: Host) -> Kern:
	return host.start_ergebnis().kern


func _bis_uhr(host: Host) -> void:
	for _i: int in MAX_SCHRITTE:
		await _bild()
		if _kern(host).zustand() == KernZustand.LIVE and _kern(host).spielzeit_s() == _uhr_s:
			break
	assert_str(String(_kern(host).zustand())).is_equal("live")
	assert_int(_kern(host).spielzeit_s()).is_equal(_uhr_s)


func _gruenden(host: Host) -> void:
	assert_bool(host.gruendung_bestaetigen("Nordsee Linie", &"blau", 3)).is_true()
	await get_tree().process_frame
	await _bis_uhr(host)
	for _i: int in 4:
		await _bild()


func _frisch_gegruendet() -> Host:
	var host: Host = _hauptszene(FakeAdapter.new())
	host.start_ergebnis().einstieg.gruendung_blatt_abgeglitten()
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZUG_MS)
	await _gruenden(host)
	return host


# Zweites Schiff, zweite Linie und neuer Takt gibt es ohne Geld nicht; ein neuer Takt der Startlinie reicht als Kommando.
func _takt_aendern(host: Host) -> void:
	var netz: LiniennetzLesesicht = _kern(host).lesesicht_register().sicht(&"liniennetz") as LiniennetzLesesicht
	var k: Kommando = Kommando.new()
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.art = Liniennetz.ART_TAKT_SETZEN
	for l: LiniennetzLesesicht.LinienSicht in netz.linien():
		if l.besitzer == KommandoDienst.BESITZER_SPIELER:
			k.nutzdaten = {Liniennetz.NUTZ_LINIE: l.quelle, Liniennetz.NUTZ_STUFE: 0 if l.takt_stufe != 0 else 1}
			break
	await _senden(host, k)


func _grundsatz_aendern(host: Host) -> void:
	var k: Kommando = Kommando.new()
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.art = Engpass.ART_GRUNDSATZ_SETZEN
	k.nutzdaten = {Engpass.NUTZ_FACH: "am_kai", Engpass.NUTZ_WAHL: String(EngpassZustand.AM_KAI_WAHLEN[1])}
	await _senden(host, k)


func _senden(host: Host, k: Kommando) -> void:
	var vorher: int = _kern(host).lesesicht_port().log_lesen(0, LOG_MAX).size()
	_kern(host).zwischenstand_ablauf().senden(k, _uhr_s)
	for _i: int in 6:
		await _bild()
	assert_int(_kern(host).lesesicht_port().log_lesen(0, LOG_MAX).size()).is_greater(vorher)


func _alte_welt() -> Host:
	var host: Host = await _frisch_gegruendet()
	_uhr_s += TAG_S
	await _bis_uhr(host)
	await _takt_aendern(host)
	await _grundsatz_aendern(host)
	_uhr_s = UHR_START_S + ALTER_S
	await _bis_uhr(host)
	# Noch in keinem Platz: Der Eintrag liegt bei der Gründung im Journal und darf nicht in die neue Welt wandern.
	await _takt_aendern(host)
	# Ohne diese Reste bewiese der Vergleich nichts.
	var fracht: Fracht = _modul(host, &"fracht") as Fracht
	assert_int(fracht.zustand().ladungen_anzahl()).is_greater(0)
	return host


func _neue_welt(host: Host) -> void:
	assert_bool(host.start_ergebnis().einstieg.neue_welt_bei_bestehender_welt()).is_true()
	assert_bool(host.start_ergebnis().einstieg.neue_welt_streifen_bestaetigt()).is_true()
	await _gruenden(host)


func _schliessen(host: Host) -> void:
	remove_child(host)
	host.free()
	await get_tree().process_frame


func _modul(host: Host, schluessel: StringName) -> Fachsystem:
	for m: Fachsystem in _kern(host).module_in_ordnung():
		if m.schluessel() == schluessel:
			return m
	return null


# Alles, was die Welt ausmacht, je Teil als Text; so nennt ein Fehlschlag den Teil.
func _stand(host: Host) -> Dictionary[String, String]:
	var kern: Kern = _kern(host)
	var r: Dictionary[String, String] = {}
	for a: AbschnittSchreiber in kern.abschnitte_schreiben(true):
		r["abschnitt " + String(a.schluessel)] = str(a.werte())
	r["laufzeit"] = str([kern.spielzeit_s(), kern.gruendungszeit_s(), kern.welt_seed(), kern.fehler_wert()])
	r["log"] = _abbild(kern.lesesicht_port().log_lesen(0, LOG_MAX), [])
	r["zufall"] = _abbild(kern.zufall_zustand(), [])
	var register: LesesichtRegister = kern.lesesicht_register()
	for m: Fachsystem in kern.module_in_ordnung():
		r["lesesicht " + String(m.schluessel())] = _abbild(register.sicht(m.schluessel()), [])
		r["system " + String(m.schluessel())] = _abbild(m, [])
	return r


# Text eines Werts samt aller Skriptvariablen der Objekte darin. Rückrufe und Knoten zählen nicht, ein schon besuchtes
# Objekt steht als Nummer. Verweise auf den Kern und auf andere Fachsysteme enden dort: Jedes hat seinen eigenen Teil.
func _abbild(wert: Variant, besucht: Array) -> String:
	match typeof(wert):
		TYPE_CALLABLE, TYPE_SIGNAL:
			return "-"
		TYPE_ARRAY:
			var teile: PackedStringArray = []
			for w: Variant in wert:
				teile.append(_abbild(w, besucht))
			return "[%s]" % ", ".join(teile)
		TYPE_DICTIONARY:
			var paare: PackedStringArray = []
			for k: Variant in wert:
				paare.append("%s: %s" % [_abbild(k, besucht), _abbild(wert[k], besucht)])
			paare.sort()
			return "{%s}" % ", ".join(paare)
		TYPE_OBJECT:
			return _objekt_abbild(wert, besucht)
	return str(wert)


func _objekt_abbild(wert: Variant, besucht: Array) -> String:
	if not is_instance_valid(wert):
		return "null"
	if not (wert is RefCounted) or wert is Kern or wert is LesesichtRegister or wert is WeakRef \
			or (wert is Fachsystem and not besucht.is_empty()):
		return "<Verweis>"
	var nummer: int = besucht.find(wert)
	if nummer >= 0:
		return "<%d>" % nummer
	besucht.append(wert)
	var felder: PackedStringArray = []
	for p: Dictionary in (wert as Object).get_property_list():
		if p["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE and not KEIN_WELTSTAND.has(p["name"]):
			felder.append("%s=%s" % [p["name"], _abbild((wert as Object).get(p["name"]), besucht)])
	return "(%s)" % ", ".join(felder)


func _gleich(ist: Dictionary[String, String], soll: Dictionary[String, String], wann: String) -> void:
	assert_array(ist.keys()).is_equal(soll.keys())
	var anders: PackedStringArray = []
	for teil: String in soll:
		if ist[teil] != soll[teil]:
			var i: int = 0
			while i < mini(ist[teil].length(), soll[teil].length()) and ist[teil][i] == soll[teil][i]:
				i += 1
			anders.append("%s: ist …%s soll …%s" % [teil, ist[teil].substr(maxi(0, i - 60), 140), soll[teil].substr(maxi(0, i - 60), 140)])
	assert_int(anders.size()).override_failure_message("%s, Reste der alten Welt:\n%s" % [wann, "\n".join(anders)]).is_equal(0)


func test_neue_welt_gleicht_einer_frischen_gruendung() -> void:
	# Arrange: gelaufene Welt; ihr Speicher bleibt für das Neuladen
	var host: Host = await _alte_welt()
	var speicher: FakeAdapter = _adapter

	# Act: im selben Host neu gründen, danach zwei Tage weiter
	await _neue_welt(host)
	var gegruendet: Dictionary[String, String] = _stand(host)
	_uhr_s += 2 * TAG_S
	await _bis_uhr(host)
	var gelaufen: Dictionary[String, String] = _stand(host)
	await _schliessen(host)
	host = _hauptszene(speicher)
	await _bis_uhr(host)
	var geladen: Dictionary[String, String] = _stand(host)
	await _schliessen(host)

	# Assert: dieselben Schritte in einem frischen Host mit leerem Speicher
	_uhr_s = UHR_START_S + ALTER_S
	var frisch: Host = await _frisch_gegruendet()
	_gleich(gegruendet, _stand(frisch), "nach der Gründung")
	_uhr_s += 2 * TAG_S
	await _bis_uhr(frisch)
	_gleich(gelaufen, _stand(frisch), "zwei Tage später")
	var frischer_speicher: FakeAdapter = _adapter
	await _schliessen(frisch)
	frisch = _hauptszene(frischer_speicher)
	await _bis_uhr(frisch)
	_gleich(geladen, _stand(frisch), "nach dem Neuladen")


# Nur die Fachsysteme: ihr Abschnitt und ihre Lesesicht. Den Kern sperrt die gescheiterte Gründung bis zum Neuladen.
func _fachstand(host: Host) -> Dictionary[String, String]:
	var r: Dictionary[String, String] = {}
	var register: LesesichtRegister = _kern(host).lesesicht_register()
	for m: Fachsystem in _kern(host).module_in_ordnung():
		var a: AbschnittSchreiber = AbschnittSchreiber.new()
		m.abschnitt_schreiben(a)
		r["abschnitt " + String(m.schluessel())] = str(a.werte())
		r["lesesicht " + String(m.schluessel())] = _abbild(register.sicht(m.schluessel()), [])
	return r


func _scheitern_lassen(host: Host) -> void:
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.ONABORT, VERZUG_MS)
	assert_bool(host.gruendung_bestaetigen("Nordsee Linie", &"blau", 3)).is_true()
	for _i: int in 20:
		await _bild()
	assert_str(String(_kern(host).kern_status().grund)).is_equal(String(GruendungAblauf.GRUND_GESCHEITERT))


# ADR-0001 Entscheidung 7 Punkt 4: Der Kern verwirft den neuen Startzustand; die Lesesichten bleiben bis zum Neuladen leer.
func test_gescheiterte_gruendung_laesst_keinen_startzustand_stehen() -> void:
	# Arrange: Stand eines Hosts ohne Welt
	var host: Host = _hauptszene(FakeAdapter.new())
	host.start_ergebnis().einstieg.gruendung_blatt_abgeglitten()
	await _bild()
	# Die Uhr behält der Kern auch nach dem Scheitern (Gründungszeit: Uhr minus Vorlauf); hier zählt nur der Stand der
	# Fachsysteme.
	var befund: LadeBefund = host.start_ergebnis().befund
	_kern(host)._spielzeit.zuruecksetzen(_uhr_s - Investitionen.vorlauf_s(befund.regeln.welt,
			befund.identitaet_regeldaten.spieler_heimathafen, SchiffeFormeln.reise_quelle(befund.schiffe_regeldaten)))
	var leer: Dictionary[String, String] = _fachstand(host)

	# Act + Assert: erste Gründung scheitert
	await _scheitern_lassen(host)
	_gleich(_fachstand(host), leer, "nach gescheiterter erster Gründung")
	await _schliessen(host)

	# Act + Assert: „Neue Welt“ über einer laufenden Welt scheitert
	host = await _alte_welt()
	assert_bool(host.start_ergebnis().einstieg.neue_welt_bei_bestehender_welt()).is_true()
	assert_bool(host.start_ergebnis().einstieg.neue_welt_streifen_bestaetigt()).is_true()
	await _scheitern_lassen(host)
	var ist: Dictionary[String, String] = _fachstand(host)
	for teil: String in leer:
		if teil.begins_with("abschnitt "):
			assert_str(ist[teil]).override_failure_message("Rest: " + teil + " " + ist[teil].left(200)).is_equal(leer[teil])
	# Im selben Kern gibt es keinen zweiten Versuch; der nächste beginnt nach dem Neuladen der Seite mit neuen Systemen.
	assert_int(_kern(host).welt_gruenden(Gruendung.new())).is_equal(-1)
