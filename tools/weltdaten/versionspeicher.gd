## Versionsspeicher des Bauwerkzeugs (Weltdaten Story 021, GDD Regeln 4 und 14, ADR-0004
## Abschnitte 1, 3 und 7). Läuft nie auf dem Gerät.
##
## Die Logik arbeitet auf Texten; Lesen und Schreiben der Dateien übernimmt der Aufrufer
## (Story 022). So bleibt sie ohne Dateisystem testbar. Der Abdruck kommt aus `Abdruck.rechnen`,
## demselben Code wie im Lader. Zahlen stehen in allen Dateien als Strings.
##
## `abdruecke.json`:
## `{"versionen": [{"regeldaten_version": "1", "abdruecke": {"welt": "<64 Hex>", ...}}]}`
## `kennungen.json`:
## `{"kennungen": {"hafen": {"1": "aktiv", "2": "entfernt"}, "region": {...}, "klasse": {...}}}`
## Eine Kennung wird nie gelöscht: Verschwindet sie aus den Daten, steht sie danach auf `entfernt`.
class_name VersionSpeicher
extends RefCounted

## Schlüssel des Versionsfelds im Mantel von `regeldaten.json`.
const VERSION_FELD: String = "regeldaten_version"
## Schlüssel des Abdrucks im Abschnitt.
const ABDRUCK_FELD: String = "abdruck"
const STATUS_AKTIV: String = "aktiv"
const STATUS_ENTFERNT: String = "entfernt"
## Kennungsart -> Listenschlüssel im Abschnitt `welt` (wie `WeltLeser`; `klasse` = `schiffsklassen`).
const KENNUNGS_LISTEN: Dictionary = {
	"region": "regionen",
	"hafen": "haefen",
	"klasse": "schiffsklassen",
}


## Ergebnis einer Prüfung: `fehler` leer = bestanden; `text` ist der neue Dateiinhalt.
class Ergebnis extends RefCounted:
	## Fehlermeldungen; leer = bestanden. Bei einem Fehler muss der Aufrufer den Build abbrechen.
	var fehler: Array[String] = []
	## Neuer Inhalt der Datei (bei einem Fehler der unveränderte alte Inhalt).
	var text: String = ""

	## Wahr, wenn die Prüfung bestanden ist (`fehler` leer).
	func ist_ok() -> bool:
		return fehler.is_empty()


## Baut den Text von `regeldaten.json` im Mantel nach ADR-0004 Abschnitt 1:
## `{"regeldaten_version": v, "<system>": {"abdruck": ..., ...}}`. `abschnitte` ist System ->
## Tabelle (Zahlen als Strings). Die Version steht nur oben, der Abdruck nur auf oberster Ebene
## des Abschnitts; vorhandene Einträge dieser Namen im Abschnitt werden verworfen.
## Die Eingabe bleibt unverändert. "" bei ungültiger Version oder einem Abschnitt, der kein
## Dictionary ist oder keinen Abdruck ergibt.
static func mantel_bauen(version: String, abschnitte: Dictionary) -> String:
	if not Ganzzahl.lesen(version).ok:
		return ""
	var mantel: Dictionary = {VERSION_FELD: version}
	for name: Variant in abschnitte.keys():
		if typeof(name) != TYPE_STRING or name == VERSION_FELD or typeof(abschnitte[name]) != TYPE_DICTIONARY:
			return ""
		var abschnitt: Dictionary = (abschnitte[name] as Dictionary).duplicate(true)
		abschnitt.erase(VERSION_FELD)
		abschnitt.erase(ABDRUCK_FELD)
		var abdruck: String = Abdruck.rechnen(abschnitt)
		if abdruck == "":
			return ""
		abschnitt[ABDRUCK_FELD] = abdruck
		mantel[name] = abschnitt
	return JSON.stringify(mantel, "\t", true)


