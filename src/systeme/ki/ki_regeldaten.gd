## Regeldaten Klasse A der KI-Reederei und ihre Prüfung (Story ki/003, GDD ki-reederei Regeln 1 und 2, Formulas, AC-6,
## ADR-0004 Abschnitt 2 und 5, TR-ki-010).
##
## Das Objekt hält die sieben Zahlenwerte und `ki_heimathaefen` des Abschnitts `ki` als Ganzzahlen und ist nach dem Bau
## unveränderlich. [method pruefen] und [method aus_abschnitt] sind reine Funktionen: Ein Verstoß nennt den Namen des Werts
## und liefert keine Regeldaten, einen stillen Rückfall gibt es nicht. Die Werte anderer Systeme für die Kreuzprüfungen
## (`deckel_teu` der Fracht, größte `kapazitaet` der Weltdaten, `stau_dauer_s` des Engpasses, Region je Hafen) kommen als
## Zahlen herein; dieses System nennt keine Klasse eines anderen Systems. `ki_name` ist Klasse B und gehört nicht hierher.
## Form von `ki_heimathaefen` im Abschnitt: eine Liste `[{besitzer, hafen}]` mit Zahlen als Text, ein Eintrag je KI-Besitzer.
class_name KiRegeldaten
extends RefCounted

## Schlüssel des Abschnitts in den Regeldaten.
const ABSCHNITT: StringName = &"ki"
## Namen der Zahlenwerte in der Reihenfolge, in der sie gelesen und gemeldet werden.
const WERTE: Array[StringName] = [
	&"ki_takt_s", &"ki_reserve_tage", &"ki_hochsee_sm", &"ki_schwelle_teu", &"ki_last_pm", &"ki_ruhe_s",
	&"ki_heimathafen_ersatz",
]
## Name der Liste der Heimathäfen.
const HEIMATHAEFEN: StringName = &"ki_heimathaefen"
## Länge eines Tages in Sekunden; `ki_takt_s` muss ihn teilen.
const TAG_S: int = 86400
const TAKT_MIN: int = 1800
const LAST_MIN: int = 500
const LAST_MAX: int = 2000
const HOCHSEE_MIN: int = 100
## 1001 heißt „nie“ (GDD Tuning Knobs).
const HOCHSEE_MAX: int = 1001
const RESERVE_MAX: int = 10
const RUHE_MAX: int = 604800
## KI-Besitzer der Stufe 1 (GDD Regel 1: Besitzer 2 bis 4).
const BESITZER_MIN: int = 2
const BESITZER_MAX: int = 4

var _takt_s: int = 0
var _reserve_tage: int = 0
var _hochsee_sm: int = 0
var _schwelle_teu: int = 0
var _last_pm: int = 0
var _ruhe_s: int = 0
var _heimathafen_ersatz: int = 0
# Besitzer -> Hafen.
var _heimathaefen: Dictionary = {}


## Ergebnis einer Prüfung: `fehler` nennen die Namen der verletzten Werte in fester Reihenfolge. `regeldaten` ist `null`,
## sobald es einen Fehler gibt.
class Pruefung extends RefCounted:
	## Namen der verletzten Werte; leer heißt gültig.
	var fehler: Array[StringName] = []
	## Die geprüften Regeldaten; `null` bei einem Fehler.
	var regeldaten: KiRegeldaten = null

	## Wahr, wenn kein Fehler vorliegt.
	func ok() -> bool:
		return fehler.is_empty()


## Abstand zweier Züge in Sekunden (Teiler von 86 400).
func takt_s() -> int:
	return _takt_s


## Tage Betriebskosten, die nach einem Kauf in der Kasse bleiben.
func reserve_tage() -> int:
	return _reserve_tage


## Mindestlänge der Linie für Hochseefrachter in Seemeilen; 1001 heißt „nie“.
func hochsee_sm() -> int:
	return _hochsee_sm


