## EO Story 021, eingehängt: Hinweisband und Menü Spielstand in der echten Szene `oberflaeche.tscn` (AC-31, Regeln 8
## und 21). Die Oberfläche reicht das Bild ans Band, liest je Bild `welt_da` aus `kern_status()`, meldet der Karte
## nur Änderungen von „Band steht“ und öffnet das Menü im [SheetStapel]. Tipps laufen als echte Maus-Ereignisse.
extends GdUnitTestSuite

const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
## Kopie von `assets/data/darstellung/hinweisband.json` als Fixture (kein Datei-I/O im Test).
const HINWEISBAND: String = """{"baender": {"probe_im_browser": "Probe im Browser", "nicht_gesichert": "Nicht gesichert",
"speicher_voll": "Speicher voll · Exportieren", "speichern_nicht_moeglich": "Speichern nicht möglich"},
"grund": "#184C58", "kante": "#648084", "kante_px": 1, "druck_grund": "#0C3440", "druck_kante": "#ECE4D4",
"druck_kante_px": 2, "schrift": "#ECE4D4", "schrift_groesse": 13, "pfeil": "›", "pille_hoehe": 32,
"treffer_hoehe": 44, "rand": 16, "radius": 16, "oben": 47, "hintergrund": "#0C3440"}"""
## Auszug von `assets/data/darstellung/spielstand_meldungen.json` mit allen Pflichtfeldern.
const MELDUNGEN: String = """{"grund_texte": {"nicht_gesichert": "Nicht gesichert. Neues seit der letzten Sicherung fehlt noch.",
"speicher_voll": "Speicher voll. Neues wird nicht gesichert.", "speichern_nicht_moeglich": "Speichern nicht möglich.",
"ohne_speicher": "In diesem Fenster wird nichts gesichert.", "datei_beschaedigt": "Datei beschädigt.",
"bitte_aktualisieren": "Bitte aktualisieren.", "schon_geladen": "Schon geladen."},
"sperren": {"sichern_haengt": {"titel": "a", "text": "b"}, "woanders_geoeffnet": {"titel": "c", "text": "d"}},
"sperre_aktionen": {"exportieren": "Exportieren", "neu_laden": "Neu laden"},
"eintraege_fehlen": {"titel": "t", "text": "x", "knopf": "k"},
"vergleich": {"diese_welt": "1", "import": "2", "aelter": "3", "unbekannt": "4", "zuerst_exportieren": "5",
"streifen_frage": "6", "streifen_folge": "7", "streifen_unumkehrbar": "8", "abbrechen": "9", "ersetzen": "10",
"einheit_tag": "Tag", "einheit_tage": "Tage", "einheit_stunden": "h", "import_titel": "11", "import_hinweis": "12",
"import_datei": "13", "import_text": "14", "trenner": "15", "pfeil": "16"},
"sheet": {"titel": "s", "text": "s", "knopf": "s"},
"eintraege": {"exportieren": "Exportieren", "importieren": "Importieren", "neue_welt": "Neue Welt",
"import_link": "Spielstand importieren"},
"schrift": "#ECE4D4", "grund": "#184C58", "kante": "#648084", "scrim": "#000000", "hintergrund": "#0C3440",
"titel_groesse": 28, "text_groesse": 15, "knopf_hoehe": 48, "rand": 16, "radius": 16, "gesperrt_deckkraft": 0.4}"""
const TEXTE: Dictionary = {
	&"eo_leiste_brennpunkte_n": "{n} Brennpunkte",
	&"eo_leiste_brennpunkte": "Brennpunkte",
	&"eo_leiste_kontor": "Kontor",
	&"eo_leiste_nah": "Nah",
	&"eo_leiste_welt": "Welt",
}
## Bild von `EO_REF` mit Safe Area oben wie im Safari-Tab (GDD Fixtures).
const BILD: Dictionary = {"b": 390.0, "h": 844.0, "safe_o": 47.0, "safe_u": 34.0}
const KF_OBEN: float = 91.0
## Breiteres Fenster am Rechner (Befund der Fensterbreite 390 auf 780 dp).
const BREITES_BILD: Vector2i = Vector2i(780, 844)


