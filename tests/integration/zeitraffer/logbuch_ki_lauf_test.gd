## Logbuch aus einem echten KI-Lauf (Zeitraffer-Story 016; ZR AC-24, KI-Reederei AC-48): Die echte KI kauft im echten Kern,
## der Ring der Zusammenfassungen geht über [LogbuchUebernahme] ins Blatt. Integrationstest, weil er Regeldaten liest und
## den Kern baut. Ergebniskarte und Phasen eines Ereignisses prüft `logbuch_blatt_test.gd`.
extends GdUnitTestSuite

const Szenarien := preload("res://tests/fixtures/ki-reederei/ki_szenarien.gd")
const SZENE: String = "res://src/anzeige/zeitraffer/logbuch_blatt.tscn"
const PFAD_KARTE: String = "res://assets/data/darstellung/ergebniskarte.json"
const PFAD_REGELN: String = "res://assets/data/darstellung/zeitraffer_regeln.json"
const BILD: Vector2i = Vector2i(390, 844)
const BESUCH_PAUSE_S: int = 600
const KI: int = 2
const KASSE_KI: int = 7_200_000
## Kauf der Linie bei +10 800 s, erster Stichtag bei +21 600 s nach der Gründung.
const ENDE_S: int = 21_600
const NR_STICHTAG: int = 20
const NR_REGION: int = 11
const NR_LINIE: int = 12
const NR_KREDIT: int = 13
const EREIGNISARTEN: Dictionary = {&"stichtag": NR_STICHTAG}
const KOMMANDOARTEN: Dictionary = {&"region_erschliessen": NR_REGION, &"linie_kaufen": NR_LINIE,
		&"kredit_aufnehmen": NR_KREDIT}
const NAMEN: Dictionary = {
	LogbuchBlatt.NAME_REEDEREI: {KI: "Südkreuz"},
	LogbuchBlatt.NAME_REGION: {4: "Afrika"},
	LogbuchBlatt.NAME_HAFEN: {5: "Santos", 7: "Dakar"},
}


# Lauf nach KI-Reederei AC-22: Region bei +3600, Kredit bei +7200, Linie bei +10 800.
func _ki_lauf() -> Szenarien.Lauf:
	var s: Szenarien.Szenario = Szenarien.ki_lauf()
	s.aufkommen = 0
	s.seams = [
		{"offset": 3700, "art": Szenarien.SEAM_KASSE, "besitzer": KI, "betrag": KASSE_KI},
		{"offset": 3700, "art": Szenarien.SEAM_LADUNG, "herkunft": 7, "ziel": 5, "menge": 120, "hafen": 7},
	] as Array[Dictionary]
	s.vor_gruendung = func(a: EchterKernAufbau) -> void:
		a.kern.ereignis_tabellen_setzen(EREIGNISARTEN, KOMMANDOARTEN)
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	assert_array(l.a.startfehler).is_empty()
	Szenarien.laufen(l, s, ENDE_S)
	return l


func _log_arten(l: Szenarien.Lauf) -> Array[String]:
	var log: KommandoLog = l.a.kern.get(&"_log") as KommandoLog
	var arten: Array[String] = []
	for i: int in log.groesse():
		if log.eintrag(i).besitzer == KI:
			arten.append(String(log.eintrag(i).art))
	return arten


func _name(art: StringName, wert: int) -> String:
	return (NAMEN.get(art, {}) as Dictionary).get(wert, "")


func test_ac24_echter_ki_lauf_zeigt_zwei_ki_zeilen_eine_abrechnung_und_keinen_kredit() -> void:
	# Arrange
	var l: Szenarien.Lauf = _ki_lauf()
	assert_array(_log_arten(l)).contains(["region_erschliessen", "kredit_aufnehmen", "linie_kaufen"])
	var jetzt: int = l.a.kern.spielzeit_s()
	var quelle: LogbuchQuelle = LogbuchQuelle.new()
	var regeln: ZeitrafferRegeln = ZeitrafferRegeln.aus_text(FileAccess.get_file_as_string(PFAD_REGELN), BESUCH_PAUSE_S)
	var uebernahme: LogbuchUebernahme = LogbuchUebernahme.new(quelle, LogbuchHaltung.new(quelle, regeln),
			l.a.kern.lesesicht_port(), EREIGNISARTEN, KOMMANDOARTEN,
			func() -> int: return jetzt, func() -> int: return l.s0)
	var lb: LogbuchBlatt = (load(SZENE) as PackedScene).instantiate() as LogbuchBlatt
	add_child(auto_free(lb))
	lb.einrichten(ZeitrafferBildWerte.laden(), ErgebniskarteWerte.aus_text(FileAccess.get_file_as_string(PFAD_KARTE)), BILD)

	# Act
	uebernahme.uebernehmen()
	var verlauf: Array[LogbuchListe.Eintrag] = []
	for z: LogbuchQuelle.Zeile in quelle.zeilen():
		var e: LogbuchListe.Eintrag = LogbuchListe.Eintrag.new()
		e.zeile = z
		verlauf.append(e)
	lb.inhalt_setzen(verlauf, [], 0, jetzt, _name)
	lb.oeffnen(LogbuchBlatt.Filter.ALLE)

	# Assert
	var ki: Array[String] = []
	var arten: Array[StringName] = []
	for kind: Node in lb.find_child("Inhalt", true, false).get_children():
		var art: StringName = kind.get_meta(&"art", &"")
		arten.append(art)
		if art == &"ki":
			ki.append((kind.find_child("Text", true, false) as Label).text)
	assert_array(ki).is_equal(["Südkreuz erschließt Afrika.", "Südkreuz eröffnet Santos – Dakar."])
	assert_int(arten.count(&"abrechnung")).is_equal(1)
	assert_int(arten.count(&"unbekannt")).is_equal(0)
	assert_int(quelle.zeilen_anzahl()).is_equal(3)
	uebernahme.trennen()