## Mindestmenge offener Ladung für eine neue Linie in TEU.
func schwelle_teu() -> int:
	return _schwelle_teu


## Last einer Schiffsladung in Promille.
func last_pm() -> int:
	return _last_pm


## Mindestabstand seit der letzten Änderung eines Fachs in Sekunden.
func ruhe_s() -> int:
	return _ruhe_s


## Ersatzhafen, wenn der Heimathafen in der Region des Spielers liegt.
func heimathafen_ersatz() -> int:
	return _heimathafen_ersatz


## Heimathafen je KI-Besitzer (Besitzer -> Hafen, Ganzzahlen); eine Kopie.
func heimathaefen() -> Dictionary:
	return _heimathaefen.duplicate()


## Prüft die sieben Zahlenwerte und die Heimathäfen in [param w] (Name auf Ganzzahl; `ki_heimathaefen` auf ein Dictionary
## Besitzer -> Hafen). [param deckel_teu] stammt aus der Fracht, [param kapazitaet_max] aus den Weltdaten, [param stau_dauer_s]
## aus dem Engpass, [param region_je_hafen] bildet jeden Hafen auf seine Region ab. Fehlt ein Wert, gilt er als verletzt.
static func pruefen(w: Dictionary, deckel_teu: int, kapazitaet_max: int, stau_dauer_s: int,
		region_je_hafen: Dictionary) -> Pruefung:
	var p: Pruefung = Pruefung.new()
	for name: StringName in WERTE:
		if not (w.get(name) is int):
			p.fehler.append(name)
	if not (w.get(HEIMATHAEFEN) is Dictionary):
		p.fehler.append(HEIMATHAEFEN)
	if not p.fehler.is_empty():
		return p
	var takt: int = w[&"ki_takt_s"]
	if takt < TAKT_MIN or takt > TAG_S or TAG_S % takt != 0:
		p.fehler.append(&"ki_takt_s")
	_bereich(p, w, &"ki_reserve_tage", 0, RESERVE_MAX)
	_bereich(p, w, &"ki_hochsee_sm", HOCHSEE_MIN, HOCHSEE_MAX)
	_bereich(p, w, &"ki_schwelle_teu", 1, deckel_teu)
	# `ki_last_pm` höchstens 1000 · deckel_teu / kapazitaet_max, ohne Division geprüft.
	_bereich(p, w, &"ki_last_pm", LAST_MIN, LAST_MAX)
	if not p.fehler.has(&"ki_last_pm") and (w[&"ki_last_pm"] as int) * kapazitaet_max > 1000 * deckel_teu:
		p.fehler.append(&"ki_last_pm")
	_bereich(p, w, &"ki_ruhe_s", stau_dauer_s, RUHE_MAX)
	var heimat: Dictionary = w[HEIMATHAEFEN]
	if not _heimathaefen_gueltig(heimat, region_je_hafen):
		p.fehler.append(HEIMATHAEFEN)
	var ersatz: int = w[&"ki_heimathafen_ersatz"]
	if not _ersatz_gueltig(ersatz, heimat, region_je_hafen):
		p.fehler.append(&"ki_heimathafen_ersatz")
	if p.fehler.is_empty():
		var r: KiRegeldaten = KiRegeldaten.new()
		r._takt_s = takt
		r._reserve_tage = w[&"ki_reserve_tage"]
		r._hochsee_sm = w[&"ki_hochsee_sm"]
		r._schwelle_teu = w[&"ki_schwelle_teu"]
		r._last_pm = w[&"ki_last_pm"]
		r._ruhe_s = w[&"ki_ruhe_s"]
		r._heimathafen_ersatz = ersatz
		r._heimathaefen = heimat.duplicate()
		p.regeldaten = r
	return p


