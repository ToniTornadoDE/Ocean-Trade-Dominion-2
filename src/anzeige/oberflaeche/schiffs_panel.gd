## Schiffs-Panel (Entscheidungs-Oberfläche Story 018; GDD Regel 8, Zeile „Schiffs-Panel“; Schiffe und Reisen, UI
## Requirements „Anzeige aus der Lesesicht“ und „Ablehnungstexte“, AC-56, AC-57; TR-oberflaeche-001). Ebene 2 aus
## „Schiffe dieser Linie“ ([signal LinienPanel.schiff_gewaehlt]) oder der Schiffsliste im Hafen-Panel. Keine Kommandos;
## einziger Knopf ist „Zur Linie“ (nur bei einem Schiff mit Linie).
##
## Das Panel liest über einen injizierten Leser `Callable(snapshot: Snapshot) -> SchiffsPanel.Daten`, der die Felder der
## Lesesicht von Schiffe und Reisen überträgt; es rechnet keine Fachwerte, nur die Stundenrundung `rund_div(…, 3600)`
## der UI Requirements. Wortlaute kommen aus [Texte] (Datei `assets/data/darstellung/schiffs_panel.json`), Farben und
## Größen aus [ErgebniskarteWerte]; alle Zeilen im Knochenweiß des Panels, nie Zinnober (ADR-0007 §1).
##
## Statische Helfer für andere Panels: [method ablehnung_text] löst die Ablehnungsgründe von Schiffe und Reisen zum Satz
## auf (für `Oberflaeche.grund_texte_setzen`) und [method vorschau_text] baut den Vorschau-Satz unter der Wahl im
## Linien-Panel (`LinienPanel.Daten.vorschau_zu`).
## Keine Animation, kein `_process`, kein Ton.
##
## Knotennamen: `Titel`, `Lage`, `Danach`, `Richtung`, `Ziel`, `Ankunft`, `Ladung`, `LadungZurueck`, `ZurLinie`.
## Entfällt eine Zeile, fehlt ihr Knoten.
class_name SchiffsPanel
extends VBoxContainer

## „Zur Linie“ öffnet das Linien-Panel der Linie des Schiffs (GDD Regel 8).
signal zur_linie(linie_id: int)

## Zustand eines Schiffs aus Sicht des Panels (Schiffe und Reisen, Felder `zustand`, `linie`, `ausscheidend`).
enum Zustand {
	## Fährt auf einer Linie.
	FAEHRT,
	## Unzugeteilt, frei auf Reede.
	UNZUGETEILT,
	## Scheidet aus der Linie aus.
	AUSSCHEIDEND,
}

## Keine Ankunft (Schiffe und Reisen `KEINE`): Zeilen Ziel und Ankunft entfallen.
const ANKUNFT_KEINE: int = -1
## Keine Linie (unzugeteilt): „Zur Linie“ entfällt.
const LINIE_KEINE: int = -1
## Sekunden je Stunde (Schiffe und Reisen UI Requirements: Stunden mit `rund_div(…, 3600)`).
const SEKUNDEN_JE_STUNDE: int = 3600
## Richtung `hin` (Lesesicht).
const RICHTUNG_HIN: StringName = &"hin"
## Richtung `zurueck` (Lesesicht).
const RICHTUNG_ZURUECK: StringName = &"zurueck"
## Gründe von Schiffe und Reisen, die „Diese Linie gibt es nicht mehr.“ zeigen.
const GRUENDE_LINIE_WEG: Array[StringName] = [&"linie_unbekannt", &"linie_aufgeloest"]
## Grund mit Zahl freier Schiffe.
const GRUND_ZU_WENIG: StringName = &"zu_wenig_schiffe"
## Gründe mit eigenem Satz gleichen Namens.
const GRUENDE_EIGEN: Array[StringName] = [&"soll_unveraendert", &"flotte_max"]


