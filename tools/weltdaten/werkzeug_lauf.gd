## Hauptlauf des Bauwerkzeugs (Weltdaten Story 022, ADR-0004 Abschnitt 7). Läuft nur beim
## Bauen, nie auf dem Gerät. `tools/weltdaten/bauen.gd` ruft ihn auf; die Aufrufoptionen und das
## Format der Quelldaten stehen in `tools/weltdaten/README.md`.
##
## Der Lauf ist atomar: Erst werden alle Prüfungen ausgeführt und alle Befunde gesammelt, dann
## werden die drei Dateien der Regeldaten und die Darstellungsdatei `kuesten.json` geschrieben (Nachtrag 2026-12-22 zu
## ADR-0004 Abschnitt 1). Bei einem einzigen Verstoß schreibt er nichts. Warnungen
## brechen nicht ab, erscheinen aber in der Ausgabe. Die Stufen 1 bis 5 des Laders und die
## Klasse-B-Prüfungen der besitzenden Epics laufen hier nicht; die Ausgabe nennt sie namentlich.
class_name WerkzeugLauf
extends RefCounted

## Standardordner der Quelldaten.
const QUELLE_STANDARD: String = "res://assets/data/regeldaten/quelle"
## Standardordner der Ausgabe.
const ZIEL_STANDARD: String = "res://assets/data/regeldaten"
## Name des Darstellungsordners neben dem Zielordner (Standard für `--darstellung`): aus dem Standardziel wird
## `res://assets/data/darstellung`.
const DARSTELLUNG_ORDNER: String = "darstellung"
## Dateinamen der Quelldaten (im Quellordner).
const DATEI_QUELLE: String = "regeldaten_quelle.json"
const DATEI_KARTE: String = "weltkarte.json"
const DATEI_KUESTEN: String = "kuesten.json"
## Dateinamen der Ausgabe (im Zielordner).
const DATEI_REGELDATEN: String = "regeldaten.json"
const DATEI_ABDRUECKE: String = "abdruecke.json"
const DATEI_KENNUNGEN: String = "kennungen.json"
## Wertebereich einer Distanz in sm (GDD Weltdaten, Tuning Knobs).
const DISTANZ_MIN: int = 30
const DISTANZ_MAX: int = 1000
## Prüfstufen, die dieser Lauf nicht ausführt (ADR-0004 Abschnitt 5).
const NICHT_GELAUFEN: Array[String] = [
	"Stufe 1 (Klasse A: Abdruck je Abschnitt, nur im Lader)",
	"Stufe 2 (Klasse A: Inhalt je Abschnitt, nur im Lader; andere Abschnitte als welt: Epics der Systeme)",
	"Stufe 3 (Querbedingungen der Klasse A: Epics der Systeme)",
	"Stufe 4 (Vorgabe-Datei der Klasse B: Epics der Stellschrauben)",
	"Stufe 5 (aktive Klasse-B-Datei: Epics der Stellschrauben)",
]


## Ergebnis eines Laufs.
class LaufErgebnis:
	extends RefCounted
	## Verstöße als Meldetexte; nichtleer heißt Abbruch.
	var verstoesse: Array[String] = []
	## Warnungen als Meldetexte; brechen nicht ab.
	var warnungen: Array[String] = []
	## Zahl der geprüften Dreiecke.
	var dreiecke_geprueft: int = 0
	## Neue Dateiinhalte (Dateiname -> Text); bei einem Verstoß der Prüfung leer.
	var dateien: Dictionary = {}
	## Neue Darstellungsdateien (Dateiname -> Text) für den Darstellungsordner: `kuesten.json`, Text der geprüften
	## Quelldatei unverändert (keine Version, kein Abdruck). Bei einem Verstoß leer.
	var darstellung_dateien: Dictionary = {}
	## Wahr, wenn der Lauf Dateien geschrieben hat.
	var geschrieben: bool = false

	## Exit-Code: 0 ohne Verstoß, sonst 1.
	func exit_code() -> int:
		return 0 if verstoesse.is_empty() else 1

	## Ausgabe in Zeilen: Verstöße, Warnungen, `dreiecke_geprueft`, nicht gelaufene Stufen, Ergebnis.
	func ausgabe() -> Array[String]:
		var zeilen: Array[String] = []
		for v: String in verstoesse:
			zeilen.append("VERSTOSS: " + v)
		for w: String in warnungen:
			zeilen.append("WARNUNG: " + w)
		zeilen.append("dreiecke_geprueft: %d" % dreiecke_geprueft)
		for s: String in WerkzeugLauf.NICHT_GELAUFEN:
			zeilen.append("NICHT GELAUFEN: " + s)
		if verstoesse.is_empty():
			zeilen.append("Build bestanden, Dateien geschrieben." if geschrieben else "Build bestanden, nichts geschrieben (--nur-pruefen).")
		else:
			zeilen.append("Build abgebrochen: %d Verstoß/Verstöße, keine Datei geschrieben." % verstoesse.size())
		return zeilen


