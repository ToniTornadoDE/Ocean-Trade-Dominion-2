## EO Story 034: Die Folge nach der Rückkehr liest im Host echte Quellen: Stichtag seit `neu_ab_s`, Nachweis-Zustand und
## Kassenstand der Besuchsgrenze (GDD Entscheidungs-Oberfläche Regel 18, Zeitraffer Regel 18a).
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const UHR_START_S: float = 1_700_000_000.0
const ZWEI_TAGE_S: float = 172_800.0
const VERZUG_MS: int = 1000
const MAX_SCHRITTE: int = 60
const MAX_NACHHOL_FRAMES: int = 4000
const LETZTER_STICHTAG_S: int = 64_800
const NAECHSTER_STICHTAG_S: int = 108_000
const _S := FolgeNachZeitraffer.NachweisStand


## Register, das je Schlüssel eine vorbereitete Sicht liefert.
class FakeRegister extends LesesichtRegister:
	var sichten: Dictionary = {}

	func sicht(schluessel: StringName) -> Lesesicht:
		return sichten.get(schluessel) as Lesesicht


var _uhr_us: int = 0
var _uhr_s: float = UHR_START_S
var _adapter: FakeAdapter
var _max_fps_vorher: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_uhr_us = 0
	_uhr_s = UHR_START_S
	_adapter = FakeAdapter.new()
	_adapter.ist_app = true


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func _fenster(beginn_s: int, zustand: int) -> NachweisLesesicht.FensterSicht:
	var f: NachweisLesesicht.FensterSicht = NachweisLesesicht.FensterSicht.new()
	f.beginn_s = beginn_s
	f.zustand = zustand
	return f


func _hauptszene() -> Host:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return _uhr_s
		e.scheiben_zeit = func() -> int:
			_uhr_us += 1000
			return _uhr_us
		e.scheibe_uhr = e.scheiben_zeit
		e.sichtbar_uhr_ms = func() -> int: return 0
		# Nur im Web-Build gehört der Abschnitt `logbuch` zum Platz.
		e.tag_quelle = func(name: StringName) -> bool: return name == Host.TAG_WEB
		e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
		e.adapter_fabrik = func() -> SpeicherAdapter: return _adapter
		(e.einstieg_quelle as EinstiegFortschritt).teil1_setzen(true)
	add_child(host)
	return auto_free(host)


func _vorruecken_bis_live(host: Host, schritte: int) -> void:
	for _i: int in schritte:
		if host.start_ergebnis().kern.zustand() == KernZustand.LIVE:
			break
		_adapter.vorruecken(VERZUG_MS)
		await get_tree().process_frame
	assert_str(String(host.start_ergebnis().kern.zustand())).is_equal("live")


func _gegruendet() -> Host:
	var host: Host = _hauptszene()
	host.start_ergebnis().einstieg.gruendung_blatt_abgeglitten()
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZUG_MS)
	assert_bool(host.gruendung_bestaetigen("Nordsee Linie", &"blau", 3)).is_true()
	await get_tree().process_frame
	await _vorruecken_bis_live(host, MAX_SCHRITTE)
	await get_tree().process_frame
	return host


func test_stichtag_zaehlt_nur_nach_der_besuchsgrenze() -> void:
	var register: FakeRegister = FakeRegister.new()
	var ls: WirtschaftLesesicht = WirtschaftLesesicht.new()
	ls.naechster_stichtag_s = NAECHSTER_STICHTAG_S
	register.sichten[&"wirtschaft"] = ls
	var grenze: Array[int] = [LETZTER_STICHTAG_S - 1]
	var quelle: Callable = HostOberflaeche.stichtag_quelle(register, func() -> int: return grenze[0])

	assert_bool(quelle.call(Snapshot.new())).is_true()
	grenze[0] = LETZTER_STICHTAG_S
	assert_bool(quelle.call(Snapshot.new())).is_false()
	register.sichten.clear()
	assert_bool(quelle.call(Snapshot.new())).is_false()