## Werte eines Bildes aus der Lesesicht von Schiffe und Reisen.
class Daten extends RefCounted:
	## Schiffs-ID.
	var schiff_id: int = 0
	## Name der Klasse (Titel).
	var klasse: String = ""
	## Zustand.
	var zustand: Zustand = Zustand.FAEHRT
	## Linien-ID; [constant LINIE_KEINE] bei unzugeteilt.
	var linie_id: int = LINIE_KEINE
	## Name der Linie.
	var linie: String = ""
	## Hafen der Reede (unzugeteilt; bei ausscheidend der Hafen danach).
	var reede_hafen: String = ""
	## Zielhafen; leer ohne.
	var ziel_hafen: String = ""
	## Restzeit bis zur Ankunft in s; [constant ANKUNFT_KEINE] ohne.
	var t_ankunft_s: int = ANKUNFT_KEINE
	## Geladene TEU.
	var ladung_teu: int = 0
	## Kapazität der Klasse in TEU.
	var kapazitaet_teu: int = 0
	## Überführung (leer, ohne Richtungszeile).
	var ueberfuehrung: bool = false
	## Richtung ([constant RICHTUNG_HIN], [constant RICHTUNG_ZURUECK]) oder leer.
	var richtung: StringName = &""


## Wortlaute und Maße aus `assets/data/darstellung/schiffs_panel.json`.
class Texte extends RefCounted:
	## Pfad der Wertedatei.
	const DATEI: String = "res://assets/data/darstellung/schiffs_panel.json"
	## Pflichtschlüssel unter `texte`.
	const SCHLUESSEL: Array[String] = ["titel", "faehrt", "frei", "ausscheidend", "danach_frei", "ladung_zurueck",
			"ziel", "ankunft", "ankunft_kurz", "ladung", "leer", "hin", "zurueck", "zur_linie",
			"eintrag", "eintrag_ladung", "eintrag_am_kai", "eintrag_wartet_kai", "eintrag_wartet_abfahrt",
			"eintrag_ueberfuehrung", "eintrag_ausscheidend",
			"vorschau_dazu", "vorschau_dazu_kurz", "vorschau_dazu_ohne", "vorschau_weg", "vorschau_dazu_eins",
			"vorschau_dazu_kurz_eins", "vorschau_dazu_ohne_eins", "vorschau_weg_eins", "zu_wenig_schiffe",
			"zu_wenig_schiffe_eins", "soll_unveraendert", "flotte_max", "linie_weg", "geht_nicht"]
	## Texte je Schlüssel.
	var t: Dictionary[String, String] = {}
	## Höhe von „Zur Linie“, dp (Schiffe AC-55: mindestens 44).
	var knopf_h: int = 0

	## Liest die Werte aus JSON; `null` bei fehlendem Schlüssel oder ungültigem Inhalt.
	static func aus_text(roh: String) -> Texte:
		var daten: Variant = JSON.parse_string(roh)
		if not daten is Dictionary:
			return null
		return aus_dict(daten as Dictionary)

	## Liest die Werte aus einem Dictionary mit `texte` und `masse`; `null` bei Fehlern.
	static func aus_dict(d: Dictionary) -> Texte:
		if not d.get("texte") is Dictionary or not d.get("masse") is Dictionary:
			return null
		var w: Texte = Texte.new()
		for s: String in SCHLUESSEL:
			if not d["texte"].get(s) is String:
				return null
			w.t[s] = d["texte"][s]
		var h: Variant = d["masse"].get("knopf_h")
		if not (h is int or h is float) or int(h) <= 0:
			return null
		w.knopf_h = int(h)
		return w

	## Setzt [param werte] in den Text des Schlüssels [param s] ein.
	func f(s: String, werte: Dictionary = {}) -> String:
		return t[s].format(werte)


var _werte: ErgebniskarteWerte
var _texte: Texte
var _leser: Callable
var _snapshot_id: int = -1
var _d: Daten = null


## [param werte]: Farben und Größen; [param texte]: Wortlaute; [param leser]: `Callable(Snapshot) -> Daten` (optional,
## sonst [method zeigen] direkt).
func _init(werte: ErgebniskarteWerte, texte: Texte, leser: Callable = Callable()) -> void:
	_werte = werte
	_texte = texte
	_leser = leser
	name = "SchiffsPanel"
	add_theme_constant_override(&"separation", werte.spalt)


