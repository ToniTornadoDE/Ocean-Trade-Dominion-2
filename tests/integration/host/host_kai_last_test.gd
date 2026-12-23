## Kai-Last und nötige Kais im echten Host (Engpass AC-41, Regel 15, Formel `kai_last_pm`; Story entscheidung/016).
## Der Host baut alle Systeme, keine Quelle wird gesetzt: Takt und Besuche müssen aus der Lesesicht des Liniennetzes
## kommen, die geplante Liegezeit aus der Lesesicht der Schiffe. Vor dem 2026-12-23 stand im Spiel immer „Kai-Last 0 %“.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const UHR_START_S: int = 1_700_000_000
const VERZUG_MS: int = 1000
const VIEWPORT: Vector2i = Vector2i(390, 844)
const MAX_SCHRITTE: int = 60
const SEED_BYTES: PackedByteArray = [1, 2, 3, 4]
const SPIELER: int = KommandoDienst.BESITZER_SPIELER
const GEGNER: int = 2
## Laufnummern der Stammobjekte des Tests, weit hinter denen der Gründung.
const NR_LINIE: int = 900001
const NR_SCHIFF: int = 900101
## Taktstufen der Regeldaten: 24 h, 8 h und 6 h.
const STUFE_24_H: int = 0
const STUFE_8_H: int = 2
const STUFE_6_H: int = 3
## Klassenkennungen der Weltdaten: Küstenfrachter und Hochseefrachter.
const KUESTENFRACHTER: StringName = &"1"
const HOCHSEEFRACHTER: StringName = &"2"

var _adapter: FakeAdapter = null
var _uhr_us: int = 0
var _max_fps_vorher: int = 0
var _groesse_vorher: Vector2i = Vector2i.ZERO
var _host: Host = null
var _hafen: int = 0
var _nachbarn: Array[int] = []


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


# Gründet und rechnet bis Live; `_hafen` hat dann keine Linie des Spielers und zwei Nachbarn in bekannter Distanz.
func _kern_live() -> Kern:
	_host = _hauptszene()
	_host.start_ergebnis().einstieg.gruendung_blatt_abgeglitten()
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZUG_MS)
	assert_bool(_host.gruendung_bestaetigen("Nordsee Linie", &"blau", 3)).is_true()
	var kern: Kern = _host.start_ergebnis().kern
	for _i: int in MAX_SCHRITTE:
		if kern.zustand() == KernZustand.LIVE:
			break
		_adapter.vorruecken(VERZUG_MS)
		await get_tree().process_frame
	assert_str(String(kern.zustand())).is_equal("live")
	_hafen_waehlen(_host.start_ergebnis().befund.regeln.welt, _netz(kern))
	return kern


func _netz(kern: Kern) -> Liniennetz:
	return _system(_systeme(kern), &"liniennetz") as Liniennetz


func _systeme(kern: Kern) -> Array[Fachsystem]:
	return (kern.get(&"_verlauf") as KernFork.Verlauf).systeme


func _system(systeme: Array[Fachsystem], schluessel: StringName) -> Fachsystem:
	for s: Fachsystem in systeme:
		if s.schluessel() == schluessel:
			return s
	return null


func _q(nummer: int) -> int:
	return Kennungen.quelle_bilden(SPIELER, nummer)


func _hafen_waehlen(welt: WeltLeser, netz: Liniennetz) -> void:
	var belegt: Array[int] = []
	for l: Linie in netz.zustand().linien():
		belegt.append_array(l.haefen)
	for a: int in welt.haefen():
		_nachbarn.clear()
		for b: int in welt.haefen():
			if b != a and welt.hat_distanz(a, b):
				_nachbarn.append(b)
		if not belegt.has(a) and _nachbarn.size() >= 2:
			_hafen = a
			return
	fail("kein freier Hafen")


# Legt eine Linie an; `mitte` macht `_hafen` zum Zwischenhafen (zwei Besuche je Takt), sonst ist er Wendehafen.
func _linie(kern: Kern, nummer: int, stufe: int, mitte: bool = false, besitzer: int = SPIELER) -> int:
	var haefen: Array[int] = [_hafen, _nachbarn[0]]
	if mitte:
		haefen = [_nachbarn[0], _hafen, _nachbarn[1]]
	var quelle: int = Kennungen.quelle_bilden(besitzer, NR_LINIE + nummer)
	_netz(kern).zustand().setzen(Linie.new(quelle, besitzer, haefen, stufe))
	return quelle


func _schiff(kern: Kern, nummer: int, linie: int, klasse: StringName) -> Schiff:
	var s: Schiff = Schiff.new(_q(NR_SCHIFF + nummer), SPIELER, klasse, _hafen)
	s.linie = linie
	s.zustand = SchiffZustand.Wert.WARTET_AUF_KAI
	(_system(_systeme(kern), &"schiffe") as SchiffeSystem).zustand().schiff_setzen(s)
	return s


func _sicht(kern: Kern) -> EngpassPaarSicht:
	return (kern.lesesicht_register().sicht(&"engpass") as EngpassRegisterLesesicht).paar_sicht(SPIELER, _hafen)


func _panel(hafen: int) -> HafenPanel:
	var o: Oberflaeche = _host.start_ergebnis().oberflaeche.oberflaeche
	o._auf_treffer(Karte.TREFFER_HAFEN, PackedInt64Array([hafen]), Vector2.ZERO)
	await get_tree().process_frame
	return o.inhalt_knoten() as HafenPanel


