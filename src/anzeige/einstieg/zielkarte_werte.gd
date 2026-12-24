## Texte und Maße von Zielkarte und Zielzeile (einstieg/026; GDD Einstieg Regel 16; UX-Spec `einstieg.md`, „Texte der Ziele“,
## Layout Zones; Muster L8 bis L11). Sie stehen im Objekt `ziele` der Datei [constant EinstiegTexte.DATEI]; diese Klasse prüft
## sie und setzt eine [EinstiegZiele.Wahl] in den fertigen [Inhalt] um. Grund, Schrift, Knöpfe und Ränder kommen aus
## [TextkarteWerte]. Fehlt ein Feld, bleibt [method aus_text] bei `null`; es gibt keinen stillen Ersatz.
class_name ZielkarteWerte
extends RefCounted

## Knöpfe, die die Karte zur Zielzeile einklappen.
const SPAETER: StringName = &"spaeter"
const ZUR_KARTE: StringName = &"zur_karte"
## Knöpfe, die der Aufrufer ausführt.
const TAKT_AENDERN: StringName = &"takt_aendern"
const INVESTIEREN: StringName = &"investieren"
const SCHIFF_ZUTEILEN: StringName = &"schiff_zuteilen"
const ANSEHEN: StringName = &"ansehen"
const WEITER: StringName = &"weiter"
const AKTIONEN: Array[StringName] = [SPAETER, ZUR_KARTE, TAKT_AENDERN, INVESTIEREN, SCHIFF_ZUTEILEN, ANSEHEN, WEITER]
## Je Text die Platzhalter, die Titel und Text zusammen enthalten müssen.
const TEXTE: Dictionary = {
	EinstiegZiele.TEXT_TAKT_WARTET: ["hafen", "stunden", "takt_neu", "takt_alt"],
	EinstiegZiele.TEXT_TAKT_ABFAHRT: ["hafen", "abfahrt", "takt_neu", "takt_alt"],
	EinstiegZiele.TEXT_TAKT_OHNE_ZEIT: ["takt_neu", "takt_alt"],
	EinstiegZiele.TEXT_TAKT_KEINE_LINIE: ["preis_linie"],
	EinstiegZiele.TEXT_TAKT_OHNE_SCHIFF: [],
	EinstiegZiele.TEXT_TAKT_ERFUELLT_DOPPELT: ["takt_neu"],
	EinstiegZiele.TEXT_TAKT_ERFUELLT: ["takt_neu"],
	EinstiegZiele.TEXT_TAKT_ERFUELLT_BEDARF: ["takt_neu", "bedarf", "schiffe"],
	EinstiegZiele.TEXT_BRENNPUNKT_RUHIG: ["teu_je_punkt"],
	EinstiegZiele.TEXT_BRENNPUNKT_ANSEHEN: [],
	EinstiegZiele.TEXT_FERN_SPAREN: ["hafen", "fernhafen", "summe"],
	EinstiegZiele.TEXT_FERN_REGION: ["hafen", "fernhafen", "summe", "preis_region"],
	EinstiegZiele.TEXT_FERN_LINIE_UND_SCHIFF: ["region", "preis_linie", "preis_schiff"],
	EinstiegZiele.TEXT_FERN_LINIE: ["region", "preis_linie"],
	EinstiegZiele.TEXT_FERN_SCHIFF: ["preis_schiff"],
	EinstiegZiele.TEXT_FERN_ZUTEILEN: [],
	EinstiegZiele.TEXT_ALLE_ERFUELLT: [],
	EinstiegZiele.TEXT_OHNE_SPEICHER: [],
}
const _MASSE: Array[String] = ["zeile_druck_deckkraft", "titel_luft", "segment_h", "segment_abstand", "segment_luft", "strich",
	"lesezeile_oben", "lesezeile_h", "balken_oben", "zeile_h", "zeile_luft", "wechsel_ms"]
const _SATZENDE: String = ". "

