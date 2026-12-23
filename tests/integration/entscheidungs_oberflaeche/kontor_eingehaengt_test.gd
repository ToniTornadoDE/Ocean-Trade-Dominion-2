## EO Story 023 Teil A (Einhängen, Kontor-Zweig): Die fertigen Bauteile der Stories 012–015 und 020 hängen in der
## [Oberflaeche]. Kontor aus der Leiste öffnet Abrechnungsbogen, Grundsätze, Kredit, Tilgen und Darstellung als Ebene 2;
## der Abrechnungsbogen der Folge ist die echte Hülle mit „Weiter“. Wirtschaft kommt als [WirtschaftLesesicht] mit
## gesetzten Feldern, Werte aus den Wertedateien.
extends GdUnitTestSuite

const Fx := preload("res://tests/unit/entscheidungs_oberflaeche/fixtures/eo_masse_fixture.gd")
const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
const EO_REF_BILD: Vector2i = Vector2i(390, 844)
const T0_MS: int = 10000
## Besitzer des Spielers in den Fakes.
const BESITZER: int = 0
## Kasse, Schuld und Rahmen der Fixture-Lage (Rohzahlen Geld).
const KASSE: int = 5_000_000
const SCHULD: int = 1_000_000
const RAHMEN: int = 4_000_000
const REGELN: Dictionary = {"zins_bp": 100, "zinsdeckel_pm": 150, "tilgung_pm": 300, "kurz_teu": 60, "kais_max": 4}

var _ls: EoFakeLs
var _kern: EoFakeKern
var _karte: EoFakeKarte
var _z16: EoFake16
var _plattform: FestePlattform
var _o: Oberflaeche
var _wls: WirtschaftLesesicht
var _stichtag: bool = false
var _einstieg: int = 0


func before_test() -> void:
	_stichtag = false
	_einstieg = 0
	_kern = EoFakeKern.new()
	_ls = EoFakeLs.new()
	_ls.kern = _kern
	_karte = auto_free(EoFakeKarte.new())
	_z16 = EoFake16.new()
	_plattform = FestePlattform.new()
	_wls = WirtschaftLesesicht.new()
	_wls.besitzer = BESITZER
	_wls.kasse = KASSE
	_wls.schuld = SCHULD
	_wls.rahmen = RAHMEN
	_wls.kassen = {BESITZER: KASSE}
	_wls.schuld_je_besitzer = {BESITZER: SCHULD}
	_wls.rahmen_je_besitzer = {BESITZER: RAHMEN}
	var bild: SubViewport = auto_free(SubViewport.new())
	bild.size = EO_REF_BILD
	add_child(bild)
	_o = load(SZENE).instantiate() as Oberflaeche
	bild.add_child(_o)
	_o.set_process(false)
	var texte: Callable = EoFakeLs.schluessel_als_text
	_o.einrichten(_ls, _kern, EoFakePrognose.new(), _karte, texte, EoFakeLs.brennpunkte_lesen, Fx.masse())
	_o.zeit_quelle_setzen(func() -> int: return T0_MS)
	_o.nachweis_schliesszeiten_setzen(EoSchliesszeitenFixture.start())
	_o.folge_quellen_setzen(Callable(), func(_s: Snapshot) -> bool: return _stichtag, Callable(), Callable())
	_o.zeitraffer_verbinden(_z16)
	var darstellung: DarstellungSheet.Werte = DarstellungSheet.Werte.aus_text(_lesen(HostOberflaeche.PFAD_DARSTELLUNG))
	_o.kontor_werte_setzen(Abrechnungsbogen.Werte.aus_text(_lesen(HostOberflaeche.PFAD_BOGEN)),
			GrundsaetzeBlatt.Werte.aus_text(_lesen(HostOberflaeche.PFAD_GRUNDSAETZE)),
			KreditSheet.Werte.aus_text(_lesen(HostOberflaeche.PFAD_KREDIT)),
			KreditSheet.Gruende.aus_text(_lesen(HostOberflaeche.PFAD_GRUENDE)), darstellung, darstellung.feld_h)
	_o.kontor_quellen_setzen(func(_s: Snapshot) -> WirtschaftLesesicht: return _wls, BESITZER,
			func() -> String: return "", Callable(), REGELN)
	_o.geraete_setzen(GeraeteEinstellungen.new(_plattform, darstellung.textgroesse_stufen))
	_o.einstieg_wiederholen_gewuenscht.connect(func() -> void: _einstieg += 1)