# Eine Linie im Wendehafen: 1920 s Liegezeit je Anlauf, 1 Anlauf bei 24 h und 3 bei 8 h.
func test_eine_linie_ergibt_kai_last_nach_takt(stufe: int, promille: int, text: String,
		_test_parameters := [[STUFE_24_H, 22, "Kai-Last 2 %"], [STUFE_8_H, 67, "Kai-Last 7 %"]]) -> void:
	# Arrange
	var kern: Kern = await _kern_live()
	_linie(kern, 0, stufe)

	# Act
	var sicht: EngpassPaarSicht = _sicht(kern)
	var p: HafenPanel = await _panel(_hafen)

	# Assert
	assert_int(sicht.kai_last_pm).is_equal(promille)
	assert_int(sicht.kais_noetig).is_equal(1)
	assert_str((p.get_node("Rolle/Inhalt/LastZeile") as Label).text).is_equal(text)
	assert_object(p.get_node_or_null("Rolle/Inhalt/RuhigZeile")).is_null()


# Sechs Linien im Zwischenhafen, Takt 6 h: 48 Anläufe je Tag, 1067 ‰ (Werte aus AC-41).
func test_viele_linien_im_zwischenhafen_nennen_die_noetigen_kais() -> void:
	# Arrange
	var kern: Kern = await _kern_live()
	for i: int in 6:
		_linie(kern, i, STUFE_6_H, true)

	# Act
	var sicht: EngpassPaarSicht = _sicht(kern)
	var p: HafenPanel = await _panel(_hafen)

	# Assert
	assert_int(sicht.anlaeufe_tag).is_equal(48)
	assert_int(sicht.kai_last_pm).is_equal(1067)
	assert_str((p.get_node("Rolle/Inhalt/LastZeile") as Label).text).is_equal("Kai-Last 107 %")
	assert_str((p.get_node("Rolle/Inhalt/RuhigZeile") as Label).text).is_equal("Für ruhigen Betrieb: 2 Kais")


# Die Linie aus der Gründung zählt ohne Zutun des Tests.
func test_linie_der_gruendung_zeigt_eine_kai_last_ueber_null() -> void:
	# Arrange
	var kern: Kern = await _kern_live()
	var start: Linie = null
	for l: Linie in _netz(kern).zustand().linien():
		if l.besitzer == SPIELER:
			start = l

	# Act
	var p: HafenPanel = await _panel(start.haefen[0])

	# Assert
	assert_str((p.get_node("Rolle/Inhalt/LastZeile") as Label).text).is_not_equal("Kai-Last 0 %")


# Die Liegezeit folgt der Klasse mit den meisten zugeteilten Schiffen: Hochseefrachter 3000 s je Anlauf.
func test_liegezeit_folgt_der_bezugsklasse_der_linie() -> void:
	# Arrange
	var kern: Kern = await _kern_live()
	var linie: int = _linie(kern, 0, STUFE_24_H)
	_schiff(kern, 0, linie, HOCHSEEFRACHTER)
	_schiff(kern, 1, linie, KUESTENFRACHTER).ausscheidend = true
	_schiff(kern, 2, linie, KUESTENFRACHTER).ausscheidend = true

	# Act
	var sicht: EngpassPaarSicht = _sicht(kern)

	# Assert
	assert_int(sicht.kai_last_pm).is_equal(35)


# Fremde und aufgelöste Linien belasten die Kais des Spielers nicht.
func test_fremde_und_aufgeloeste_linien_zaehlen_nicht() -> void:
	# Arrange
	var kern: Kern = await _kern_live()
	_linie(kern, 0, STUFE_24_H)
	_linie(kern, 1, STUFE_6_H, false, GEGNER)
	_netz(kern).zustand().linie(_linie(kern, 2, STUFE_6_H)).status = Linie.Status.AUFGELOEST

	# Act
	var sicht: EngpassPaarSicht = _sicht(kern)

	# Assert
	assert_int(sicht.anlaeufe_tag).is_equal(1)
	assert_int(sicht.kai_last_pm).is_equal(22)


# Regel 15: die Zahl wartender Schiffe je Linie kommt aus der Lesesicht der Schiffe.
func test_wartende_schiffe_zaehlen_auf_ihrer_linie() -> void:
	# Arrange
	var kern: Kern = await _kern_live()
	var linie: int = _linie(kern, 0, STUFE_24_H)
	var engpass: Engpass = _system(_systeme(kern), &"engpass") as Engpass
	var paar: EngpassZustand.EngpassPaar = EngpassZustand.EngpassPaar.new()
	for i: int in 2:
		var s: Schiff = _schiff(kern, i, linie, KUESTENFRACHTER)
		paar.warteschlange.append(EngpassZustand.EngpassAnfrage.neu(s.quelle, s.quelle, 0))
	paar.stau_seit = 0
	engpass.zustand().paar_setzen(SPIELER, _hafen, paar)

	# Act
	var wartende: int = engpass.wartende_auf_linie(SPIELER, linie)

	# Assert
	assert_int(wartende).is_equal(2)


# Lesen ändert nichts: kein Fehler im Zähler des Kerns, die Sicht einer Kopie sieht nur ihre eigenen Linien.
func test_kopie_liest_die_linien_ihres_eigenen_verlaufs() -> void:
	# Arrange
	var kern: Kern = await _kern_live()
	var kopie: KernFork = kern.fork(&"prognose", 0)
	_linie(kern, 0, STUFE_24_H)

	# Act
	var in_kopie: EngpassPaarSicht = \
			(kopie.register.sicht(&"engpass") as EngpassRegisterLesesicht).paar_sicht(SPIELER, _hafen)

	# Assert
	assert_int(in_kopie.kai_last_pm).is_equal(0)
	assert_int(_sicht(kern).kai_last_pm).is_equal(22)
