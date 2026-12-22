## EO Story 028: Sheet mit den Ergebniskarten auf den Treffer Kerbe (GDD entscheidungs-oberflaeche.md Regel 17, Zeile
## „Kerbe (Nachweis)“; GDD nachweis.md Regel 4 und Game Feel „Tipp auf die Kerbe“; Karte Regel 15). Echte Oberfläche mit
## `FAKE_KARTE`, `FAKE_LS` (Kommando-Log und Nachweis-Lesesicht gesetzt) und `FAKE_KERN`; die Quelle der Karten ist die
## echte des Hosts ([method HostOberflaeche.ergebniskarten_quelle]). Texte des Nachweises aus `NwTexteFixture`.
## Der Teil von AC-72 mit echter Karte und Screenshot liegt außerhalb dieser Datei (Hauptsession).
extends GdUnitTestSuite

const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
const EO_REF_BILD: Vector2i = Vector2i(390, 844)
## Skala der Geldwerte (GDD Zahlenformat: 100) und Fensterlänge 8 h (Nachweis AC-6).
const SKALA: int = 100
const ACHT_H_S: int = 28_800
## Linie Nord (EO-Fixtures) und die Einträge des Logs: Position 4 trägt den Eingriff 41 (Linie Nord), Position 5 den
## Eingriff 52 (zweite Kerbe), Position 6 den Kaikauf 63 (ohne Kerbe).
const LINIE_NORD: int = 3
const POS_NORD: int = 4
const POS_ZWEITE: int = 5
const POS_KAI: int = 6
const ID_NORD: int = 41
const ID_ZWEITE: int = 52
const ID_KAI: int = 63

var _ls: EoFakeLs
var _kern: EoFakeKern
var _karte: EoFakeKarte
var _o: Oberflaeche


func before_test() -> void:
	_kern = EoFakeKern.new()
	_ls = EoFakeLs.new()
	_ls.kern = _kern
	_ls.log = [_log(POS_NORD, ID_NORD), _log(POS_ZWEITE, ID_ZWEITE), _log(POS_KAI, ID_KAI)] as Array[LogEintrag]
	var sicht: NachweisLesesicht = NachweisLesesicht.new()
	sicht.skala_geld = SKALA
	sicht.fenster = [_fenster([_zeile(ID_NORD, LINIE_NORD, true, "Takt Nord kürzer."),
			_zeile(ID_ZWEITE, LINIE_NORD + 1, true, "Takt Süd kürzer."),
			_zeile(ID_KAI, 0, false, "Kai in Hamburg gekauft.")] as Array[NachweisLesesicht.Zeile])] \
			as Array[NachweisLesesicht.FensterSicht]
	_ls.nachweis = sicht
	_karte = auto_free(EoFakeKarte.new())
	var bild: SubViewport = auto_free(SubViewport.new())
	bild.size = EO_REF_BILD
	add_child(bild)
	_o = load(SZENE).instantiate() as Oberflaeche
	bild.add_child(_o)
	_o.einrichten(_ls, _kern, EoFakePrognose.new(), _karte, func(k: StringName) -> String: return String(k),
			EoFakeLs.brennpunkte_lesen)
	_o.karte_zweig_werte_setzen(ErgebniskarteWerte.aus_text(FileAccess.get_file_as_string(HostOberflaeche.PFAD_ERGEBNISKARTE)),
			null, null, null, null, null)
	# Bausteine statt Satz (ADR-0015 Nachtrag 2026-12-22): Namen der Linien wie die Lesesichten der Darstellung.
	var b: ErgebniskarteDatenAusFenster.Bausteine = ErgebniskarteDatenAusFenster.Bausteine.new()
	b.namen = func(z: NachweisLesesicht.Zeile) -> PackedStringArray:
		return PackedStringArray([{LINIE_NORD: "Nord", LINIE_NORD + 1: "Süd"}.get(z.ziel, ""), "", ""])
	_o.ergebniskarten_quelle_setzen(HostOberflaeche.ergebniskarten_quelle(_ls,
			NachweisSatz.aus_text(NwTexteFixture.TABELLE_JSON), func(k: StringName) -> String: return String(k), -1, b))


# --- Fabrikfunktionen ----------------------------------------------------------------------------------------------

static func _log(position: int, eingriff: int) -> LogEintrag:
	var le: LogEintrag = LogEintrag.new()
	le.log_index = position
	le.eingriff_id = eingriff
	return le


static func _zeile(id: int, ziel: int, kerbe: bool, _satz_alt: String = "") -> NachweisLesesicht.Zeile:
	var z: NachweisLesesicht.Zeile = NachweisLesesicht.Zeile.new()
	z.eingriff_id = id
	z.art = NachweisSatz.ART_TAKT if kerbe else NachweisSatz.ART_LINIE_KAUFEN
	z.ziel = ziel
	z.alter_wert = 86_400
	z.neuer_wert = 43_200
	z.zustand = NachweisZustand.Wert.GESEHEN
	z.ermittelt = true
	z.se = 2
	z.sp = 1
	z.betrag = 630_000
	z.vergleich = 1
	z.hat_bahn = kerbe
	z.kerbe = kerbe
	return z


