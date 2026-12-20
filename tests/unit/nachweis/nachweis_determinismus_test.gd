## Nachweis Story 029: Determinismus (GDD nachweis.md AC-48, erster Satz). Dieselben Eingaben aller Doubles ergeben bei zwei
## frischen Nachweisen wortgleiche Einträge, Fensterdaten und Lesesicht; Lesen ändert nichts, ein zweites Fertigstellen
## wirkt nicht. Nur Werte im Speicher, kein Kern, keine Datei, keine Zeit, kein Zufall.
extends GdUnitTestSuite

const Nw1 = preload("res://tests/fixtures/nachweis/nw1.gd")
const NwWa = preload("res://tests/support/nachweis/nw_wa_double.gd")
const NwSichtSystem = preload("res://tests/support/nachweis/nw_sicht_system.gd")
const NwEchtform = preload("res://tests/support/nachweis/nw_echtform.gd")

const T_Z: int = 0
const T_ENDE: int = 86_400
const E1: int = 1
const E2: int = 2
const OHNE_ALLE: int = 0
const ERLOES: StringName = WirtschaftLesesicht.ART_ERLOES

var _wa: NwWa
var _sr: NwEchtform.SchiffeEcht
var _fehler: FehlerPort
var _eingaben: NachweisFertigstellen.FertigEingaben


func before_test() -> void:
	_wa = NwWa.new()
	_sr = NwEchtform.SchiffeEcht.new()
	_fehler = FehlerPort.new()
	_eingaben = NachweisFertigstellen.FertigEingaben.new()
	_eingaben.messpunkte_s = Nw1.MESSPUNKTE_S
	_eingaben.bk_min = Nw1.BETRIEBSKOSTEN_TAG_K
	_eingaben.erloes_grund = 5_250
	_eingaben.n_je_klasse = [3]
	_eingaben.kosten_tag_je_klasse = [Nw1.BETRIEBSKOSTEN_TAG_K]


## Ein frischer Nachweis mit denselben festen Quellen.
func _neu() -> Nachweis:
	var n: Nachweis = Nachweis.new(KontrollPlaner.new())
	n.fehler_setzen(_fehler)
	var pm: Array[int] = [20, 60, 200]
	n.schwellen_quelle_setzen(func() -> Array[int]: return pm)
	n.stellschrauben_setzen(NachweisStellschrauben.new(200, 1000, 500, 21))
	n.skala_geld_quelle_setzen(func() -> int: return 100)
	return n


func _register(t_s: int, verlauf: int = Nw1.VERLAUF_HAUPT) -> LesesichtRegister:
	var systeme: Array[Fachsystem] = [
		NwSichtSystem.new(Wirtschaft.SCHLUESSEL, _wa.ansicht(verlauf)),
		NwSichtSystem.new(SchiffeSystem.SCHLUESSEL, _sr),
	]
	return LesesichtRegister.new(Spielzeit.new(t_s), systeme)


## Nimmt `anzahl` Maßnahmen an, hält alle Verläufe und gibt das Fenster frei; die Erlöse sind fest.
func _vorbereiten(n: Nachweis, anzahl: int, erloese: Array[int]) -> void:
	_wa.l_setzen(Nw1.VERLAUF_HAUPT, ERLOES, T_ENDE, erloese[0])
	_wa.l_setzen(E1, ERLOES, T_ENDE, erloese[1])
	_wa.l_setzen(E2, ERLOES, T_ENDE, erloese[2])
	_wa.l_setzen(OHNE_ALLE, ERLOES, T_ENDE, erloese[3])
	n.zwischenstand_angelegt(T_Z, 0, _register(T_Z))
	for id: int in range(1, anzahl + 1):
		var k: Kommando = Kommando.new()
		k.art = &"takt_setzen"
		k.besitzer = Nw1.BESITZER_SPIELER
		k.nutzdaten = {"linie": id, "stufe": 0}
		k.eingriff_id = id
		var zeit: int = T_Z + 1 + (id - 1) * 1_800
		n.kommando_angenommen(k, id - 1, zeit, Wirkung.new(), _register(zeit))
	n.fenster_zu(T_Z).sichern(NachweisMessung.messwerte_lesen(_register(T_ENDE), T_ENDE))
	for id: int in range(1, anzahl + 1):
		n.kontrolle_am_halt(T_Z, id, T_ENDE, _register(T_ENDE, id))
	if anzahl >= 2:
		n.kontrolle_am_halt(T_Z, OHNE_ALLE, T_ENDE, _register(T_ENDE, OHNE_ALLE))


## Ein fertiges Fenster aus einem frischen Nachweis; jeder Lauf baut frische Doubles mit denselben Eingaben (keine geteilte Instanz).
func _fertiger(anzahl: int, erloese: Array[int]) -> Nachweis:
	_wa = NwWa.new()
	_sr = NwEchtform.SchiffeEcht.new()
	var n: Nachweis = _neu()
	_vorbereiten(n, anzahl, erloese)
	assert_bool(n.fenster_fertigstellen(T_Z, _eingaben)).is_true()
	return n


