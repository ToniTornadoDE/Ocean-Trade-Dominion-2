## EO Story 022: Brennpunkt-Sheet mit echter [Karte] (AC-32; Karte AC-24). Die echte [Oberflaeche] meldet Fokus und
## Oberkante, die Karte mit den echten Weltdaten verschiebt den Fokus darüber. Lesesichten, Kern und Prognose sind Doubles.
extends GdUnitTestSuite

const SOLL: GDScript = preload("res://tests/fixtures/karte/platzwahl_soll.gd")
const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
const EO_REF: Vector2i = Vector2i(390, 844)
const EO_KLEIN: Vector2i = Vector2i(320, 568)
const ROTTERDAM: int = 2
const BUENOS_AIRES: int = 6
const LINIE: int = 10
const BILD_S: float = 0.05
const TOL: float = 0.01

var _karte: Karte
var _o: Oberflaeche


func _aufbauen(bild: Vector2i, hafen: int = ROTTERDAM) -> void:
	var fenster: SubViewport = auto_free(SubViewport.new())
	fenster.size = bild
	add_child(fenster)
	_karte = SOLL.karte("ruhebild", Vector2(bild), KarteFakes.werte())
	_karte.set_process(false)
	fenster.add_child(_karte)
	_o = load(SZENE).instantiate() as Oberflaeche
	fenster.add_child(_o)
	_o.set_process(false)
	var kern: EoFakeKern = EoFakeKern.new()
	var ls: EoFakeLs = EoFakeLs.new()
	ls.kern = kern
	_o.einrichten(ls, kern, EoFakePrognose.new(), _karte, EoFakeLs.schluessel_als_text, EoFakeLs.brennpunkte_lesen,
			OberflaecheMasse.aus_text(_lesen(HostOberflaeche.PFAD_MASSE)))
	_o.zeit_quelle_setzen(func() -> int: return 0)
	var schiffs_roh: String = _lesen(HostOberflaeche.PFAD_SCHIFFS_PANEL)
	_o.karte_zweig_werte_setzen(ErgebniskarteWerte.aus_text(_lesen(HostOberflaeche.PFAD_ERGEBNISKARTE)),
			LinienPanel.Texte.aus_text(_lesen(HostOberflaeche.PFAD_LINIEN_PANEL)), SchiffsPanel.Texte.aus_text(schiffs_roh),
			HafenPanel.Texte.aus_text(_lesen(HostOberflaeche.PFAD_HAFEN_PANEL)),
			InfokarteFremdeLinie.Texte.aus_text(schiffs_roh),
			PrognoseZeile.Werte.aus_text(_lesen(HostOberflaeche.PFAD_PROGNOSE_ZEILE)))
	var liste: BrennpunktListe = BrennpunktListe.new()
	liste.eintraege.append(Brennpunkt.neu(Brennpunkt.Art.ENGPASS, hafen, 0, 1000, []))
	liste.gesamt = 1
	_o.karte_zweig_quellen_setzen(func(_s: Snapshot) -> BrennpunktListe: return liste, Callable(), Callable(), Callable(),
			Callable())
	_o.brennpunkt_quellen_setzen(_kandidaten, 3)


func _lesen(pfad: String) -> String:
	return FileAccess.get_file_as_string(pfad)


func _kandidaten(_bp: Brennpunkt) -> Array[Kommando]:
	var aus: Array[Kommando] = []
	for soll: int in 3:
		var k: Kommando = Kommando.new()
		k.besitzer = 1
		k.art = SchiffeApi.ART_SCHIFFSZAHL_SETZEN
		k.nutzdaten = {SchiffeApi.NUTZ_LINIE: LINIE, SchiffeApi.NUTZ_SOLL: soll + 2}
		aus.append(k)
	return aus


# Öffnet das Sheet über den Treffer der Karte und lässt [param bilder] Bilder zu 50 ms laufen; das erste nimmt die Rufe auf.
func _oeffnen(bilder: int, hafen: int = ROTTERDAM) -> void:
	_karte.treffer.emit(Karte.TREFFER_BRENNPUNKT, PackedInt64Array([hafen, Karte.BRENNPUNKT_ORT_HAFEN]), Vector2.ZERO)
	for _i: int in 3:
		_o._process(0.0)
		await get_tree().process_frame
	for _i: int in bilder:
		_karte._process(BILD_S)


func _fokus_unten() -> float:
	return _karte.fokus_rechteck().end.y + _karte.bild().versatz_dy


func test_ac32_fokus_rotterdam_liegt_nach_200_ms_ganz_ueber_der_oberkante() -> void:
	_aufbauen(EO_REF)
	await _oeffnen(5)
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.BRENNPUNKT)
	assert_float(_karte.fokus_rechteck().size.y).is_greater(0.0)
	assert_float(_o.stapel().oberkante()).is_between(1.0, EO_REF.y - 1.0)
	assert_float(_fokus_unten()).is_less_equal(_o.stapel().oberkante() + TOL)


# Rotterdam liegt im Startausschnitt schon hoch genug; ein Hafen im Süden braucht den Auto-Versatz wirklich.
func test_ac32_fokus_im_sueden_wird_ueber_die_oberkante_verschoben() -> void:
	_aufbauen(EO_REF, BUENOS_AIRES)
	await _oeffnen(5, BUENOS_AIRES)
	assert_float(_karte.fokus_rechteck().end.y).is_greater(_o.stapel().oberkante())
	assert_float(_karte.bild().versatz_dy).is_less(0.0)
	assert_float(_fokus_unten()).is_less_equal(_o.stapel().oberkante() + TOL)


# OQ-12 / BP-OQ-3: Beobachtung auf 320 × 568, die Zahlen stehen in der Story.
func test_oq12_kleines_geraet_fokus_rotterdam_liegt_ueber_der_oberkante() -> void:
	_aufbauen(EO_KLEIN)
	await _oeffnen(5)
	assert_float(_karte.fokus_rechteck().size.y).is_greater(0.0)
	assert_float(_fokus_unten()).is_less_equal(_o.stapel().oberkante() + TOL)
