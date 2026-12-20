## Regel 8 „Was die KI nie tut“ im Log von Besitzer 2 (KI Story ki/012, GDD AC-29): kein `linie_aufloesen`, kein
## `kredit_tilgen`, kein `grundsatz_setzen(am_kai, ...)`, kein `schiffszahl_setzen` mit einem Soll unter dem aktuellen
## `schiffe_zugeteilt`. Gelesen wird das Kommando-Log des Kerns über Läufe von `KI-Lauf`, `KI-Kette` und den Läufen der
## Stories 008 bis 011 (Kette, Engpass und Kredit, Stichtag mit Erlösen). Der Gegenlauf lässt das KI-Double genau diese
## Kommandos senden: die Prüfung muss sie finden. Integrationstest, weil er Regeldaten-Dateien liest und den echten Kern baut.
extends GdUnitTestSuite

const Szenarien := preload("res://tests/fixtures/ki-reederei/ki_szenarien.gd")

const KI: int = 2
const TAKT_S: int = 3600
const VERBOTEN: Array[StringName] = [&"linie_aufloesen", &"kredit_tilgen"]


# Erster Verstoß gegen Regel 8 für [param k] oder ""; [param zugeteilt] ist `schiffe_zugeteilt` je Linie vor dem Zug.
static func verstoss(k: Kommando, zugeteilt: Dictionary) -> String:
	if VERBOTEN.has(k.art):
		return String(k.art)
	if k.art == &"grundsatz_setzen" and k.nutzdaten.get("fach") == &"am_kai":
		return "grundsatz_setzen(am_kai)"
	if k.art == &"schiffszahl_setzen":
		var linie: int = k.nutzdaten.get("linie", 0) as int
		if (k.nutzdaten.get("soll", 0) as int) < (zugeteilt.get(linie, 0) as int):
			return "schiffszahl_setzen unter schiffe_zugeteilt"
	return ""


# Führt den Lauf in Zugschritten bis [param bis_s] und prüft jeden neuen Eintrag von Besitzer 2 gegen die Lage vor dem
# Schritt. Liefert {verstoesse: Array[String], arten: Array[String]}.
func _lauf_pruefen(s: Szenarien.Szenario, l: Szenarien.Lauf, bis_s: int) -> Dictionary:
	var ki: KiReederei = l.a.system(&"ki") as KiReederei
	var log: KommandoLog = l.a.kern.get(&"_log") as KommandoLog
	var verstoesse: Array[String] = []
	var arten: Array[String] = []
	var gesehen: int = 0
	var offset: int = l.a.kern.spielzeit_s() - l.s0
	while offset < bis_s:
		var zugeteilt: Dictionary = {}
		for linie: KiLage.LinieLage in ki.lage_bauen(KI).linien:
			zugeteilt[linie.quelle] = linie.schiffe_zugeteilt
		offset = mini(offset + TAKT_S, bis_s)
		Szenarien.laufen(l, s, offset)
		for i: int in range(gesehen, log.groesse()):
			var k: Kommando = log.eintrag(i)
			if k.besitzer != KI:
				continue
			arten.append(String(k.art))
			var v: String = verstoss(k, zugeteilt)
			if v != "":
				verstoesse.append(v)
		gesehen = log.groesse()
	return {"verstoesse": verstoesse, "arten": arten}


func _aufbau(s: Szenarien.Szenario) -> Szenarien.Lauf:
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	assert_array(l.a.startfehler).is_empty()
	(l.a.system(&"ki") as KiReederei).kommando_port_setzen(l.a.kern.kommando_dienst())
	return l


func test_ki_lauf_8_tage_ohne_verbotenes() -> void:
	var s: Szenarien.Szenario = Szenarien.ki_lauf()
	var r: Dictionary = _lauf_pruefen(s, _aufbau(s), 8 * 86_400)
	assert_array(r["verstoesse"] as Array).is_empty()


func test_ki_kette_ohne_verbotenes_und_mit_schiffszahl_setzen() -> void:
	var s: Szenarien.Szenario = Szenarien.ki_kette()
	var r: Dictionary = _lauf_pruefen(s, _aufbau(s), 4 * 86_400)
	assert_array(r["verstoesse"] as Array).is_empty()
	# Nicht leer: die Läufe enthalten die erlaubten Arten, die Regel hat also etwas zu prüfen.
	assert_array(r["arten"] as Array).contains(["schiff_kaufen", "schiffszahl_setzen", "linie_kaufen"])


