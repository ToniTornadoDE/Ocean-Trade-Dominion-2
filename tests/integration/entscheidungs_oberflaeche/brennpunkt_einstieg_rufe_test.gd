## Rufe des Einstiegs an das Brennpunkt-Sheet (GDD Einstieg Regel 10; `design/ux/einstieg.md` EI-UX-AC-9 und -11):
## [method Oberflaeche.brennpunkt_sheet_oeffnen_zu] öffnet genau den übergebenen Eintrag,
## [method Oberflaeche.prognose_zeile_rechteck] liefert die Lage der Prognose-Zeile.
extends GdUnitTestSuite

const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
const EO_REF_BILD: Vector2i = Vector2i(390, 844)
## Dieselbe Zahl als Hafen und als Linie.
const ZAHL: int = 7
const LINIE_A: int = 2
const LINIE_B: int = 4
const SCHWERE: int = 1000
const SOLL_WERTE: Array[int] = [2, 3]


## Kern, der auf Wunsch jede Maßnahme mit der ersten Zielzahl ablehnt.
class KernMitErsterAblehnung:
	extends EoFakeKern

	var erste_ablehnen: bool = false

	func kommando_pruefen(kommando: Kommando) -> PruefErgebnis:
		var e: PruefErgebnis = super(kommando)
		if erste_ablehnen and int(kommando.nutzdaten[SchiffeApi.NUTZ_SOLL]) == SOLL_WERTE[0]:
			e.angenommen = false
			e.grund = &"linie_unbekannt"
		return e


var _o: Oberflaeche
var _karte: EoFakeKarte
var _kern: KernMitErsterAblehnung
var _liste: BrennpunktListe
var _engpass: Brennpunkt
var _berg_a: Brennpunkt
var _berg_b: Brennpunkt
var _takt: Brennpunkt


func before_test() -> void:
	_engpass = _bp(Brennpunkt.Art.ENGPASS, ZAHL, 0)
	_berg_a = _bp(Brennpunkt.Art.FRACHTBERG, ZAHL, LINIE_A)
	_berg_b = _bp(Brennpunkt.Art.FRACHTBERG, ZAHL, LINIE_B)
	_takt = _bp(Brennpunkt.Art.TAKT, 0, ZAHL)
	_liste = BrennpunktListe.new()
	_liste.eintraege.assign([_engpass, _berg_a, _berg_b, _takt])
	_liste.gesamt = _liste.eintraege.size()
	_kern = KernMitErsterAblehnung.new()
	var ls := EoFakeLs.new()
	ls.kern = _kern
	_karte = auto_free(EoFakeKarte.new())
	var bild: SubViewport = auto_free(SubViewport.new())
	bild.size = EO_REF_BILD
	add_child(bild)
	_o = load(SZENE).instantiate() as Oberflaeche
	bild.add_child(_o)
	_o.set_process(false)
	_o.einrichten(ls, _kern, EoFakePrognose.new(), _karte, EoFakeLs.schluessel_als_text, EoFakeLs.brennpunkte_lesen,
			OberflaecheMasse.aus_text(_lesen(HostOberflaeche.PFAD_MASSE)))
	_o.zeit_quelle_setzen(func() -> int: return 0)
	var schiffs_roh: String = _lesen(HostOberflaeche.PFAD_SCHIFFS_PANEL)
	_o.karte_zweig_werte_setzen(ErgebniskarteWerte.aus_text(_lesen(HostOberflaeche.PFAD_ERGEBNISKARTE)),
			LinienPanel.Texte.aus_text(_lesen(HostOberflaeche.PFAD_LINIEN_PANEL)), SchiffsPanel.Texte.aus_text(schiffs_roh),
			HafenPanel.Texte.aus_text(_lesen(HostOberflaeche.PFAD_HAFEN_PANEL)),
			InfokarteFremdeLinie.Texte.aus_text(schiffs_roh),
			PrognoseZeile.Werte.aus_text(_lesen(HostOberflaeche.PFAD_PROGNOSE_ZEILE)))
	_o.karte_zweig_quellen_setzen(func(_s: Snapshot) -> BrennpunktListe: return _liste, Callable(), Callable(),
			func(_s: Snapshot, _k: int) -> HafenPanel.Daten: return HafenPanel.Daten.new(), Callable())
	_o.brennpunkt_quellen_setzen(_kandidaten, SOLL_WERTE.size())


func _lesen(pfad: String) -> String:
	return FileAccess.get_file_as_string(pfad)