func _lesen(pfad: String) -> String:
	return FileAccess.get_file_as_string(pfad)


func _kontor() -> Kontor:
	_o.leiste().kontor_getippt.emit()
	return _o.inhalt_knoten() as Kontor


func test_kontor_eingehaengt_leiste_oeffnet_kontor_mit_inhalt() -> void:
	var k: Kontor = _kontor()
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.KONTOR)
	assert_object(k).is_not_null()
	assert_bool(k.inhalt_lesen().eintraege.has(Kontor.EINTRAG_TILGEN)).is_true()
	assert_int(_o.stapel().oben().liste_eintraege.size()).is_equal(k.inhalt_lesen().eintraege.size())


func test_kontor_eingehaengt_abrechnung_ist_ebene_2_ohne_weiter() -> void:
	_kontor().tippen(Kontor.EINTRAG_ABRECHNUNG)
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.ABRECHNUNGSBOGEN)
	assert_int(_o.stapel().tiefe()).is_equal(2)
	assert_bool(_o.stapel().oben().mit_knopfzeile).is_false()
	assert_object(_o.inhalt_knoten() as Abrechnungsbogen).is_not_null()
	_o.zurueck()
	assert_object(_o.inhalt_knoten() as Kontor).is_not_null()


# GDD Regel 4: Der Bogen ist Knochenweiß mit Petrol-Text; auf dem Petrol-Sheet war er unlesbar (Tipptest 2026-12-22).
func test_kontor_eingehaengt_bogen_hat_hellen_grund_und_das_kontor_nicht() -> void:
	var werte: Abrechnungsbogen.Werte = Abrechnungsbogen.Werte.aus_text(_lesen(HostOberflaeche.PFAD_BOGEN))
	_o.leiste().kontor_getippt.emit()
	var kontor: Color = (_o._sheet.get_theme_stylebox(&"panel") as StyleBoxFlat).bg_color
	_o._kontor_eintrag(Kontor.EINTRAG_ABRECHNUNG)
	assert_that((_o._sheet.get_theme_stylebox(&"panel") as StyleBoxFlat).bg_color).is_equal(werte.knochenweiss)
	_o.zurueck()
	assert_that((_o._sheet.get_theme_stylebox(&"panel") as StyleBoxFlat).bg_color).is_equal(kontor)


func test_kontor_eingehaengt_kredit_ist_ebene_2_mit_lage() -> void:
	_kontor().tippen(Kontor.EINTRAG_KREDIT)
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.KREDIT)
	assert_int(_o.stapel().tiefe()).is_equal(2)
	var ks: KreditSheet = _o.inhalt_knoten() as KreditSheet
	assert_object(ks).is_not_null()
	assert_int(ks.lage().rahmen).is_equal(RAHMEN)
	assert_int(ks.lage().zins_bp).is_equal(REGELN["zins_bp"])
	assert_object(_o.kommando_weg(_o.stapel().oben())).is_same(ks.weg())


func test_kontor_eingehaengt_tilgen_ist_ebene_2() -> void:
	_kontor().tippen(Kontor.EINTRAG_TILGEN)
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.TILGEN)
	assert_object(_o.inhalt_knoten() as KreditSheet).is_not_null()


