## Prüft Abbrechen und die Wege über „neue Welt“ (Reederei-Identität Story 011; GDD Regeln 2 und 7, States „Laden gescheitert“
## und „Gründung“, AC-13 erster Teil, AC-19, AC-20; ADR-0007, ADR-0002 §16). Hauptszene mit Fake-Adapter und Fake-Uhr; der Fall
## und der Rückweg kommen vom [Einstieg]; das Blatt baut der Host.
## Datei-I/O und echter Kern, deshalb unter `tests/integration/`.
##
## Spion auf `Host.gruendung_bestaetigen`: Es setzt `_gruendung_vorgemerkt`; nach Abbrechen bleibt der Wert `null`, das Blatt
## hat nie `gruenden_getippt` gesendet, und der Adapter sah kein Beanspruchen und kein Schreiben mehr.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const UHR_START_S: int = 1_700_000_000
const SCHEIBEN_SCHRITT_US: int = 1000
const VERZUG_MS: int = 1000
const NAME: String = "Nordsee Linie"
const MAX_SCHRITTE: int = 14
const MELDUNGSCODES: Array[StringName] = [&"L4", &"L5", &"L6"]

var _adapter: FakeAdapter = null
var _uhr_us: int = 0
var _max_fps_vorher: int = 0
var _schreib_id: int = 5000
var _gruenden_signale: int = 0
var _abbrechen_signale: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_gruenden_signale = 0
	_abbrechen_signale = 0


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func _aufbauen(app: bool = true, vorher: Callable = Callable()) -> Host:
	_adapter = FakeAdapter.new()
	_adapter.ist_app = app
	_uhr_us = 0
	if vorher.is_valid():
		vorher.call()
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return UHR_START_S
		e.scheiben_zeit = func() -> int:
			_uhr_us += SCHEIBEN_SCHRITT_US
			return _uhr_us
		e.scheibe_uhr = e.scheiben_zeit
		e.tag_quelle = func(_name: StringName) -> bool: return false
		e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
		e.adapter_fabrik = func() -> SpeicherAdapter: return _adapter
	add_child(host)
	await get_tree().process_frame
	return auto_free(host)


func _platz_ablegen(name: String, bytes: PackedByteArray) -> void:
	_schreib_id += 1
	_adapter.schreiben(_schreib_id, AdapterFormat.STORE_PLAETZE, name.to_utf8_buffer(), bytes, 0)


# Ein Platz, den die Prüfung ablehnt: richtige Länge, falsche Kennung.
func _ungueltiger_platz(fuellung: int) -> PackedByteArray:
	var bytes: PackedByteArray = PlatzFormat.bauen(StFixture.kopf(), StFixture.abschnitte_mit_kern(), StFixture.uhr()).bytes
	bytes[0] = 0x58
	bytes[bytes.size() - 1] = fuellung
	return bytes


# Ein Platz, dessen Abschnitt `identitaet` eine höhere Version trägt als der Build.
func _platz_mit_neuerer_identitaet() -> PackedByteArray:
	var abschnitte: Dictionary = StFixture.abschnitte_mit_kern()
	abschnitte["identitaet"] = PlatzFormat.Abschnitt.new(99, {"name": "Nordlicht", "hausfarbe": "minze", "heimathafen": 1})
	return PlatzFormat.bauen(StFixture.kopf(), abschnitte, StFixture.uhr()).bytes


func _plaetze_bytes() -> Array[PackedByteArray]:
	var liste: Array[PackedByteArray] = []
	for n: String in ["A", "B"]:
		liste.append(_adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, n.to_utf8_buffer()))
	return liste


func _zugriffe(art: StringName) -> int:
	var n: int = 0
	for p: FakeAdapter.ProtokollEintrag in _adapter.protokoll():
		if p.art == art:
			n += 1
	return n


