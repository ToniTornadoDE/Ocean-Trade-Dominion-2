## EO Story 010: Folge nach dem Zeitraffer (AC-22, Regel 18), Dispo-Band (AC-25, Regel 22) und Systemgeste im Bogen der
## Folge (AC-47, UR18, KZ4; TR-oberflaeche-006). 16 ist `FAKE_16` ([EoFake16]), die Schließzeiten kommen aus der Fabrik
## [EoSchliesszeitenFixture], die Zeit aus einer injizierten Uhr. Die Geste kommt über [FestePlattform] wie im Host; der
## Web-Beleg von AC-47 (Playwright) liegt außerhalb.
extends GdUnitTestSuite

const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
const TEXTE: Dictionary = {
	&"eo_leiste_brennpunkte_n": "{n} Brennpunkte",
	&"eo_leiste_brennpunkte": "Brennpunkte",
	&"eo_leiste_kontor": "Kontor",
	&"eo_leiste_nah": "Nah",
	&"eo_leiste_welt": "Welt",
	&"eo_querformat_hinweis": "Ocean Trade Dominion läuft im Hochformat. Bitte das Gerät drehen.",
}
const EO_REF_BILD: Vector2i = Vector2i(390, 844)
## Kennung eines Hafens der Fixtures (für einen Kartentreffer).
const HAFEN_HAMBURG: int = 1
## Startzeit der Uhr in ms.
const T0_MS: int = 10000

var _ls: EoFakeLs
var _kern: EoFakeKern
var _karte: EoFakeKarte
var _z16: EoFake16
var _plattform: FestePlattform
var _o: Oberflaeche
var _jetzt_ms: int = T0_MS
var _nachweis: FolgeNachZeitraffer.NachweisStand = FolgeNachZeitraffer.NachweisStand.KEINER
var _stichtag: bool = false
var _kasse: int = 0
var _reduziert: bool = false


func before_test() -> void:
	_jetzt_ms = T0_MS
	_nachweis = FolgeNachZeitraffer.NachweisStand.KEINER
	_stichtag = false
	_kasse = 0
	_reduziert = false
	_kern = EoFakeKern.new()
	_ls = EoFakeLs.new()
	_ls.kern = _kern
	_karte = auto_free(EoFakeKarte.new())
	_z16 = EoFake16.new()
	_plattform = FestePlattform.new()
	var bild: SubViewport = auto_free(SubViewport.new())
	bild.size = EO_REF_BILD
	add_child(bild)
	_o = load(SZENE).instantiate() as Oberflaeche
	bild.add_child(_o)
	_o.set_process(false)
	var texte: Callable = func(k: StringName) -> String: return TEXTE[k]
	_o.einrichten(_ls, _kern, EoFakePrognose.new(), _karte, texte, EoFakeLs.brennpunkte_lesen)
	_o.plattform_verbinden(_plattform, texte)
	_o.zeit_quelle_setzen(func() -> int: return _jetzt_ms)
	_o.nachweis_schliesszeiten_setzen(EoSchliesszeitenFixture.start())
	_o.folge_quellen_setzen(
		func(_s: Snapshot) -> FolgeNachZeitraffer.NachweisStand: return _nachweis,
		func(_s: Snapshot) -> bool: return _stichtag,
		func(_s: Snapshot) -> bool: return _kasse < 0,
		func() -> bool: return _reduziert)
	_o.zeitraffer_verbinden(_z16)


# AC-22: Stichtag und 2 offene Brennpunkte: zuerst der Bogen, nach „Weiter“ die Liste; die Leiste ist im Lauf verdeckt.
func test_folge_mit_stichtag_oeffnet_erst_bogen_dann_nach_weiter_die_liste() -> void:
	_stichtag = true
	_offene_brennpunkte(2)
	_o.lauf_beginnt()
	assert_bool(_o.leiste().visible).is_false()
	assert_int(_o.eingabe_sperre().wirksam()).is_equal(EingabeSperre.Grund.LAUF)
	_bild()
	assert_bool(_o.leiste().visible).is_false()

	_z16.melden_ende()
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.ABRECHNUNGSBOGEN)
	assert_int(_o.stapel().tiefe()).is_equal(1)
	assert_int(_o.folge().schritt()).is_equal(FolgeNachZeitraffer.Schritt.BOGEN)
	_o.folge_weiter()

	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.BRENNPUNKTLISTE)
	assert_int(_o.stapel().tiefe()).is_equal(1)
	assert_int(_o.eingabe_sperre().wirksam()).is_equal(EingabeSperre.Grund.KEINE)


