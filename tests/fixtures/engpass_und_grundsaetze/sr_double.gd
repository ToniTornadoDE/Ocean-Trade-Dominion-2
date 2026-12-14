## `SR-Double` (Engpass Story 004, GDD "Testvoraussetzungen"): ersetzt Schiffe und Reisen in den
## Logic-ACs von Engpass. Konkrete Unterklasse von [SchiffeApi] (kein `mock()` auf der abstrakten
## Klasse). Ruft `kai_anfragen`, `kai_freigeben` und `kai_verlassen` an einer [EngpassApi] in der
## vom Test vorgegebenen Folge, liefert je Schiff `quelle`, Besitzer, Linie, `takt_h` und
## Lösch-Menge und protokolliert jedes `kai_zugewiesen` mit der Sekunde.
##
## Deterministisch: keine Uhr, kein Zufall. Die Sekunde setzt der Test ([member jetzt_s] oder
## [member Schritt.sekunde]). Der Klassenname weicht vom `SrDouble` von Fracht ab, damit beide
## Doubles im selben Projekt bestehen.
class_name EgSrDouble
extends SchiffeApi

## Aufrufe, die [method folge_ausfuehren] kennt.
const KAI_ANFRAGEN: StringName = &"kai_anfragen"
const KAI_FREIGEBEN: StringName = &"kai_freigeben"
const KAI_VERLASSEN: StringName = &"kai_verlassen"
## Antwort in [member Ausfuehrung.antwort], wenn der Aufruf keine Antwort hat.
const OHNE_ANTWORT: int = -1


## Stammdaten eines Schiffs, wie Engpass sie von Schiffe und Reisen liest.
class SchiffDaten extends RefCounted:
	var quelle: int = 0
	var besitzer: int = 0
	var linie: int = 0
	var takt_h: int = 0
	var loesch_menge: int = 0

	static func neu(quelle_: int, besitzer_: int, linie_: int, takt_h_: int, loesch_menge_: int) -> SchiffDaten:
		var s: SchiffDaten = SchiffDaten.new()
		s.quelle = quelle_
		s.besitzer = besitzer_
		s.linie = linie_
		s.takt_h = takt_h_
		s.loesch_menge = loesch_menge_
		return s


## Ein Schritt der vorgegebenen Folge. [member sekunde] -1 lässt [member jetzt_s] unverändert.
class Schritt extends RefCounted:
	var aufruf: StringName = &""
	var schiff: int = 0
	var hafen: int = 0
	var sekunde: int = -1

	static func neu(aufruf_: StringName, schiff_: int, hafen_: int, sekunde_: int = -1) -> Schritt:
		var s: Schritt = Schritt.new()
		s.aufruf = aufruf_
		s.schiff = schiff_
		s.hafen = hafen_
		s.sekunde = sekunde_
		return s


## Ein gerufener Schritt mit der Antwort ([constant OHNE_ANTWORT] außer bei `kai_anfragen`).
class Ausfuehrung extends RefCounted:
	var aufruf: StringName = &""
	var schiff: int = 0
	var hafen: int = 0
	var antwort: int = OHNE_ANTWORT


## Ein Rückruf `kai_zugewiesen` mit der Sekunde, in der er kam.
class Zuweisung extends RefCounted:
	var schiff: int = 0
	var sekunde: int = 0

	static func neu(schiff_: int, sekunde_: int) -> Zuweisung:
		var z: Zuweisung = Zuweisung.new()
		z.schiff = schiff_
		z.sekunde = sekunde_
		return z


## Aktuelle Sekunde für das Protokoll von `kai_zugewiesen`.
var jetzt_s: int = 0
## Jeder Rückruf `kai_zugewiesen` in der Reihenfolge des Eintreffens.
var zuweisungen: Array[Zuweisung] = []
## Jeder von [method folge_ausfuehren] gerufene Schritt in Reihenfolge.
var ausfuehrungen: Array[Ausfuehrung] = []

var _schiffe: Dictionary[int, SchiffDaten] = {}


## Trägt ein Schiff mit seinen Stammdaten ein; ein gleiches `quelle` ersetzt den Eintrag.
func schiff_eintragen(quelle: int, besitzer: int, linie: int, takt_h: int, loesch_menge: int) -> void:
	_schiffe[quelle] = SchiffDaten.neu(quelle, besitzer, linie, takt_h, loesch_menge)


## Besitzer des Schiffs; 0, wenn es nicht eingetragen ist.
func besitzer_von(quelle: int) -> int:
	return _daten(quelle).besitzer


## Linie des Schiffs; 0, wenn es nicht eingetragen ist.
func linie_von(quelle: int) -> int:
	return _daten(quelle).linie


## `takt_h` der Linie des Schiffs; 0, wenn es nicht eingetragen ist.
func takt_h_von(quelle: int) -> int:
	return _daten(quelle).takt_h


## Lösch-Menge des Schiffs in TEU; 0, wenn es nicht eingetragen ist.
func loesch_menge_von(quelle: int) -> int:
	return _daten(quelle).loesch_menge


## Ruft die [param folge] der Reihe nach an [param api] und liefert die gerufenen Schritte.
## Unbekannte Aufrufe werden übersprungen und nicht protokolliert.
func folge_ausfuehren(api: EngpassApi, folge: Array[Schritt]) -> Array[Ausfuehrung]:
	var lauf: Array[Ausfuehrung] = []
	for s: Schritt in folge:
		if s.sekunde >= 0:
			jetzt_s = s.sekunde
		var a: Ausfuehrung = Ausfuehrung.new()
		a.aufruf = s.aufruf
		a.schiff = s.schiff
		a.hafen = s.hafen
		match s.aufruf:
			KAI_ANFRAGEN:
				a.antwort = api.kai_anfragen(s.schiff, s.hafen)
			KAI_FREIGEBEN:
				api.kai_freigeben(s.schiff, s.hafen)
			KAI_VERLASSEN:
				api.kai_verlassen(s.schiff, s.hafen)
			_:
				continue
		lauf.append(a)
		ausfuehrungen.append(a)
	return lauf


## Quellen der zugewiesenen Schiffe in Reihenfolge.
func zugewiesene_schiffe() -> Array[int]:
	var ergebnis: Array[int] = []
	for z: Zuweisung in zuweisungen:
		ergebnis.append(z.schiff)
	return ergebnis


func kai_zugewiesen(schiff: int) -> void:
	zuweisungen.append(Zuweisung.neu(schiff, jetzt_s))


func takt_geaendert(_linie: int) -> void:
	return


func linie_aufgeloest(_linie: int) -> void:
	return


func schiff_anlegen_pruefen(_besitzer: int, _hafen: int, _klasse: int) -> PruefErgebnis:
	return PruefErgebnis.new()


func schiff_anlegen(_quelle: int, _besitzer: int, _hafen: int, _klasse: int) -> void:
	return


func _daten(quelle: int) -> SchiffDaten:
	var d: SchiffDaten = _schiffe.get(quelle)
	if d == null:
		return SchiffDaten.neu(quelle, 0, 0, 0, 0)
	return d
