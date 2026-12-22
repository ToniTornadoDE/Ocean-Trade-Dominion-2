## Karte Story 021 an der EO: Wahl eines Maßnahmen-Felds im Brennpunkt-Sheet ruft [method Karte.prognose_wahl] mit Art,
## Kennung und Stufe des Kandidaten; Abwahl, Senden und Schließen rufen [constant Karte.WAHL_KEINE].
extends GdUnitTestSuite

const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
const EO_REF_BILD: Vector2i = Vector2i(390, 844)
const T0_MS: int = 10000
const SPIELER: int = 0
const HAFEN_ID: int = 3
const LINIE_ID: int = 7
const LINIE_OHNE_HAFEN: int = 9
const JE_BP: int = 3
const STUFE: int = 2
const MESSPUNKT_S: int = 60
const LOHNT: StringName = &"lohnt_morgen"
const HEIMATHAFEN: int = 5

var _ls: EoFakeLs
var _kern: EoFakeKern
var _karte: EoFakeKarte
var _prognose: EoFakePrognose
var _o: Oberflaeche
var _liste: BrennpunktListe
var _angefragt: Array[Brennpunkt] = []
var _grundsatz: bool = false


func before_test() -> void:
	_angefragt.clear()
	_grundsatz = false
	_kern = EoFakeKern.new()
	_ls = EoFakeLs.new()
	_ls.kern = _kern
	_karte = auto_free(EoFakeKarte.new())
	_prognose = EoFakePrognose.new()
	_liste = BrennpunktListe.new()
	_liste.eintraege.append(Brennpunkt.neu(Brennpunkt.Art.FRACHTBERG, HAFEN_ID, LINIE_ID, 1200, []))
	_liste.eintraege.append(Brennpunkt.neu(Brennpunkt.Art.TAKT, 0, LINIE_OHNE_HAFEN, 1100, []))
	var bild: SubViewport = auto_free(SubViewport.new())
	bild.size = EO_REF_BILD
	add_child(bild)
	_o = load(SZENE).instantiate() as Oberflaeche
	bild.add_child(_o)
	_o.set_process(false)
	_o.einrichten(_ls, _kern, _prognose, _karte, HostOberflaeche.schluessel_als_text, EoFakeLs.brennpunkte_lesen)
	_o.zeit_quelle_setzen(func() -> int: return T0_MS)
	var schiffs_roh: String = _lesen(HostOberflaeche.PFAD_SCHIFFS_PANEL)
	_o.karte_zweig_werte_setzen(ErgebniskarteWerte.aus_text(_lesen(HostOberflaeche.PFAD_ERGEBNISKARTE)),
			LinienPanel.Texte.aus_text(_lesen(HostOberflaeche.PFAD_LINIEN_PANEL)), SchiffsPanel.Texte.aus_text(schiffs_roh),
			HafenPanel.Texte.aus_text(_lesen(HostOberflaeche.PFAD_HAFEN_PANEL)),
			InfokarteFremdeLinie.Texte.aus_text(schiffs_roh),
			PrognoseZeile.Werte.aus_text(_lesen(HostOberflaeche.PFAD_PROGNOSE_ZEILE)))
	_o.karte_zweig_quellen_setzen(func(_s: Snapshot) -> BrennpunktListe: return _liste, Callable(), Callable(),
			func(_s: Snapshot, _k: int) -> HafenPanel.Daten: return HafenPanel.Daten.new(), Callable())
	_o.brennpunkt_quellen_setzen(_kandidaten, JE_BP)


func _lesen(pfad: String) -> String:
	return FileAccess.get_file_as_string(pfad)


func _kandidaten(bp: Brennpunkt) -> Array[Kommando]:
	_angefragt.append(bp)
	var k: Kommando = Kommando.new()
	k.besitzer = SPIELER
	if _grundsatz:
		k.art = EngpassApi.ART_GRUNDSATZ_SETZEN
		k.nutzdaten = {EngpassApi.NUTZ_FACH: &"am_kai", EngpassApi.NUTZ_WAHL: &"kurz"}
		return [k]
	k.art = &"schiffszahl_setzen"
	k.nutzdaten = {"linie": bp.linie, "ziel": 2}
	return [k]


func _knoten() -> EoBrennpunktSheetKnoten:
	return _o.inhalt_knoten() as EoBrennpunktSheetKnoten


