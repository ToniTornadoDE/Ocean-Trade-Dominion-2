## Regeldaten Klasse A von Investitionen und Netzstile und ihre Prüfung (Story investitionen/002, GDD Formulas
## „Startwerte“ und „Wertebereiche beim Laden der Regeldaten“, AC-3, AC-4, AC-35, ADR-0004 Abschnitt 2 und 5,
## TR-investitionen-013).
##
## Das Objekt hält die elf Werte des Abschnitts `investitionen` als Ganzzahlen und ist nach dem Bau unveränderlich.
## [method pruefen] und [method aus_abschnitt] sind reine Funktionen: Ein Verstoß nennt den Namen des Werts und liefert
## keine Regeldaten, einen stillen Rückfall gibt es nicht. Die Werte anderer Systeme für die Kreuzprüfungen
## (Regionenzahl und `start_kais` je Hafen aus den Weltdaten, Zahl der Taktstufen und `linien_max` aus dem
## Liniennetz, `kapazitaet` des Küstenfrachters aus den Weltdaten) kommen als Zahlen herein. Der Abschnitt ist wie die übrigen Fachsystem-Abschnitte im Bündel optional (ADR-0004 §5);
## fehlt er, bleibt das Objekt am Befund `null`; dieses System nennt keine Klasse eines anderen Systems.
class_name InvestitionenRegeldaten
extends RefCounted

## Schlüssel des Abschnitts in den Regeldaten.
const ABSCHNITT: StringName = &"investitionen"

## Namen der Werte in der Reihenfolge, in der sie gelesen und gemeldet werden.
const WERTE: Array[StringName] = [
	&"linie_preis", &"kai_preis", &"region_basis", &"region_faktor_pm", &"start_takt_stufe", &"stil_min_linien",
	&"stil_min_haefen", &"stil_direkt_max_pm", &"stil_hub_min_pm", &"kais_max", &"startladung_teu",
]
## Name der Kreuzprüfung: `region_preis(regionen_zahl − 1)` über der Preisgrenze.
const KREUZ_REGION_PREIS: StringName = &"kreuz.region_preis"
## Name der Kreuzprüfung: Rundung der Regionsfolge.
const KREUZ_REGION_RUNDUNG: StringName = &"kreuz.region_rundung"
## Name der Kreuzprüfung: Preis aller Kais bis `kais_max`.
const KREUZ_KAI_PREIS: StringName = &"kreuz.kai_preis"
## Name der Kreuzprüfung: `start_kais` über `kais_max`.
const KREUZ_START_KAIS: StringName = &"kreuz.start_kais"

## Obergrenze der Einzelpreise `linie_preis`, `kai_preis` und `region_basis`.
const PREIS_MAX: int = 1000000000000
## Obergrenze jedes Einzelpreises nach den Kreuzprüfungen (10^13).
const SUMME_MAX: int = 10000000000000
## Bereich von `region_faktor_pm`.
const FAKTOR_MIN: int = 1001
const FAKTOR_MAX: int = 3000
## Bereich von `kais_max`.
const KAIS_MAX_MIN: int = 2
const KAIS_MAX_MAX: int = 16
## Bereich von `stil_min_haefen`.
const HAEFEN_MIN: int = 2
const HAEFEN_MAX: int = 12
## Bereich der Schwellen in Promille.
const PROMILLE_MAX: int = 1000
## Untergrenze von `region_basis · (region_faktor_pm − 1000)`, damit die Rundung die Folge nie stehen lässt.
const RUNDUNG_MIN: int = 500

var _linie_preis: int = 0
var _kai_preis: int = 0
var _region_basis: int = 0
var _region_faktor_pm: int = 0
var _start_takt_stufe: int = 0
var _stil_min_linien: int = 0
var _stil_min_haefen: int = 0
var _stil_direkt_max_pm: int = 0
var _stil_hub_min_pm: int = 0
var _kais_max: int = 0
var _startladung_teu: int = 0