## Liest die Optionen, die Dateien, führt den Lauf aus und schreibt bei Erfolg die drei Dateien und `kuesten.json`.
## Optionen: `--quelle=<Ordner>`, `--ziel=<Ordner>`, `--darstellung=<Ordner>` (Standard: Ordner `darstellung` neben dem
## Zielordner), `--konstanten=<Datei>`, `--nur-pruefen`. Eine unbekannte Option ist ein Verstoß.
static func starten(args: PackedStringArray) -> LaufErgebnis:
	var quelle: String = QUELLE_STANDARD
	var ziel: String = ZIEL_STANDARD
	var darstellung: String = ""
	var konstanten_pfad: String = WerkzeugKonstanten.PFAD
	var nur_pruefen: bool = false
	var erg: LaufErgebnis = LaufErgebnis.new()
	for arg: String in args:
		if arg.begins_with("--quelle="):
			quelle = arg.trim_prefix("--quelle=")
		elif arg.begins_with("--ziel="):
			ziel = arg.trim_prefix("--ziel=")
		elif arg.begins_with("--darstellung="):
			darstellung = arg.trim_prefix("--darstellung=")
		elif arg.begins_with("--konstanten="):
			konstanten_pfad = arg.trim_prefix("--konstanten=")
		elif arg == "--nur-pruefen":
			nur_pruefen = true
		else:
			erg.verstoesse.append("Unbekannte Option: %s" % arg)
	if not erg.verstoesse.is_empty():
		return erg
	if darstellung == "":
		darstellung = ziel.get_base_dir().path_join(DARSTELLUNG_ORDNER)
	var texte: Dictionary = {}
	for name: String in [DATEI_QUELLE, DATEI_KARTE, DATEI_KUESTEN]:
		var pfad: String = quelle.path_join(name)
		if not FileAccess.file_exists(pfad):
			erg.verstoesse.append("Quelldatei fehlt: %s" % pfad)
		else:
			texte[name] = FileAccess.get_file_as_string(pfad)
	if not erg.verstoesse.is_empty():
		return erg
	if not FileAccess.file_exists(konstanten_pfad):
		erg.verstoesse.append("Konstantendatei fehlt: %s" % konstanten_pfad)
		return erg
	var konstanten: WerkzeugKonstanten = WerkzeugKonstanten.laden(konstanten_pfad)
	var alt_abdruecke: String = _lesen_oder_leer(ziel.path_join(DATEI_ABDRUECKE))
	var alt_kennungen: String = _lesen_oder_leer(ziel.path_join(DATEI_KENNUNGEN))
	erg = bauen(texte, konstanten, alt_abdruecke, alt_kennungen)
	if erg.verstoesse.is_empty() and not nur_pruefen:
		_schreiben(erg, ziel, darstellung)
	return erg


