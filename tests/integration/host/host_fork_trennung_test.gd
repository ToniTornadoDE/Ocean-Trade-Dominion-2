## Story simulationskern/075: Keine Rechenkopie des Kerns berührt die echte Welt. Geprüft wird mit dem echten Host nach
## einem Neuladen, für alle Arten von Kopien (Prognose, geladener Zwischenstand, Kontrollverlauf daraus):
## - Struktur: Von den Systemen und Ports der Kopie führt kein Verweis zu einem System oder einer API des Hauptverlaufs.
## - Wirkung: Kein Kommando in einer Kopie und keine 48 Stunden Rechnung ändern einen Abschnitt des Hauptverlaufs.
## Systeme und Kommandoarten kommen aus dem Kern selbst. Ein neues System ist damit erfasst; eine neue Kommandoart ohne
## Nutzdaten in [method _kandidaten] lässt den Test scheitern.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const UHR_START_S: int = 1_700_000_000
const VERZUG_MS: int = 1000
const LAUF_S: int = 48 * 3600
const VIEWPORT: Vector2i = Vector2i(390, 844)
const MAX_SCHRITTE: int = 60
const KREDIT: int = 100
const SEED_BYTES: PackedByteArray = [1, 2, 3, 4]
const SPIELER: int = KommandoDienst.BESITZER_SPIELER

var _adapter: FakeAdapter = null
var _uhr_us: int = 0
var _max_fps_vorher: int = 0
var _groesse_vorher: Vector2i = Vector2i.ZERO


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_groesse_vorher = get_tree().root.size
	get_tree().root.size = VIEWPORT
	_adapter = FakeAdapter.new()
	_adapter.ist_app = true
	_uhr_us = 0


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher
	get_tree().root.size = _groesse_vorher


func _hauptszene() -> Host:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return UHR_START_S
		e.zufall_quelle = func() -> PackedByteArray: return SEED_BYTES
		e.scheiben_zeit = func() -> int:
			_uhr_us += 1000
			return _uhr_us
		e.scheibe_uhr = e.scheiben_zeit
		e.sichtbar_uhr_ms = func() -> int: return 0
		e.tag_quelle = func(_name: StringName) -> bool: return false
		e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
		e.adapter_fabrik = func() -> SpeicherAdapter: return _adapter
		(e.einstieg_quelle as EinstiegFortschritt).teil1_setzen(true)
	add_child(host)
	return auto_free(host)


func _bild() -> void:
	_adapter.vorruecken(VERZUG_MS)
	await get_tree().process_frame


func _bis_live(host: Host) -> void:
	for _i: int in MAX_SCHRITTE:
		if host.start_ergebnis().kern.zustand() == KernZustand.LIVE:
			break
		await _bild()
	assert_str(String(host.start_ergebnis().kern.zustand())).is_equal("live")


# Gründet, setzt die Schiffszahl auf 0 (Eingriff mit Zwischenstand), versteckt, schließt und lädt neu.
func _nach_neuladen() -> Host:
	var host: Host = _hauptszene()
	host.start_ergebnis().einstieg.gruendung_blatt_abgeglitten()
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZUG_MS)
	assert_bool(host.gruendung_bestaetigen("Nordsee Linie", &"blau", 3)).is_true()
	await get_tree().process_frame
	await _bis_live(host)
	for _i: int in 4:
		await _bild()
	var kern: Kern = host.start_ergebnis().kern
	var k: Kommando = _kandidaten(host, SchiffeApi.ART_SCHIFFSZAHL_SETZEN)[0]
	k.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = 1
	kern.zwischenstand_ablauf().senden(k, UHR_START_S)
	for _i: int in 4:
		await _bild()
	assert_int(kern.kontroll_verwaltung().zwischenstand_anzahl()).is_equal(1)
	kern.sichtbarkeit_setzen(false)
	for _i: int in MAX_SCHRITTE:
		_adapter.vorruecken(VERZUG_MS)
	remove_child(host)
	host.free()
	await get_tree().process_frame
	host = _hauptszene()
	await _bis_live(host)
	assert_str(String(host.start_ergebnis().kern.lade_grund())).is_empty()
	assert_int(host.start_ergebnis().kern.kontroll_verwaltung().zwischenstand_anzahl()).is_equal(1)
	return host


func _geladener_zwischenstand(host: Host) -> KernFork:
	var verwaltung: KontrollVerwaltung = host.start_ergebnis().kern.kontroll_verwaltung()
	var stand: KontrollVerwaltung.Zwischenstand = (verwaltung.get(&"_zwischenstaende") as Array)[0]
	# Den Datensatz liest die Verwaltung sonst erst beim ersten Kontrollversuch.
	if stand.fork == null:
		assert_bool(verwaltung.call(&"_dekodieren", stand) as bool).is_true()
	return stand.fork