## Ergebnis einer Prüfung: `fehler` nennen die Namen der verletzten Werte in fester Reihenfolge ([constant WERTE], dann
## die Kreuzprüfungen). `regeldaten` ist `null`, sobald es einen Fehler gibt.
class Pruefung extends RefCounted:
	## Namen der verletzten Werte; leer heißt gültig.
	var fehler: Array[StringName] = []
	## Die geprüften Regeldaten; `null` bei einem Fehler.
	var regeldaten: InvestitionenRegeldaten = null

	## Wahr, wenn kein Fehler vorliegt.
	func ok() -> bool:
		return fehler.is_empty()


## Eröffnungspreis einer Linie (Rohzahl).
func linie_preis() -> int:
	return _linie_preis


## Preis je zusätzlichem Kai (Rohzahl).
func kai_preis() -> int:
	return _kai_preis


## Preis der ersten zusätzlichen Region (Rohzahl).
func region_basis() -> int:
	return _region_basis


## Faktor je weiterer Region in Promille.
func region_faktor_pm() -> int:
	return _region_faktor_pm


## Index der Startstufe in `takt_stufen_s` des Liniennetzes.
func start_takt_stufe() -> int:
	return _start_takt_stufe


## Mindestzahl aktiver Linien für ein Stilmaß.
func stil_min_linien() -> int:
	return _stil_min_linien


## Mindestzahl bedienter Häfen für ein Stilmaß.
func stil_min_haefen() -> int:
	return _stil_min_haefen


## Obergrenze des Etiketts „Direkt“ in Promille.
func stil_direkt_max_pm() -> int:
	return _stil_direkt_max_pm


## Untergrenze des Etiketts „Hub“ in Promille.
func stil_hub_min_pm() -> int:
	return _stil_hub_min_pm


## Höchstzahl der Kais je Besitzer und Hafen.
func kais_max() -> int:
	return _kais_max


## Ladung des Startschiffs bei der Gründung in TEU (Regel 15); 0: Es legt leer ab.
func startladung_teu() -> int:
	return _startladung_teu


## `region_preis(regionen_zahl − 1)` für die Ladeprüfung: Die Folge `region_preis(n) = rund_div(region_preis(n − 1) ·
## faktor_pm, 1000)` ab `basis`, iterativ mit [method Festkomma.rund_div]. Liefert -1, sobald ein Glied
## [constant SUMME_MAX] übersteigt; so ist das Zwischenprodukt höchstens 10^13 · 3000 und läuft nicht über.
## Bei weniger als 2 Regionen gilt `basis`.
static func region_preis_pruefwert(basis: int, faktor_pm: int, regionen_zahl: int) -> int:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var preis: int = basis
	if preis > SUMME_MAX:
		return -1
	for _schritt: int in maxi(regionen_zahl - 2, 0):
		preis = Festkomma.rund_div(preis * faktor_pm, 1000, fehler)
		if preis > SUMME_MAX:
			return -1
	return preis