# Das Blatt kommt vom Host (Produktweg); der Test zählt nur `gruenden_getippt` und `abbrechen_getippt` mit.
func _blatt_vom_host(host: Host) -> Gruendungsblatt:
	var blatt: Gruendungsblatt = host.start_ergebnis().gruendungsblatt
	assert_object(blatt).is_not_null()
	blatt.gruenden_getippt.connect(func(_p: GruendungsblattZustand.Parameter) -> void: _gruenden_signale += 1)
	blatt.abbrechen_getippt.connect(func() -> void: _abbrechen_signale += 1)
	return blatt


func _name_eingeben(blatt: Gruendungsblatt, text: String) -> void:
	blatt.namensfeld().text = text
	blatt.namensfeld().text_changed.emit(text)


# Gründet über den Host und rückt die Fake-Zeit vor, bis der Einstieg übernommen hat (Karte).
func _welt_gruenden(host: Host) -> void:
	var einstieg: Einstieg = host.start_ergebnis().einstieg
	einstieg.gruendung_blatt_abgeglitten()
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZUG_MS)
	assert_bool(host.gruendung_bestaetigen(NAME, &"blau", 3)).is_true()
	await get_tree().process_frame
	for _i: int in MAX_SCHRITTE:
		if einstieg.bildschirm() == Verteilung.Bildschirm.KARTE:
			break
		_adapter.vorruecken(VERZUG_MS)
		await get_tree().process_frame
		await get_tree().process_frame
	assert_int(einstieg.bildschirm()).is_equal(Verteilung.Bildschirm.KARTE)
	_adapter.standard_plan = null


# AC-1 (GDD AC-20), erster Lauf: zwei ungültige Plätze.
func test_ac1_zwei_ungueltige_plaetze_zeigen_die_meldung_und_abbrechen_kehrt_dorthin_zurueck() -> void:
	var host: Host = await _aufbauen(true, func() -> void:
		_platz_ablegen("A", _ungueltiger_platz(1))
		_platz_ablegen("B", _ungueltiger_platz(2)))
	await _meldung_und_abbrechen_pruefen(host)


# AC-1 (GDD AC-20), zweiter Lauf: ein Platz mit einem Abschnitt `identitaet` höherer Version.
func test_ac1_neuere_identitaet_zeigt_die_meldung_und_abbrechen_kehrt_dorthin_zurueck() -> void:
	var host: Host = await _aufbauen(true, func() -> void:
		_platz_ablegen("A", _platz_mit_neuerer_identitaet()))
	await _meldung_und_abbrechen_pruefen(host)


func _meldung_und_abbrechen_pruefen(host: Host) -> void:
	var e: Host.Ergebnis = host.start_ergebnis()
	assert_str(String(e.fehler)).is_empty()
	# Beim Start öffnet kein Blatt; der Einstieg zeigt die Meldung mit „neue Welt“.
	assert_bool(MELDUNGSCODES.has(e.einstieg.wahl().code)).is_true()
	assert_int(e.einstieg.bildschirm()).is_equal(Verteilung.Bildschirm.MELDUNG)
	assert_object(e.gruendungsblatt).is_null()
	assert_bool(e.einstieg.wahl().hat_knopf(&"neue_welt")).is_true()
	assert_int(e.einstieg.gruendungsfall()).is_equal(GruendungsblattZustand.Fall.LEER)
	var plaetze: Array[PackedByteArray] = _plaetze_bytes()
	var beanspruchen: int = _zugriffe(FakeAdapter.ART_BEANSPRUCHEN)
	var schreiben: int = _zugriffe(FakeAdapter.ART_SCHREIBEN)
	var kern_zustand: StringName = e.kern.zustand()
	# „neue Welt“: das Blatt mit „Abbrechen“ links und „Reederei gründen“ rechts (GDD AC-19).
	assert_bool(e.einstieg.neue_welt_waehlen()).is_true()
	assert_int(e.einstieg.bildschirm()).is_equal(Verteilung.Bildschirm.GRUENDUNGSBLATT)
	assert_int(e.einstieg.gruendungsfall()).is_equal(GruendungsblattZustand.Fall.LADEN_GESCHEITERT)
	var blatt: Gruendungsblatt = _blatt_vom_host(host)
	await get_tree().process_frame
	assert_object(blatt.abbrechen_knopf()).is_not_null()
	assert_float(blatt.abbrechen_knopf().global_position.x).is_less(blatt.gruenden_knopf().global_position.x)
	# Eingaben, dann Abbrechen: zurück zur Meldung, nichts geschrieben, kein Dienst gerufen.
	_name_eingeben(blatt, NAME)
	blatt.abbrechen_tippen()
	assert_int(_abbrechen_signale).is_equal(1)
	assert_int(e.einstieg.bildschirm()).is_equal(Verteilung.Bildschirm.MELDUNG)
	assert_str(String(e.einstieg.zustand())).is_equal("meldung")
	assert_bool(e.einstieg.wahl().hat_knopf(&"neue_welt")).is_true()
	assert_object(e.gruendungsblatt).is_null()
	_keine_wirkung(host, plaetze, beanspruchen, schreiben)
	# Die Lesesicht der Identität ist über das Host-Ergebnis nicht erreichbar (ApiRegister nur per Matrix); der Kern bleibt unverändert.
	assert_str(String(e.kern.zustand())).is_equal(String(kern_zustand))
	# Die Meldung bietet „neue Welt“ weiter an, das Blatt öffnet wieder leer.
	assert_bool(e.einstieg.neue_welt_waehlen()).is_true()
	assert_int(e.einstieg.gruendungsfall()).is_equal(GruendungsblattZustand.Fall.LADEN_GESCHEITERT)