# Je Art eine frische Kopie; `zwischenstand` ist die Vorlage der Kontrollverläufe selbst.
func _kopie(host: Host, art: StringName) -> KernFork:
	match art:
		&"prognose":
			return host.start_ergebnis().kern.fork(&"prognose", 1)
		&"zwischenstand":
			return _geladener_zwischenstand(host)
	return KernFork.erzeugen(&"kontrolle", KernFork.KEIN_ERSATZ, _geladener_zwischenstand(host).als_verlauf())


func _kommando(art: StringName, nutzdaten: Dictionary) -> Kommando:
	var k: Kommando = Kommando.new()
	k.besitzer = SPIELER
	k.art = art
	k.nutzdaten = nutzdaten
	return k


# Mögliche Kommandos des Spielers zur [param art]; das erste, das die Kopie annimmt, gilt.
func _kandidaten(host: Host, art: StringName) -> Array[Kommando]:
	var aus: Array[Kommando] = []
	var befund: LadeBefund = host.start_ergebnis().befund
	var haefen: Array = Array(befund.regeln.welt.haefen())
	var linie: int = 0
	var netz: LiniennetzLesesicht = host.start_ergebnis().kern.lesesicht_register().sicht(&"liniennetz") as LiniennetzLesesicht
	for l: LiniennetzLesesicht.LinienSicht in netz.linien():
		if l.besitzer == SPIELER:
			linie = l.quelle
			break
	match art:
		SchiffeApi.ART_SCHIFFSZAHL_SETZEN:
			for soll: int in 3:
				aus.append(_kommando(art, {SchiffeApi.NUTZ_LINIE: linie, SchiffeApi.NUTZ_SOLL: soll}))
		Liniennetz.ART_TAKT_SETZEN:
			for stufe: int in 5:
				aus.append(_kommando(art, {Liniennetz.NUTZ_LINIE: linie, Liniennetz.NUTZ_STUFE: stufe}))
		Liniennetz.ART_LINIE_AUFLOESEN:
			aus.append(_kommando(art, {Liniennetz.NUTZ_LINIE: linie}))
		Engpass.ART_GRUNDSATZ_SETZEN:
			for fach: StringName in HostZeitrafferNamen.FAECHER:
				for wahl: StringName in EngpassZustand.wahlen_des_fachs(fach):
					aus.append(_kommando(art, {Engpass.NUTZ_FACH: String(fach), Engpass.NUTZ_WAHL: String(wahl)}))
		Investitionen.ART_KAI_KAUFEN:
			for hafen: int in haefen:
				for zahl: int in range(1, 4):
					aus.append(_kommando(art, Investitionen.kai_nutzdaten(hafen, zahl,
							befund.investitionen_regeldaten.kai_preis())))
		Investitionen.ART_LINIE_KAUFEN:
			for a: int in haefen:
				for b: int in haefen:
					for stufe: int in 5:
						var n: Dictionary = Investitionen.linie_nutzdaten([a, b], stufe,
								InvestitionenFormeln.kaufpreis_linie(befund.investitionen_regeldaten))
						n[KommandoDienst.NUTZ_EINGRIFF] = 1
						aus.append(_kommando(art, n))
		Investitionen.ART_REGION_ERSCHLIESSEN:
			for region: int in 20:
				aus.append(_kommando(art, {Investitionen.NUTZ_REGION: region}))
		InvestitionenKauf.ART_SCHIFF_KAUFEN:
			for klasse: int in 6:
				for hafen: int in haefen:
					aus.append(_kommando(art, {InvestitionenKauf.NUTZ_KLASSE: klasse, InvestitionenKauf.NUTZ_HAFEN: hafen,
							InvestitionenKauf.NUTZ_STAMM_NEU: 1}))
		Wirtschaft.KOMMANDO_KREDIT_AUFNEHMEN, Wirtschaft.KOMMANDO_KREDIT_TILGEN:
			aus.append(_kommando(art, {Wirtschaft.NUTZ_BETRAG: KREDIT}))
	return aus


# Sendet das erste angenommene Kommando der Art; liefert sonst die Gründe.
func _senden(host: Host, fork: KernFork, art: StringName) -> String:
	var gruende: Dictionary = {}
	for k: Kommando in _kandidaten(host, art):
		var e: PruefErgebnis = fork.kommandos.kommando_senden(k)
		if e.angenommen:
			return ""
		gruende[e.grund] = true
	return "%s: kein Kommando angenommen %s" % [art, gruende.keys()]


# Abschnitte des Hauptverlaufs als Hashwert je Schlüssel.
func _welt(host: Host) -> Dictionary:
	var summen: Dictionary = {"fehler": host.start_ergebnis().kern.fehler_wert()}
	for s: AbschnittSchreiber in host.start_ergebnis().kern.abschnitte_schreiben(true):
		summen[String(s.schluessel)] = hash(s.werte())
	return summen