## Lesezeile über dem Balken, ohne und mit offenem Erlös.
var lesezeile: String = ""
var lesezeile_offen: String = ""
## Zeichen am rechten Rand der Zielzeile.
var zeile_pfeil: String = ""
## Fläche der Zielzeile, solange der Finger liegt.
var zeile_druck: Color = Color.WHITE
var zeile_druck_deckkraft: float = 0.0
## Luft zwischen Titel und Segmenten in dp.
var titel_luft: float = 0.0
## Höhe von Segmenten und Balken, Abstand der Segmente, Luft darunter und Umrissstärke in dp.
var segment_h: float = 0.0
var segment_abstand: float = 0.0
var segment_luft: float = 0.0
var strich: float = 0.0
## Luft über der Lesezeile, ihre Zeilenhöhe und Luft über dem Balken in dp.
var lesezeile_oben: float = 0.0
var lesezeile_h: float = 0.0
var balken_oben: float = 0.0
## Höhe der Zielzeile und Luft zwischen Kurzname, Stand und Pfeil in dp.
var zeile_h: float = 0.0
var zeile_luft: float = 0.0
## Dauer des Erscheinens und des Wechsels zwischen Karte und Zeile in Millisekunden.
var wechsel_ms: float = 0.0

var _texte: Dictionary = {}
var _knoepfe: Dictionary = {}


## Übersetzt Kennungen und Zeiten der Auswahl in Anzeigetext.
class Namen extends RefCounted:
	## `func(hafen: int) -> String`.
	var hafen: Callable
	## `func(region: int) -> String`.
	var region: Callable
	## `func(zeit_s: int) -> String`: Tag und Uhrzeit der Ortszeit, etwa „Do 22:37“.
	var zeit: Callable
	## `func(roh: int) -> String`: Anzeigebetrag, etwa „152 000“.
	var betrag: Callable


## Fertiger Inhalt beider Formen.
class Inhalt extends RefCounted:
	var titel: String = ""
	var text: String = ""
	## Aktionen aus [constant AKTIONEN], leer ohne Knopf, und ihre Aufschriften.
	var links: StringName = &""
	var rechts: StringName = &""
	var links_text: String = ""
	var rechts_text: String = ""
	## Gefüllte und offene Segmente; leer ohne Segmente.
	var segmente: Array[bool] = []
	## Füllung des Balkens in Promille, [constant EinstiegZiele.KEIN_WERT] ohne Balken.
	var fortschritt_pm: int = EinstiegZiele.KEIN_WERT
	var lesezeile: String = ""
	## Linker Teil der Zielzeile; leer, wenn dieser Text keine Zielzeile hat (Erfüllt-Text, Schlusstext).
	var zeile: String = ""
	var stand: String = ""


## Liest das Objekt `ziele` aus [param roh]; `null` bei ungültigem JSON, fehlendem Text, Platzhalter oder Knopf, unbekannter
## Aktion, ungültiger Farbe oder einem Maß, das keine positive Zahl ist.
static func aus_text(roh: String) -> ZielkarteWerte:
	var daten: Variant = JSON.parse_string(roh)
	if not (daten is Dictionary) or not ((daten as Dictionary).get("ziele") is Dictionary):
		return null
	var d: Dictionary = daten["ziele"]
	if not (d.get("texte") is Dictionary) or not (d.get("knoepfe") is Dictionary):
		return null
	var w: ZielkarteWerte = ZielkarteWerte.new()
	for aktion: StringName in AKTIONEN:
		if not _ist_text((d["knoepfe"] as Dictionary).get(String(aktion))):
			return null
	for schluessel: StringName in TEXTE:
		if not _eintrag_gueltig((d["texte"] as Dictionary).get(String(schluessel)), TEXTE[schluessel]):
			return null
	for feld: String in ["lesezeile", "lesezeile_offen", "zeile_pfeil"]:
		if not _ist_text(d.get(feld)):
			return null
		w.set(feld, d[feld])
	if not _nennt(w.lesezeile, ["gespart", "summe"]) or not _nennt(w.lesezeile_offen, ["gespart", "summe", "offen"]):
		return null
	if not (d.get("zeile_druck") is String) or not Color.html_is_valid(d["zeile_druck"]):
		return null
	w.zeile_druck = Color.html(d["zeile_druck"])
	for feld: String in _MASSE:
		var wert: Variant = d.get(feld)
		if not (wert is float or wert is int) or float(wert) <= 0.0:
			return null
		w.set(feld, float(wert))
	w._texte = d["texte"]
	w._knoepfe = d["knoepfe"]
	return w