static func _fenster(zeilen: Array[NachweisLesesicht.Zeile]) -> NachweisLesesicht.FensterSicht:
	var f: NachweisLesesicht.FensterSicht = NachweisLesesicht.FensterSicht.new()
	f.zustand = NachweisZustand.Wert.GESEHEN
	f.ergebnisse_da = true
	f.laenge_s = ACHT_H_S
	f.zeilen = zeilen
	return f


func _sheet() -> ErgebniskartenSheet:
	return _o.find_child("ErgebniskartenSheet", true, false) as ErgebniskartenSheet


func _saetze(sheet: ErgebniskartenSheet) -> Array[String]:
	var aus: Array[String] = []
	for k: Ergebniskarte in sheet.karten():
		aus.append((k.find_child("Satz", true, false) as Label).text)
	return aus


# Ein Tipp zählt beim Loslassen, damit ein Wischer keiner ist.
func _tipp() -> InputEventMouseButton:
	var e: InputEventMouseButton = InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = false
	return e


# --- Regel 17, Kerbe -----------------------------------------------------------------------------------------------

func test_kerbe_ein_eintrag_oeffnet_ebene_1_mit_genau_dieser_karte_nur_oberkante_kein_kommando() -> void:
	_karte.rufe.clear()

	_karte.melden(Oberflaeche.TREFFER_KERBE, POS_NORD)

	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.ERGEBNISKARTEN)
	assert_int(_o._stapel.ebenen().size()).is_equal(1)
	var sheet: ErgebniskartenSheet = _sheet()
	assert_object(sheet).is_not_null()
	assert_array(_saetze(sheet)).is_equal(["Takt Nord von 24 h auf 12 h."] as Array[String])
	assert_array(_karte.ruf_namen()).is_equal([EoFakeKarte.RUF_SHEET_OBERKANTE] as Array[StringName])
	assert_int(_kern.gesendet.size()).is_equal(0)
	assert_int(_kern.geprueft.size()).is_equal(0)


func test_kerbe_zwei_positionen_zeigt_beide_karten_in_treffer_reihenfolge() -> void:
	_karte.melden_mehrere(Oberflaeche.TREFFER_KERBE, PackedInt64Array([POS_ZWEITE, POS_NORD]))

	assert_array(_saetze(_sheet())).is_equal(["Takt Süd von 24 h auf 12 h.", "Takt Nord von 24 h auf 12 h."] as Array[String])
	assert_int(_kern.gesendet.size()).is_equal(0)


func test_kerbe_ohne_quelle_oeffnet_leeres_sheet_ohne_fehler() -> void:
	_o.ergebniskarten_quelle_setzen(Callable())

	_karte.melden(Oberflaeche.TREFFER_KERBE, POS_NORD)

	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.ERGEBNISKARTEN)
	assert_object(_sheet()).is_null()


func test_kerbe_position_ohne_log_eintrag_ergibt_keine_karte() -> void:
	_karte.melden(Oberflaeche.TREFFER_KERBE, 99)

	assert_int(_sheet().karten().size()).is_equal(0)


# --- Nachweis Game Feel „Tipp auf die Kerbe“ -----------------------------------------------------------------------

func test_tipp_auf_kerbe_sheet_steht_im_selben_aufruf_ohne_tween() -> void:
	# Erstes Bild ≤ 100 ms und Stand nach 200 ms: Inhalt und Sichtbarkeit stehen synchron im Treffer-Aufruf, ohne Übergang
	# (damit auch bei reduzierter Bewegung ohne Übergang); kein Tween läuft.
	_karte.melden(Oberflaeche.TREFFER_KERBE, POS_NORD)

	var sheet: ErgebniskartenSheet = _sheet()
	assert_int(sheet.karten().size()).is_equal(1)
	assert_bool(sheet.is_visible_in_tree()).is_true()
	assert_int(get_tree().get_processed_tweens().size()).is_equal(0)


func test_karte_mit_kerbe_meldet_tipp_karte_ohne_kerbe_nicht() -> void:
	_karte.melden_mehrere(Oberflaeche.TREFFER_KERBE, PackedInt64Array([POS_NORD, POS_KAI]))
	var sheet: ErgebniskartenSheet = _sheet()
	var getippt: Array[int] = []
	sheet.karte_angetippt.connect(func(i: int) -> void: getippt.append(i))
	_karte.rufe.clear()

	sheet.karten()[0].gui_input.emit(_tipp())
	sheet.karten()[1].gui_input.emit(_tipp())

	assert_bool(sheet.karten()[0].ist_antippbar()).is_true()
	assert_bool(sheet.karten()[1].ist_antippbar()).is_false()
	assert_array(getippt).is_equal([0] as Array[int])
	assert_int(_kern.gesendet.size()).is_equal(0)
	assert_array(_karte.ruf_namen()).is_empty()


func test_karten_bleiben_nach_weiterem_bild_unveraendert() -> void:
	_karte.melden(Oberflaeche.TREFFER_KERBE, POS_NORD)
	var vorher: Ergebniskarte = _sheet().karten()[0]

	_o._process(0.0)

	assert_int(_sheet().karten().size()).is_equal(1)
	assert_bool(is_same(_sheet().karten()[0], vorher)).is_true()