## Alle Eigenschaften eines Objekts als Text, rekursiv durch Objekte und Listen (Skriptvariablen, Reihenfolge fest).
func _flach(wert: Variant) -> String:
	if wert is Array:
		var teile: PackedStringArray = []
		for element: Variant in wert:
			teile.append(_flach(element))
		return "[" + ",".join(teile) + "]"
	if wert is Dictionary:
		var schluessel: Array = (wert as Dictionary).keys()
		schluessel.sort()
		var teile_d: PackedStringArray = []
		for s: Variant in schluessel:
			teile_d.append("%s=%s" % [_flach(s), _flach((wert as Dictionary)[s])])
		return "{" + ",".join(teile_d) + "}"
	if wert is Object and wert != null:
		var o: Object = wert as Object
		var teile_o: PackedStringArray = []
		for p: Dictionary in o.get_property_list():
			if (int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE) != 0:
				teile_o.append("%s=%s" % [p["name"], _flach(o.get(p["name"]))])
		return "<" + ",".join(teile_o) + ">"
	return var_to_str(wert)


func _eintrag_texte(n: Nachweis) -> Array[String]:
	var texte: Array[String] = []
	for e: NachweisEintrag in n.eintraege():
		texte.append(e.zu_text())
	return texte


# AC-1 (GDD AC-48): Eingriffe mit Rücknahme, Rest und „zusammen“
func test_zwei_frische_nachweise_geben_wortgleiche_eintraege() -> void:
	var erloese: Array[int] = [1_000_000, 990_000, 1_200_000, 1_000_000]
	var a: Nachweis = _fertiger(2, erloese)
	var b: Nachweis = _fertiger(2, erloese)
	assert_int(a.eintraege().size()).is_equal(2)
	assert_int(b.eintraege().size()).is_equal(2)
	assert_array(_eintrag_texte(a)).is_not_empty()
	assert_array(_eintrag_texte(a)).is_equal(_eintrag_texte(b))
	var fa: NachweisFenster = a.fenster_zu(T_Z)
	var fb: NachweisFenster = b.fenster_zu(T_Z)
	assert_str(fa.rest.zu_text()).is_equal(fb.rest.zu_text())
	assert_str(fa.zusammen.zu_text()).is_equal(fb.zusammen.zu_text())
	assert_str(var_to_str(a.fensterdaten_lesen())).is_equal(var_to_str(b.fensterdaten_lesen()))


# AC-1: ein Eingriff, kein Rest, kein „zusammen“
func test_ein_eingriff_ist_wortgleich() -> void:
	var erloese: Array[int] = [1_000_000, 900_000, 0, 0]
	var a: Nachweis = _fertiger(1, erloese)
	var b: Nachweis = _fertiger(1, erloese)
	assert_array(_eintrag_texte(a)).is_not_empty()
	assert_array(_eintrag_texte(a)).is_equal(_eintrag_texte(b))
	assert_str(var_to_str(a.fensterdaten_lesen())).is_equal(var_to_str(b.fensterdaten_lesen()))


# AC-1: die Lesesicht beider Nachweise
func test_lesesicht_ist_wortgleich() -> void:
	var erloese: Array[int] = [1_000_000, 990_000, 1_200_000, 1_000_000]
	var a: NachweisLesesicht = _fertiger(2, erloese).lesesicht() as NachweisLesesicht
	var b: NachweisLesesicht = _fertiger(2, erloese).lesesicht() as NachweisLesesicht
	assert_int(a.fenster.size()).is_equal(1)
	assert_bool(a.fenster[0].ergebnisse_da).is_true()
	assert_int(a.fenster[0].zeilen.size()).is_greater_equal(3)
	assert_str(_flach(a)).is_equal(_flach(b))


# AC-1: die Reihenfolge der Quellaufrufe ändert nichts (Eingriffe nacheinander ohne Zufall)
func test_wiederholte_laeufe_im_selben_double_bleiben_gleich() -> void:
	var erloese: Array[int] = [1_000_000, 990_000, 1_200_000, 1_000_000]
	var erste: Array[String] = _eintrag_texte(_fertiger(2, erloese))
	for _lauf: int in 3:
		assert_array(_eintrag_texte(_fertiger(2, erloese))).is_equal(erste)


# GDD „Lesen ohne Wirkung“: Lesesicht und Fensterdaten lesen ändern nichts
func test_lesen_ohne_wirkung() -> void:
	var n: Nachweis = _fertiger(2, [1_000_000, 990_000, 1_200_000, 1_000_000])
	var vorher: String = var_to_str(n.fensterdaten_lesen())
	var texte: Array[String] = _eintrag_texte(n)
	var sicht1: String = _flach(n.lesesicht())
	var sicht2: String = _flach(n.lesesicht())
	assert_str(sicht2).is_equal(sicht1)
	assert_str(var_to_str(n.fensterdaten_lesen())).is_equal(vorher)
	assert_array(_eintrag_texte(n)).is_equal(texte)


# AC-1: ein zweites Fertigstellen desselben Fensters wirkt nicht
func test_zweites_fertigstellen_aendert_nichts() -> void:
	var n: Nachweis = _fertiger(2, [1_000_000, 990_000, 1_200_000, 1_000_000])
	var vorher: String = var_to_str(n.fensterdaten_lesen())
	assert_bool(n.fenster_fertigstellen(T_Z, _eingaben)).is_false()
	assert_str(var_to_str(n.fensterdaten_lesen())).is_equal(vorher)
