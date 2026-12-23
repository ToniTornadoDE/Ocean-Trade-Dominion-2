## Test-Messung Story 007: Der Host füllt jedes Feld von Besuchs- und Eingriffssatz aus seiner echten Quelle (GDD
## `test-messung.md` Regeln 3 und 5). Produktionsstart der Hauptszene; ersetzt sind Uhr, Scheibe, Speicher und Build-Kennung.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const SPIELER: int = 1
const VORLAUF_S: int = 86_400
const SCHRITT_S: int = 3_600
const BILDER_MAX: int = 200_000
const KENNUNG: String = "abc1234-20261223"

var _max_fps_vorher: int = 0
var _kennung_vorher: Variant = null
var _uhr_us: int = 0
var _nachweis: Nachweis = null
var _fake_uhr: FakeUhr = null


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_kennung_vorher = ProjectSettings.get_setting(HostEingaenge.KENNUNG_SCHLUESSEL, null)
	ProjectSettings.set_setting(HostEingaenge.KENNUNG_SCHLUESSEL, KENNUNG)
	_uhr_us = 0
	_nachweis = Nachweis.new()
	_fake_uhr = FakeUhr.new(EchterKernAufbau.UHR_START_S)


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher
	ProjectSettings.set_setting(HostEingaenge.KENNUNG_SCHLUESSEL, _kennung_vorher)


# [param echter_kern] true: Kern des Hosts mit [FakeAdapter]; false: Kern mit Fake-Uhr und Fake-Speicher (schnelles Rechnen).
func _start(echter_kern: bool) -> Host:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return EchterKernAufbau.UHR_START_S
		e.scheiben_zeit = func() -> int:
			_uhr_us += 1000
			return _uhr_us
		e.scheibe_uhr = e.scheiben_zeit
		e.tag_quelle = func(_name: StringName) -> bool: return false
		e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
		if echter_kern:
			var adapter: FakeAdapter = FakeAdapter.new()
			e.adapter_fabrik = func() -> SpeicherAdapter: return adapter
			return
		e.adapter_fabrik = func() -> SpeicherAdapter: return FakeAdapter.ohne_datenbank()
		e.nachweis = _nachweis
		e.kern_fabrik = func(_uhr: UhrPort, _scheiben: ScheibenPort, _speicher: SpeicherPort, regeln: Regeldaten,
				hausfarben: RefCounted, einstellungen: KernEinstellungen) -> Kern:
			var kern: Kern = Kern.new(_fake_uhr, FakeScheibe.new(), FakeSpeicher.new(), regeln, hausfarben, einstellungen)
			kern.ereignisse_je_sekunde_setzen(EchterKernAufbau.EREIGNISSE_JE_SEKUNDE)
			return kern
	add_child(host)
	return auto_free(host)


func _aufbau(e: Host.Ergebnis) -> EchterKernAufbau:
	var a: EchterKernAufbau = EchterKernAufbau.new()
	a.kern = e.kern
	a.uhr = _fake_uhr
	a.befund = e.befund
	a.ergebnis = e
	assert_bool(a.gruenden()).is_true()
	a.bestuecken()
	var schiffe: SchiffeSystem = a.system(&"schiffe") as SchiffeSystem
	for nr: int in range(2, 6):
		schiffe.api().schiff_anlegen(SPIELER * 8388608 + nr, SPIELER, EchterKernAufbau.HEIMATHAFEN, EchterKernAufbau.KLASSE_K)
	schiffe.schiffszahl_teilwirkung(SPIELER, EchterKernAufbau.LINIE, 5)
	a.abarbeiten()
	a.live(VORLAUF_S, SCHRITT_S)
	return a


# Regel 3, „Beim Weltstart gilt der Startzustand“: Regionen und Stilmaß der neuen Welt, dazu Wanduhr und Build-Kennung.
func test_besuchssatz_der_neuen_welt_traegt_den_startzustand() -> void:
	var host: Host = _start(true)
	var e: Host.Ergebnis = host.start_ergebnis()
	assert_str(String(e.fehler)).is_empty()

	assert_bool(host.gruendung_bestaetigen("Nordsee Linie", &"blau", 3)).is_true()
	for _i: int in 60:
		if e.kern.zustand() == KernZustand.LIVE:
			break
		await get_tree().process_frame
	assert_str(String(e.kern.zustand())).is_equal("live")

	var sicht: InvestitionenLesesicht.BesitzerSicht = (e.kern.lesesicht_register().sicht(&"investitionen")
			as InvestitionenLesesicht).besitzer_sicht(SPIELER)
	assert_int(sicht.regionen.size()).is_greater(0)
	var s: MessungStand = e.messung.quelle().stand()
	assert_int(s.besuche_anzahl()).is_equal(1)
	var satz: MessungStand.BesuchsSatz = s.besuch(0)
	assert_int(satz.wand_utc_s).is_equal(EchterKernAufbau.UHR_START_S)
	assert_int(satz.regionen).is_equal(sicht.regionen.size())
	assert_int(satz.hub_pm).is_equal(sicht.hub_pm)
	assert_str(s.builds[satz.build]).is_equal(KENNUNG)


# Regel 5: `vollstaendig` kommt aus der Ablage der Prognose. Fertige Prognose 1; unvollständig oder ohne Eintrag 0.
func test_eingriffssatz_traegt_vollstaendig_aus_der_ablage(fall: String, erwartet: int,
		_test_parameters := [["vollstaendig", 1], ["unvollstaendig", 0], ["ohne_eintrag", 0]]) -> void:
	var e: Host.Ergebnis = _start(false).start_ergebnis()
	assert_str(String(e.fehler)).is_empty()
	var a: EchterKernAufbau = _aufbau(e)
	var p: Prognose = a.kern.prognose as Prognose
	var k: Kommando = Kommando.new()
	k.art = SchiffeSystem.ART_SCHIFFSZAHL_SETZEN
	k.besitzer = SPIELER
	k.nutzdaten = {SchiffeSystem.NUTZ_LINIE: EchterKernAufbau.LINIE, SchiffeSystem.NUTZ_SOLL: 3}
	if fall != "ohne_eintrag":
		var kandidaten: Array[Kommando] = [k]
		var nummer: int = p.lauf_anfordern(&"linie", kandidaten, &"oeffnen")
		for _i: int in BILDER_MAX:
			a.kern.bild()
			if p.juengster_lauf() != null and p.juengster_lauf().nummer == nummer and p.juengster_lauf().erreicht >= 1:
				break
	var befehl: Kommando = KommandoLog.kopiere_kommando(k)
	befehl.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	var id: int = a.kern.zwischenstand_ablauf().senden(befehl, a.kern.spielzeit_s()).eingriff_id
	assert_int(id).is_greater(0)
	a.abarbeiten()
	if fall == "ohne_eintrag":
		assert_object(p.ablage().eintrag(id)).is_null()
	else:
		assert_bool(p.ablage().eintrag(id).vollstaendig).is_true()
		if fall == "unvollstaendig":
			assert_bool(p.ablage().vollstaendig_setzen(id, false)).is_true()
	a.live(e.fenster_max_s + 1, SCHRITT_S)
	e.messung.host_bild()
	e.messung.bild(null, _nachweis.lesesicht() as NachweisLesesicht)

	var s: MessungStand = e.messung.quelle().stand()
	assert_int(s.eingriffe_anzahl()).is_equal(1)
	assert_int(s.eingriff(0).eingriffs_id).is_equal(id)
	assert_int(s.eingriff(0).vollstaendig).is_equal(erwartet)
	assert_str(s.builds[s.eingriff(0).build]).is_equal(KENNUNG)
