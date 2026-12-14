## Formel `anziehung` und Welle von Fracht und Nachfrage (Fracht Story 009, GDD Regel 6 und Formulas
## `anziehung`, ADR-0001, ADR-0005 Abschnitt 5, TR-fracht-003, TR-fracht-004).
##
## Reine Funktionen auf Ganzzahlen: die Dreieckswelle je Hafenpaar und die Anziehung je Hafen aus dem
## Tag. Der Wert wird aus dem Tag gerechnet und nie fortgeschrieben, darum driftet er nicht. Die Phase
## je Paar kommt als Parameter (Story 013 zieht sie einmal bei der Gründung). Die Funktionen lesen und
## ändern keinen Zustand außer dem übergebenen Fehlerzähler.
class_name AnziehungRechnung
extends RefCounted

## Sekunden je Spieltag.
const SEKUNDEN_JE_TAG: int = 86400
## Index der Ziehung für die Phase (Ereignisart `nachfrage_phase`, Quelle: Hafen a des Paars).
const PHASE_INDEX: int = 0


## Spieltag aus Sekunden: `ab_div(jetzt, 86400)`. Eine der drei Stellen, an denen `ab_div` gilt.
static func spieltag_aus(jetzt_s: int, fehler: Fehlerzaehler) -> int:
	return Festkomma.ab_div(jetzt_s, SEKUNDEN_JE_TAG, fehler)


## Phase eines Paars aus dem Zufallswert `w` (`zufall_wert(welt_seed, quelle_a, nachfrage_phase, 0)`):
## `zufall_bereich(w, periode)`, also 0 bis `periode - 1`.
static func phase(w: int, periode: int, fehler: Fehlerzaehler) -> int:
	return Zufall.zufall_bereich(w, periode, fehler)


## Welle des Paars am Tag `spieltag`: Dreieck zwischen `-amp` und `+amp`,
## `rund_div(amp * (P - 2 * |2 * ((spieltag + phase) mod P) - P|), P)`. `mod` rechnet auf nichtnegativem Wert.
static func welle(amp: int, periode: int, phase_p: int, spieltag: int, fehler: Fehlerzaehler) -> int:
	if periode <= 0:
		# Regeldaten halten die Periode bei 2 bis 365 (FrachtRegeln.PERIODE_MIN/MAX), dieser Zweig ist
		# nur ein Schutz. Der Architektur-Scan verbietet `erhoehen()` in Systemen; die Division durch
		# eine Periode 0 zählt der Kern selbst (Festkomma.rund_div: Ergebnis 0, E+1).
		return Festkomma.rund_div(amp, 0, fehler)
	var m: int = posmod(spieltag + phase_p, periode)
	var zaehler: int = amp * (periode - 2 * absi(2 * m - periode))
	return Festkomma.rund_div(zaehler, periode, fehler)


## Welle eines Paars aus den Regeldaten, `phase_p` aus der Phase des Paars.
static func welle_paar(paar: FrachtRegeln.Paar, phase_p: int, spieltag: int, fehler: Fehlerzaehler) -> int:
	return welle(paar.amp, paar.periode, phase_p, spieltag, fehler)


## Anziehung des Hafens `hafen` am Tag `spieltag`: `basis + s * welle` für das Paar, in dem er liegt
## (+1 als Hafen a, -1 als Hafen b). `phasen` führt die Phase je Paar in der Reihenfolge von
## [method FrachtRegeln.paare]. Ein Hafen ohne Paar oder ohne Phase behält seine `basis`.
static func anziehung(regeln: FrachtRegeln, phasen: Array[int], hafen: int, spieltag: int,
		fehler: Fehlerzaehler) -> int:
	var summe: int = regeln.start_basis(hafen)
	var paare: Array[FrachtRegeln.Paar] = regeln.paare()
	for i: int in paare.size():
		var p: FrachtRegeln.Paar = paare[i]
		if i >= phasen.size() or (p.a != hafen and p.b != hafen):
			continue
		var w: int = welle_paar(p, phasen[i], spieltag, fehler)
		summe += w if p.a == hafen else -w
	return summe


## Anziehung aller Häfen der Regeldaten am Tag `spieltag`: Hafenkennung -> Wert.
static func anziehung_aller(regeln: FrachtRegeln, phasen: Array[int], spieltag: int,
		fehler: Fehlerzaehler) -> Dictionary[int, int]:
	var r: Dictionary[int, int] = {}
	for h: int in regeln.haefen():
		r[h] = anziehung(regeln, phasen, h, spieltag, fehler)
	return r