func test_kontor_eingehaengt_kredit_bekommt_neue_lage_je_snapshot() -> void:
	_kontor().tippen(Kontor.EINTRAG_KREDIT)
	_wls.rahmen = RAHMEN * 2
	# Jeder Abruf der Lesesicht liefert einen neuen Snapshot (EoFakeLs).
	_o._process(0.0)
	assert_int((_o.inhalt_knoten() as KreditSheet).lage().rahmen).is_equal(RAHMEN * 2)


func test_kontor_eingehaengt_darstellung_ist_ebene_2() -> void:
	_kontor().tippen(Kontor.EINTRAG_DARSTELLUNG)
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.DARSTELLUNG)
	assert_int(_o.stapel().tiefe()).is_equal(2)
	assert_object(_o.inhalt_knoten() as DarstellungSheet).is_not_null()


func test_kontor_eingehaengt_grundsaetze_ist_ebene_2_und_schliesst_beim_verlassen() -> void:
	_kontor().tippen(Kontor.EINTRAG_GRUNDSAETZE)
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.GRUNDSAETZE)
	assert_bool(_o.stapel().oben().ebene_2).is_true()
	assert_object(_o.grundsaetze_blatt()).is_not_null()
	_o.zurueck()
	assert_object(_o.grundsaetze_blatt()).is_null()


func test_kontor_eingehaengt_einstieg_meldet_wunsch() -> void:
	_kontor().tippen(Kontor.EINTRAG_EINSTIEG)
	assert_int(_einstieg).is_equal(1)


func test_kontor_eingehaengt_folge_oeffnet_echten_bogen_mit_weiter() -> void:
	_stichtag = true
	_o.lauf_beginnt()
	_z16.melden_ende()
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.ABRECHNUNGSBOGEN)
	assert_bool(_o.stapel().oben().mit_knopfzeile).is_true()
	var b: Abrechnungsbogen = _o.inhalt_knoten() as Abrechnungsbogen
	assert_object(b).is_not_null()
	b.weiter_tippen()
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.KEINE)


# Review 2026-12-22: Die Einträge des Bogens waren gezeichnet, aber ohne Empfänger.
func test_kontor_eingehaengt_bogen_kredit_oeffnet_kredit_als_ebene_2() -> void:
	_kontor().tippen(Kontor.EINTRAG_ABRECHNUNG)
	(_o.inhalt_knoten() as Abrechnungsbogen).knopf(Abrechnungsbogen.EINTRAG_KREDIT).pressed.emit()
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.KREDIT)
	assert_int((_o.inhalt_knoten() as KreditSheet).lage().rahmen).is_equal(RAHMEN)


func test_kontor_eingehaengt_bogen_tilgen_oeffnet_tilgen() -> void:
	_kontor().tippen(Kontor.EINTRAG_ABRECHNUNG)
	(_o.inhalt_knoten() as Abrechnungsbogen).knopf(Abrechnungsbogen.EINTRAG_TILGEN).pressed.emit()
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.TILGEN)


func test_kontor_eingehaengt_bogen_investieren_oeffnet_investieren() -> void:
	_kontor().tippen(Kontor.EINTRAG_ABRECHNUNG)
	(_o.inhalt_knoten() as Abrechnungsbogen).knopf(Abrechnungsbogen.EINTRAG_INVESTIEREN).pressed.emit()
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.INVESTIEREN)


func test_kontor_eingehaengt_bogen_der_folge_kredit_und_zurueck_behaelt_weiter() -> void:
	_stichtag = true
	_o.lauf_beginnt()
	_z16.melden_ende()
	(_o.inhalt_knoten() as Abrechnungsbogen).knopf(Abrechnungsbogen.EINTRAG_KREDIT).pressed.emit()
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.KREDIT)
	assert_int(_o.stapel().tiefe()).is_equal(2)
	_o.zurueck()
	var b: Abrechnungsbogen = _o.inhalt_knoten() as Abrechnungsbogen
	assert_object(b.weiter_knopf()).is_not_null()
	b.weiter_tippen()
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.KEINE)