## Liest das Bild [param snapshot] über den Leser und zeigt es; bei unveränderter Snapshot-ID nichts.
func aktualisieren(snapshot: Snapshot) -> void:
	if snapshot == null or snapshot.snapshot_id == _snapshot_id or not _leser.is_valid():
		return
	_snapshot_id = snapshot.snapshot_id
	zeigen(_leser.call(snapshot) as Daten)


## Zeigt Titel, Lesezeilen und „Zur Linie“ aus [param d]. Bestehende Knoten bleiben, damit ein Tipp über mehrere
## Snapshots ankommt.
func zeigen(d: Daten) -> void:
	_d = d
	var ab := KnotenAbgleich.new(self)
	for paar: Array in zeilen(_texte, d):
		_label(ab, paar[0], paar[1])
	if d.linie_id != LINIE_KEINE:
		var linie: int = d.linie_id
		var b: Button = ab.knopf("ZurLinie", func() -> void: zur_linie.emit(linie))
		b.text = _texte.f("zur_linie")
		b.custom_minimum_size = Vector2(_texte.knopf_h, _texte.knopf_h)
		b.add_theme_font_size_override(&"font_size", _werte.groesse_satz)
		b.add_theme_color_override(&"font_color", _werte.schrift)
	ab.fertig()


## Gezeigtes Schiff; null vor dem ersten Bild.
func daten() -> Daten:
	return _d


## Lesezeilen zu [param d] als Paare `[Knotenname, Text]` in Anzeigereihenfolge (Schiffe und Reisen, UI Requirements
## „Anzeige aus der Lesesicht“).
static func zeilen(texte: Texte, d: Daten) -> Array[Array]:
	var z: Array[Array] = [["Titel", texte.f("titel", {"klasse": d.klasse})]]
	match d.zustand:
		Zustand.FAEHRT:
			z.append(["Lage", texte.f("faehrt", {"linie": d.linie})])
		Zustand.UNZUGETEILT:
			z.append(["Lage", texte.f("frei", {"hafen": d.reede_hafen})])
		Zustand.AUSSCHEIDEND:
			z.append(["Lage", texte.f("ausscheidend", {"linie": d.linie})])
			z.append(["Danach", texte.f("danach_frei", {"hafen": d.reede_hafen})])
	var richtung: String = richtung_text(texte, d)
	if not richtung.is_empty():
		z.append(["Richtung", richtung])
	if not d.ziel_hafen.is_empty() and d.t_ankunft_s != ANKUNFT_KEINE:
		z.append(["Ziel", texte.f("ziel", {"hafen": d.ziel_hafen})])
		z.append(["Ankunft", ankunft_text(texte, d.t_ankunft_s)])
	if d.zustand != Zustand.UNZUGETEILT:
		z.append(["Ladung", ladung_text(texte, d)])
	if d.zustand == Zustand.AUSSCHEIDEND and d.ladung_teu > 0:
		z.append(["LadungZurueck", texte.f("ladung_zurueck")])
	return z


## Richtungszeile „hin“ oder „zurück“; leer bei Überführung, unzugeteilt oder ohne Richtung.
static func richtung_text(texte: Texte, d: Daten) -> String:
	if d.ueberfuehrung or d.zustand == Zustand.UNZUGETEILT:
		return ""
	if d.richtung == RICHTUNG_HIN:
		return texte.f("hin")
	if d.richtung == RICHTUNG_ZURUECK:
		return texte.f("zurueck")
	return ""


## „Ankunft in N h“ mit `rund_div(t, 3600)`; unter 3600 s der Satz „unter 1 h“.
static func ankunft_text(texte: Texte, t_s: int) -> String:
	if t_s < SEKUNDEN_JE_STUNDE:
		return texte.f("ankunft_kurz")
	return texte.f("ankunft", {"h": HafenPanel.rund_div(t_s, SEKUNDEN_JE_STUNDE)})