## Führt alle Prüfungen auf Texten aus, ohne Dateizugriff. `texte` enthält die drei Quelldateien
## nach Dateiname. `abdruecke_alt` und `kennungen_alt` sind die bisherigen Inhalte ("" = fehlt).
## Bei bestandenem Lauf enthält `dateien` die drei neuen Inhalte und `darstellung_dateien` den Text von `kuesten.json`
## (die geprüfte Quelle unverändert), sonst bleiben beide leer.
static func bauen(texte: Dictionary, k: WerkzeugKonstanten, abdruecke_alt: String, kennungen_alt: String) -> LaufErgebnis:
	var erg: LaufErgebnis = LaufErgebnis.new()
	if not k.gueltig():
		erg.verstoesse.append("werkzeug.json: Konstanten fehlen oder liegen außerhalb des erlaubten Bereichs")
		return erg
	var quelle: Variant = JSON.parse_string(str(texte.get(DATEI_QUELLE, "")))
	var karte: Variant = JSON.parse_string(str(texte.get(DATEI_KARTE, "")))
	var kuesten: Variant = JSON.parse_string(str(texte.get(DATEI_KUESTEN, "")))
	if typeof(quelle) != TYPE_DICTIONARY or typeof((quelle as Dictionary).get("welt")) != TYPE_DICTIONARY:
		erg.verstoesse.append("%s: kein Objekt mit Abschnitt welt" % DATEI_QUELLE)
	if typeof(karte) != TYPE_DICTIONARY:
		erg.verstoesse.append("%s: kein Objekt" % DATEI_KARTE)
	if typeof(kuesten) != TYPE_DICTIONARY or typeof((kuesten as Dictionary).get("umrisse")) != TYPE_ARRAY:
		erg.verstoesse.append("%s: kein Objekt mit Liste umrisse" % DATEI_KUESTEN)
	if not erg.verstoesse.is_empty():
		return erg
	var welt: Dictionary = (quelle as Dictionary)["welt"] as Dictionary
	var fehler: Array[String] = []
	var haefen_ids: Array[int] = _kennungen_lesen(welt.get("haefen"), "Hafen", fehler)
	var lagen: Dictionary = _lagen_lesen(karte as Dictionary, haefen_ids, fehler)
	var boegen: Dictionary = _boegen_lesen(karte as Dictionary, fehler)
	var distanzen: Dictionary = _distanzen_lesen(welt, haefen_ids, fehler)
	var umrisse: Array = _umrisse_lesen((kuesten as Dictionary)["umrisse"] as Array, fehler)
	erg.verstoesse.append_array(fehler)
	_namen_pruefen(erg, welt)
	var umriss_ok: bool = true
	for umriss: Dictionary in umrisse:
		for meldung: String in Umriss.umriss_pruefen(umriss, k.segmente):
			erg.verstoesse.append(meldung)
			umriss_ok = false
	if not fehler.is_empty():
		return erg
	_distanzen_pruefen(erg, distanzen, boegen, haefen_ids, k)
	var lage_a: LagePruefung.LageErgebnis = LagePruefung.hafenabstand_pruefen(lagen, k.sehne_min)
	var lage_b: LagePruefung.LageErgebnis = LagePruefung.referenzraum_pruefen(lagen, boegen)
	for v: LagePruefung.LageVerstoss in lage_a.verstoesse + lage_b.verstoesse:
		erg.verstoesse.append(v.text())
	_boegen_pruefen(erg, boegen, lagen, umrisse, umriss_ok, k)
	_speicher_pruefen(erg, quelle as Dictionary, welt, abdruecke_alt, kennungen_alt)
	if erg.verstoesse.is_empty():
		erg.darstellung_dateien = {DATEI_KUESTEN: str(texte[DATEI_KUESTEN])}
	return erg


# Namen: nur das Muster, die Texttabelle ist noch nicht angebunden.
static func _namen_pruefen(erg: LaufErgebnis, welt: Dictionary) -> void:
	for liste: String in ["regionen", "haefen", "schiffsklassen"]:
		var eintraege: Variant = welt.get(liste)
		for meldung: String in NamePruefung.name_key_pruefen(eintraege as Array if eintraege is Array else []):
			erg.verstoesse.append("%s: %s" % [liste, meldung])


# Bogenzahl, Knick, Überlauf (Warnung) und Land-Kollision; Land nur bei angenommenen Umrissen.
static func _boegen_pruefen(erg: LaufErgebnis, boegen: Dictionary, lagen: Dictionary,
		umrisse: Array, umriss_ok: bool, k: WerkzeugKonstanten) -> void:
	var zahl: BogenPruefung.BogenErgebnis = BogenPruefung.bogenzahl_pruefen(boegen)
	var knick: BogenPruefung.BogenErgebnis = BogenPruefung.knick_pruefen(boegen, k.knick_max)
	var ueberlauf: BogenPruefung.BogenErgebnis = BogenPruefung.ueberlauf_pruefen(boegen)
	for b: BogenPruefung.BogenErgebnis in [zahl, knick, ueberlauf]:
		for v: BogenPruefung.BogenBefund in b.verstoesse:
			erg.verstoesse.append(v.text())
		for w: BogenPruefung.BogenBefund in b.warnungen:
			erg.warnungen.append(w.text())
	if umriss_ok and zahl.bestanden():
		var land: LandPruefung.LandErgebnis = LandPruefung.boegen_pruefen(umrisse, lagen, boegen, k.segmente, k.hafen_freiraum)
		for v: LandPruefung.LandVerstoss in land.verstoesse:
			erg.verstoesse.append(v.text())