# AC-18: Kai-Engpass an 5 und Kasse 4 599 999 bei +3500: Grundsatz, Kredit, Kai.
func test_engpass_lauf_ohne_verbotenes() -> void:
	var s: Szenarien.Szenario = Szenarien.ki_lauf()
	s.aufkommen = 0
	s.seams = [
		{"offset": 3500, "art": Szenarien.SEAM_ENGPASS_KAI, "besitzer": KI, "hafen": 5, "kais": 1},
		{"offset": 3500, "art": Szenarien.SEAM_KASSE, "besitzer": KI, "betrag": 4_599_999},
	] as Array[Dictionary]
	var r: Dictionary = _lauf_pruefen(s, _aufbau(s), 4 * 86_400)
	assert_array(r["verstoesse"] as Array).is_empty()
	assert_array(r["arten"] as Array).contains(["grundsatz_setzen", "kredit_aufnehmen", "kai_kaufen"])


# AC-22/23: Kredit bei Kasse 7 300 000, danach ein Stichtag mit Erlösen: die KI tilgt auch dann nicht selbst.
func test_kredit_lauf_mit_stichtag_ohne_kredit_tilgen() -> void:
	var s: Szenarien.Szenario = Szenarien.ki_lauf()
	s.aufkommen = 0
	s.seams = [
		{"offset": 3700, "art": Szenarien.SEAM_KASSE, "besitzer": KI, "betrag": 7_300_000},
		{"offset": 3700, "art": Szenarien.SEAM_LADUNG, "herkunft": 7, "ziel": 5, "menge": 120, "hafen": 7},
		{"offset": 7300, "art": Szenarien.SEAM_LADUNG_ENTFERNEN, "haefen": [5, 7]},
	] as Array[Dictionary]
	var l: Szenarien.Lauf = _aufbau(s)
	var w: Wirtschaft = l.a.system(&"wirtschaft") as Wirtschaft
	var r: Dictionary = _lauf_pruefen(s, l, 21_599)
	(w.konto(KI) as Konto).periode.erloese = 20_000_000
	var r2: Dictionary = _lauf_pruefen(s, l, 4 * 86_400)
	assert_array(r["verstoesse"] as Array).is_empty()
	assert_array(r2["verstoesse"] as Array).is_empty()
	assert_array(r["arten"] as Array).contains(["kredit_aufnehmen"])
	assert_int(w.konto(KI).schuld).is_less(3_500_000)


# Gegenlauf: sendet das KI-Double die verbotenen Kommandos, stehen sie im Log und die Prüfung findet jedes.
func test_gegenlauf_double_mit_verbotenem_wird_gefunden() -> void:
	var s: Szenarien.Szenario = Szenarien.ki_lauf()
	s.aufkommen = 0
	s.ki_kommandos = [
		{"offset": 100, "art": &"kredit_aufnehmen", "nutzdaten": {"betrag": 1_000_000}},
		{"offset": 200, "art": &"kredit_tilgen", "nutzdaten": {"betrag": 500_000}},
		{"offset": 300, "art": &"grundsatz_setzen", "nutzdaten": {"fach": &"am_kai", "wahl": &"dichter_takt"}},
		{"offset": 400, "art": &"schiffszahl_setzen", "nutzdaten": {"linie": 20_971_520, "soll": 0}},
		{"offset": 500, "art": &"linie_aufloesen", "nutzdaten": {"linie": 20_971_520}},
	] as Array[Dictionary]
	var r: Dictionary = _lauf_pruefen(s, _aufbau(s), 3600)
	var v: Array = r["verstoesse"]
	assert_array(r["arten"] as Array).contains(["kredit_tilgen", "linie_aufloesen"])
	assert_bool(v.has("kredit_tilgen")).is_true()
	assert_bool(v.has("linie_aufloesen")).is_true()
	assert_bool(v.has("grundsatz_setzen(am_kai)")).is_true()
	assert_bool(v.has("schiffszahl_setzen unter schiffe_zugeteilt")).is_true()


func test_verstoss_findet_jede_der_vier_arten_und_laesst_erlaubtes_durch() -> void:
	var k: Kommando = Kommando.new()
	k.art = &"schiffszahl_setzen"
	k.nutzdaten = {"linie": 7, "soll": 2}
	assert_str(verstoss(k, {7: 3})).is_not_empty()
	assert_str(verstoss(k, {7: 2})).is_empty()
	k.art = &"grundsatz_setzen"
	k.nutzdaten = {"fach": &"bei_stau", "wahl": &"kurz_laden"}
	assert_str(verstoss(k, {})).is_empty()