func _bp(art: Brennpunkt.Art, hafen: int, linie: int) -> Brennpunkt:
	return Brennpunkt.neu(art, hafen, linie, SCHWERE, [] as Array[StringName])


func _kandidaten(_b: Brennpunkt) -> Array[Kommando]:
	var r: Array[Kommando] = []
	for soll: int in SOLL_WERTE:
		var k := Kommando.new()
		k.art = SchiffeApi.ART_SCHIFFSZAHL_SETZEN
		k.nutzdaten = {SchiffeApi.NUTZ_LINIE: LINIE_A, SchiffeApi.NUTZ_SOLL: soll}
		r.append(k)
	return r


func _feld(i: int) -> Button:
	return _o.inhalt_knoten().find_child("Feld%d" % i, false, false) as Button


func _offener() -> Brennpunkt:
	return _o.brennpunkt_sheet().brennpunkt()


func test_oeffnen_zu_trifft_jeden_eintrag_trotz_gleicher_zahl_und_gleichem_ort() -> void:
	for bp: Brennpunkt in _liste.eintraege:
		_o.brennpunkt_sheet_oeffnen_zu(bp)
		assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.BRENNPUNKT)
		assert_int(_o.stapel().tiefe()).is_equal(1)
		assert_object(_offener()).is_same(bp)


func test_oeffnen_zu_setzt_den_fokus_mit_ort_und_schliessen_beendet_ihn() -> void:
	_o.brennpunkt_sheet_oeffnen_zu(_takt)
	assert_array(_karte.rufe).contains([[EoFakeKarte.RUF_FOKUS, [[ZAHL, Oberflaeche.BRENNPUNKT_ORT_LINIE]]]])
	_karte.rufe.clear()
	_o.schliessen()
	assert_array(_karte.rufe).contains([[EoFakeKarte.RUF_FOKUS, []]])


func test_oeffnen_zu_wirkt_im_schritt_des_einstiegs_und_ohne_eintrag_nicht() -> void:
	_o.einstieg_schritt(true)
	_o.brennpunkt_sheet_oeffnen_zu(null)
	assert_bool(_o.stapel().leer()).is_true()
	_o.brennpunkt_sheet_oeffnen_zu(_berg_b)
	assert_object(_offener()).is_same(_berg_b)


func test_zurueck_aus_hafen_ansehen_zeigt_wieder_denselben_eintrag() -> void:
	_o.brennpunkt_sheet_oeffnen_zu(_berg_b)
	(_o.inhalt_knoten().find_child("HafenAnsehen", false, false) as Button).pressed.emit()
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.HAFEN)
	_o.zurueck()
	assert_object(_offener()).is_same(_berg_b)


func test_rechteck_ist_die_untere_zeile_im_ersten_feld() -> void:
	# Arrange
	_o.brennpunkt_sheet_oeffnen_zu(_engpass)
	await await_idle_frame()
	await await_idle_frame()
	# Act
	var r: Rect2 = _o.prognose_zeile_rechteck()
	# Assert
	var feld: Rect2 = _feld(0).get_global_rect()
	assert_bool(r.has_area()).is_true()
	assert_bool(feld.encloses(r)).is_true()
	# Der Umriss liegt außen um das Rechteck und darf Zeile 1 (obere Hälfte des Felds) nicht schneiden.
	assert_float(r.position.y - EoBrennpunktSheetKnoten.UMRISS_ABSTAND).is_greater_equal(feld.get_center().y - 1.0)


func test_rechteck_ueberspringt_gesperrte_felder_und_ist_ohne_freies_feld_leer() -> void:
	_kern.erste_ablehnen = true
	_o.brennpunkt_sheet_oeffnen_zu(_engpass)
	await await_idle_frame()
	await await_idle_frame()
	assert_bool(_o.brennpunkt_sheet().feld_gesperrt(0)).is_true()
	assert_bool(_feld(1).get_global_rect().encloses(_o.prognose_zeile_rechteck())).is_true()


func test_rechteck_leer_ohne_sheet_und_bei_geloestem_brennpunkt() -> void:
	assert_bool(_o.prognose_zeile_rechteck() == Rect2()).is_true()
	_o.brennpunkt_sheet_oeffnen_zu(_engpass)
	await await_idle_frame()
	await await_idle_frame()
	_liste.eintraege.clear()
	(_o.inhalt_knoten() as EoBrennpunktSheetKnoten).aktualisieren(EoFakeLs.new().snapshot())
	assert_bool(_o.brennpunkt_sheet().geloest()).is_true()
	assert_bool(_o.prognose_zeile_rechteck() == Rect2()).is_true()