# UX `kontor.md` KO-5: Der Kopf des Bogens nennt alle Stichtage seit der Besuchsgrenze; der auf der Grenze zählt nicht.
func test_zahl_der_stichtage_zaehlt_ab_der_besuchsgrenze() -> void:
	# Arrange
	var register: FakeRegister = FakeRegister.new()
	var ls: WirtschaftLesesicht = WirtschaftLesesicht.new()
	ls.naechster_stichtag_s = NAECHSTER_STICHTAG_S
	register.sichten[&"wirtschaft"] = ls
	var grenze: Array[int] = [0]
	var quelle: Callable = HostOberflaeche.stichtage_quelle(register, func() -> int: return grenze[0])
	var abstand_s: int = WirtschaftFormeln.STICHTAG_ABSTAND_S

	# Act und Assert
	for fall: Array in [[LETZTER_STICHTAG_S, 0], [LETZTER_STICHTAG_S - 1, 1], [LETZTER_STICHTAG_S - abstand_s, 1],
			[LETZTER_STICHTAG_S - 2 * abstand_s - 1, 3]]:
		grenze[0] = fall[0]
		assert_int(quelle.call(Snapshot.new())).is_equal(fall[1])
	register.sichten.clear()
	assert_int(quelle.call(Snapshot.new())).is_equal(0)


func test_nachweis_haelt_nur_auf_wenn_er_beim_ende_bereit_war() -> void:
	var port: EoFakeLs = EoFakeLs.new()
	var nachweis: NachweisLesesicht = NachweisLesesicht.new()
	port.nachweis = nachweis
	var quelle: Callable = HostOberflaeche.nachweis_stand_quelle(port)
	nachweis.fenster = [_fenster(100, NachweisZustand.Wert.GESEHEN)]
	assert_int(quelle.call(Snapshot.new())).is_equal(_S.KEINER)

	nachweis.fenster.append(_fenster(200, NachweisZustand.Wert.BEREIT))
	assert_int(quelle.call(Snapshot.new())).is_equal(_S.BEREIT)
	nachweis.fenster[1].zustand = NachweisZustand.Wert.GESEHEN
	assert_int(quelle.call(Snapshot.new())).is_equal(_S.GESEHEN)

	nachweis.fenster[1].zustand = NachweisZustand.Wert.IM_LOGBUCH
	assert_int(quelle.call(Snapshot.new())).is_equal(_S.KEINER)


func test_nach_zwei_tagen_oeffnet_der_bogen_mit_saldo_von_selbst() -> void:
	var erster: Host = await _gegruendet()
	_uhr_s += 5.0
	for _i: int in 6:
		_adapter.vorruecken(VERZUG_MS)
		await get_tree().process_frame
	# Verstecken sichert den Platz mit `gesehen_bis_s` und `kasse_gesehen` (Zeitraffer Regel 18a).
	erster.start_ergebnis().kern.sichtbarkeit_setzen(false)
	for _i: int in MAX_SCHRITTE:
		_adapter.vorruecken(VERZUG_MS)
	remove_child(erster)
	await get_tree().process_frame
	_uhr_s = UHR_START_S + ZWEI_TAGE_S
	var zweiter: Host = _hauptszene()
	await _vorruecken_bis_live(zweiter, MAX_NACHHOL_FRAMES)
	await get_tree().process_frame
	var o: Oberflaeche = zweiter.start_ergebnis().oberflaeche.oberflaeche

	o.ende_der_rueckkehr()

	assert_str(String(o.offene_oberflaeche())).is_equal(String(Oberflaeche.ABRECHNUNGSBOGEN))
	assert_int(o.folge().schritt()).is_equal(FolgeNachZeitraffer.Schritt.BOGEN)
	assert_bool(o._kasse_neu_ab() is int).is_true()


func test_frisch_gegruendet_oeffnet_kein_bogen() -> void:
	var host: Host = await _gegruendet()
	var o: Oberflaeche = host.start_ergebnis().oberflaeche.oberflaeche

	o.ende_der_rueckkehr()

	assert_str(String(o.offene_oberflaeche())).is_not_equal(String(Oberflaeche.ABRECHNUNGSBOGEN))
