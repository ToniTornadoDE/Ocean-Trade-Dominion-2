## Tests zu ZR AC-33 (Zeitraffer-Story 017; GDD `zeitraffer-rueckkehr-logbuch.md` UI Requirements „Verbote“;
## Test-Messung AC-23): Kein Text der Zeitraffer-Screens trägt ein Prozentzeichen, einen Tageszähler, eine Quote oder
## eine Serie. Geprüft werden alle Texte aus `zeitraffer_bild.json` und `zeitraffer_eingabe.json`, die gebauten Labels
## von Halbblatt und Logbuch in einer Welt mit 10 Besuchen und die fertig gesetzten Texte von Lauf und Aufholen.
extends GdUnitTestSuite

const Verbote = preload("res://tests/fixtures/zeitraffer/verbote_017.gd")
const Saetze = preload("res://tests/fixtures/zeitraffer/zr_017_saetze.gd")
const DATEIEN: Array[String] = ["res://assets/data/darstellung/zeitraffer_bild.json",
		"res://assets/data/darstellung/zeitraffer_eingabe.json"]
const SZENE_HB: String = "res://src/anzeige/zeitraffer/rueckkehr_halbblatt.tscn"
const SZENE_LB: String = "res://src/anzeige/zeitraffer/logbuch_blatt.tscn"
const PFAD_KARTE: String = "res://assets/data/darstellung/ergebniskarte.json"
const PFAD_REGELN: String = "res://assets/data/darstellung/zeitraffer_regeln.json"
const BILD: Vector2i = Vector2i(390, 844)
## Beispiele, die jedes Verbot treffen muss (Selbstprüfung der Muster).
const VERBOTEN: Array[String] = ["12 %", "12%", "Tag 5", "Tag {n}", "3. Tag", "3/10", "{a}/{b}", "Quote 30",
		"7 von 10", "Serie: 4", "5 Tage in Folge"]
## Texte, die erlaubt bleiben: Dauer, Menge, zwei Weltzeiten, Wochentag, Betrag.
const ERLAUBT: Array[String] = ["3 Tage", "1 Tag", "{n} Tage", "14 h · 3 Fenster", "Netz holt auf · Do 22:00 von Sa 09:00",
		"Seit Mo 19:40", "HEUTE", "Abrechnung + 94 400", "Zeitraffer, 2 Tage. Tippen zum Beenden."]
## Abwesenheiten für Lauf und Aufholen in s: 5 min, 3 h, 2 Tage, 20 Tage.
const ABWESENHEITEN: Array[int] = [300, 10800, 172800, 1728000]
const NAMEN: Dictionary = {
	&"reederei": {2: "Südkreuz"},
	&"region": {5: "Afrika"},
	&"hafen": {11: "Santos", 12: "Dakar"},
}
const EREIGNISSE: Dictionary = {7: "Hafenmesse in Hamburg, mehr Fracht ab Mo 21:40 für 5 h",
		8: "Hafenmesse in Hamburg, Fracht wieder normal"}


func _namen(art: StringName, wert: int) -> String:
	if art == LogbuchBlatt.NAME_EREIGNIS:
		return EREIGNISSE.get(wert, "")
	return (NAMEN.get(art, {}) as Dictionary).get(wert, "")


func _fehler(texte: PackedStringArray, ort: String) -> Array[String]:
	var aus: Array[String] = []
	for t: String in texte:
		var v: PackedStringArray = Verbote.treffer(t)
		if not v.is_empty():
			aus.append("%s: „%s“ (%s)" % [ort, t, ", ".join(v)])
	return aus


func test_muster_treffen_verbotene_beispiele() -> void:
	for t: String in VERBOTEN:
		assert_array(Array(Verbote.treffer(t))).override_failure_message("nicht erkannt: " + t).is_not_empty()


func test_muster_lassen_erlaubte_texte_durch() -> void:
	assert_array(_fehler(PackedStringArray(ERLAUBT), "erlaubt")).is_empty()


func test_json_texte_ohne_verbote() -> void:
	var fehler: Array[String] = []
	var zahl: int = 0
	for pfad: String in DATEIEN:
		var texte: PackedStringArray = Verbote.texte_aus(JSON.parse_string(FileAccess.get_file_as_string(pfad)))
		zahl += texte.size()
		fehler.append_array(_fehler(texte, pfad.get_file()))
	assert_int(zahl).is_greater(40)
	assert_array(fehler).is_empty()


func test_halbblatt_labels_ohne_verbote() -> void:
	var hb: RueckkehrHalbblatt = (load(SZENE_HB) as PackedScene).instantiate() as RueckkehrHalbblatt
	add_child(auto_free(hb))
	var pct: int = int((JSON.parse_string(FileAccess.get_file_as_string(PFAD_REGELN)) as Dictionary)["blatt_hoehe_max"])
	hb.einrichten(ZeitrafferBildWerte.laden(), ErgebniskarteWerte.aus_text(FileAccess.get_file_as_string(PFAD_KARTE)),
			pct, BILD)
	hb.inhalt_setzen(Saetze.KOPF_T_S, Saetze.ABW_S, Saetze.halbblatt_fenster(), Saetze.halbblatt_verlauf(12),
			func(z: LogbuchQuelle.Zeile) -> String: return LogbuchBlatt.zeilen_text(ZeitrafferBildWerte.laden(), z, _namen))
	var texte: PackedStringArray = Verbote.label_texte(hb)
	assert_int(texte.size()).is_greater(Saetze.BESUCHE)
	assert_array(_fehler(texte, "Halbblatt")).is_empty()


func test_logbuch_labels_ohne_verbote_in_beiden_filtern() -> void:
	var lb: LogbuchBlatt = (load(SZENE_LB) as PackedScene).instantiate() as LogbuchBlatt
	add_child(auto_free(lb))
	lb.einrichten(ZeitrafferBildWerte.laden(), ErgebniskarteWerte.aus_text(FileAccess.get_file_as_string(PFAD_KARTE)),
			BILD)
	lb.inhalt_setzen(Saetze.logbuch_verlauf(), Saetze.logbuch_fenster(), 3 * Saetze.TAG, Saetze.JETZT_S, _namen)
	for f: LogbuchBlatt.Filter in [LogbuchBlatt.Filter.ALLE, LogbuchBlatt.Filter.NEU]:
		lb.oeffnen(f)
		var texte: PackedStringArray = Verbote.label_texte(lb)
		assert_int(texte.size()).is_greater(Saetze.BESUCHE)
		assert_array(_fehler(texte, "Logbuch %d" % f)).is_empty()


func test_lauf_und_aufholen_texte_ohne_verbote() -> void:
	var w: ZeitrafferBildWerte = ZeitrafferBildWerte.laden()
	var e: LaufEingabeWerte = LaufEingabeWerte.laden()
	var texte: PackedStringArray = [w.text(ZeitrafferBildWerte.TEXT_NETZ_HOLT_AUF)]
	for abw: int in ABWESENHEITEN:
		var kurz: Array = StreifenGeometrie.gesamtzeit_kurz(abw, Fehlerzaehler.new())
		texte.append(w.text(kurz[0]).replace("{n}", str(kurz[1])))
		texte.append(w.text(ZeitrafferBildWerte.TEXT_AUFHOLEN).replace("{gerechnet}", w.zeit_text(Saetze.KOPF_T_S))
				.replace("{ziel}", w.zeit_text(Saetze.KOPF_T_S + abw)))
		texte.append(e.lauf_satz(abw))
	assert_array(_fehler(texte, "Lauf/Aufholen")).is_empty()