## Abdrücke je Abschnitt aus einem Mantel-Text (System -> Abdruck, sortiert nach Name).
## `{}` bei Text, der kein Mantel ist, oder bei einem Abschnitt ohne Abdruck.
static func abdruecke_aus_mantel(mantel_text: String) -> Dictionary:
	var geparst: Variant = JSON.parse_string(mantel_text)
	if typeof(geparst) != TYPE_DICTIONARY:
		return {}
	var ergebnis: Dictionary = {}
	for name: Variant in (geparst as Dictionary).keys():
		var abschnitt: Variant = (geparst as Dictionary)[name]
		if typeof(abschnitt) != TYPE_DICTIONARY:
			continue
		var abdruck: Variant = (abschnitt as Dictionary).get(ABDRUCK_FELD)
		if typeof(abdruck) != TYPE_STRING:
			return {}
		ergebnis[str(name)] = abdruck
	return ergebnis


## Prüft die Abdrücke des Mantels gegen `abdruecke.json` (Weltdaten Regel 14).
## `abdruecke_text` "" = Datei fehlt, Speicher leer. Die Version des Mantels ist neu: Eintrag
## wird angehängt. Die Version ist bekannt: Alle Abschnitte müssen denselben Abdruck haben,
## Abschnitte dürfen weder fehlen noch hinzukommen; sonst Fehler (Versionssprung nötig).
## Bestehende Einträge bleiben unverändert, ein Eintrag wird nie überschrieben.
## Darstellung, Texte, Werkzeug-Konstanten und die Reihenfolge in der Datei zählen nicht,
## denn der Abdruck deckt sie nicht ab.
static func abdruecke_pruefen(abdruecke_text: String, mantel_text: String) -> Ergebnis:
	var erg: Ergebnis = Ergebnis.new()
	erg.text = abdruecke_text
	var mantel: Variant = JSON.parse_string(mantel_text)
	var version_roh: Variant = (mantel as Dictionary).get(VERSION_FELD) if typeof(mantel) == TYPE_DICTIONARY else null
	var version: GanzzahlErgebnis = Ganzzahl.lesen(version_roh) if typeof(version_roh) == TYPE_STRING else null
	var neu: Dictionary = abdruecke_aus_mantel(mantel_text)
	if version == null or not version.ok or neu.is_empty():
		erg.fehler.append("Mantel ungültig: regeldaten_version oder Abdruck eines Abschnitts fehlt")
		return erg
	var versionen: Array = []
	if abdruecke_text != "":
		var gelesen: Variant = _versionen_lesen(abdruecke_text)
		if gelesen == null:
			erg.fehler.append("abdruecke.json ungültig")
			return erg
		versionen = gelesen
	for eintrag: Variant in versionen:
		var e: Dictionary = eintrag as Dictionary
		if Ganzzahl.lesen(e[VERSION_FELD]).wert != version.wert:
			continue
		erg.fehler.assign(_unterschiede(str(version.wert), e["abdruecke"] as Dictionary, neu))
		return erg
	var angehaengt: Array = versionen.duplicate(true)
	angehaengt.append({VERSION_FELD: str(version.wert), "abdruecke": neu})
	erg.text = JSON.stringify({"versionen": angehaengt}, "\t", true)
	return erg


