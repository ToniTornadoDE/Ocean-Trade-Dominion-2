## Darstellungswerte des Logstreifens, der Warte-Pille und der Aufholen-Decke (Zeitraffer-Story 011; GDD
## `zeitraffer-rueckkehr-logbuch.md`, Regeln 5 bis 7, Visual/Audio Requirements; UX-Spec `design/ux/zeitraffer.md`,
## Layout Zones, States & Variants, Transitions). Liest `assets/data/darstellung/zeitraffer_bild.json`.
##
## Fehlt ein Feld oder ist es ungültig, bleibt [method aus_text] bei `null`; es gibt keinen stillen Ersatzwert.
## Schema: Farben als Hex (`knochenweiss`, `petrol`, `petrol_tief`); ganze Zahlen in dp bzw. ms (siehe die Felder);
## Prozente 0 bis 100; `wochentage` genau 7 Texte ab Montag; `texte` mit allen Schlüsseln aus [constant SCHLUESSEL].
## Die Texte sind vorläufig, bis es eine Texttabelle gibt. Die Streifenbreite ist [constant ZeitrafferRegeln.STREIFEN_B]
## und steht nicht in dieser Datei; jede x-Lage im Streifen muss kleiner als sie sein.
class_name ZeitrafferBildWerte
extends RefCounted

## Pfad der Werte-Datei.
const PFAD: String = "res://assets/data/darstellung/zeitraffer_bild.json"
## Textschlüssel der Uhrzeit des Läufers und der Pille („{tag} {hh}:{mm}“).
const TEXT_ZEIT: StringName = &"zr.zeit"
## Textschlüssel der Warte-Pille.
const TEXT_NETZ_HOLT_AUF: StringName = &"zr.netz_holt_auf"
## Textschlüssel der Aufholen-Pille („{gerechnet}“, „{ziel}“).
const TEXT_AUFHOLEN: StringName = &"zr.aufholen_pille"
## Alle Pflichtschlüssel unter `texte`.
const SCHLUESSEL: Array[StringName] = [StreifenGeometrie.SCHLUESSEL_MIN, StreifenGeometrie.SCHLUESSEL_H,
		StreifenGeometrie.SCHLUESSEL_TAGE, StreifenGeometrie.SCHLUESSEL_T, TEXT_ZEIT, TEXT_NETZ_HOLT_AUF, TEXT_AUFHOLEN]

## Streifen, Zunge, Pillen (Knochenweiß `#ECE4D4`).
var knochenweiss: Color = Color.WHITE
## Zeichen, Läufer, Schrift auf Knochenweiß, Lauf-Tönung (Petrol `#0C3440`).
var petrol: Color = Color.BLACK
## Lochung, Warte-Tönung, Decke (Petrol-Tief `#082C38`).
var petrol_tief: Color = Color.BLACK
## Linke Kante der Gesamtzeit in dp.
var gesamt_x: int = 0
## Oberkante der Gesamtzeit in dp.
var gesamt_y: int = 0
## Schriftgröße der Gesamtzeit in dp (fett).
var gesamt_groesse: int = 0
## Mitte der Lochung in x in dp.
var lochung_x: int = 0
## Durchmesser eines Lochs in dp.
var lochung_d: int = 0
## Mitte des ersten Lochs in y in dp.
var lochung_y0: int = 0
## Abstand der Löcher in dp.
var lochung_abstand: int = 0
## Länge eines Zeitstrichs ab x 0 in dp.
var strich_kurz: int = 0
## Länge des Strichs um 00:00 ab x 0 in dp.
var strich_lang: int = 0
## Stärke der Zeitstriche in dp.
var strich_dicke: int = 0
## Mitte der ersten Punktreihe in x in dp.
var punkt_x_a: int = 0
## Mitte der zweiten, versetzten Punktreihe in x in dp.
var punkt_x_b: int = 0
## Durchmesser eines Ankunftspunkts in dp.
var punkt_d: int = 0
## Linke Kante der Klammer-Spur 0 in dp.
var klammer_x0: int = 0
## Linke Kante der Klammer-Spur 1 in dp.
var klammer_x1: int = 0
## Stärke der Klammer in dp.
var klammer_dicke: int = 0
## Länge des Fußes an Beginn und Ende der Klammer in dp.
var klammer_fuss: int = 0
## Breite der Stichtags-Marke ab x 0 in dp.
var marke_breite: int = 0
## Höhe der Stichtags-Marke in dp.
var marke_hoehe: int = 0
## Stärke der Läufer-Linie in dp.
var laeufer_dicke: int = 0
## Kantenlänge der Zunge rechts am Streifen in dp.
var zunge: int = 0
## Höhe des Läufer-Etiketts in dp.
var etikett_hoehe: int = 0
## Waagrechter Innenrand des Etiketts in dp.
var etikett_innen: int = 0
## Schriftgröße des Etiketts in dp (fett).
var etikett_groesse: int = 0
## Höhe der Warte- und der Aufholen-Pille in dp.
var pille_hoehe: int = 0
## Waagrechter Innenrand der Pillen in dp.
var pille_innen: int = 0
## Schriftgröße der Pillen in dp (fett).
var pille_groesse: int = 0
## Abstand der Warte-Pille über `safe_u` in dp.
var pille_abstand_unten: int = 0
## Unterer sicherer Rand in dp (Referenz 34).
var safe_u: int = 0
## Deckkraft der Petrol-Tönung über dem gelaufenen Teil in Prozent.
var lauf_toenung_pct: int = 0
## Deckkraft der Petrol-Tief-Tönung unter dem stehenden Läufer in Prozent.
var warte_toenung_pct: int = 0
## Deckkraft der Aufholen-Decke in Prozent.
var decke_pct: int = 0
## Einblenddauer der Warte-Pille in ms (0 bei reduzierter Bewegung).
var pille_ein_ms: int = 0
## Einblenddauer der Aufholen-Decke in ms (0 bei reduzierter Bewegung).
var decke_ein_ms: int = 0
## Wochentage ab Montag (Weltzeit 0 ist Montag 00:00).
var wochentage: PackedStringArray = PackedStringArray()
## Vorläufige Texte je Schlüssel.
var texte: Dictionary = {}