func _ebenen_kopf() -> EoEbenenKopf:
	return _o.get_node("Sheet/EbenenKopf") as EoEbenenKopf


# Regel 5, R2: Auf Ebene 1 steht kein „‹ Zurück“, auf Ebene 2 steht es mit Titel in der Titelzeile und führt zurück.
func test_kontor_eingehaengt_zurueck_steht_nur_auf_ebene_2_und_fuehrt_zum_kontor() -> void:
	var masse: OberflaecheMasse = Fx.masse()
	for e: Array in [[Kontor.EINTRAG_KREDIT, "Kredit"],
			[Kontor.EINTRAG_GRUNDSAETZE, "Grundsätze der Reederei"], [Kontor.EINTRAG_DARSTELLUNG, "Darstellung"],
			[Kontor.EINTRAG_SPIELSTAND, "Spielstand"]]:
		var k: Kontor = _kontor()
		assert_bool(_ebenen_kopf().visible).is_false()
		k.tippen(e[0])
		await get_tree().process_frame

		assert_int(_o.stapel().tiefe()).is_equal(2)
		assert_str(_ebenen_kopf().titel_text()).is_equal(e[1])
		var knopf: Button = _ebenen_kopf().knopf()
		assert_str(knopf.text).is_equal("‹ Zurück")
		assert_bool(knopf.is_visible_in_tree() and knopf.size.x >= masse.bedien_min and knopf.size.y >= masse.bedien_min).is_true()
		var sheet: Control = _o.get_node("Sheet")
		var kopf: Rect2 = knopf.get_global_rect()
		assert_float(kopf.position.y).is_greater_equal(sheet.global_position.y)
		if _o.inhalt_knoten() != null:
			assert_float(_o.inhalt_knoten().global_position.y).is_greater_equal(kopf.end.y)
		knopf.pressed.emit()

		assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.KONTOR)
		assert_bool(_ebenen_kopf().visible).is_false()
		_o.schliessen()


# UX `kontor.md`, Bogen-Kopf: Der Bogen trägt „‹ Zurück“ in seinem Petrol-Kopf, nicht in einer Zeile darüber.
func test_kontor_eingehaengt_bogen_auf_ebene_2_traegt_zurueck_im_eigenen_kopf() -> void:
	# Arrange
	_kontor().tippen(Kontor.EINTRAG_ABRECHNUNG)
	await get_tree().process_frame

	# Assert
	var b: Abrechnungsbogen = _o.inhalt_knoten() as Abrechnungsbogen
	assert_bool(_ebenen_kopf().visible).is_false()
	assert_str(b.zurueck_knopf().text).is_equal("‹ Zurück")
	assert_float(b.zurueck_knopf().size.y).is_greater_equal(Fx.masse().bedien_min)
	assert_object(b.weiter_knopf()).is_null()

	# Act
	b.zurueck_knopf().pressed.emit()

	# Assert
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.KONTOR)


# Der Titel steht einmal: Der Kopf übernimmt ihn, die eigene Titelzeile des Blatts weicht.
func test_kontor_eingehaengt_titel_steht_auf_ebene_2_nur_einmal() -> void:
	_kontor().tippen(Kontor.EINTRAG_KREDIT)

	assert_bool((_o.inhalt_knoten().get_node("Titel") as Label).visible).is_false()


func test_kontor_eingehaengt_texte_aus_datei() -> void:
	var a: HostOberflaeche = HostOberflaeche.aus_roh(HostOberflaeche.dateien_lesen())
	assert_str(a.fehler_pfad).is_empty()
	var t: Variant = HostOberflaeche.texte_aus(_lesen(HostOberflaeche.PFAD_TEXTE))
	assert_str(String((t as Dictionary)["eo_querformat_hinweis"])).is_equal(
			"Ocean Trade Dominion läuft im Hochformat. Bitte das Gerät drehen.")
	assert_object(HostOberflaeche.texte_aus("{}")).is_null()