## Prüft die Kennungen des Abschnitts `welt` gegen `kennungen.json` (Weltdaten Regel 4).
## `kennungen_text` "" = Datei fehlt. Eine Kennung, die als `entfernt` geführt wird und wieder
## in den Daten steht, ist ein Fehler. Neue Kennungen kommen als `aktiv` hinzu; eine geführte
## Kennung, die aus den Daten verschwunden ist, wird `entfernt`. Doppelte Kennungen in einer
## Liste sind ein Fehler.
static func kennungen_pruefen(kennungen_text: String, welt: Dictionary) -> Ergebnis:
	var erg: Ergebnis = Ergebnis.new()
	erg.text = kennungen_text
	var alt: Dictionary = {}
	if kennungen_text != "":
		var gelesen: Variant = _kennungen_lesen(kennungen_text)
		if gelesen == null:
			erg.fehler.append("kennungen.json ungültig")
			return erg
		alt = gelesen
	var neu: Dictionary = {}
	for art: String in KENNUNGS_LISTEN.keys():
		var stand: Dictionary = (alt.get(art, {}) as Dictionary).duplicate()
		var aktuell: Dictionary = {}
		var liste: Variant = welt.get(KENNUNGS_LISTEN[art])
		for eintrag: Variant in (liste as Array if liste is Array else []):
			var roh: Variant = (eintrag as Dictionary).get("id") if eintrag is Dictionary else null
			var id: GanzzahlErgebnis = Ganzzahl.lesen(roh) if typeof(roh) == TYPE_STRING else null
			if id == null or not id.ok:
				erg.fehler.append("Art %s: Kennung %s ist keine Ganzzahl" % [art, str(roh)])
				continue
			var schluessel: String = str(id.wert)
			if aktuell.has(schluessel):
				erg.fehler.append("Art %s: Kennung %s kommt doppelt vor" % [art, schluessel])
			aktuell[schluessel] = true
			if stand.get(schluessel) == STATUS_ENTFERNT:
				erg.fehler.append("Art %s: Kennung %s wurde entfernt und darf nicht neu vergeben werden" % [art, schluessel])
			else:
				stand[schluessel] = STATUS_AKTIV
		for schluessel: String in stand.keys():
			if not aktuell.has(schluessel):
				stand[schluessel] = STATUS_ENTFERNT
		neu[art] = stand
	if not erg.fehler.is_empty():
		return erg
	erg.text = JSON.stringify({"kennungen": neu}, "\t", true)
	return erg


static func _unterschiede(version: String, alt: Dictionary, neu: Dictionary) -> Array[String]:
	var fehler: Array[String] = []
	for name: String in neu.keys():
		if not alt.has(name):
			fehler.append("Version %s: Abschnitt %s ist neu; Regeldaten geändert, Version erhöhen" % [version, name])
		elif alt[name] != neu[name]:
			fehler.append("Version %s: Abdruck von Abschnitt %s geändert; Regeldaten geändert, Version erhöhen" % [version, name])
	for name: String in alt.keys():
		if not neu.has(name):
			fehler.append("Version %s: Abschnitt %s fehlt; Regeldaten geändert, Version erhöhen" % [version, name])
	return fehler


# Liste der Versionseinträge oder null bei ungültigem Aufbau.
static func _versionen_lesen(text: String) -> Variant:
	var geparst: Variant = JSON.parse_string(text)
	if typeof(geparst) != TYPE_DICTIONARY or typeof((geparst as Dictionary).get("versionen")) != TYPE_ARRAY:
		return null
	var gesehen: Dictionary = {}
	for eintrag: Variant in (geparst as Dictionary)["versionen"] as Array:
		if typeof(eintrag) != TYPE_DICTIONARY or typeof((eintrag as Dictionary).get("abdruecke")) != TYPE_DICTIONARY:
			return null
		var v: Variant = (eintrag as Dictionary).get(VERSION_FELD)
		if typeof(v) != TYPE_STRING or not Ganzzahl.lesen(v).ok or gesehen.has(Ganzzahl.lesen(v).wert):
			return null
		gesehen[Ganzzahl.lesen(v).wert] = true
	return (geparst as Dictionary)["versionen"]


# Art -> Kennung -> Status oder null bei ungültigem Aufbau.
static func _kennungen_lesen(text: String) -> Variant:
	var geparst: Variant = JSON.parse_string(text)
	if typeof(geparst) != TYPE_DICTIONARY or typeof((geparst as Dictionary).get("kennungen")) != TYPE_DICTIONARY:
		return null
	var arten: Dictionary = (geparst as Dictionary)["kennungen"]
	for art: Variant in arten.keys():
		if typeof(arten[art]) != TYPE_DICTIONARY:
			return null
		for status: Variant in (arten[art] as Dictionary).values():
			if status != STATUS_AKTIV and status != STATUS_ENTFERNT:
				return null
	return arten
