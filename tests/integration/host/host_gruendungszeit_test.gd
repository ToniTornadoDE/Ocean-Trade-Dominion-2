## Story spielstand/054: Gründungszeit im Platzkopf mit dem echten Host (Spielstand Regel 4, AC-25, ADR-0002 §7).
## Rundlauf einer neuen Welt, Plätze der Formatversionen 0 und 1 und der Import eines alten Exports. Die alten Plätze
## entstehen aus einer wirklich gelaufenen Welt ([FormatAltFixture]), damit Welt-Seed und Weltplan echt sind.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const UHR_START_S: int = 1_700_000_000
const VERZUG_MS: int = 1000
## Drei Tage: genug für mehrere Planungen und ein aktives Ereignis; aufgeräumte prüft der Unit-Test.
const ALTER_S: int = 3 * 86400
const UHR_SCHRITT_US: int = 1000
const MAX_SCHRITTE: int = 3000
const SEED_BYTES: PackedByteArray = [1, 2, 3, 4]
const VIEWPORT: Vector2i = Vector2i(390, 844)

var _adapter: FakeAdapter = null
var _uhr_s: int = UHR_START_S
var _uhr_us: int = 0
var _max_fps_vorher: int = 0
var _groesse_vorher: Vector2i = Vector2i.ZERO
var _einstieg: EinstiegFortschritt = null
var _neu_geladen: int = 0
## Gründungssekunde der Welt: Bestätigung minus Vorlauf (investitionen/018), aus den Regeldaten gerechnet.
var _gruendung_s: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_groesse_vorher = get_tree().root.size
	get_tree().root.size = VIEWPORT
	_adapter = FakeAdapter.new()
	_adapter.ist_app = true
	_uhr_s = UHR_START_S
	_uhr_us = 0
	_neu_geladen = 0


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher
	get_tree().root.size = _groesse_vorher


func _hauptszene() -> Host:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return _uhr_s
		# Fester Welt-Seed: Zwei Gründungen ergeben dieselbe Welt.
		e.zufall_quelle = func() -> PackedByteArray: return SEED_BYTES
		e.scheiben_zeit = func() -> int:
			_uhr_us += UHR_SCHRITT_US
			return _uhr_us
		e.scheibe_uhr = e.scheiben_zeit
		# Fester Stand: Fristen und Lücken-Erkennung hängen nicht an der Last des Rechners.
		e.sichtbar_uhr_ms = func() -> int: return 0
		e.tag_quelle = func(_name: StringName) -> bool: return false
		e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
		e.neu_laden = func() -> void: _neu_geladen += 1
		e.adapter_fabrik = func() -> SpeicherAdapter: return _adapter
		_einstieg = e.einstieg_quelle as EinstiegFortschritt
		_einstieg.teil1_setzen(true)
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


# Gründet und lässt beide Plätze bestätigen; danach ruht der Speicher.
func _gegruendet() -> Host:
	var host: Host = _hauptszene()
	host.start_ergebnis().einstieg.gruendung_blatt_abgeglitten()
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZUG_MS)
	assert_bool(host.gruendung_bestaetigen("Nordsee Linie", &"blau", 3)).is_true()
	var befund: LadeBefund = host.start_ergebnis().befund
	var vorlauf_s: int = Investitionen.vorlauf_s(befund.regeln.welt, befund.identitaet_regeldaten.spieler_heimathafen,
			SchiffeFormeln.reise_quelle(befund.schiffe_regeldaten))
	assert_int(vorlauf_s).is_greater(0)
	_gruendung_s = _uhr_s - vorlauf_s
	await get_tree().process_frame
	await _bis_live(host)
	for _i: int in 4:
		await _bild()
	return host


# Alter der Welt nach [method _gelaufene_welt]: Laufzeit seit der Bestätigung plus Vorlauf.
func _alter_s() -> int:
	return ALTER_S + UHR_START_S - _gruendung_s


func _schliessen(host: Host) -> void:
	remove_child(host)
	host.free()
	await get_tree().process_frame


func _neu_laden() -> Host:
	var host: Host = _hauptszene()
	await _bis_live(host)
	assert_str(String(host.start_ergebnis().kern.lade_grund())).is_empty()
	return host


func _platz(name: String) -> LadePipeline.GelesenerPlatz:
	return LadePipeline.platz_pruefen(StringName(name), _roh(name))


func _roh(name: String) -> PackedByteArray:
	return _adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, name.to_utf8_buffer())


# Ersetzt beide gespeicherten Plätze durch dieselben in der Formatversion [param version].
func _plaetze_altern(version: int) -> void:
	for name: String in ["A", "B"]:
		_adapter._ablegen(AdapterFormat.STORE_PLAETZE, name.to_utf8_buffer(), FormatAltFixture.alt_aus(_roh(name), version))
		assert_int(_roh(name).decode_s64(4)).is_equal(version)
		assert_int(_platz(name).gruendungszeit).is_equal(0)


# Eine Welt, die [constant ALTER_S] gelaufen ist; danach ist der Host geschlossen und der Stand gesichert.
func _gelaufene_welt() -> void:
	var host: Host = await _gegruendet()
	assert_int(host.start_ergebnis().kern.gruendungszeit_s()).is_equal(_gruendung_s)
	_uhr_s += ALTER_S
	for _i: int in MAX_SCHRITTE:
		await _bild()
		if host.start_ergebnis().kern.spielzeit_s() >= _uhr_s and host.start_ergebnis().kern.zustand() == KernZustand.LIVE:
			break
	assert_int(host.start_ergebnis().kern.spielzeit_s()).is_equal(_uhr_s)
	await _sichern(host)
	await _schliessen(host)


