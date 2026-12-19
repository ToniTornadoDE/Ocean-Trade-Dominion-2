## Darstellungswerte der Spielstand-Meldungen jenseits der Bänder (Spielstand-Story 038; UX-Spec `spielstand.md`):
## Grund-Zeilen des Menüs, Sperre über der Karte, Sheet „Speichern nicht möglich“, gesperrte Einträge. Liest
## `assets/data/darstellung/spielstand_meldungen.json`. Die Texte der Bänder stehen in `hinweisband.json`
## ([HinweisbandWerte]). Fehlt ein Feld oder ist es ungültig, bleibt [method aus_text] bei `null`; es gibt keinen
## stillen Ersatzwert.
##
## Schema: `grund_texte` (Objekt mit `nicht_gesichert`, `speicher_voll`, `speichern_nicht_moeglich`,
## `ohne_speicher`, `datei_beschaedigt`, `bitte_aktualisieren`, `schon_geladen`), `sperren` (Objekt mit
## `sichern_haengt` und `woanders_geoeffnet` als Objekt `titel`, `text`), `sperre_aktionen`
## (`exportieren`, `neu_laden`), `eintraege_fehlen` (`titel`, `text`, `knopf`), `vergleich` (Texte des Import-Vergleichs,
## siehe `_VERGLEICH`), `sheet` (`titel`, `text`, `knopf`), `eintraege` (`exportieren`, `importieren`,
## `neue_welt`, `import_link`), alle nicht leer; Farben als Hex: `schrift`, `grund`, `kante`, `scrim`,
## `hintergrund`; ganze Zahlen in dp: `titel_groesse` und `text_groesse` (größer 0), `knopf_hoehe`, `rand`, `radius`;
## `gesperrt_deckkraft` zwischen 0 und 1.
class_name SpielstandMeldungenWerte
extends RefCounted

const _GRUND_KENNUNGEN: Array[String] = ["nicht_gesichert", "speicher_voll", "speichern_nicht_moeglich",
		"ohne_speicher", "datei_beschaedigt", "bitte_aktualisieren", "schon_geladen"]
const _SPERREN: Array[String] = ["sichern_haengt", "woanders_geoeffnet"]
const _VERGLEICH: Array[String] = ["diese_welt", "import", "aelter", "unbekannt", "zuerst_exportieren",
		"streifen_frage", "streifen_folge", "streifen_unumkehrbar", "abbrechen", "ersetzen", "einheit_tag", "einheit_tage",
		"einheit_stunden", "import_titel", "import_hinweis", "import_datei", "import_text", "trenner", "pfeil"]
const _AKTIONEN: Array[String] = ["exportieren", "neu_laden"]
const _EINTRAEGE: Array[String] = ["exportieren", "importieren", "neue_welt", "import_link"]

var sheet_titel: String = ""
var sheet_text: String = ""
var sheet_knopf: String = ""
var eintraege_fehlen_titel: String = ""
var eintraege_fehlen_text: String = ""
var eintraege_fehlen_knopf: String = ""
var schrift: Color = Color.WHITE
var grund: Color = Color.BLACK
var kante: Color = Color.BLACK
var scrim: Color = Color.BLACK
var hintergrund: Color = Color.BLACK
var titel_groesse: int = 0
var text_groesse: int = 0
var knopf_hoehe: int = 0
var rand: int = 0
var radius: int = 0
## Deckkraft eines gesperrten Eintrags (UX: 40 %).
var gesperrt_deckkraft: float = 1.0

var _grund_texte: Dictionary = {}
var _sperren: Dictionary = {}
var _aktionen: Dictionary = {}
var _eintraege: Dictionary = {}
var _vergleich: Dictionary = {}


## Grund-Zeile des Menüs zu dieser Kennung; leer, wenn unbekannt.
func grund_text(kennung: StringName) -> String:
	return str(_grund_texte.get(String(kennung), ""))


## Titel der Sperre über der Karte; leer, wenn unbekannt.
func sperre_titel(kennung: StringName) -> String:
	return str((_sperren.get(String(kennung), {}) as Dictionary).get("titel", ""))


## Satz der Sperre über der Karte; leer, wenn unbekannt.
func sperre_text(kennung: StringName) -> String:
	return str((_sperren.get(String(kennung), {}) as Dictionary).get("text", ""))


## Beschriftung einer Aktion der Sperre; leer, wenn unbekannt.
func aktion_text(kennung: StringName) -> String:
	return str(_aktionen.get(String(kennung), ""))


## Beschriftung eines Menü-Eintrags; leer, wenn unbekannt.
func eintrag_text(kennung: StringName) -> String:
	return str(_eintraege.get(String(kennung), ""))