## Liest den Abschnitt `ki` (Zahlen als Text, ADR-0004 Abschnitt 2) und prüft ihn wie [method pruefen]. Ein fehlender oder
## nicht ganzzahliger Wert ist ein Fehler mit dem Namen des Werts; Folgefehler aus fehlenden Werten werden nicht gemeldet.
## Eine Heimathafen-Liste mit einem unlesbaren Eintrag, einem doppelten Besitzer oder ohne Eintrag ist ein Fehler von
## `ki_heimathaefen`. Weitere Schlüssel (`abdruck`, `ki_name` der Klasse B) liest die Funktion nicht.
static func aus_abschnitt(abschnitt: Dictionary, deckel_teu: int, kapazitaet_max: int, stau_dauer_s: int,
		region_je_hafen: Dictionary) -> Pruefung:
	var lesefehler: Array[StringName] = []
	var w: Dictionary = {}
	for name: StringName in WERTE:
		var g: GanzzahlErgebnis = Ganzzahl.lesen(abschnitt.get(String(name)))
		if g.ok:
			w[name] = g.wert
		else:
			lesefehler.append(name)
	var heimat: Variant = _heimathaefen_lesen(abschnitt.get(String(HEIMATHAEFEN)))
	if heimat == null:
		lesefehler.append(HEIMATHAEFEN)
	else:
		w[HEIMATHAEFEN] = heimat
	if not lesefehler.is_empty():
		var p: Pruefung = Pruefung.new()
		p.fehler = lesefehler
		return p
	return pruefen(w, deckel_teu, kapazitaet_max, stau_dauer_s, region_je_hafen)


# Liste `[{besitzer, hafen}]` als Dictionary Besitzer -> Hafen; `null` bei jeder Abweichung (auch doppelter Besitzer).
static func _heimathaefen_lesen(roh: Variant) -> Variant:
	if not (roh is Array) or (roh as Array).is_empty():
		return null
	var ergebnis: Dictionary = {}
	for eintrag: Variant in roh as Array:
		if not (eintrag is Dictionary):
			return null
		var b: GanzzahlErgebnis = Ganzzahl.lesen((eintrag as Dictionary).get("besitzer"))
		var h: GanzzahlErgebnis = Ganzzahl.lesen((eintrag as Dictionary).get("hafen"))
		if not b.ok or not h.ok or ergebnis.has(b.wert):
			return null
		ergebnis[b.wert] = h.wert
	return ergebnis


# Jeder Besitzer liegt in 2 bis 4, jeder Hafen existiert, und seine Region hat mindestens zwei Häfen.
static func _heimathaefen_gueltig(heimat: Dictionary, region_je_hafen: Dictionary) -> bool:
	if heimat.is_empty():
		return false
	for besitzer: Variant in heimat.keys():
		if not (besitzer is int) or (besitzer as int) < BESITZER_MIN or (besitzer as int) > BESITZER_MAX:
			return false
		if not _region_hat_zwei_haefen(heimat[besitzer], region_je_hafen):
			return false
	return true


# Der Ersatzhafen existiert, seine Region hat zwei Häfen und ist nicht die Region eines Heimathafens.
static func _ersatz_gueltig(ersatz: int, heimat: Dictionary, region_je_hafen: Dictionary) -> bool:
	if not _region_hat_zwei_haefen(ersatz, region_je_hafen):
		return false
	for besitzer: Variant in heimat.keys():
		if region_je_hafen.get(heimat[besitzer]) == region_je_hafen[ersatz]:
			return false
	return true


static func _region_hat_zwei_haefen(hafen: Variant, region_je_hafen: Dictionary) -> bool:
	if not (hafen is int) or not region_je_hafen.has(hafen):
		return false
	var zahl: int = 0
	for andere: Variant in region_je_hafen.keys():
		if region_je_hafen[andere] == region_je_hafen[hafen]:
			zahl += 1
	return zahl >= 2


static func _bereich(p: Pruefung, w: Dictionary, name: StringName, untergrenze: int, obergrenze: int) -> void:
	var wert: int = w[name]
	if wert < untergrenze or wert > obergrenze:
		p.fehler.append(name)
