## EO Stories 023 und 025: Einträge, Zustände und Maße der Brennpunktliste in der echten [Oberflaeche] (UX
## `design/ux/brennpunkt.md`, Component Inventory; Brennpunkte und Maßnahmen Regeln 9 bis 11).
extends GdUnitTestSuite

const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
const HAFEN: int = 7
const LINIE: int = 3

var _o: Oberflaeche
var _zustaende: Array[StringName] = []


func before_test() -> void:
	var bild: SubViewport = auto_free(SubViewport.new())
	bild.size = Vector2i(390, 844)
	add_child(bild)
	_o = load(SZENE).instantiate() as Oberflaeche
	bild.add_child(_o)
	_o.set_process(false)
	_o.einrichten(EoFakeLs.new(), EoFakeKernJournal.new(), EoFakePrognose.new(), auto_free(EoFakeKarte.new()),
			EoFakeLs.schluessel_als_text, EoFakeLs.brennpunkte_lesen,
			OberflaecheMasse.aus_text(FileAccess.get_file_as_string(HostOberflaeche.PFAD_MASSE)))
	var schiffe: String = FileAccess.get_file_as_string(HostOberflaeche.PFAD_SCHIFFS_PANEL)
	_o.karte_zweig_werte_setzen(ErgebniskarteWerte.aus_text(FileAccess.get_file_as_string(HostOberflaeche.PFAD_ERGEBNISKARTE)),
			LinienPanel.Texte.aus_text(FileAccess.get_file_as_string(HostOberflaeche.PFAD_LINIEN_PANEL)),
			SchiffsPanel.Texte.aus_text(schiffe),
			HafenPanel.Texte.aus_text(FileAccess.get_file_as_string(HostOberflaeche.PFAD_HAFEN_PANEL)),
			InfokarteFremdeLinie.Texte.aus_text(schiffe),
			PrognoseZeile.Werte.aus_text(FileAccess.get_file_as_string(HostOberflaeche.PFAD_PROGNOSE_ZEILE)))
	_o.karte_zweig_quellen_setzen(_liste, Callable(), Callable(), Callable(), Callable())
	_o.brennpunkt_texte_quellen_setzen(_text, func(_b: Array[Brennpunkt]) -> Array[StringName]: return _zustaende,
			Callable())


func _liste(_s: Snapshot) -> BrennpunktListe:
	var l := BrennpunktListe.new()
	l.eintraege.assign([Brennpunkt.neu(Brennpunkt.Art.ENGPASS, HAFEN, 0, 3000, []),
			Brennpunkt.neu(Brennpunkt.Art.LEER, 0, LINIE, 1000, [])])
	l.gesamt = 2
	return l


func _text(bp: Brennpunkt, _s: Snapshot) -> EoBrennpunktText:
	var t := EoBrennpunktText.new()
	t.eintrag = "Eintrag %d" % bp.art
	t.beleg = "Beleg %d" % bp.art
	return t


func _eintrag(i: int) -> EoZweiZeilenEintrag:
	return _o.inhalt_knoten().find_child("Eintrag%d" % i, false, false) as EoZweiZeilenEintrag


func test_offener_eintrag_zeigt_beleg_bearbeiteter_kerbe() -> void:
	# Arrange
	_zustaende = [EoBrennpunktText.OFFEN, EoBrennpunktText.BEARBEITET]
	# Act
	_o.leiste().brennpunkte_getippt.emit()
	# Assert
	assert_str(_eintrag(0).titel_text()).is_equal("Eintrag 0")
	assert_str(_eintrag(0).unterzeile_text()).is_equal("Beleg 0")
	assert_bool(_eintrag(0).hat_kerbe()).is_false()
	assert_str(_eintrag(1).unterzeile_text()).is_equal("bm_gesetzt")
	assert_bool(_eintrag(1).hat_kerbe()).is_true()
	assert_object(_o.inhalt_knoten().find_child("Leer", false, false)).is_null()


func test_eintrag_ohne_massnahme_nennt_das_in_zeile_2() -> void:
	_zustaende = [EoBrennpunktText.OHNE_MASSNAHME, EoBrennpunktText.OFFEN]
	_o.leiste().brennpunkte_getippt.emit()
	assert_str(_eintrag(0).unterzeile_text()).is_equal("bm_keine_massnahme")


func test_alles_erledigt_steht_ueber_den_eintraegen_und_zaehlt_als_lesezeile() -> void:
	# Arrange
	_zustaende = [EoBrennpunktText.BEARBEITET, EoBrennpunktText.OHNE_MASSNAHME]
	# Act
	_o.leiste().brennpunkte_getippt.emit()
	# Assert
	var leer: Label = _o.inhalt_knoten().find_child("Leer", false, false) as Label
	assert_str(leer.text).is_equal("bm_alles_bearbeitet")
	assert_int(leer.get_index()).is_less(_eintrag(0).get_index())
	assert_array(_o.stapel().oben().kopf_lesezeilen).is_equal([24.0])
	assert_array(_o.stapel().oben().liste_eintraege).is_equal([60.0, 60.0])