## Setzt [param wahl] in Text um. Fehlt der Auswahl ein Wert, entfällt der Satz, der ihn nennt (Muster L8); „Investieren“
## entfällt, solange die Kasse den nächsten Kauf nicht deckt.
func inhalt(wahl: EinstiegZiele.Wahl, namen: Namen) -> Inhalt:
	var e: Dictionary = _texte[String(wahl.text)]
	var platz: Dictionary = _platzhalter(wahl, namen)
	var i: Inhalt = Inhalt.new()
	i.titel = String(e["titel"]).format(platz)
	i.text = _saetze(String(e["text"]), platz)
	i.links = StringName(e["links"])
	i.rechts = StringName(e["rechts"])
	if i.rechts == INVESTIEREN and not wahl.kauf_gedeckt:
		i.rechts = &""
	i.links_text = String(_knoepfe.get(String(i.links), ""))
	i.rechts_text = String(_knoepfe.get(String(i.rechts), ""))
	i.segmente = wahl.segmente.duplicate()
	i.fortschritt_pm = wahl.fortschritt_pm
	if i.fortschritt_pm != EinstiegZiele.KEIN_WERT:
		i.lesezeile = (lesezeile_offen if wahl.offen > 0 else lesezeile).format(platz)
	i.zeile = e["zeile"]
	i.stand = _saetze(String(e["stand"]), platz)
	return i


# Nur Werte, die die Auswahl liefert.
static func _platzhalter(w: EinstiegZiele.Wahl, namen: Namen) -> Dictionary:
	var aus: Dictionary = {}
	var zahlen: Dictionary = {"stunden": w.stunden, "takt_alt": w.takt_alt_h, "takt_neu": w.takt_neu_h, "bedarf": w.bedarf,
			"schiffe": w.schiffe, "teu_je_punkt": w.teu_je_punkt}
	for feld: String in zahlen:
		if zahlen[feld] != EinstiegZiele.KEIN_WERT:
			aus[feld] = zahlen[feld]
	var betraege: Dictionary = {"preis_region": w.preis_region, "preis_linie": w.preis_linie, "preis_schiff": w.preis_schiff,
			"summe": w.summe, "gespart": w.gespart, "offen": w.offen}
	for feld: String in betraege:
		if betraege[feld] != EinstiegZiele.KEIN_WERT:
			aus[feld] = namen.betrag.call(betraege[feld])
	if w.hafen != EinstiegZiele.KEIN_WERT:
		aus["hafen"] = namen.hafen.call(w.hafen)
	if w.fernhafen != EinstiegZiele.KEIN_WERT:
		aus["fernhafen"] = namen.hafen.call(w.fernhafen)
	if w.region != EinstiegZiele.KEIN_WERT:
		aus["region"] = namen.region.call(w.region)
	if w.abfahrt_s != EinstiegZiele.KEIN_WERT:
		aus["abfahrt"] = namen.zeit.call(w.abfahrt_s)
	if w.fortschritt_pm != EinstiegZiele.KEIN_WERT:
		# Abgerundet: 100 % steht erst da, wenn alles bezahlt ist.
		aus["prozent"] = w.fortschritt_pm / 10
	return aus


# Setzt [param platz] ein und lässt Sätze mit fehlendem Wert weg.
static func _saetze(vorlage: String, platz: Dictionary) -> String:
	var saetze: PackedStringArray = PackedStringArray()
	for satz: String in vorlage.trim_suffix(".").split(_SATZENDE):
		var fertig: String = satz.format(platz)
		if not fertig.contains("{"):
			saetze.append(fertig)
	if saetze.is_empty():
		return ""
	return _SATZENDE.join(saetze) + ("." if vorlage.ends_with(".") else "")


static func _eintrag_gueltig(eintrag: Variant, plaetze: Array) -> bool:
	if not (eintrag is Dictionary):
		return false
	var e: Dictionary = eintrag
	for feld: String in ["links", "rechts", "zeile", "stand"]:
		if not (e.get(feld) is String):
			return false
	for feld: String in ["links", "rechts"]:
		if e[feld] != "" and not AKTIONEN.has(StringName(e[feld])):
			return false
	return _ist_text(e.get("titel")) and _ist_text(e.get("text")) and _nennt(e["titel"] + e["text"], plaetze)


static func _nennt(text: String, plaetze: Array) -> bool:
	return plaetze.all(func(platz: String) -> bool: return text.contains("{%s}" % platz))


static func _ist_text(wert: Variant) -> bool:
	return wert is String and (wert as String).strip_edges() != ""
