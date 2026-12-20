## Modulhülle der Reederei-Identität (Story 001, GDD Regeln 6, 8, 9; ADR-0005 §1, §3, §6, §8).
##
## Sitzt in der Systemordnung an der Stelle `identitaet` (zuerst). Der Abschnitt gilt nur für Besitzer 1,
## entsteht bei der Anlage der Welt und ändert sich danach nie: kein Kommando, kein Ereignis, kein Zufall.
## Format v1, Feldreihenfolge: `name` (Text), `hausfarbe` (Text), `heimathafen` (Ganzzahl).
## Namensprüfung, Normalisierung, Gründungsblatt und die Ladeprüfung des Namens sind spätere Stories.
## Fehlaufrufe gehen über [method Fachsystem.fehler_melden]; die Hülle hat keinen eigenen Zähler.
class_name Identitaet
extends Fachsystem

## Zustandsschlüssel in der Systemordnung.
const SCHLUESSEL: StringName = &"identitaet"
## Version des Abschnitts (endgültiges Format v1).
const VERSION: int = 1
## Fehlaufruf: Anlage ohne Gründung, ohne Namen oder ohne Hausfarbe.
const FEHLER_GRUENDUNG: StringName = &"identitaet_gruendung_fehlt"
## Fehlaufruf: Kommando an Identität; das System besitzt keines.
const FEHLER_KOMMANDOART: StringName = &"identitaet_unbekannte_kommandoart"
## Fehlaufruf: Ereignis an Identität; das System besitzt keines.
const FEHLER_EREIGNISART: StringName = &"identitaet_unbekannte_ereignisart"
## Längster Name, den das Laden annimmt, in Codepunkten nach NFC (GDD Edge Case „Laden und Versionen“, Formel
## `laenge`, ADR-0011 Entscheidung 1). Das ist die Grenze der Ladeprüfung, nicht `name_max` der Eingabe: ein Platz
## aus einem Build mit größerem `name_max` bleibt ladbar.
const NAME_LAENGE_LADEN_MAX: int = 32
## Rückfall der Hausfarbe, wenn Schlüssel, Eintrag oder Datei fehlen (ADR-0004 §4, GDD Regel 10: Minze). Er gehört
## diesem System; der Hex-Wert entsteht nur beim Lesen und geht nie in Zustand, Prüfsumme oder Zwischenstand ein.
const HAUSFARBE_RUECKFALL_HEX: String = "#40D0B0"
## Schlüssel der Hausfarbe Minze: der Rückfall und die Vorwahl des Gründungsblatts (GDD Regel 2; ADR-0014 Entscheidung 1).
const HAUSFARBE_RUECKFALL_SCHLUESSEL: StringName = &"minze"
## Grund der Ablehnung jedes Kommandos.
const GRUND_UNBEKANNTE_ART: StringName = &"unbekannte_art"

## Name der Reederei, so wie eingegeben.
var name: String = ""
## Schlüssel der Hausfarbe.
var hausfarbe: StringName = &""
## Kennung des Heimathafens; 0 vor der Anlage.
var heimathafen: int = 0

var _regeldaten: IdentitaetRegeldaten
var _weltdaten: WeltLeser
var _tabellen: UnicodeTabellen = null
var _angelegt: bool = false
var _api: IdentitaetApi = null
var _lesesichten: LesesichtRegister = null
var _hausfarben: HausfarbenLeser = null


## [param regeldaten] sind die geprüften Regeldaten, [param weltdaten] der Leser der Weltdaten (Region des Hafens),
## [param tabellen] die Unicode-Tabellen für die Länge des Namens beim Laden. Ohne Tabellen (`null`) lehnt das Laden
## jeden Abschnitt ab; es gibt keine Standardtabellen. [param hausfarben] ist der Leser der Hex-Werte (ADR-0004 §4);
## im Spielstart baut ihn [HostSysteme] aus den Darstellungsdaten (ADR-0005 §1: Host-Objekte sind
## Konstruktor-Abhängigkeiten); kein anderes Fachsystem erhält ihn. [method kopieren] teilt die Referenz.
## Ohne Leser gilt der Rückfall Minze.
func _init(regeldaten: IdentitaetRegeldaten, weltdaten: WeltLeser, tabellen: UnicodeTabellen = null,
		hausfarben: HausfarbenLeser = null) -> void:
	_regeldaten = regeldaten
	_weltdaten = weltdaten
	_tabellen = tabellen
	_hausfarben = hausfarben


## Das Objekt für die Rolle `IdentitaetApi`; dieselbe Instanz bei jedem Aufruf.
func api() -> IdentitaetApi:
	if _api == null:
		_api = Zugang.new(self)
	return _api


## Der Leser der Hausfarben, den diese Hülle hält; null, solange sie keinen erhalten hat.
func hausfarben_leser() -> HausfarbenLeser:
	return _hausfarben


## true, sobald Startzustand oder Laden den Abschnitt gesetzt haben.
func ist_angelegt() -> bool:
	return _angelegt


func schluessel() -> StringName:
	return SCHLUESSEL


func version() -> int:
	return VERSION


## Format v1: `name`, `hausfarbe`, `heimathafen`.
func abschnitt_schreiben(schreiber: AbschnittSchreiber) -> void:
	schreiber.text(name)
	schreiber.text(String(hausfarbe))
	schreiber.ganzzahl(heimathafen)


