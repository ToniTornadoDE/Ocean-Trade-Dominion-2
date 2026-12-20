## Nachweis Story 030: Der Host bindet die Fertig-Quelle und die Ablage-Quelle des Nachweises (GDD nachweis.md Regeln 6,
## 7, 11 und 12; TR-nachweis-005, TR-nachweis-015). Der Start ist der echte Produktionsstart der Hauptszene. Nur Uhr,
## Scheibe und Speicher des Kerns sind Fakes (Haken `kern_fabrik`), damit der Test die Spielzeit selbst treibt und die
## Gründung ohne Datenbank sichert. Welt und Linie legt [EchterKernAufbau] auf dem Kern des Hosts an.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const SPIELER: int = 1
const VORLAUF_S: int = 86_400
const SCHRITT_S: int = 3_600
const ABLAGE_ID: int = 4711

var _max_fps_vorher: int = 0
var _uhr_us: int = 0
var _nachweis: Nachweis = null
var _fake_uhr: FakeUhr = null


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_uhr_us = 0
	_nachweis = Nachweis.new()
	_fake_uhr = FakeUhr.new(EchterKernAufbau.UHR_START_S)


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func _start() -> Host:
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
		e.adapter_fabrik = func() -> SpeicherAdapter: return FakeAdapter.ohne_datenbank()
		e.nachweis = _nachweis
		e.kern_fabrik = func(_uhr: UhrPort, _scheiben: ScheibenPort, _speicher: SpeicherPort, regeln: Regeldaten,
				hausfarben: RefCounted, einstellungen: KernEinstellungen) -> Kern:
			var kern: Kern = Kern.new(_fake_uhr, FakeScheibe.new(), FakeSpeicher.new(), regeln, hausfarben, einstellungen)
			kern.ereignisse_je_sekunde_setzen(EchterKernAufbau.EREIGNISSE_JE_SEKUNDE)
			return kern
	add_child(host)
	return auto_free(host)


# Aufbau über dem Kern des Hosts: gründet die Welt und legt Linie und Schiffe an (wie nachweis/025).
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
	return a


func _vorruecken(a: EchterKernAufbau, sekunden: int) -> void:
	a.uhr.vorwaerts(sekunden)
	a.kern.zeit_pruefen()
	a.kern.auf_zielzeit_vorruecken()
	a.abarbeiten()


func test_fertig_eingaben_stammen_aus_regeldaten_und_lesesicht_der_wirtschaft() -> void:
	var host: Host = _start()
	var e: Host.Ergebnis = host.start_ergebnis()
	var a: EchterKernAufbau = _aufbau(e)

	var f: NachweisFertigstellen.FertigEingaben = host.call(&"_nachweis_fertig_eingaben_lesen", e)

	assert_array(f.messpunkte_s).is_equal(e.befund.prognose_einstellungen.messpunkte_s)
	assert_int(f.erloes_grund).is_equal(e.befund.wirtschaft_regeldaten.erloes_grund)
	var welt: WeltLeser = e.befund.regeln.welt
	var klassen: Array[int] = []
	for klasse: int in welt.klassen():
		klassen.append(klasse)
	klassen.sort()
	# Unabhängige Gegenprobe der Flotte: die Lesesicht von Schiffe (die Gründung bringt eigene Schiffe mit).
	var flotte: Dictionary = (e.kern.lesesicht_register().sicht(&"schiffe") as SchiffeLesesicht).flotte(SPIELER)
	assert_int(int(flotte.get(StringName(str(EchterKernAufbau.KLASSE_K)), 0))).is_greater_equal(5)
	var bk_min: int = -1
	var kosten: Array[int] = []
	var anzahl: Array[int] = []
	for klasse: int in klassen:
		var tag: int = welt.betriebskosten_tag(klasse)
		kosten.append(tag)
		bk_min = tag if bk_min < 0 else mini(bk_min, tag)
		anzahl.append(int(flotte.get(StringName(str(klasse)), 0)))
	assert_array(f.kosten_tag_je_klasse).is_equal(kosten)
	assert_array(f.n_je_klasse).is_equal(anzahl)
	assert_int(f.bk_min).is_equal(bk_min)
	assert_int(f.bk_min).is_greater(1)
	assert_int(a.kern.spielzeit_s()).is_greater_equal(0)


func test_fertig_eingaben_ohne_lesesicht_sind_leer() -> void:
	var host: Host = _start()
	var e: Host.Ergebnis = host.start_ergebnis()

	var f: NachweisFertigstellen.FertigEingaben = host.call(&"_nachweis_fertig_eingaben_lesen", e)

	assert_array(f.n_je_klasse).is_empty()
	assert_array(f.kosten_tag_je_klasse).is_empty()
	assert_int(f.bk_min).is_equal(0)