## Lesesicht des Spielstands mit gesteuertem Sicherungsstatus; Vorrang und Tipp-Regel bleiben die echten.
class SteuerSicht extends SpielstandLesesicht:
	var status: SpeicherStatus.Wert = SpeicherStatus.Wert.GESICHERT

	var ohne_band: bool = false

	func _status() -> SpeicherStatus.Wert:
		return status

	func band() -> StringName:
		return SpielstandLesesicht.BAND_KEINS if ohne_band else super()


## Lesesicht des Kerns mit einstellbarem Kernzustand (ohne Welt: [constant KernZustand.LADEN]).
class ZustandLs extends EoFakeLs:
	var zustand: StringName = KernZustand.LIVE

	func kern_status() -> KernStatus:
		var s: KernStatus = KernStatus.new()
		s.zustand = zustand
		return s


var _ls: ZustandLs
var _sicht: SteuerSicht
var _karte: EoFakeKarte
var _o: Oberflaeche
var _bild: SubViewport
var _kern: EoFakeKern


func before_test() -> void:
	var umgebung: SpeicherUmgebung = SpeicherUmgebung.new(FakeAdapter.new(), AuftragsZaehler.new())
	umgebung.pruefen()
	_sicht = SteuerSicht.new(umgebung, null, KernStatus.new())
	_ls = ZustandLs.new()
	_kern = EoFakeKern.new()
	_karte = auto_free(EoFakeKarte.new())
	_bild = auto_free(SubViewport.new())
	_bild.size = Vector2i(int(BILD["b"]), int(BILD["h"]))
	add_child(_bild)
	_o = load(SZENE).instantiate() as Oberflaeche
	_bild.add_child(_o)
	_o.set_process(false)
	_o.einrichten(_ls, _kern, EoFakePrognose.new(), _karte, func(k: StringName) -> String: return TEXTE[k],
			EoFakeLs.brennpunkte_lesen, null, _sicht, HinweisbandWerte.aus_text(HINWEISBAND),
			SpielstandMeldungenWerte.aus_text(MELDUNGEN))
	_o.bild_setzen(BILD, KF_OBEN)


# AC-31: ohne Band ist das Band über die Oberfläche unsichtbar, Probe im Tab macht es sichtbar
func test_band_ueber_oberflaeche_sichtbar_und_unsichtbar() -> void:
	_sicht.status = SpeicherStatus.Wert.GESICHERT
	var app: FakeAdapter = FakeAdapter.new()
	app.ist_app = true
	var umgebung: SpeicherUmgebung = SpeicherUmgebung.new(app, AuftragsZaehler.new())
	umgebung.pruefen()
	var ohne: SteuerSicht = SteuerSicht.new(umgebung, null, KernStatus.new())
	var o: Oberflaeche = load(SZENE).instantiate() as Oberflaeche
	_bild.add_child(o)
	o.set_process(false)
	var karte: EoFakeKarte = auto_free(EoFakeKarte.new())
	o.einrichten(_ls, EoFakeKern.new(), EoFakePrognose.new(), karte, func(k: StringName) -> String: return TEXTE[k],
			EoFakeLs.brennpunkte_lesen, null, ohne, HinweisbandWerte.aus_text(HINWEISBAND),
			SpielstandMeldungenWerte.aus_text(MELDUNGEN))

	o._process(0.0)
	_o._process(0.0)

	assert_bool(o.hinweisband().steht()).is_false()
	assert_bool(o.hinweisband().visible).is_false()
	assert_bool(_o.hinweisband().steht()).is_true()
	assert_bool(_o.hinweisband().visible).is_true()
	assert_str(_o.hinweisband().band_text()).is_equal("Probe im Browser")
	assert_float(_o.hinweisband().position.y).is_equal(float(BILD["safe_o"]))
	o.free()