# Systeme des Hauptverlaufs und ihre APIs, mit Namen.
func _echte(host: Host) -> Dictionary:
	var echte: Dictionary = {}
	var verlauf: KernFork.Verlauf = host.start_ergebnis().kern.get(&"_verlauf") as KernFork.Verlauf
	for system: Fachsystem in verlauf.systeme:
		echte[system.get_instance_id()] = "System %s" % system.schluessel()
		if system.has_method(&"api"):
			echte[(system.call(&"api") as Object).get_instance_id()] = "API %s" % system.schluessel()
	return echte


# Alle Wege von [param wurzeln] zu einem Objekt aus [param echte]: Skriptvariablen, Listen, Wörterbücher und Callables.
func _wege(wurzeln: Dictionary, echte: Dictionary) -> PackedStringArray:
	var funde: PackedStringArray = PackedStringArray()
	var gesehen: Dictionary = {}
	var offen: Array = []
	for name: String in wurzeln:
		offen.append([name, wurzeln[name]])
	while not offen.is_empty():
		var paar: Array = offen.pop_back()
		var pfad: String = paar[0]
		var wert: Variant = paar[1]
		match typeof(wert):
			TYPE_CALLABLE:
				offen.append([pfad + "()", (wert as Callable).get_object()])
				if (wert as Callable).is_custom():
					continue
				for a: Variant in (wert as Callable).get_bound_arguments():
					offen.append([pfad + "(bind)", a])
			TYPE_ARRAY:
				for i: int in (wert as Array).size():
					offen.append(["%s[%d]" % [pfad, i], wert[i]])
			TYPE_DICTIONARY:
				for s: Variant in wert:
					offen.append(["%s[%s]" % [pfad, s], wert[s]])
			TYPE_OBJECT:
				if not is_instance_valid(wert) or gesehen.has((wert as Object).get_instance_id()):
					continue
				var id: int = (wert as Object).get_instance_id()
				gesehen[id] = true
				if echte.has(id):
					funde.append("%s -> %s" % [pfad, echte[id]])
					continue
				if wert is Script or wert is Node:
					continue
				for p: Dictionary in (wert as Object).get_property_list():
					if int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE:
						offen.append(["%s.%s" % [pfad, p["name"]], (wert as Object).get(p["name"])])
	return funde


# AC-3: Kein Verweis aus einer Kopie in die echte Welt.
func test_kopien_nach_neuladen_verweisen_nie_auf_den_hauptverlauf() -> void:
	var host: Host = await _nach_neuladen()
	var echte: Dictionary = _echte(host)
	for art: StringName in [&"prognose", &"zwischenstand", &"kontrolle"]:
		var fork: KernFork = _kopie(host, art)
		var wurzeln: Dictionary = {"kommandos": fork.kommandos, "lesesichten": fork.lesesichten, "register": fork.register,
				"fork": fork}
		for system: Fachsystem in fork.systeme():
			wurzeln[String(system.schluessel())] = system
		assert_array(Array(_wege(wurzeln, echte))).override_failure_message(
				"%s: %s" % [art, "\n".join(_wege(wurzeln, echte))]).is_empty()


# AC-4: Jede Kommandoart in jeder Kopie, danach 48 Stunden Rechnung: Alle Abschnitte des Hauptverlaufs bleiben, auch die Kasse.
func test_kein_kommando_in_einer_kopie_aendert_die_echte_welt(art: StringName,
		_test_parameters := [[&"prognose"], [&"kontrolle"]]) -> void:
	var host: Host = await _nach_neuladen()
	var vorher: Dictionary = _welt(host)
	assert_bool(vorher.has("wirtschaft")).is_true()
	var arten: Array[StringName] = []
	for system: Fachsystem in (host.start_ergebnis().kern.get(&"_verlauf") as KernFork.Verlauf).systeme:
		arten.append_array(system.kommandoarten())
	assert_int(arten.size()).is_greater(0)
	for kommandoart: StringName in arten:
		var fork: KernFork = _kopie(host, art)
		if kommandoart == Wirtschaft.KOMMANDO_KREDIT_TILGEN:
			assert_str(_senden(host, fork, Wirtschaft.KOMMANDO_KREDIT_AUFNEHMEN)).is_empty()
			fork.bis(fork.spielzeit_s() + 1)
		assert_str(_senden(host, fork, kommandoart)).is_empty()
		fork.bis(fork.spielzeit_s() + LAUF_S)
		assert_int(fork.fehler_wert()).override_failure_message("%s: Fehler im Fork" % kommandoart).is_equal(0)
		var nachher: Dictionary = _welt(host)
		for name: String in vorher:
			assert_int(nachher[name] as int).override_failure_message("%s in %s ändert Abschnitt %s der echten Welt"
					% [kommandoart, art, name]).is_equal(vorher[name] as int)