## Prüft die elf Werte in [param w] (Name auf Ganzzahl) und die vier Kreuzprüfungen. [param regionen_zahl] und
## [param start_kais] (je Hafen) stammen aus den Weltdaten, [param takt_stufen_zahl] und [param linien_max] aus dem
## Liniennetz, [param kapazitaet_k] ist die `kapazitaet` des Küstenfrachters. Fehlt ein Wert in [param w], gilt er als verletzt.
static func pruefen(w: Dictionary, regionen_zahl: int, start_kais: Array[int], takt_stufen_zahl: int,
		linien_max: int, kapazitaet_k: int) -> Pruefung:
	var p: Pruefung = Pruefung.new()
	for name: StringName in WERTE:
		if not (w.get(name) is int):
			p.fehler.append(name)
	if not p.fehler.is_empty():
		return p
	var kais_max: int = w[&"kais_max"]
	_bereich(p, w, &"linie_preis", 1, PREIS_MAX)
	_bereich(p, w, &"kai_preis", 1, PREIS_MAX)
	_bereich(p, w, &"region_basis", 1, PREIS_MAX)
	_bereich(p, w, &"region_faktor_pm", FAKTOR_MIN, FAKTOR_MAX)
	_bereich(p, w, &"start_takt_stufe", 0, takt_stufen_zahl - 1)
	_bereich(p, w, &"stil_min_linien", 1, linien_max)
	_bereich(p, w, &"stil_min_haefen", HAEFEN_MIN, HAEFEN_MAX)
	_bereich(p, w, &"stil_direkt_max_pm", 0, PROMILLE_MAX)
	_bereich(p, w, &"stil_hub_min_pm", 0, PROMILLE_MAX)
	_bereich(p, w, &"kais_max", KAIS_MAX_MIN, KAIS_MAX_MAX)
	_bereich(p, w, &"startladung_teu", 0, kapazitaet_k)
	if not p.fehler.has(&"stil_direkt_max_pm") and not p.fehler.has(&"stil_hub_min_pm") \
			and (w[&"stil_direkt_max_pm"] as int) >= (w[&"stil_hub_min_pm"] as int):
		p.fehler.append(&"stil_hub_min_pm")
	# Kreuzprüfungen nur über Werte, die ihren Bereich einhalten (kein Überlauf des Zwischenprodukts).
	if not p.fehler.has(&"region_basis") and not p.fehler.has(&"region_faktor_pm"):
		if (w[&"region_basis"] as int) * ((w[&"region_faktor_pm"] as int) - 1000) < RUNDUNG_MIN:
			p.fehler.append(KREUZ_REGION_RUNDUNG)
		if region_preis_pruefwert(w[&"region_basis"], w[&"region_faktor_pm"], regionen_zahl) < 0:
			p.fehler.append(KREUZ_REGION_PREIS)
	if not p.fehler.has(&"kai_preis") and not p.fehler.has(&"kais_max") and not start_kais.is_empty():
		var kleinster: int = start_kais.min()
		if (w[&"kai_preis"] as int) * (kais_max - kleinster) > SUMME_MAX:
			p.fehler.append(KREUZ_KAI_PREIS)
	if not p.fehler.has(&"kais_max"):
		for start: int in start_kais:
			if start > kais_max:
				p.fehler.append(KREUZ_START_KAIS)
				break
	if p.fehler.is_empty():
		var r: InvestitionenRegeldaten = InvestitionenRegeldaten.new()
		r._linie_preis = w[&"linie_preis"]
		r._kai_preis = w[&"kai_preis"]
		r._region_basis = w[&"region_basis"]
		r._region_faktor_pm = w[&"region_faktor_pm"]
		r._start_takt_stufe = w[&"start_takt_stufe"]
		r._stil_min_linien = w[&"stil_min_linien"]
		r._stil_min_haefen = w[&"stil_min_haefen"]
		r._stil_direkt_max_pm = w[&"stil_direkt_max_pm"]
		r._stil_hub_min_pm = w[&"stil_hub_min_pm"]
		r._kais_max = kais_max
		r._startladung_teu = w[&"startladung_teu"]
		p.regeldaten = r
	return p


## Liest den Abschnitt `investitionen` (Zahlen als Text, ADR-0004 Abschnitt 2) und prüft ihn. Ein fehlender oder nicht
## ganzzahliger Wert ist ein Fehler mit dem Namen des Werts; Folgefehler aus fehlenden Werten werden nicht gemeldet.
static func aus_abschnitt(abschnitt: Dictionary, regionen_zahl: int, start_kais: Array[int], takt_stufen_zahl: int,
		linien_max: int, kapazitaet_k: int) -> Pruefung:
	var lesefehler: Array[StringName] = []
	var w: Dictionary = {}
	for name: StringName in WERTE:
		var g: GanzzahlErgebnis = Ganzzahl.lesen(abschnitt.get(String(name)))
		if g.ok:
			w[name] = g.wert
		else:
			lesefehler.append(name)
	if not lesefehler.is_empty():
		var p: Pruefung = Pruefung.new()
		p.fehler = lesefehler
		return p
	return pruefen(w, regionen_zahl, start_kais, takt_stufen_zahl, linien_max, kapazitaet_k)


static func _bereich(p: Pruefung, w: Dictionary, name: StringName, untergrenze: int, obergrenze: int) -> void:
	var wert: int = w[name]
	if wert < untergrenze or wert > obergrenze:
		p.fehler.append(name)