func test_ablage_quelle_liest_den_eintrag_der_prognose() -> void:
	var host: Host = _start()
	var e: Host.Ergebnis = host.start_ergebnis()
	var ablage: PrognoseAblage = (e.kern.prognose as Prognose).ablage()
	assert_object(ablage).is_not_null()

	assert_dict(host.call(&"_nachweis_ablage_lesen", ABLAGE_ID, e)).is_empty()

	assert_bool(ablage.anlegen(ABLAGE_ID, 1, true)).is_true()
	assert_bool(ablage.messpunkt_anfuegen(ABLAGE_ID, 120, 900, 1, 0)).is_true()
	var roh: Dictionary = host.call(&"_nachweis_ablage_lesen", ABLAGE_ID, e)
	assert_array(roh.get(Nachweis.ABLAGE_DELTA, [])).is_equal([120])
	assert_array(roh.get(Nachweis.ABLAGE_ERL_BASIS, [])).is_equal([900])

	assert_bool(ablage.messpunkt_anfuegen(ABLAGE_ID, 150, 1000, 1, 0)).is_true()
	assert_array(host.call(&"_nachweis_ablage_lesen", ABLAGE_ID, e).get(Nachweis.ABLAGE_DELTA, [])).is_equal([120, 150])


func test_fenster_mit_eingriff_wird_am_fensterende_fertig() -> void:
	var e: Host.Ergebnis = _start().start_ergebnis()
	assert_str(String(e.fehler)).is_empty()
	assert_bool(e.nachweis_angemeldet).is_true()
	var a: EchterKernAufbau = _aufbau(e)
	a.live(VORLAUF_S, SCHRITT_S)
	var t_z: int = a.kern.spielzeit_s()
	var k: Kommando = Kommando.new()
	k.art = SchiffeSystem.ART_SCHIFFSZAHL_SETZEN
	k.besitzer = SPIELER
	k.nutzdaten = {SchiffeSystem.NUTZ_LINIE: EchterKernAufbau.LINIE, SchiffeSystem.NUTZ_SOLL: 3,
			KommandoDienst.NUTZ_EINGRIFF: true}
	var eingriff: PruefErgebnis = a.kern.zwischenstand_ablauf().senden(k, t_z)
	assert_bool(eingriff.angenommen).is_true()

	# Das Fenster endet an der Grenze `fenster_max_s` aus Klasse B (Datei des Produktionsstarts).
	assert_int(e.fenster_max_s).is_greater(0)
	_vorruecken(a, e.fenster_max_s)
	_vorruecken(a, 1)

	assert_bool(_nachweis.fenster_freigegeben(t_z)).is_true()
	assert_bool(_nachweis.fenster_zu(t_z).fertig).is_true()
	var eintrag: NachweisEintrag = _nachweis.eintrag_finden(eingriff.eingriff_id)
	assert_object(eintrag).is_not_null()
	assert_bool(eintrag.fertig).is_true()
	assert_str(String(eintrag.grund)).is_empty()
	assert_int(eintrag.basis).is_greater_equal(1)


# Nachweis Story 031 AC-1: Der Host bindet den FehlerPort des Hauptverlaufs an den Nachweis.
func test_fehlerport_des_nachweises_ist_der_des_kerns() -> void:
	var e: Host.Ergebnis = _start().start_ergebnis()

	assert_bool(_nachweis.get(&"_fehler_gebunden")).is_true()
	assert_object(_nachweis.get(&"_fehler")).is_same(e.kern.fehler_port())


# Nachweis Story 031 AC-2: Ein Fehlaufruf des Nachweises (Schwellen fehlen beim Fertigstellen) zählt beim Kern.
func test_fehlaufruf_des_nachweises_zaehlt_beim_kern() -> void:
	var e: Host.Ergebnis = _start().start_ergebnis()
	_nachweis.zwischenstand_angelegt(100, 1, null)
	var k: Kommando = Kommando.new()
	k.art = &"takt_setzen"
	k.besitzer = SPIELER
	k.eingriff_id = 1
	k.nutzdaten = {"linie": 1, "stufe": 0}
	_nachweis.kommando_angenommen(k, 1, 100, Wirkung.new(), null)
	assert_object(_nachweis.eintrag_finden(1)).is_not_null()
	_nachweis.schwellen_quelle_setzen(func() -> Array[int]: return [] as Array[int])
	var vorher: int = e.kern.fehler_wert()

	_nachweis.eintrag_fertigstellen(1, SCHRITT_S, 0, 0, [] as Array[int], 1)

	assert_int(e.kern.fehler_wert()).is_greater(vorher)
	assert_bool(_nachweis.eintrag_finden(1).fertig).is_false()