# AC-22: ohne Stichtag direkt die Liste; Schließen der Liste beendet die Folge.
func test_folge_ohne_stichtag_oeffnet_direkt_die_liste() -> void:
	_offene_brennpunkte(2)
	_o.lauf_beginnt()
	_z16.melden_ende()

	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.BRENNPUNKTLISTE)
	_o.schliessen()
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.KEINE)
	assert_bool(_o.folge().laeuft()).is_false()
	assert_bool(_o.leiste().visible).is_true()


# AC-22: ohne Stichtag und ohne offene Brennpunkte bleibt Ruhe; die Leiste steht wieder.
func test_folge_ohne_stichtag_und_ohne_brennpunkte_bleibt_ruhe() -> void:
	_offene_brennpunkte(0)
	_o.lauf_beginnt()
	_z16.melden_ende()

	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.KEINE)
	assert_bool(_o.folge().laeuft()).is_false()
	assert_bool(_o.leiste().visible).is_true()


# AC-22: Der Beginn des Laufs schließt einen offenen Stapel (neuer Besuch) und verdeckt die Leiste bis zum Ende.
func test_lauf_schliesst_den_stapel_und_verdeckt_die_leiste_bis_zum_ende() -> void:
	_offene_brennpunkte(0)
	_karte.melden(Oberflaeche.TREFFER_HAFEN, HAFEN_HAMBURG)
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.HAFEN)
	_o.lauf_beginnt()

	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.KEINE)
	assert_bool(_o.leiste().visible).is_false()
	_karte.melden(Oberflaeche.TREFFER_HAFEN, HAFEN_HAMBURG)
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.KEINE)
	assert_bool(_o.leiste().visible).is_false()
	_z16.melden_ende()
	assert_bool(_o.leiste().visible).is_true()


# AC-22 (KO9): „Logbuch“ im Kontor ersetzt den Stapel; FAKE_16 protokolliert „Logbuch öffnen“.
func test_kontor_logbuch_schliesst_den_stapel_und_ruft_logbuch_oeffnen() -> void:
	_o.leiste().kontor_getippt.emit()
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.KONTOR)
	_o.kontor_logbuch()

	assert_bool(_o.stapel().leer()).is_true()
	assert_bool(_z16.blatt_offen).is_true()
	assert_array(_z16.protokoll).contains_exactly([EoFake16.LOGBUCH_OEFFNEN])


# AC-22 (Halbblatt-Fall): Bogen erst nach halten_ms + max_zwei_fenster_ms ab dem Wechsel nach Gesehen.
func test_nachweis_bereit_oeffnet_bogen_erst_nach_halten_plus_obergrenze_ab_gesehen() -> void:
	var zeiten: NachweisSchliesszeiten = EoSchliesszeitenFixture.start()
	var warte_ms: int = zeiten.halten_ms() + zeiten.max_zwei_fenster_ms()
	_stichtag = true
	_offene_brennpunkte(2)
	_nachweis = FolgeNachZeitraffer.NachweisStand.BEREIT
	_o.lauf_beginnt()
	_z16.melden_ende()
	assert_int(_o.folge().schritt()).is_equal(FolgeNachZeitraffer.Schritt.NACHWEIS)
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.KEINE)
	_jetzt_ms += warte_ms * 3
	_bild()
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.KEINE)

	_nachweis = FolgeNachZeitraffer.NachweisStand.GESEHEN
	var gesehen_ms: int = _jetzt_ms
	_bild()
	_jetzt_ms = gesehen_ms + warte_ms - 1
	_bild()
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.KEINE)
	_jetzt_ms = gesehen_ms + warte_ms
	_bild()

	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.ABRECHNUNGSBOGEN)
	assert_int(_o.folge().schritt()).is_equal(FolgeNachZeitraffer.Schritt.BOGEN)


# AC-22 (Halbblatt-Fall): ein Tipp auf die Karte öffnet den Bogen sofort und öffnet selbst kein Panel.
func test_tipp_auf_die_karte_kuerzt_die_wartezeit_ab() -> void:
	_stichtag = true
	_nachweis = FolgeNachZeitraffer.NachweisStand.GESEHEN
	_o.lauf_beginnt()
	_z16.melden_ende()
	_bild()
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.KEINE)
	_karte.melden(Oberflaeche.TREFFER_HAFEN, HAFEN_HAMBURG)

	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.ABRECHNUNGSBOGEN)
	assert_bool(_karte.ruf_namen().has(&"hafenauswahl")).is_false()