const _FARBEN: Array[String] = ["knochenweiss", "petrol", "petrol_tief"]
const _GANZ_AB_NULL: Array[String] = ["gesamt_x", "gesamt_y", "lochung_x", "lochung_y0", "punkt_x_a", "punkt_x_b",
		"klammer_x0", "klammer_x1", "etikett_innen", "pille_innen", "pille_abstand_unten", "safe_u", "pille_ein_ms",
		"decke_ein_ms"]
const _GANZ_POSITIV: Array[String] = ["gesamt_groesse", "lochung_d", "lochung_abstand", "strich_kurz", "strich_lang",
		"strich_dicke", "punkt_d", "klammer_dicke", "klammer_fuss", "marke_breite", "marke_hoehe", "laeufer_dicke", "zunge",
		"etikett_hoehe", "etikett_groesse", "pille_hoehe", "pille_groesse"]
const _PROZENT: Array[String] = ["lauf_toenung_pct", "warte_toenung_pct", "decke_pct"]
const _IM_STREIFEN: Array[String] = ["gesamt_x", "lochung_x", "strich_kurz", "strich_lang", "punkt_x_a", "punkt_x_b",
		"klammer_x0", "klammer_x1", "marke_breite"]


## Liest die Werte-Datei unter [param pfad]; `null`, wenn sie fehlt oder ungültig ist.
static func laden(pfad: String = PFAD) -> ZeitrafferBildWerte:
	if not FileAccess.file_exists(pfad):
		return null
	return aus_text(FileAccess.get_file_as_string(pfad))


## Liest [param roh]; `null` bei ungültigem JSON, fehlendem oder falsch getyptem Feld, Wert außerhalb des Bereichs
## oder einer x-Lage, die nicht im Streifen liegt.
static func aus_text(roh: String) -> ZeitrafferBildWerte:
	var daten: Variant = JSON.parse_string(roh)
	if not (daten is Dictionary):
		return null
	var d: Dictionary = daten
	var w: ZeitrafferBildWerte = ZeitrafferBildWerte.new()
	for feld: String in _FARBEN:
		if not (d.get(feld) is String) or not Color.html_is_valid(d[feld]):
			return null
		w.set(feld, Color.html(d[feld]))
	for feld: String in _GANZ_AB_NULL + _GANZ_POSITIV + _PROZENT:
		var wert: Variant = d.get(feld)
		if not (wert is float or wert is int) or not is_equal_approx(float(wert), roundf(float(wert))):
			return null
		var ganz: int = int(roundf(float(wert)))
		if ganz < 0 or (ganz == 0 and _GANZ_POSITIV.has(feld)) or (ganz > 100 and _PROZENT.has(feld)):
			return null
		w.set(feld, ganz)
	for feld: String in _IM_STREIFEN:
		if int(w.get(feld)) >= ZeitrafferRegeln.STREIFEN_B:
			return null
	if w.lochung_x + w.lochung_d / 2 > ZeitrafferRegeln.STREIFEN_B:
		return null
	var tage: Variant = d.get("wochentage")
	if not (tage is Array) or (tage as Array).size() != 7:
		return null
	for tag: Variant in tage:
		if not (tag is String) or (tag as String).is_empty():
			return null
		w.wochentage.append(tag)
	var t: Variant = d.get("texte")
	if not (t is Dictionary):
		return null
	for schluessel: StringName in SCHLUESSEL:
		var text: Variant = (t as Dictionary).get(String(schluessel))
		if not (text is String) or (text as String).is_empty():
			return null
		w.texte[schluessel] = text
	return w


## Text zum [param schluessel]; leer, wenn er fehlt.
func text(schluessel: StringName) -> String:
	return texte.get(schluessel, "")


## Wochentag und Uhrzeit der Weltzeit [param t_s] (s), z. B. „Di 06:40“. Weltzeit 0 ist Montag 00:00.
func zeit_text(t_s: int) -> String:
	var f: Fehlerzaehler = Fehlerzaehler.new()
	var tag: int = Festkomma.ab_div(t_s, StreifenGeometrie.TAG_S, f)
	var rest: int = t_s - tag * StreifenGeometrie.TAG_S
	var hh: int = rest / StreifenGeometrie.STUNDE_S
	var mm: int = (rest - hh * StreifenGeometrie.STUNDE_S) / StreifenGeometrie.MINUTE_S
	return text(TEXT_ZEIT).replace("{tag}", wochentage[posmod(tag, 7)]).replace("{hh}", "%02d" % hh) \
			.replace("{mm}", "%02d" % mm)
