## Anschluss der Entscheidungs-Oberfläche an den Host (EO Story 023, Implementation Notes; ADR-0007 §2, ADR-0009 §5,
## ADR-0013 Entscheidung 4 Nachtrag 2026-12-21).
##
## Der Host liest beim echten Spielstart die Wertedateien der Oberfläche ([method dateien_lesen]), prüft sie vor dem
## Ladebildschirm ([method aus_roh]; ungültig ist ein Startfehler wie bei der Karte) und hängt die Oberfläche direkt über
## der Karte ein. Eingerichtet wird sie nach dem Ladebildschirm ([method einrichten]), weil erst dann die
## [SpeicherUmgebung] für die [SpielstandLesesicht] steht. Je Sitzung entsteht genau eine [GeraeteEinstellungen]; ihr
## Wert „Bewegung reduzieren“ geht beim Start und bei jeder Änderung an die Karte.
class_name HostOberflaeche
extends RefCounted

## Szene der Entscheidungs-Oberfläche.
const SZENE: PackedScene = preload("res://src/anzeige/oberflaeche/oberflaeche.tscn")
## Maße der Oberfläche ([OberflaecheMasse]).
const PFAD_MASSE: String = "res://assets/data/darstellung/oberflaeche.json"
## Werte der Kommandowege ([KommandoWeg.Werte]).
const PFAD_KOMMANDO_WEG: String = "res://assets/data/darstellung/kommando_weg.json"
## Werte des Hinweisbands ([HinweisbandWerte]).
const PFAD_HINWEISBAND: String = "res://assets/data/darstellung/hinweisband.json"
## Werte des Menüs Spielstand ([SpielstandMeldungenWerte]).
const PFAD_MELDUNGEN: String = "res://assets/data/darstellung/spielstand_meldungen.json"
## Werte des Darstellung-Sheets ([DarstellungSheet.Werte]); der Host braucht daraus `textgroesse_stufen`.
const PFAD_DARSTELLUNG: String = "res://assets/data/darstellung/darstellung.json"
## Alle Dateien in der Reihenfolge der Prüfung.
const PFADE: Array[String] = [PFAD_MASSE, PFAD_KOMMANDO_WEG, PFAD_HINWEISBAND, PFAD_MELDUNGEN, PFAD_DARSTELLUNG]

## Pfad der ersten ungültigen Datei; leer, wenn alle gültig sind.
var fehler_pfad: String = ""
## Die eingehängte Oberfläche; `null` vor [method anhaengen].
var oberflaeche: Oberflaeche = null
## Die Geräte-Einstellungen der Sitzung; `null` vor [method einrichten].
var geraete: GeraeteEinstellungen = null
## Wahr, sobald [method einrichten] gelaufen ist.
var eingerichtet: bool = false

var _masse: OberflaecheMasse = null
var _weg_werte: KommandoWeg.Werte = null
var _band_werte: HinweisbandWerte = null
var _meldungen_werte: SpielstandMeldungenWerte = null
var _darstellung_werte: DarstellungSheet.Werte = null


## Liest die Texte aller Wertedateien der Oberfläche, Schlüssel ist der Pfad. Eine fehlende Datei liefert `""`.
static func dateien_lesen() -> Dictionary:
	var roh: Dictionary = {}
	for pfad: String in PFADE:
		roh[pfad] = FileAccess.get_file_as_string(pfad) if FileAccess.file_exists(pfad) else ""
	return roh


## Baut die Werte aus [param roh] (Ergebnis von [method dateien_lesen]). Ist eine Datei ungültig, steht ihr Pfad in
## [member fehler_pfad] und die Oberfläche wird nicht gebaut.
static func aus_roh(roh: Dictionary) -> HostOberflaeche:
	var a: HostOberflaeche = HostOberflaeche.new()
	a._masse = OberflaecheMasse.aus_text(String(roh.get(PFAD_MASSE, "")))
	a._weg_werte = KommandoWeg.Werte.aus_text(String(roh.get(PFAD_KOMMANDO_WEG, "")))
	a._band_werte = HinweisbandWerte.aus_text(String(roh.get(PFAD_HINWEISBAND, "")))
	a._meldungen_werte = SpielstandMeldungenWerte.aus_text(String(roh.get(PFAD_MELDUNGEN, "")))
	a._darstellung_werte = DarstellungSheet.Werte.aus_text(String(roh.get(PFAD_DARSTELLUNG, "")))
	var werte: Array[Object] = [a._masse, a._weg_werte, a._band_werte, a._meldungen_werte, a._darstellung_werte]
	for i: int in werte.size():
		if werte[i] == null:
			a.fehler_pfad = PFADE[i]
			break
	return a


## Hängt die Oberfläche als Kind von [param host] direkt über [param karte] ein (unter Ladebildschirm und
## Gründungsblatt, die später kommen). Ohne gültige Werte geschieht nichts.
func anhaengen(host: Node, karte: Karte) -> void:
	if fehler_pfad != "" or oberflaeche != null:
		return
	oberflaeche = SZENE.instantiate() as Oberflaeche
	host.add_child(oberflaeche)
	if karte != null and karte.get_parent() == host:
		host.move_child(oberflaeche, karte.get_index() + 1)


## Richtet die eingehängte Oberfläche ein: Ports des Kerns, Karte, Maße, Lesesicht des Spielstands (nur mit
## [param umgebung] und [param spielstand]), Band- und Menüwerte, Kommandowege; danach Plattform, Schließzeiten des
## Nachweises (dasselbe Objekt wie für Einstieg und Karte) und die Geräte-Einstellungen. [param texte] ist
## `func(schluessel: StringName) -> String`.
func einrichten(kern: Kern, karte: Karte, plattform: PlattformPort, schliesszeiten: NachweisSchliesszeiten,
		umgebung: SpeicherUmgebung, spielstand: Spielstand, texte: Callable) -> void:
	if oberflaeche == null or eingerichtet:
		return
	var sicht: SpielstandLesesicht = null
	if umgebung != null and spielstand != null:
		sicht = SpielstandLesesicht.new(umgebung, spielstand, kern.kern_status())
	var brennpunkte: Callable = func(_snapshot: Snapshot) -> Array[bool]:
		var leer: Array[bool] = []
		return leer
	oberflaeche.einrichten(kern.lesesicht_port(), kern.kommando_dienst(), kern.prognose, karte, texte, brennpunkte,
			_masse, sicht, _band_werte, _meldungen_werte, _weg_werte)
	eingerichtet = true
	if plattform != null:
		oberflaeche.plattform_verbinden(plattform, texte)
		geraete = GeraeteEinstellungen.new(plattform, _darstellung_werte.textgroesse_stufen)
		karte.bewegung_reduziert_setzen(geraete.bewegung_reduziert())
		geraete.bewegung_geaendert.connect(karte.bewegung_reduziert_setzen)
		var g: GeraeteEinstellungen = geraete
		oberflaeche.folge_quellen_setzen(Callable(), Callable(), Callable(), func() -> bool: return g.bewegung_reduziert())
	if schliesszeiten != null:
		oberflaeche.nachweis_schliesszeiten_setzen(schliesszeiten)


## Vorläufige Textquelle, bis eine Textdatei der Oberfläche existiert: liefert den Schlüssel selbst.
static func schluessel_als_text(schluessel: StringName) -> String:
	return String(schluessel)
