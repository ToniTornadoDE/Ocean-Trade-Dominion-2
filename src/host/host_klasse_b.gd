## Klasse-B-Datei des Kerns beim Start (host/027; ADR-0001 Nachtrag Klasse-B-Werte, ADR-0003 „Messbau an“,
## ADR-0004 §2: Zahlen als Text). Der Host liest `assets/data/regeldaten/kern_klasse_b.json`, prüft sie und
## gibt den Block `klasse_b` vor dem ersten `zeit_pruefen()` an den Kern ([method Kern.klasse_b_uebernehmen]).
##
## Die Kostensonde entsteht im Kern aus dem Paar `messschwelle_us` und `c_max_us`. Im Spieler-Lauf entfernt
## [method lesen] das Paar aus dem Block: Der Kern baut dann keine Sonde, und es gibt keine Uhrlesung. Im Messbau
## ist das Paar Pflicht, ein fehlender Wert ist ein Startfehler mit Grund.
## Der Ladeweg liest nur Text; das Öffnen der Datei ist [method laden].
class_name HostKlasseB
extends RefCounted

## Pfad der Klasse-B-Datei des Kerns.
const PFAD: String = "res://assets/data/regeldaten/kern_klasse_b.json"
## Werte der Kostensonde (nur im Messbau gebraucht).
const SONDE_SCHLUESSEL: Array[StringName] = [&"messschwelle_us", &"c_max_us"]
## Pflichtwerte mit eigenem Setter am Kern (`klasse_b_uebernehmen` liest sie nicht). Fehlt einer, scheitert der Start.
const SCHLUESSEL_UHR_PLAUSIBEL: StringName = &"uhr_plausibel_s"
const SCHLUESSEL_NACHHOL_SICHERUNG: StringName = &"nachhol_sicherung_s"
## Höchstwert je Bild auf `journal_frist_ms` und `platz_frist_ms` (ADR-0003 §6, Nachtrag 2026-12-22); mindestens 1.
const SCHLUESSEL_FRIST_BILD_MAX: StringName = &"frist_bild_max_ms"


## Ergebnis des Lesens: [member block] ist der Block für den Kern, [member grund] leer bei Erfolg.
class Lesung extends RefCounted:
	## Block `klasse_b` für `Kern.klasse_b_uebernehmen` (Werte als Text).
	var block: Dictionary = {}
	## Wert von `uhr_plausibel_s` in Sekunden; -1 nur bei einem Fehler (dann ist [member grund] gesetzt).
	var uhr_plausibel_s: int = -1
	## Wert von `nachhol_sicherung_s` in Sekunden; -1 nur bei einem Fehler (dann ist [member grund] gesetzt).
	var nachhol_sicherung_s: int = -1
	## Wert von `frist_bild_max_ms`; -1 nur bei einem Fehler (dann ist [member grund] gesetzt).
	var frist_bild_max_ms: int = -1
	## Grund des Scheiterns für den Entwickler; leer, wenn die Datei brauchbar ist.
	var grund: String = ""

	func ok() -> bool:
		return grund == ""


## Liest [constant PFAD]; leerer Text, wenn die Datei fehlt.
static func laden() -> String:
	if not FileAccess.file_exists(PFAD):
		return ""
	return FileAccess.get_file_as_string(PFAD)


## Baut die Lesung aus dem Text der Datei. [param messbau] verlangt das Paar der Sonde; ohne Messbau
## fehlt es im Block, auch wenn die Datei es trägt. Leerer Text heißt: Datei fehlt.
static func lesen(roh: String, messbau: bool) -> Lesung:
	var l: Lesung = Lesung.new()
	if roh == "":
		l.grund = "Datei fehlt oder ist leer: %s" % PFAD
		return l
	var json: JSON = JSON.new()
	if json.parse(roh) != OK:
		l.grund = "kein gültiges JSON: %s" % json.get_error_message()
		return l
	var wurzel: Variant = json.data
	if not (wurzel is Dictionary) or not ((wurzel as Dictionary).get("klasse_b") is Dictionary):
		l.grund = "Block klasse_b fehlt"
		return l
	l.block = ((wurzel as Dictionary)["klasse_b"] as Dictionary).duplicate()
	if messbau:
		for name: StringName in SONDE_SCHLUESSEL:
			if not l.block.has(String(name)):
				l.grund = "Messbau braucht %s (Kostensonde)" % name
				return l
	else:
		for name: StringName in SONDE_SCHLUESSEL:
			l.block.erase(String(name))
	l.uhr_plausibel_s = _optional(l, SCHLUESSEL_UHR_PLAUSIBEL)
	l.nachhol_sicherung_s = _optional(l, SCHLUESSEL_NACHHOL_SICHERUNG)
	l.frist_bild_max_ms = _optional(l, SCHLUESSEL_FRIST_BILD_MAX)
	if l.frist_bild_max_ms == 0:
		l.frist_bild_max_ms = -1
		if l.grund == "":
			l.grund = "%s muss mindestens 1 sein" % SCHLUESSEL_FRIST_BILD_MAX
	return l