## Liest v1 auf einer Kopie; eine unbekannte Version, ein fehlendes oder überzähliges Feld, ein leerer Name
## und ein Name über [constant NAME_LAENGE_LADEN_MAX] Codepunkten nach NFC ([method UnicodeNamen.laenge]) liefern
## false (der Zustand bleibt unverändert). Eine Länge unter 0 heißt „keine Tabellen“ und lehnt ebenfalls ab.
## Der Name bleibt wie gespeichert, auch zerlegt; es gibt keine stille Reparatur. Weitere Prüfungen gibt es beim
## Laden nicht (GDD Zeile „Laden und Versionen“): Zeichen, Gleichheit mit KI-Namen, eine leere Hausfarbe und ein
## unbekannter Heimathafen werden angenommen, damit Regeldaten-Updates keine bestehende Welt brechen.
func abschnitt_lesen(leser: AbschnittLeser, version_: int) -> bool:
	if version_ != VERSION:
		return false
	var gelesener_name: String = leser.text()
	var gelesene_farbe: String = leser.text()
	var gelesener_hafen: int = leser.ganzzahl()
	if not leser.ok() or not leser.am_ende():
		return false
	if gelesener_name.is_empty():
		return false
	var laenge: int = UnicodeNamen.laenge(gelesener_name, _tabellen)
	if laenge < 0 or laenge > NAME_LAENGE_LADEN_MAX:
		return false
	name = gelesener_name
	hausfarbe = StringName(gelesene_farbe)
	heimathafen = gelesener_hafen
	_angelegt = true
	return true


func kopieren() -> Fachsystem:
	var kopie: Identitaet = Identitaet.new(_regeldaten, _weltdaten, _tabellen, _hausfarben)
	kopie.name = name
	kopie.hausfarbe = hausfarbe
	kopie.heimathafen = heimathafen
	kopie._angelegt = _angelegt
	return kopie


func ereignisarten() -> Array[StringName]:
	return []


func kommandoarten() -> Array[StringName]:
	return []


## Lehnt jedes Kommando ab; Identität besitzt keines.
func kommando_pruefen(_kommando: Kommando) -> PruefErgebnis:
	var ergebnis: PruefErgebnis = PruefErgebnis.new()
	ergebnis.grund = GRUND_UNBEKANNTE_ART
	ergebnis.angenommen = false
	return ergebnis


## Wirkt nie; ein Aufruf ist ein Fehlaufruf.
func kommando_anwenden(kommando: Kommando) -> Wirkung:
	fehler_melden(FEHLER_KOMMANDOART, kommando.besitzer)
	return Wirkung.new()


## Wirkt nie; ein Aufruf ist ein Fehlaufruf.
func ereignis_behandeln(ereignis: Ereignis) -> void:
	fehler_melden(FEHLER_EREIGNISART, ereignis.nummer)


## Legt den Abschnitt an: `name` und `hausfarbe` aus der [param gruendung], `heimathafen` aus dem Regeldaten-Wert
## `spieler_heimathafen` (GDD Regel 6). Fehlt die Gründung, der Name oder die Hausfarbe, meldet das System
## einen Fehlaufruf und legt nichts an: es gibt keinen stillen Vorgabewert.
func startzustand_anlegen(gruendung: Gruendung, lesesichten: LesesichtRegister) -> void:
	_lesesichten = lesesichten
	if gruendung == null or gruendung.name.is_empty() or gruendung.hausfarbe == &"":
		fehler_melden(FEHLER_GRUENDUNG, 1)
		return
	name = gruendung.name
	hausfarbe = gruendung.hausfarbe
	heimathafen = _regeldaten.spieler_heimathafen
	_angelegt = true


## Verwirft den Startzustand einer gescheiterten Gründung: Name, Hausfarbe und Heimathafen sind leer.
func startzustand_verwerfen() -> void:
	name = ""
	hausfarbe = &""
	heimathafen = 0
	_angelegt = false


func nach_laden_ableiten(lesesichten: LesesichtRegister) -> void:
	_lesesichten = lesesichten


## Hook [method Fachsystem.lesesicht] (ADR-0005 §3, §7): die Lesesicht der Identität zum Stand des Verlaufs, als neue
## Kopie. So liest die KI-Reederei über das [LesesichtRegister] nur `heimatregion` von Besitzer 1 (Story ki/005).
func lesesicht(_register: LesesichtRegister) -> Lesesicht:
	return _lesesicht()


# Neue Kopie der Sicht; die Region kommt aus den Weltdaten (0, wenn der Hafen dort fehlt).
func _lesesicht() -> IdentitaetLesesicht:
	var sicht: IdentitaetLesesicht = IdentitaetLesesicht.new()
	sicht.name = name
	sicht.hausfarbe_schluessel = hausfarbe
	sicht.heimathafen = heimathafen
	sicht.hausfarbe_hex = _hex_lesen()
	sicht.heimatregion = _weltdaten.feld(WeltLeser.ART_HAFEN, heimathafen, &"region_id")
	sicht.gueltig_ab_s = _lesesichten.laufzeit_s() if _lesesichten != null else 0
	return sicht


# Hex-Wert zum Schlüssel; Rückfall Minze bei fehlendem Leser, Schlüssel oder Eintrag. Nur hier entsteht der Wert.
func _hex_lesen() -> String:
	var hex: String = _hausfarben.hex(hausfarbe) if _hausfarben != null else ""
	return hex if not hex.is_empty() else HAUSFARBE_RUECKFALL_HEX


## Zugang für die Rolle `IdentitaetApi`.
class Zugang extends IdentitaetApi:
	var _huelle: Identitaet

	func _init(huelle: Identitaet) -> void:
		_huelle = huelle

	func identitaet_lesen() -> IdentitaetLesesicht:
		return _huelle._lesesicht()