## „180 von 300 TEU“; bei Überführung „leer“.
static func ladung_text(texte: Texte, d: Daten) -> String:
	if d.ueberfuehrung:
		return texte.f("leer")
	return texte.f("ladung", {"teu": d.ladung_teu, "kap": d.kapazitaet_teu})


## Eintrag „Name · Zustand, Ladung ›“ für „Schiffe dieser Linie“ (UX `panels.md`, Schiffs-Eintrag). Ladung ohne
## Kapazität wie im Wireframe, damit der Eintrag auf 320 dp einzeilig bleibt; die Kapazität nennt das Schiffs-Panel.
## [param zustand] ist der Textschlüssel des Zustands; leer heißt in Fahrt, dann steht die Richtung.
static func eintrag_text(texte: Texte, d: Daten, zustand: String = "") -> String:
	var ladung: String = texte.f("leer") if d.ueberfuehrung else texte.f("eintrag_ladung", {"teu": d.ladung_teu})
	return texte.f("eintrag", {"klasse": d.klasse, "ladung": ladung,
			"zustand": richtung_text(texte, d) if zustand.is_empty() else texte.f(zustand)})


## Vorschau-Satz zu `zuteilung_vorschau(linie, soll)`: [param aenderung] Schiffe mehr (> 0) oder weniger (< 0),
## [param ankunft_s] früheste Ankunft am Wendehafen oder [constant ANKUNFT_KEINE]. Leer bei 0 Schiffen. Bei genau
## einem Schiff gilt der Schlüssel mit Endung `_eins` (Einzahl, UX panels.md „Zahlen“).
static func vorschau_text(texte: Texte, aenderung: int, ankunft_s: int) -> String:
	if aenderung < 0:
		return texte.f(_zahl("vorschau_weg", -aenderung), {"n": -aenderung})
	if aenderung == 0:
		return ""
	if ankunft_s == ANKUNFT_KEINE:
		return texte.f(_zahl("vorschau_dazu_ohne", aenderung), {"n": aenderung})
	if ankunft_s < SEKUNDEN_JE_STUNDE:
		return texte.f(_zahl("vorschau_dazu_kurz", aenderung), {"n": aenderung})
	return texte.f(_zahl("vorschau_dazu", aenderung),
			{"n": aenderung, "h": HafenPanel.rund_div(ankunft_s, SEKUNDEN_JE_STUNDE)})


## Schlüssel in Einzahl (`_eins`) bei [param n] gleich 1, sonst [param schluessel].
static func _zahl(schluessel: String, n: int) -> String:
	return schluessel + "_eins" if n == 1 else schluessel


## Satz zu einem Ablehnungsgrund von Schiffe und Reisen (UI Requirements „Ablehnungstexte“); [param freie]: unzugeteilte
## eigene plus ausscheidende dieser Linie (nur für `zu_wenig_schiffe`). Unbekannte Gründe: leer (anderes System).
static func ablehnung_text(texte: Texte, grund: StringName, freie: int = 0) -> String:
	if grund == GRUND_ZU_WENIG:
		return texte.f("zu_wenig_schiffe_eins") if freie == 1 else texte.f("zu_wenig_schiffe", {"n": freie})
	if grund in GRUENDE_EIGEN:
		return texte.f(String(grund))
	if grund in GRUENDE_LINIE_WEG:
		return texte.f("linie_weg")
	if grund in SchiffsPanel.gruende_unerreichbar():
		return texte.f("geht_nicht")
	return ""


## Im Normalbetrieb unerreichbare Gründe („Das geht gerade nicht.“); im Test per Hook ausgelöst (AC-56).
static func gruende_unerreichbar() -> Array[StringName]:
	return [&"hafen_unbekannt", &"klasse_unbekannt", &"nicht_besitzer", &"soll_ungueltig"]


func _label(ab: KnotenAbgleich, knoten: String, text: String) -> void:
	var l: Label = ab.label(knoten)
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override(&"font_size", _werte.groesse_satz)
	l.add_theme_color_override(&"font_color", _werte.schrift)