## Liest `fenster_max_s` und `eingriffe_nachweis_max` aus dem Text der Datei für die Ladeprüfung der Prognose (INV-3 und
## `horizont_s` gleich `fenster_max_s`, Story prognose/002). Liefert `{}`, wenn der Text leer oder kein Block `klasse_b` ist
## oder ein Wert fehlt oder keine Ganzzahl ist (die Lesung meldet das beim Start); sonst beide Namen mit Ganzzahlen.
static func prognose_bezug(roh: String) -> Dictionary:
	if roh == "":
		return {}
	var wurzel: Variant = JSON.parse_string(roh)
	if not (wurzel is Dictionary) or not ((wurzel as Dictionary).get("klasse_b") is Dictionary):
		return {}
	var block: Dictionary = (wurzel as Dictionary)["klasse_b"] as Dictionary
	var werte: Dictionary = {}
	for name: StringName in [&"fenster_max_s", &"eingriffe_nachweis_max"]:
		var g: GanzzahlErgebnis = Ganzzahl.lesen(block.get(String(name)))
		if not g.ok:
			return {}
		werte[name] = g.wert
	return werte


## Wendet die Setter an, die `klasse_b_uebernehmen` nicht ersetzt: `uhr_plausibel_s`, `nachhol_sicherung_s` und
## `frist_bild_max_ms` (diesen auch an Spielstand und Gründung, [method frist_bild_max_anwenden]). Die Setter wirken wie `klasse_b_uebernehmen` vor `laden_starten`.
static func setter_anwenden(kern: Kern, l: Lesung) -> void:
	if l.uhr_plausibel_s >= 0:
		kern.uhr_plausibel_setzen(l.uhr_plausibel_s)
	if l.nachhol_sicherung_s >= 0:
		kern.nachhol_sicherung_setzen(l.nachhol_sicherung_s)
	if l.frist_bild_max_ms > 0:
		kern.frist_bild_max_setzen(l.frist_bild_max_ms)


## Gibt `zwischenstand_max` (ADR-0015 Regel 7) an [param spielstand]: So viele Zwischenstand-Datensätze behält das Laden.
## Fehlt der Wert oder ist er keine Ganzzahl ab 1, bleibt der Vorschlagswert der [LadePipeline].
static func zwischenstand_max_anwenden(spielstand: Spielstand, l: Lesung) -> void:
	var wert: GanzzahlErgebnis = Ganzzahl.lesen(l.block.get("zwischenstand_max"))
	if wert.ok and wert.wert > 0:
		spielstand.zwischenstand_max_setzen(wert.wert)


## Gibt die Höchstzahl der Kontrollverläufe eines Fensters an [param spielstand] (ADR-0015 Regel 3): `eingriffe_nachweis_max`
## plus `investitionen_nachweis_max` plus den Verlauf ohne alle. Fehlt ein Wert, bleibt der Vorschlagswert der [LadePipeline].
static func verlaeufe_je_fenster_anwenden(spielstand: Spielstand, l: Lesung) -> void:
	var eingriffe: GanzzahlErgebnis = Ganzzahl.lesen(l.block.get(String(KontrollPlaner.NAME_EINGRIFFE)))
	var investitionen: GanzzahlErgebnis = Ganzzahl.lesen(l.block.get(String(KontrollPlaner.NAME_INVESTITIONEN)))
	if eingriffe.ok and investitionen.ok and eingriffe.wert >= 0 and investitionen.wert >= 0:
		spielstand.verlaeufe_je_fenster_setzen(eingriffe.wert + investitionen.wert + 1)


## Gibt `frist_bild_max_ms` an [param spielstand] und [param gruendung] (beide zählen `platz_frist_ms`). [param gruendung]
## darf `null` sein.
static func frist_bild_max_anwenden(spielstand: Spielstand, gruendung: SpielstandGruendung, l: Lesung) -> void:
	if l.frist_bild_max_ms <= 0:
		return
	spielstand.frist_bild_max_setzen(l.frist_bild_max_ms)
	if gruendung != null:
		gruendung.frist_bild_max_setzen(l.frist_bild_max_ms)


# Liest einen Pflichtwert; -1 und Grund, wenn er fehlt oder keine gültige Ganzzahl ist. Kein stiller Standard.
static func _optional(l: Lesung, name: StringName) -> int:
	if not l.block.has(String(name)):
		if l.grund == "":
			l.grund = "%s fehlt" % name
		return -1
	var g: GanzzahlErgebnis = Ganzzahl.lesen(l.block[String(name)])
	if not g.ok or g.wert < 0:
		if l.grund == "":
			l.grund = "%s ist keine gültige Ganzzahl" % name
		return -1
	return g.wert
