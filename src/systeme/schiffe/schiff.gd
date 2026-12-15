## Schiff als Stammobjekt (Schiffe und Reisen Story 005, GDD Regeln 1, 17, 18; TR-schiffe-001/002).
##
## Feldreihenfolge (für den Zustandsabschnitt, Story 008): `quelle`, `besitzer`, `klasse`, `linie`,
## `hafen`, `richtung`, `abschnitt`, `zustand`, `t_start`, `t_ankunft`, `t_abfahrt`,
## `planungsnummer`, `ausscheidend`, `posten`, `reisezaehler`.
## Das Schiff hat kein Feld für Tags (ADR-0005 §10). `quelle` und `besitzer` ändern sich nie: kein Setter.
## Die `kapazitaet` steht in den Weltdaten der Klasse und wird nicht gespeichert.
class_name Schiff
extends RefCounted

## Linie 0 heißt unzugeteilt.
const KEINE_LINIE: int = 0
## Marke „keine Zeit“ für `t_start`, `t_ankunft` und `t_abfahrt` (gleich [constant Linie.KEINE]).
const KEINE_ZEIT: int = Linie.KEINE

## Stammobjekt-Kennung des Schiffs.
var quelle: int:
	get:
		return _quelle
## Besitzer des Schiffs.
var besitzer: int:
	get:
		return _besitzer
## Schiffsklasse aus den Weltdaten.
var klasse: StringName = &""
## Zugeteilte Linie, 0 heißt unzugeteilt.
var linie: int = KEINE_LINIE
## Aktueller Hafen oder Hafen des letzten Abschnitts.
var hafen: int = 0
## Fahrtrichtung auf der Linie.
var richtung: Linie.Richtung = Linie.Richtung.HIN
## Index in der Hafenfolge der Linie.
var abschnitt: int = 0
## Zustand nach den Zustandsregeln.
var zustand: SchiffZustand.Wert = SchiffZustand.Wert.UNZUGETEILT
## Weltsekunde des Starts des Abschnitts, sonst [constant Linie.KEINE].
var t_start: int = Linie.KEINE
## Weltsekunde der Ankunft, sonst [constant Linie.KEINE].
var t_ankunft: int = Linie.KEINE
## Weltsekunde der (reservierten) Abfahrt, sonst [constant Linie.KEINE].
var t_abfahrt: int = Linie.KEINE
## Nummer der aktuellen Planung; Ereignisse mit anderer Nummer sind veraltet (Regel 13).
var planungsnummer: int = 0
## Wahr, wenn das Schiff nach dem Abschnitt oder der Liegezeit unzugeteilt wird.
var ausscheidend: bool = false
## Posten an Bord.
var posten: Array[Posten] = []
## Zähler der nächsten Reise oder Überführung, 0 bis 2^32−1.
var reisezaehler: int = 0

var _quelle: int = 0
var _besitzer: int = 0


## Legt ein unzugeteiltes Schiff ohne Posten an.
func _init(p_quelle: int = 0, p_besitzer: int = 0, p_klasse: StringName = &"", p_hafen: int = 0,
		p_richtung: Linie.Richtung = Linie.Richtung.HIN) -> void:
	_quelle = p_quelle
	_besitzer = p_besitzer
	klasse = p_klasse
	hafen = p_hafen
	richtung = p_richtung


## Summe der Mengen aller Posten in TEU.
func ladung_teu() -> int:
	var summe: int = 0
	for p: Posten in posten:
		summe += p.menge_teu
	return summe


## Freier Platz bei `kapazitaet`: `max(0, kapazitaet − Ladung)`. Posten bleiben auch dann an Bord,
## wenn die Kapazität unter die Ladung sinkt.
func frei(kapazitaet: int) -> int:
	return maxi(0, kapazitaet - ladung_teu())


## Vergibt die Kennung der nächsten Reise oder Überführung und zählt `reisezaehler` hoch.
## Die erste Kennung trägt den Zähler 0. Erschöpfung des Zählers regelt Story 020: nach
## 2^32−1 liefert der Aufruf eine Kennung, deren `gueltig()` falsch ist.
func reise_vergeben() -> ReiseKennung:
	var k: ReiseKennung = ReiseKennung.neu(_quelle, reisezaehler)
	reisezaehler += 1
	return k