## Text des Import-Vergleichs zu dieser Kennung; leer, wenn unbekannt.
func vergleich_text(kennung: StringName) -> String:
	return str(_vergleich.get(String(kennung), ""))


## Spielzeit als „3 Tage 4 h“ oder „1 Tag 2 h“ (ganze Tage, ganze Stunden, abgerundet); negative Werte zählen als 0.
func spielzeit_text(sekunden: int) -> String:
	var s: int = maxi(sekunden, 0)
	var tage: int = s / 86400
	return "%d %s %d %s" % [tage, vergleich_text(&"einheit_tag" if tage == 1 else &"einheit_tage"),
			(s % 86400) / 3600, vergleich_text(&"einheit_stunden")]


## Liest [param roh]; `null` bei leerem Text, ungültigem JSON, fehlendem, leerem oder falsch getyptem Feld.
static func aus_text(roh: String) -> SpielstandMeldungenWerte:
	var daten: Variant = JSON.parse_string(roh)
	if not (daten is Dictionary):
		return null
	var d: Dictionary = daten
	var grund_texte: Dictionary = _texte(d, "grund_texte", _GRUND_KENNUNGEN)
	var aktionen: Dictionary = _texte(d, "sperre_aktionen", _AKTIONEN)
	var eintraege: Dictionary = _texte(d, "eintraege", _EINTRAEGE)
	var sheet: Dictionary = _texte(d, "sheet", ["titel", "text", "knopf"])
	var fehlen: Dictionary = _texte(d, "eintraege_fehlen", ["titel", "text", "knopf"])
	var vergleich: Dictionary = _texte(d, "vergleich", _VERGLEICH)
	if grund_texte.is_empty() or aktionen.is_empty() or eintraege.is_empty() or sheet.is_empty() \
			or fehlen.is_empty() or vergleich.is_empty():
		return null
	var sperren: Dictionary = {}
	if not (d.get("sperren") is Dictionary):
		return null
	for kennung: String in _SPERREN:
		var eintrag: Variant = (d["sperren"] as Dictionary).get(kennung)
		if not (eintrag is Dictionary):
			return null
		var paar: Dictionary = _texte({"x": eintrag}, "x", ["titel", "text"])
		if paar.is_empty():
			return null
		sperren[kennung] = paar
	for feld: String in ["schrift", "grund", "kante", "scrim", "hintergrund"]:
		if not (d.get(feld) is String) or not Color.html_is_valid(d[feld]):
			return null
	for feld: String in ["titel_groesse", "text_groesse", "knopf_hoehe", "rand", "radius"]:
		var wert: Variant = d.get(feld)
		if not (wert is float or wert is int) or float(wert) < 0.0 or not is_equal_approx(float(wert), roundf(float(wert))):
			return null
	if int(d["titel_groesse"]) <= 0 or int(d["text_groesse"]) <= 0:
		return null
	var deckkraft: Variant = d.get("gesperrt_deckkraft")
	if not (deckkraft is float or deckkraft is int) or float(deckkraft) < 0.0 or float(deckkraft) > 1.0:
		return null
	var w: SpielstandMeldungenWerte = SpielstandMeldungenWerte.new()
	w._grund_texte = grund_texte
	w._sperren = sperren
	w._aktionen = aktionen
	w._eintraege = eintraege
	w._vergleich = vergleich
	w.eintraege_fehlen_titel = fehlen["titel"]
	w.eintraege_fehlen_text = fehlen["text"]
	w.eintraege_fehlen_knopf = fehlen["knopf"]
	w.sheet_titel = sheet["titel"]
	w.sheet_text = sheet["text"]
	w.sheet_knopf = sheet["knopf"]
	w.schrift = Color.html(d["schrift"])
	w.grund = Color.html(d["grund"])
	w.kante = Color.html(d["kante"])
	w.scrim = Color.html(d["scrim"])
	w.hintergrund = Color.html(d["hintergrund"])
	w.titel_groesse = int(d["titel_groesse"])
	w.text_groesse = int(d["text_groesse"])
	w.knopf_hoehe = int(d["knopf_hoehe"])
	w.rand = int(d["rand"])
	w.radius = int(d["radius"])
	w.gesperrt_deckkraft = float(deckkraft)
	return w


## Das Objekt unter [param feld] mit allen [param schluessel] als nicht leere Texte; sonst ein leeres Objekt.
static func _texte(d: Dictionary, feld: String, schluessel: Array) -> Dictionary:
	var objekt: Variant = d.get(feld)
	if not (objekt is Dictionary):
		return {}
	var aus: Dictionary = {}
	for k: String in schluessel:
		var t: Variant = (objekt as Dictionary).get(k)
		if not (t is String) or (t as String) == "":
			return {}
		aus[k] = t
	return aus