# Distanzbereich, Toleranzband und Dreiecksregel; `dreiecke_geprueft` kommt aus der Dreiecksregel.
static func _distanzen_pruefen(erg: LaufErgebnis, distanzen: Dictionary, boegen: Dictionary,
		haefen_ids: Array[int], k: WerkzeugKonstanten) -> void:
	var paare: Array = distanzen.keys()
	paare.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.x < b.x or (a.x == b.x and a.y < b.y))
	for paar: Vector2i in paare:
		var d: int = distanzen[paar] as int
		if d < DISTANZ_MIN or d > DISTANZ_MAX:
			erg.verstoesse.append("Distanz: Paar %d-%d, distanz %d außerhalb %d bis %d" % [paar.x, paar.y, d, DISTANZ_MIN, DISTANZ_MAX])
	var laengen: Dictionary = {}
	for paar: Vector2i in boegen.keys():
		laengen[paar] = Geometrie.kartenlaenge(boegen[paar] as Array, k.segmente)
	var band: PruefungDistanz.DistanzErgebnis = PruefungDistanz.toleranzband_pruefen(distanzen, laengen, k.toleranz_pm, k.sm_je_dp)
	var dreieck: PruefungDistanz.DistanzErgebnis = PruefungDistanz.dreiecksregel_pruefen(haefen_ids, distanzen)
	for v: PruefungDistanz.DistanzVerstoss in band.verstoesse + dreieck.verstoesse:
		erg.verstoesse.append(v.text())
	erg.dreiecke_geprueft = dreieck.dreiecke_geprueft


# Version, Abdrücke und Kennungen; setzt bei Erfolg `dateien`.
static func _speicher_pruefen(erg: LaufErgebnis, quelle: Dictionary, welt: Dictionary,
		abdruecke_alt: String, kennungen_alt: String) -> void:
	var version_roh: Variant = quelle.get(VersionSpeicher.VERSION_FELD)
	var version: GanzzahlErgebnis = Ganzzahl.lesen(version_roh) if typeof(version_roh) == TYPE_STRING else null
	if version == null or not version.ok:
		erg.verstoesse.append("%s: regeldaten_version fehlt oder ist keine Ganzzahl als Text" % DATEI_QUELLE)
		return
	var abschnitte: Dictionary = {}
	for name: Variant in quelle.keys():
		if name != VersionSpeicher.VERSION_FELD:
			abschnitte[name] = quelle[name]
	var mantel: String = VersionSpeicher.mantel_bauen(str(version_roh), abschnitte)
	if mantel == "":
		erg.verstoesse.append("%s: Mantel nicht baubar (jeder Abschnitt muss ein Objekt sein)" % DATEI_QUELLE)
		return
	var kenn: VersionSpeicher.Ergebnis = VersionSpeicher.kennungen_pruefen(kennungen_alt, welt)
	erg.verstoesse.append_array(kenn.fehler)
	var abd: VersionSpeicher.Ergebnis = VersionSpeicher.abdruecke_pruefen(abdruecke_alt, mantel)
	erg.verstoesse.append_array(abd.fehler)
	# Entscheidung: eine neue Version unter der höchsten bekannten ist ein Rückschritt.
	if abd.fehler.is_empty() and abdruecke_alt != "":
		var hoechste: int = _hoechste_version(abdruecke_alt)
		if version.wert < hoechste and abd.text != abdruecke_alt.strip_edges():
			erg.verstoesse.append("Version %d liegt unter der höchsten gebauten Version %d" % [version.wert, hoechste])
	if erg.verstoesse.is_empty():
		erg.dateien = {DATEI_REGELDATEN: mantel, DATEI_ABDRUECKE: abd.text, DATEI_KENNUNGEN: kenn.text}


static func _hoechste_version(abdruecke_text: String) -> int:
	var geparst: Variant = JSON.parse_string(abdruecke_text)
	var hoechste: int = -9223372036854775807
	if typeof(geparst) == TYPE_DICTIONARY and typeof((geparst as Dictionary).get("versionen")) == TYPE_ARRAY:
		for e: Variant in (geparst as Dictionary)["versionen"] as Array:
			var v: GanzzahlErgebnis = Ganzzahl.lesen((e as Dictionary).get(VersionSpeicher.VERSION_FELD))
			if v.ok:
				hoechste = maxi(hoechste, v.wert)
	return hoechste


