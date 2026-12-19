## Feste Texte des Einstiegs (einstieg/005 und 008; GDD Einstieg Regel 2 Zeile L10, Regel 3, States „Ohne Speicher“).
## Die Datei `assets/data/darstellung/einstieg_texte.json` trägt sie; diese Klasse prüft sie. Fehlt ein Feld oder ist es
## leer, bleibt [method aus_text] bei `null`, und es gibt keinen stillen Ersatzwert.
class_name EinstiegTexte
extends RefCounted

## Pfad der Textdatei.
const DATEI: String = "res://assets/data/darstellung/einstieg_texte.json"
## Zahl der Schritte der Installationsanleitung (GDD Regel 3: drei Schritte).
const ANLEITUNG_SCHRITTE: int = 3

## Text des Hinweisbands über der Karte ohne Speicher.
var hinweisband_ohne_speicher: String = ""
## Titel der Installationsanleitung.
var anleitung_titel: String = ""
## Satz zur Sicherheit unter dem Titel.
var anleitung_sicherheit: String = ""
## Die drei Schritte für iOS Safari.
var anleitung_schritte_ios: Array[String] = []
## Die drei Schritte des allgemeinen Texts (andere Systeme, Browser-Menü).
var anleitung_schritte_allgemein: Array[String] = []
## Hinweis zur Haltbarkeit im Browser.
var anleitung_haltbarkeit: String = ""
## Beschriftung des einzigen Knopfs der Anleitung.
var anleitung_knopf: String = ""


## Liest [param roh]; `null` bei ungültigem JSON oder fehlendem, leerem oder falsch getyptem Feld.
static func aus_text(roh: String) -> EinstiegTexte:
	var daten: Variant = JSON.parse_string(roh)
	if not (daten is Dictionary):
		return null
	var d: Dictionary = daten
	for feld: String in ["hinweisband_ohne_speicher", "anleitung_titel", "anleitung_sicherheit", "anleitung_haltbarkeit",
			"anleitung_knopf"]:
		if not (d.get(feld) is String) or (d[feld] as String).strip_edges() == "":
			return null
	var ios: Array[String] = _schritte(d.get("anleitung_schritte_ios"))
	var allgemein: Array[String] = _schritte(d.get("anleitung_schritte_allgemein"))
	if ios.is_empty() or allgemein.is_empty():
		return null
	var t: EinstiegTexte = EinstiegTexte.new()
	t.hinweisband_ohne_speicher = d["hinweisband_ohne_speicher"]
	t.anleitung_titel = d["anleitung_titel"]
	t.anleitung_sicherheit = d["anleitung_sicherheit"]
	t.anleitung_haltbarkeit = d["anleitung_haltbarkeit"]
	t.anleitung_knopf = d["anleitung_knopf"]
	t.anleitung_schritte_ios = ios
	t.anleitung_schritte_allgemein = allgemein
	return t


## Liest [constant DATEI]; `null`, wenn sie fehlt oder ungültig ist.
static func laden() -> EinstiegTexte:
	return aus_text(FileAccess.get_file_as_string(DATEI))


# Genau [constant ANLEITUNG_SCHRITTE] nicht leere Texte; sonst eine leere Liste.
static func _schritte(roh: Variant) -> Array[String]:
	var ergebnis: Array[String] = []
	if not (roh is Array) or (roh as Array).size() != ANLEITUNG_SCHRITTE:
		return ergebnis
	for eintrag: Variant in roh as Array:
		if not (eintrag is String) or (eintrag as String).strip_edges() == "":
			return [] as Array[String]
		ergebnis.append(eintrag)
	return ergebnis