# UX-Spec `einstieg.md` und `hauptbildschirm.md`: Band 47 bis 79 dp, Treffer bis 91 (TD-004)
func test_pille_steht_oben_in_der_trefferflaeche() -> void:
	_o._process(0.0)
	var band: Hinweisband = _o.hinweisband()
	var oben: float = band.global_position.y + band.pillen_rechteck().position.y
	assert_float(oben).is_equal(47.0)
	assert_float(oben + band.pillen_rechteck().size.y).is_equal(79.0)
	assert_float(band.get_global_rect().end.y).is_equal(91.0)


# Befund 2026-12-22: Ändert sich nur die Fenstergröße, meldet die Plattform keine neue Lage; Band und Stapel folgen
# trotzdem dem neuen Bild und behalten die Safe Area.
func test_band_und_sheet_folgen_der_fenstergroesse_ohne_neue_lage() -> void:
	_o.plattform_verbinden(FestePlattform.new(PlattformLage.new({&"safe_o": BILD["safe_o"], &"safe_u": BILD["safe_u"]})),
			func(k: StringName) -> String: return String(k))
	_o._process(0.0)
	_o.leiste().kontor_getippt.emit()
	_karte.rufe.clear()

	_bild.size = BREITES_BILD
	await _layout()

	assert_float(_o.hinweisband().get_global_rect().get_center().x).is_equal(BREITES_BILD.x / 2.0)
	assert_float(_o.hinweisband().position.y).is_equal(float(BILD["safe_o"]))
	assert_array(_karte.ruf_namen()).contains([EoFakeKarte.RUF_SHEET_OBERKANTE])


# AC-31: Tipp aufs Band öffnet das Menü Spielstand als Ebene 1 im Stapel, mit Grund im Kopf
func test_tipp_auf_band_oeffnet_menue_im_stapel_als_ebene_1() -> void:
	_sicht.status = SpeicherStatus.Wert.NICHT_GESICHERT
	_o._process(0.0)
	await _layout()

	await _tippen(_o.hinweisband())

	assert_int(_o.stapel().tiefe()).is_equal(1)
	assert_str(String(_o.offene_oberflaeche())).is_equal(String(Oberflaeche.SPIELSTAND))
	assert_bool(_o.menue_spielstand().visible).is_true()
	assert_bool(_o.menue_spielstand().aus_band()).is_true()
	assert_str(_o.menue_spielstand().grund_text()).is_equal("Nicht gesichert. Neues seit der letzten Sicherung fehlt noch.")


# Regel 6: Ersetzt das Menü ein Panel der Karte, endet dessen Ruf beim Schließen; sonst bliebe die Karte abgedunkelt.
func test_tipp_auf_band_ueber_einem_panel_beendet_den_ruf_an_die_karte() -> void:
	for fall: Array in [[Oberflaeche.TREFFER_HAFEN, EoFakeKarte.RUF_HAFENAUSWAHL, -1],
			[Oberflaeche.TREFFER_EIGENE_LINIE, EoFakeKarte.RUF_LINIENFILTER, -1],
			[Oberflaeche.TREFFER_BRENNPUNKT, EoFakeKarte.RUF_FOKUS, []]]:
		_karte.melden(fall[0], 1)
		_karte.rufe.clear()
		_o._auf_band_tipp(&"probe_im_browser")
		assert_str(String(_o.offene_oberflaeche())).is_equal(String(Oberflaeche.SPIELSTAND))
		_o.schliessen()
		assert_array(_karte.rufe).contains([[fall[1], fall[2]]])


# AC-31: Kontor → Spielstand setzt dasselbe Menü als Ebene 2 auf, ohne Grund-Zeile; Wahl geht nach außen
func test_kontor_spielstand_ebene_2_und_wahl_geht_nach_aussen() -> void:
	_o._process(0.0)
	_o.leiste().kontor_getippt.emit()
	var gewaehlt: Array[StringName] = []
	var bestaetigen: Array[StringName] = []
	_o.spielstand_eintrag_gewaehlt.connect(func(e: StringName) -> void: gewaehlt.append(e))
	_o.spielstand_bestaetigung_gewuenscht.connect(func(e: StringName) -> void: bestaetigen.append(e))

	_o.spielstand_aus_kontor()
	_o.menue_spielstand().tippen(&"neue_welt")
	_o.menue_spielstand().tippen(&"exportieren")

	assert_int(_o.stapel().tiefe()).is_equal(2)
	assert_str(String(_o.offene_oberflaeche())).is_equal(String(Oberflaeche.SPIELSTAND))
	assert_str(_o.menue_spielstand().grund_text()).is_equal("")
	assert_array(bestaetigen).is_equal([&"neue_welt"])
	assert_array(gewaehlt).is_equal([&"exportieren"])