static func _punkt(roh: Variant, was: String, fehler: Array[String]) -> Variant:
	if typeof(roh) != TYPE_DICTIONARY:
		fehler.append("%s: Punkt fehlt oder ist kein Objekt" % was)
		return null
	var x: GanzzahlErgebnis = Ganzzahl.lesen((roh as Dictionary).get("x"))
	var y: GanzzahlErgebnis = Ganzzahl.lesen((roh as Dictionary).get("y"))
	if not x.ok or not y.ok:
		fehler.append("%s: x oder y ist keine Ganzzahl als Text" % was)
		return null
	return Vector2i(x.wert, y.wert)


static func _kennungen_lesen(liste: Variant, was: String, fehler: Array[String]) -> Array[int]:
	var ids: Array[int] = []
	if typeof(liste) != TYPE_ARRAY:
		fehler.append("welt: Liste %s fehlt" % was)
		return ids
	for e: Variant in liste as Array:
		var id: GanzzahlErgebnis = Ganzzahl.lesen((e as Dictionary).get("id") if e is Dictionary else null)
		if id.ok:
			ids.append(id.wert)
		else:
			fehler.append("welt: %s mit ungültiger Kennung" % was)
	ids.sort()
	return ids


static func _lagen_lesen(karte: Dictionary, haefen_ids: Array[int], fehler: Array[String]) -> Dictionary:
	var lagen: Dictionary = {}
	var liste: Variant = karte.get("haefen")
	if typeof(liste) != TYPE_ARRAY:
		fehler.append("%s: Liste haefen fehlt" % DATEI_KARTE)
		return lagen
	for e: Variant in liste as Array:
		var d: Dictionary = e as Dictionary if e is Dictionary else {}
		var id: GanzzahlErgebnis = Ganzzahl.lesen(d.get("id"))
		var p: Variant = _punkt({"x": d.get("karte_x"), "y": d.get("karte_y")}, "%s: Hafen %s" % [DATEI_KARTE, str(d.get("id"))], fehler)
		if id.ok and p != null:
			lagen[id.wert] = p
	for id: int in haefen_ids:
		if not lagen.has(id):
			fehler.append("%s: Hafen %d hat keine Lage" % [DATEI_KARTE, id])
	return lagen


static func _paar(d: Dictionary, was: String, fehler: Array[String]) -> Variant:
	var a: GanzzahlErgebnis = Ganzzahl.lesen(d.get("hafen_a"))
	var b: GanzzahlErgebnis = Ganzzahl.lesen(d.get("hafen_b"))
	if not a.ok or not b.ok or a.wert >= b.wert:
		fehler.append("%s: Paar %s-%s ist ungültig (hafen_a muss kleiner als hafen_b sein)" % [was, str(d.get("hafen_a")), str(d.get("hafen_b"))])
		return null
	return Vector2i(a.wert, b.wert)


static func _boegen_lesen(karte: Dictionary, fehler: Array[String]) -> Dictionary:
	var boegen: Dictionary = {}
	var liste: Variant = karte.get("distanzen")
	if typeof(liste) != TYPE_ARRAY:
		fehler.append("%s: Liste distanzen fehlt" % DATEI_KARTE)
		return boegen
	for e: Variant in liste as Array:
		var d: Dictionary = e as Dictionary if e is Dictionary else {}
		var paar: Variant = _paar(d, DATEI_KARTE, fehler)
		if paar == null:
			continue
		var pfad: Array = []
		var roh: Variant = d.get("boegen")
		if typeof(roh) != TYPE_ARRAY or (roh as Array).is_empty():
			fehler.append("%s: Paar %d-%d hat keine Bögen" % [DATEI_KARTE, (paar as Vector2i).x, (paar as Vector2i).y])
			continue
		var was: String = "%s: Paar %d-%d" % [DATEI_KARTE, (paar as Vector2i).x, (paar as Vector2i).y]
		for b: Variant in roh as Array:
			var bd: Dictionary = b as Dictionary if b is Dictionary else {}
			var a: Variant = _punkt(bd.get("a"), was + " Punkt a", fehler)
			var kp: Variant = _punkt(bd.get("k"), was + " Punkt k", fehler)
			var e2: Variant = _punkt(bd.get("b"), was + " Punkt b", fehler)
			if a != null and kp != null and e2 != null:
				var bogen: Array[Vector2i] = [a as Vector2i, kp as Vector2i, e2 as Vector2i]
				pfad.append(bogen)
		boegen[paar] = pfad
	return boegen