func _keine_wirkung(host: Host, plaetze: Array[PackedByteArray], beanspruchen: int, schreiben: int, aufrufe: int = 0) -> void:
	assert_array(_plaetze_bytes()).is_equal(plaetze)
	assert_int(_zugriffe(FakeAdapter.ART_BEANSPRUCHEN)).is_equal(beanspruchen)
	assert_int(_zugriffe(FakeAdapter.ART_SCHREIBEN)).is_equal(schreiben)
	# Spion auf `gruendung_bestaetigen` (AC-3): der Zähler des Hosts bleibt 0, nie ein Gründen-Signal.
	assert_int(host.bestaetigungs_aufrufe()).is_equal(aufrufe)
	assert_object(host.get("_gruendung_vorgemerkt")).is_null()
	assert_int(_gruenden_signale).is_equal(0)


# AC-2 (GDD AC-13, erster Teil): bestehende Welt, „neue Welt“, Abbrechen.
func test_ac2_abbrechen_bei_bestehender_welt_laesst_plaetze_und_generation_unveraendert() -> void:
	var host: Host = await _aufbauen(true)
	await _welt_gruenden(host)
	var e: Host.Ergebnis = host.start_ergebnis()
	var zustand_vorher: StringName = e.einstieg.zustand()
	var plaetze: Array[PackedByteArray] = _plaetze_bytes()
	assert_bool(plaetze[0].is_empty() and plaetze[1].is_empty()).is_false()
	var beanspruchen: int = _zugriffe(FakeAdapter.ART_BEANSPRUCHEN)
	var schreiben: int = _zugriffe(FakeAdapter.ART_SCHREIBEN)
	var aufrufe: int = host.bestaetigungs_aufrufe()
	assert_bool(e.einstieg.neue_welt_bei_bestehender_welt()).is_true()
	assert_int(e.einstieg.gruendungsfall()).is_equal(GruendungsblattZustand.Fall.BESTEHENDE_WELT)
	var blatt: Gruendungsblatt = _blatt_vom_host(host)
	await get_tree().process_frame
	assert_object(blatt.abbrechen_knopf()).is_not_null()
	assert_float(blatt.abbrechen_knopf().global_position.x).is_less(blatt.gruenden_knopf().global_position.x)
	_name_eingeben(blatt, "Andere Linie")
	blatt.abbrechen_tippen()
	assert_int(e.einstieg.bildschirm()).is_equal(Verteilung.Bildschirm.KARTE)
	assert_str(String(e.einstieg.zustand())).is_equal(String(zustand_vorher))
	assert_int(e.einstieg.gruendungsfall()).is_equal(GruendungsblattZustand.Fall.LEER)
	_keine_wirkung(host, plaetze, beanspruchen, schreiben, aufrufe)