# Regel 21 / Karte Regel 14: die Karte erhält hinweisband_steht nur beim Einrichten und bei Änderung
func test_karte_erhaelt_hinweisband_steht_nur_bei_aenderung() -> void:
	_o._process(0.0)
	_o._process(0.0)
	_sicht.status = SpeicherStatus.Wert.NICHT_GESICHERT
	_o._process(0.0)

	assert_array(_band_rufe()).is_equal([false, true])


# Regel 21: verschwindet das Band, meldet die Oberfläche false
func test_karte_erhaelt_false_wenn_band_verschwindet() -> void:
	_o._process(0.0)
	_sicht.ohne_band = true
	_o._process(0.0)
	_o._process(0.0)

	assert_array(_band_rufe()).is_equal([false, true, false])


# AC-31: ohne Welt (Kernzustand laden) steht das Band, der Tipp bewirkt nichts
func test_ohne_welt_tipp_auf_band_bewirkt_nichts() -> void:
	_ls.zustand = KernZustand.LADEN
	_o._process(0.0)
	await _layout()

	await _tippen(_o.hinweisband())

	assert_bool(_o.hinweisband().steht()).is_true()
	assert_bool(_o.stapel().leer()).is_true()
	assert_str(String(_o.offene_oberflaeche())).is_equal(String(Oberflaeche.KEINE))


# Review 2026-12-22, Regel 11: solange ein Kommando auf das Journal wartet, ersetzt der Tipp aufs Band den Stapel nicht.
func test_tipp_auf_band_beim_warten_auf_das_journal_laesst_den_stapel() -> void:
	_sicht.status = SpeicherStatus.Wert.NICHT_GESICHERT
	_o._process(0.0)
	_o.leiste().kontor_getippt.emit()
	_kern.antwort_senden = PruefErgebnis.new()
	_kern.antwort_senden.offen = true
	_o.kommando_weg(_o.stapel().oben()).senden(Kommando.new(), 0)
	assert_bool(_o.eingabe_frei()).is_false()

	_o.hinweisband().menue_gewuenscht.emit(&"nicht_gesichert")

	assert_str(String(_o.offene_oberflaeche())).is_equal(String(Oberflaeche.KONTOR))


func _band_rufe() -> Array:
	var werte: Array = []
	for r: Array in _karte.rufe:
		if r[0] == EoFakeKarte.RUF_HINWEISBAND_STEHT:
			werte.append(r[1])
	return werte


func _layout() -> void:
	await get_tree().process_frame
	await get_tree().process_frame


# Echter Tipp: Maustaste in der Mitte von [param ziel] drücken und lösen.
func _tippen(ziel: Control) -> void:
	for gedrueckt: bool in [true, false]:
		var e: InputEventMouseButton = InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = gedrueckt
		e.position = ziel.get_global_rect().get_center()
		e.global_position = e.position
		_bild.push_input(e)
	await get_tree().process_frame


# Textgröße (Regel 25, AC-48): Das Band folgt den Geräte-Einstellungen; der gesperrte Rand der Karte bleibt.
func test_band_waechst_mit_der_textgroesse_und_der_kartenrand_bleibt() -> void:
	_sicht.status = SpeicherStatus.Wert.SPEICHER_VOLL
	_o._process(0.016)
	var band: Hinweisband = _o.get_node("Hinweisband")
	var unten: float = band.unterkante()
	assert_bool(band.steht()).is_true()
	_o._schrift_setzen(2000)
	assert_int(band.schrift_groesse()).is_equal(26)
	assert_float(band.unterkante()).is_equal(unten)
	_o._schrift_setzen(1000)
	assert_int(band.schrift_groesse()).is_equal(13)