static func _distanzen_lesen(welt: Dictionary, haefen_ids: Array[int], fehler: Array[String]) -> Dictionary:
	var distanzen: Dictionary = {}
	var liste: Variant = welt.get("distanzen")
	if typeof(liste) != TYPE_ARRAY:
		fehler.append("welt: Liste distanzen fehlt")
		return distanzen
	for e: Variant in liste as Array:
		var d: Dictionary = e as Dictionary if e is Dictionary else {}
		var paar: Variant = _paar(d, "welt", fehler)
		var wert: GanzzahlErgebnis = Ganzzahl.lesen(d.get("distanz"))
		if paar != null and not wert.ok:
			fehler.append("welt: Paar %d-%d hat eine Distanz, die keine Ganzzahl als Text ist" % [(paar as Vector2i).x, (paar as Vector2i).y])
		elif paar != null:
			distanzen[paar] = wert.wert
	return distanzen


static func _umrisse_lesen(liste: Array, fehler: Array[String]) -> Array:
	var umrisse: Array = []
	for e: Variant in liste:
		var d: Dictionary = e as Dictionary if e is Dictionary else {}
		var name: String = str(d.get("name", "<ohne Name>"))
		var stuecke: Array = []
		var roh: Variant = d.get("stuecke")
		if typeof(roh) != TYPE_ARRAY:
			fehler.append("%s: Umriss %s ohne Liste stuecke" % [DATEI_KUESTEN, name])
			continue
		for s: Variant in roh as Array:
			var sd: Dictionary = s as Dictionary if s is Dictionary else {}
			var a: Variant = _punkt(sd.get("a"), "%s: Umriss %s Punkt a" % [DATEI_KUESTEN, name], fehler)
			var kp: Variant = _punkt(sd.get("k"), "%s: Umriss %s Punkt k" % [DATEI_KUESTEN, name], fehler)
			var b: Variant = _punkt(sd.get("b"), "%s: Umriss %s Punkt b" % [DATEI_KUESTEN, name], fehler)
			if a != null and kp != null and b != null:
				var stueck: Array[Vector2i] = [a as Vector2i, kp as Vector2i, b as Vector2i]
				stuecke.append(stueck)
		umrisse.append({Umriss.NAME: name, Umriss.STUECKE: stuecke})
	return umrisse


static func _lesen_oder_leer(pfad: String) -> String:
	return FileAccess.get_file_as_string(pfad) if FileAccess.file_exists(pfad) else ""


# Schreibt alle Dateien atomar: erst die drei Regeldaten-Dateien in [param ziel] und `kuesten.json` in [param darstellung]
# als `.neu`, dann alle umbenennen. Scheitert ein Schritt, werden die `.neu`-Dateien entfernt und es bleibt ein Verstoß;
# vorhandene Dateien bleiben.
static func _schreiben(erg: LaufErgebnis, ziel: String, darstellung: String) -> void:
	var pfade: Array[String] = []
	var inhalte: Array[String] = []
	for name: String in erg.dateien.keys():
		pfade.append(ziel.path_join(name))
		inhalte.append(erg.dateien[name] as String)
	for name: String in erg.darstellung_dateien.keys():
		pfade.append(darstellung.path_join(name))
		inhalte.append(erg.darstellung_dateien[name] as String)
	for ordner: String in [ziel, darstellung]:
		if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ordner)) != OK:
			erg.verstoesse.append("Zielordner nicht anlegbar: %s" % ordner)
			return
	for i: int in pfade.size():
		var f: FileAccess = FileAccess.open(pfade[i] + ".neu", FileAccess.WRITE)
		if f == null:
			erg.verstoesse.append("Datei nicht schreibbar: %s" % pfade[i])
			_neu_entfernen(pfade)
			return
		f.store_string(inhalte[i])
		f.close()
	for pfad: String in pfade:
		var global: String = ProjectSettings.globalize_path(pfad)
		if DirAccess.rename_absolute(global + ".neu", global) != OK:
			erg.verstoesse.append("Datei nicht ersetzbar: %s" % pfad)
			_neu_entfernen(pfade)
			return
	erg.geschrieben = true


# Entfernt übrig gebliebene `.neu`-Dateien eines gescheiterten Schreibens.
static func _neu_entfernen(pfade: Array[String]) -> void:
	for pfad: String in pfade:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(pfad + ".neu"))