# Öffnet das Sheet am Hafen und liefert dem ersten Lauf eine Sicht mit Stufe [constant STUFE] für den einzigen Kandidaten.
func _oeffnen_mit_stufe() -> EoBrennpunktSheetKnoten:
	_karte.melden(Oberflaeche.TREFFER_BRENNPUNKT, HAFEN_ID)
	var messpunkte: Array[int] = [MESSPUNKT_S]
	var schluessel: Array[StringName] = [LOHNT]
	_ls.prognose_sicht = PrognoseLesesicht.aus_lauf(_prognose.anforderungen.size(), [[STUFE]], messpunkte, schluessel)
	var k: EoBrennpunktSheetKnoten = _knoten()
	k.aktualisieren(_ls.snapshot())
	_karte.rufe.clear()
	return k


func _wahl_rufe() -> Array:
	return _karte.rufe.filter(func(r: Array) -> bool: return r[0] == EoFakeKarte.RUF_PROGNOSE_WAHL).map(
			func(r: Array) -> Array: return r[1])


func test_prognose_wahl_feld_mit_linie_ruft_karte_mit_linie_und_stufe() -> void:
	var k: EoBrennpunktSheetKnoten = _oeffnen_mit_stufe()
	(k.find_child("Feld0", false, false) as Button).pressed.emit()
	assert_array(_wahl_rufe()).is_equal([[Karte.WAHL_LINIE, LINIE_ID, STUFE]])


func test_prognose_wahl_ohne_stufe_ruft_karte_nicht() -> void:
	_karte.melden(Oberflaeche.TREFFER_BRENNPUNKT, HAFEN_ID)
	_karte.rufe.clear()
	(_knoten().find_child("Feld0", false, false) as Button).pressed.emit()
	assert_array(_wahl_rufe()).is_empty()


func test_prognose_wahl_abwahl_ruft_wahl_keine() -> void:
	var k: EoBrennpunktSheetKnoten = _oeffnen_mit_stufe()
	var feld: Button = k.find_child("Feld0", false, false) as Button
	feld.pressed.emit()
	feld.pressed.emit()
	assert_array(_wahl_rufe()).is_equal([[Karte.WAHL_LINIE, LINIE_ID, STUFE], [Karte.WAHL_KEINE, -1, 0]])


func test_prognose_wahl_nach_dem_senden_ruft_wahl_keine() -> void:
	var k: EoBrennpunktSheetKnoten = _oeffnen_mit_stufe()
	(k.find_child("Feld0", false, false) as Button).pressed.emit()
	(k.find_child("Bestaetigen", false, false) as Button).pressed.emit()
	assert_array(_wahl_rufe().back()).is_equal([Karte.WAHL_KEINE, -1, 0])


func test_prognose_wahl_schliessen_ruft_wahl_keine() -> void:
	var k: EoBrennpunktSheetKnoten = _oeffnen_mit_stufe()
	(k.find_child("Feld0", false, false) as Button).pressed.emit()
	_o.schliessen()
	assert_array(_wahl_rufe().back()).is_equal([Karte.WAHL_KEINE, -1, 0])


func test_prognose_wahl_folgt_nachreifender_stufe_nur_bei_aenderung() -> void:
	var k: EoBrennpunktSheetKnoten = _oeffnen_mit_stufe()
	(k.find_child("Feld0", false, false) as Button).pressed.emit()
	k.aktualisieren(_ls.snapshot())
	var messpunkte: Array[int] = [MESSPUNKT_S]
	var schluessel: Array[StringName] = [LOHNT]
	_ls.prognose_sicht = PrognoseLesesicht.aus_lauf(_prognose.anforderungen.size(), [[STUFE + 1]], messpunkte, schluessel)
	k.aktualisieren(_ls.snapshot())
	assert_array(_wahl_rufe()).is_equal([[Karte.WAHL_LINIE, LINIE_ID, STUFE], [Karte.WAHL_LINIE, LINIE_ID, STUFE + 1]])


func test_prognose_wahl_grundsatz_ruft_karte_mit_heimathafen_und_stufe() -> void:
	_grundsatz = true
	_ls.identitaet = IdentitaetLesesicht.new()
	_ls.identitaet.heimathafen = HEIMATHAFEN
	var k: EoBrennpunktSheetKnoten = _oeffnen_mit_stufe()
	(k.find_child("Feld0", false, false) as Button).pressed.emit()
	assert_array(_wahl_rufe()).is_equal([[Karte.WAHL_HAFEN, HEIMATHAFEN, STUFE]])


func test_prognose_wahl_grundsatz_ohne_heimathafen_ruft_karte_nicht() -> void:
	_grundsatz = true
	var k: EoBrennpunktSheetKnoten = _oeffnen_mit_stufe()
	(k.find_child("Feld0", false, false) as Button).pressed.emit()
	assert_array(_wahl_rufe()).is_empty()