# AC-22 (Halbblatt-Fall): bei reduzierter Bewegung ist die Wartezeit 0.
func test_reduzierte_bewegung_wartet_nicht() -> void:
	_reduziert = true
	_stichtag = true
	_nachweis = FolgeNachZeitraffer.NachweisStand.GESEHEN
	_o.lauf_beginnt()
	_z16.melden_ende()
	_bild()

	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.ABRECHNUNGSBOGEN)
	assert_int(_o.folge().wartezeit_ms(true)).is_equal(0)
	assert_int(_o.folge().wartezeit_ms(false)).is_equal(
			EoSchliesszeitenFixture.HALTEN_MS + EoSchliesszeitenFixture.MAX_ZWEI_MS)


# AC-22 / KZ4: Griff am Bogen der Folge wirkt wie „Weiter“.
func test_griff_am_bogen_der_folge_wirkt_wie_weiter() -> void:
	_stichtag = true
	_offene_brennpunkte(2)
	_o.lauf_beginnt()
	_z16.melden_ende()
	_o.schliessen()

	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.BRENNPUNKTLISTE)


# AC-25: Kasse unter null: Dispo-Band in Kontor und Bogen, nicht in Ruhe (über der Karte) und nicht in der Liste.
func test_dispo_band_steht_nur_im_kopf_von_kontor_und_bogen() -> void:
	_kasse = -1
	_stichtag = true
	_offene_brennpunkte(2)
	assert_bool(_o.dispo_band_steht()).is_false()
	_o.leiste().kontor_getippt.emit()
	assert_bool(_o.dispo_band_steht()).is_true()
	_o.lauf_beginnt()
	_z16.melden_ende()
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.ABRECHNUNGSBOGEN)
	assert_bool(_o.dispo_band_steht()).is_true()
	_o.folge_weiter()
	assert_bool(_o.dispo_band_steht()).is_false()

	_kasse = 0
	_o.leiste().kontor_getippt.emit()
	_bild()
	assert_bool(_o.dispo_band_steht()).is_false()


# AC-47: Systemgeste im Bogen der Folge mit 2 offenen Brennpunkten wirkt wie „Weiter“: Bogen zu, Liste offen.
func test_systemgeste_im_bogen_der_folge_oeffnet_die_liste() -> void:
	_stichtag = true
	_offene_brennpunkte(2)
	_o.lauf_beginnt()
	_z16.melden_ende()
	_plattform.zurueck_geste.emit()

	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.BRENNPUNKTLISTE)
	assert_int(_o.folge().schritt()).is_equal(FolgeNachZeitraffer.Schritt.LISTE)


# AC-47: ohne offene Brennpunkte bleibt nach der Geste Ruhe.
func test_systemgeste_im_bogen_ohne_brennpunkte_fuehrt_in_ruhe() -> void:
	_stichtag = true
	_offene_brennpunkte(0)
	_o.lauf_beginnt()
	_z16.melden_ende()
	_plattform.zurueck_geste.emit()

	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.KEINE)
	assert_bool(_o.folge().laeuft()).is_false()


# AC-47 Gegenprobe (AC-30): in der Liste der Folge wirkt die Geste wie Schließen und beendet die Folge.
func test_systemgeste_in_der_liste_der_folge_beendet_die_folge() -> void:
	_offene_brennpunkte(2)
	_o.lauf_beginnt()
	_z16.melden_ende()
	_plattform.zurueck_geste.emit()

	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.KEINE)
	assert_bool(_o.folge().laeuft()).is_false()


# Regel 18: Öffnet der Spieler während des Wartens selbst eine Oberfläche, endet die Folge; der Bogen ersetzt sie nicht.
func test_eigene_oberflaeche_beim_warten_auf_den_nachweis_beendet_die_folge() -> void:
	_stichtag = true
	_nachweis = FolgeNachZeitraffer.NachweisStand.BEREIT
	_o.lauf_beginnt()
	_z16.melden_ende()
	_o.leiste().kontor_getippt.emit()
	_nachweis = FolgeNachZeitraffer.NachweisStand.KEINER
	_bild()

	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.KONTOR)
	assert_bool(_o.folge().laeuft()).is_false()


func _offene_brennpunkte(n: int) -> void:
	var gesetzt: Array[bool] = []
	for i: int in n:
		gesetzt.append(false)
	_ls.brennpunkte_gesetzt = gesetzt
	_bild()


func _bild() -> void:
	_o._process(0.0)