# GDD AC-19: bei leerem Speicher gibt es kein „Abbrechen“.
func test_ac19_leerer_speicher_hat_kein_abbrechen() -> void:
	var host: Host = await _aufbauen(true)
	var e: Host.Ergebnis = host.start_ergebnis()
	assert_int(e.einstieg.gruendungsfall()).is_equal(GruendungsblattZustand.Fall.LEER)
	var blatt: Gruendungsblatt = _blatt_vom_host(host)
	assert_object(blatt.abbrechen_knopf()).is_null()
	assert_bool(e.einstieg.gruendung_abbrechen()).is_false()
	assert_int(e.einstieg.bildschirm()).is_equal(Verteilung.Bildschirm.GRUENDUNGSBLATT)


# GDD Regel 7: Im Fall „bestehende Welt“ beansprucht „Gründen“ erst nach dem Bestätigungsstreifen „Neue Welt“. Den Streifen baut eine
# spätere Story; hier ruft der Test `neue_welt_streifen_bestaetigt` an seiner Stelle.
func test_bestehende_welt_beansprucht_nur_nach_dem_streifen() -> void:
	var host: Host = await _aufbauen(true)
	await _welt_gruenden(host)
	var e: Host.Ergebnis = host.start_ergebnis()
	var beanspruchen: int = _zugriffe(FakeAdapter.ART_BEANSPRUCHEN)
	assert_bool(e.einstieg.neue_welt_bei_bestehender_welt()).is_true()
	assert_bool(e.einstieg.gruenden_erlaubt()).is_false()
	var aufrufe: int = host.bestaetigungs_aufrufe()
	# Ohne Streifen: der Host lehnt ab, nichts vorgemerkt, nichts beansprucht.
	assert_bool(host.gruendung_bestaetigen("Andere Linie", &"blau", 3)).is_false()
	assert_int(host.bestaetigungs_aufrufe()).is_equal(aufrufe + 1)
	assert_object(host.get("_gruendung_vorgemerkt")).is_null()
	for _i: int in 3:
		_adapter.vorruecken(VERZUG_MS)
		await get_tree().process_frame
	assert_int(_zugriffe(FakeAdapter.ART_BEANSPRUCHEN)).is_equal(beanspruchen)
	# Mit Streifen folgt der normale Weg: vorgemerkt, dann beansprucht.
	assert_bool(e.einstieg.neue_welt_streifen_bestaetigt()).is_true()
	assert_bool(e.einstieg.gruenden_erlaubt()).is_true()
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZUG_MS)
	assert_bool(host.gruendung_bestaetigen("Andere Linie", &"blau", 3)).is_true()
	assert_object(host.get("_gruendung_vorgemerkt")).is_not_null()
	for _i: int in MAX_SCHRITTE:
		_adapter.vorruecken(VERZUG_MS)
		await get_tree().process_frame
		await get_tree().process_frame
	assert_int(_zugriffe(FakeAdapter.ART_BEANSPRUCHEN)).is_greater(beanspruchen)


# Dasselbe im Fall „Laden gescheitert“ (GDD Regel 7, erster Spiegelstrich).
func test_laden_gescheitert_beansprucht_nur_nach_dem_streifen() -> void:
	var host: Host = await _aufbauen(true, func() -> void:
		_platz_ablegen("A", _ungueltiger_platz(1))
		_platz_ablegen("B", _ungueltiger_platz(2)))
	var e: Host.Ergebnis = host.start_ergebnis()
	var beanspruchen: int = _zugriffe(FakeAdapter.ART_BEANSPRUCHEN)
	assert_bool(e.einstieg.neue_welt_waehlen()).is_true()
	assert_bool(host.gruendung_bestaetigen(NAME, &"blau", 3)).is_false()
	assert_object(host.get("_gruendung_vorgemerkt")).is_null()
	assert_int(_zugriffe(FakeAdapter.ART_BEANSPRUCHEN)).is_equal(beanspruchen)
	assert_bool(e.einstieg.gruendung_abbrechen()).is_true()
	assert_bool(e.einstieg.gruenden_erlaubt()).is_true()
