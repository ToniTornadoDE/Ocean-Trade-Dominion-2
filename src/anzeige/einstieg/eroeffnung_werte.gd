## Texte und Dauern der Eröffnung (einstieg/023; GDD Einstieg Regel 7 und Tuning Knobs; UX-Spec `einstieg.md`, „Titel und
## Texte der Szenen und Schritte“). Sie stehen im Objekt `eroeffnung` der Datei [constant EinstiegTexte.DATEI]; diese Klasse
## prüft sie. Fehlt ein Feld, bleibt [method aus_text] bei `null`; es gibt keinen stillen Ersatz.
class_name EroeffnungWerte
extends RefCounted

## Schlüssel des Ersatztexts der Ankunft, wenn der Erlös schon gebucht ist.
const ANKUNFT_GEBUCHT: StringName = &"ankunft_gebucht"
## Szenen mit den Platzhaltern, die Titel und Text zusammen enthalten müssen.
const SZENEN: Dictionary = {
	&"bereit": ["{hafen_a}", "{name}", "{kasse}"],
	&"beladen": ["{hafen_a}"],
	&"fahrt": ["{hafen_b}"],
	&"ankunft": ["{hafen_b}"],
	ANKUNFT_GEBUCHT: ["{hafen_b}"],
}
const _TEXTE: Array[String] = ["leinen_los", "zeitraffer", "kasse", "plus", "rueckblick"]
const _DAUERN: Array[String] = ["beladen_ms", "fahrt_ms", "loeschen_ms"]

## Aufschrift des Knopfs in der ersten Szene.
var leinen_los: String = ""
## Zusatz zur Uhrzeit in der Kopfzeile, solange die Zeit gerafft läuft.
var zeitraffer: String = ""
## Wort vor der Kasse in der Kopfzeile.
var kasse: String = ""
## Offener Erlös in der Kopfzeile mit `{betrag}`.
var plus: String = ""
## Einziger Text der Kopfzeile im Rückblick.
var rueckblick: String = ""
## Dauer der Szene „Beladen“ in Millisekunden (`eroeffnung_beladen_ms`).
var beladen_ms: int = 0
## Dauer der Szene „Fahrt“ in Millisekunden (`eroeffnung_fahrt_ms`).
var fahrt_ms: int = 0
## Dauer der Bewegung in der Szene „Ankunft“ in Millisekunden (`eroeffnung_loeschen_ms`).
var loeschen_ms: int = 0

var _szenen: Dictionary = {}


## Liest das Objekt `eroeffnung` aus [param roh]; `null` bei ungültigem JSON, fehlendem Text oder Platzhalter oder einer
## Dauer, die keine positive ganze Zahl ist.
static func aus_text(roh: String) -> EroeffnungWerte:
	var daten: Variant = JSON.parse_string(roh)
	if not (daten is Dictionary) or not ((daten as Dictionary).get("eroeffnung") is Dictionary):
		return null
	var d: Dictionary = daten["eroeffnung"]
	if not (d.get("szenen") is Dictionary) or not _TEXTE.all(func(feld: String) -> bool: return _ist_text(d.get(feld))):
		return null
	for szene: StringName in SZENEN:
		var eintrag: Variant = (d["szenen"] as Dictionary).get(String(szene))
		if not (eintrag is Dictionary) or not _ist_text((eintrag as Dictionary).get("titel")) \
				or not _ist_text((eintrag as Dictionary).get("text")):
			return null
		for platz: String in SZENEN[szene]:
			if not (String(eintrag["titel"]) + String(eintrag["text"])).contains(platz):
				return null
	var w: EroeffnungWerte = EroeffnungWerte.new()
	for feld: String in _DAUERN:
		var wert: Variant = d.get(feld)
		if not (wert is float or wert is int) or float(wert) < 1.0 or float(wert) != floorf(float(wert)):
			return null
		w.set(feld, int(wert))
	for feld: String in _TEXTE:
		w.set(feld, d[feld])
	if not w.plus.contains("{betrag}"):
		return null
	w._szenen = d["szenen"]
	return w


## Titel der Szene [param szene] mit [param werte] an den Platzhaltern.
func titel(szene: StringName, werte: Dictionary) -> String:
	return String(_szenen[String(szene)]["titel"]).format(werte)


## Text der Szene [param szene] mit [param werte] an den Platzhaltern.
func text(szene: StringName, werte: Dictionary) -> String:
	return String(_szenen[String(szene)]["text"]).format(werte)


static func _ist_text(wert: Variant) -> bool:
	return wert is String and (wert as String).strip_edges() != ""