# Verstecken und Zeigen, zweimal: Danach tragen beide Plätze den aktuellen Stand.
func _sichern(host: Host) -> void:
	for _i: int in 2:
		host.start_ergebnis().kern.sichtbarkeit_setzen(false)
		await _bild()
		await _bild()
		host.start_ergebnis().kern.sichtbarkeit_setzen(true)
		await _bild()


func _export_dauer(host: Host) -> int:
	var gezeigt: Array[int] = []
	var ablauf: HostSpielstandAblauf = host.start_ergebnis().spielstand_ablauf
	var merken: Callable = func(_n: String, _r: bool, _z: int, _s: int, dauer: int) -> void: gezeigt.append(dauer)
	ablauf.export_zeigen.connect(merken)
	ablauf.export_anbieten()
	ablauf.export_zeigen.disconnect(merken)
	return gezeigt[0]


func test_neue_welt_traegt_die_gruendungszeit_in_beiden_plaetzen_und_behaelt_sie() -> void:
	await _gelaufene_welt()
	for name: String in ["A", "B"]:
		assert_int(_platz(name).formatversion).is_equal(2)
		assert_int(_platz(name).gruendungszeit).is_equal(_gruendung_s)
	_uhr_s += 100
	var host: Host = await _neu_laden()
	assert_int(host.start_ergebnis().kern.gruendungszeit_s()).is_equal(_gruendung_s)
	await _sichern(host)
	assert_int(_platz("A").gruendungszeit).is_equal(_gruendung_s)
	assert_int(_platz("B").gruendungszeit).is_equal(_gruendung_s)
	assert_int(_export_dauer(host)).is_between(_alter_s(), _alter_s() + 200)


func test_alter_platz_rechnet_die_gruendung_beim_laden_zurueck_und_schreibt_sie(version: int, _test_parameters := [[0], [1]]) -> void:
	await _gelaufene_welt()
	_plaetze_altern(version)
	var host: Host = _hauptszene()
	await _bis_live(host)
	assert_int(host.start_ergebnis().kern.gruendungszeit_s()).override_failure_message("Version %d" % version) \
			.is_equal(_gruendung_s)
	await _sichern(host)
	for name: String in ["A", "B"]:
		assert_int(_roh(name).decode_s64(4)).is_equal(2)
		assert_int(_platz(name).gruendungszeit).is_equal(_gruendung_s)
	assert_int(_export_dauer(host)).is_equal(_alter_s())
	await _schliessen(host)


func test_ohne_eindeutiges_ergebnis_bleibt_die_gruendungszeit_unbekannt() -> void:
	var host: Host = await _gegruendet()
	var kern: Kern = host.start_ergebnis().kern
	# Kurz laufen lassen, bis die erste Planung ein Ereignis angelegt hat.
	_uhr_s += 60
	while kern.spielzeit_s() < _uhr_s:
		await _bild()
	for modul: Fachsystem in kern.module_in_ordnung():
		if modul is Ereignisse:
			var e: EreignisEintrag = (modul as Ereignisse).zustand().eintraege()[0]
			e.beginn += 1
			(modul as Ereignisse).zustand().eintrag_setzen(e)
	await _sichern(host)
	await _schliessen(host)
	_plaetze_altern(1)
	host = await _neu_laden()
	assert_int(host.start_ergebnis().kern.gruendungszeit_s()).is_equal(0)
	await _sichern(host)
	assert_int(_platz("A").gruendungszeit).is_equal(0)
	assert_int(_export_dauer(host)).is_equal(-1)


# Vor dem Laden ist die Gründungszeit des Exports unbekannt (Vergleich); nach Ersetzen und Laden steht sie fest.
func test_import_eines_alten_exports() -> void:
	await _gelaufene_welt()
	var export: SpielstandExport = SpielstandExport.new()
	export.platz_merken(&"A", FormatAltFixture.alt_aus(_roh("A"), 1), 0)
	var text: String = SpielstandExport.text_aus_block(export.exportieren())

	_adapter = FakeAdapter.new()
	_adapter.ist_app = true
	# Erwartet ist unten die Gründungszeit der exportierten Welt, nicht die der zweiten.
	var export_gruendung_s: int = _gruendung_s
	var host: Host = await _gegruendet()
	_gruendung_s = export_gruendung_s
	var o: Oberflaeche = host.start_ergebnis().oberflaeche.oberflaeche
	o.spielstand_import_text_geprueft.emit(text)
	await _bild()
	var texte: PackedStringArray = []
	for l: Node in o.find_children("*", "Label", true, false):
		if (l as Label).is_visible_in_tree():
			texte.append((l as Label).text)
	assert_str(" | ".join(texte)).contains("Spielzeit unbekannt")
	(o.find_child("Ausfuehren", true, false) as Button).pressed.emit()
	for _i: int in 6:
		await _bild()
	assert_int(_neu_geladen).is_equal(1)
	assert_int(_platz("A").gruendungszeit).is_equal(0)
	await _schliessen(host)

	host = await _neu_laden()
	assert_int(host.start_ergebnis().kern.gruendungszeit_s()).is_equal(_gruendung_s)
	await _sichern(host)
	assert_int(_platz("A").gruendungszeit).is_equal(_gruendung_s)
	assert_int(_platz("B").gruendungszeit).is_equal(_gruendung_s)
