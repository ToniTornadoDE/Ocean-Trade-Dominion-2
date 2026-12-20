## Plant die Kontrollverläufe eines Fensters und rechnet Ergebnis und Rest (GDD Regel 18, Formeln
## `eingriffs_ergebnis` und `zusammenspiel_rest`, ADR-0001 Entscheidung 6, ADR-0004 §6).
##
## Die Plätze gehen in zwei Kontingenten in Log-Reihenfolge: Maßnahmen bis
## [member eingriffe_nachweis_max], Investitionen mit ID ([constant INVESTITIONSARTEN]) bis
## [member investitionen_nachweis_max]. Ein Kauf nimmt nie einer Maßnahme den Platz und umgekehrt.
## Ab zwei Eingriffen mit Platz läuft zusätzlich ein Verlauf ohne alle Eingriffe (Eingriffs-ID 0), der
## beide Arten weglässt. Eingriffe ohne Platz wirken normal, haben aber keinen Kontrollverlauf; der
## Nachweis zeigt sie als "nicht ermittelt".
##
## Die Grenzen sind Klasse B und gehören nicht zum Zustand: [method aus_klasse_b] lehnt eine Datei, die
## INV-1 verletzt, ganz ab; es gelten die Vorgaben, und der Planer merkt einen Protokolleintrag für den
## Host ([method protokoll]). Der Planer berührt weder Prüfsumme noch Zwischenstände.
class_name KontrollPlaner
extends RefCounted

## Vorgabe für [member eingriffe_nachweis_max].
const VORGABE_EINGRIFFE: int = 3
## Vorgabe für [member investitionen_nachweis_max].
const VORGABE_INVESTITIONEN: int = 2
## INV-1: Obergrenze der Summe beider Kontingente.
const SUMME_MAX: int = 5
## INV-1: Untergrenze für Maßnahmen.
const EINGRIFFE_MIN: int = 2
## INV-1: Untergrenze für Investitionen.
const INVESTITIONEN_MIN: int = 1
## Kommandoarten der Investitionen mit ID (Investitionen und Netzstile Regeln 7 und 9).
const INVESTITIONSARTEN: Array[StringName] = [&"linie_kaufen", &"kai_kaufen", &"linie_aufloesen"]
## Klasse-B-Name des Maßnahmen-Kontingents.
const NAME_EINGRIFFE: StringName = &"eingriffe_nachweis_max"
## Klasse-B-Name des Investitions-Kontingents.
const NAME_INVESTITIONEN: StringName = &"investitionen_nachweis_max"

## Höchste Zahl Maßnahmen mit Kontrollverlauf je Fenster.
var eingriffe_nachweis_max: int = VORGABE_EINGRIFFE
## Höchste Zahl Investitionen mit Kontrollverlauf je Fenster.
var investitionen_nachweis_max: int = VORGABE_INVESTITIONEN

var _abgelehnt: bool = false
var _protokoll: Array[String] = []


## Gibt true zurück, wenn die beiden Grenzen INV-1 erfüllen.
static func grenzen_gueltig(eingriffe_max: int, investitionen_max: int) -> bool:
	return eingriffe_max >= EINGRIFFE_MIN and investitionen_max >= INVESTITIONEN_MIN \
			and eingriffe_max + investitionen_max <= SUMME_MAX


## Baut den Planer aus dem Block `klasse_b` der Klasse-B-Datei (Werte als Text, ADR-0004 §2). Fehlt ein
## Wert, ist er keine Ganzzahl oder verletzt das Paar INV-1, lehnt der Planer beide ab: Es gelten die
## Vorgaben, [method abgelehnt] ist true und [method protokoll] trägt einen Eintrag.
static func aus_klasse_b(klasse_b: Dictionary) -> KontrollPlaner:
	var planer: KontrollPlaner = KontrollPlaner.new()
	var e: GanzzahlErgebnis = Ganzzahl.lesen(klasse_b.get(String(NAME_EINGRIFFE), klasse_b.get(NAME_EINGRIFFE)))
	var i: GanzzahlErgebnis = Ganzzahl.lesen(klasse_b.get(String(NAME_INVESTITIONEN), klasse_b.get(NAME_INVESTITIONEN)))
	if not e.ok or not i.ok or not grenzen_gueltig(e.wert, i.wert):
		planer._abgelehnt = true
		planer._protokoll.append("Klasse-B-Datei abgelehnt: %s und %s verletzen INV-1; es gelten %d und %d" % [
				NAME_EINGRIFFE, NAME_INVESTITIONEN, VORGABE_EINGRIFFE, VORGABE_INVESTITIONEN])
		return planer
	planer.eingriffe_nachweis_max = e.wert
	planer.investitionen_nachweis_max = i.wert
	return planer


## Gibt true zurück, wenn [param art] eine Investition mit ID ist.
static func ist_investition(art: StringName) -> bool:
	return INVESTITIONSARTEN.has(art)


## Eingriffsergebnis: [code]wert_haupt - wert_kontrolle[/code]. Negative Werte bleiben erhalten.
static func ergebnis(wert_haupt: int, wert_kontrolle: int) -> int:
	return wert_haupt - wert_kontrolle


## Ergebnisse je Kontrollverlauf in der Reihenfolge von [param kontroll_werte]; bei k = 0 leer.
static func ergebnisse(wert_haupt: int, kontroll_werte: Array[int]) -> Array[int]:
	var liste: Array[int] = []
	for wert: int in kontroll_werte:
		liste.append(ergebnis(wert_haupt, wert))
	return liste


## Rest "Zusammenspiel/Markt": [code](wert_haupt - wert_ohne_alle) - Σ ergebnisse[/code]. Bei k = 0
## (keine Ergebnisse) und k = 1 gibt es keinen Verlauf ohne alle; der Rest ist per Definition 0.
static func rest(wert_haupt: int, wert_ohne_alle: int, einzelergebnisse: Array[int]) -> int:
	if einzelergebnisse.size() < 2:
		return 0
	var summe: int = 0
	for wert: int in einzelergebnisse:
		summe += wert
	return (wert_haupt - wert_ohne_alle) - summe


## Wahr, wenn [method aus_klasse_b] die Datei abgelehnt hat (es gelten die Vorgaben).
func abgelehnt() -> bool:
	return _abgelehnt


## Protokolleinträge für den Host; sie liegen weder im Zustand noch in der Prüfsumme.
func protokoll() -> Array[String]:
	return _protokoll


## Eingriffs-IDs mit Kontrollverlauf, in Log-Reihenfolge. [param ids] und [param arten] sind parallel
## (Eingriffe des Fensters in Log-Reihenfolge). Ab zwei Plätzen folgt die ID 0 (Verlauf ohne alle).
func plaene(ids: Array[int], arten: Array[StringName]) -> Array[int]:
	var plan: Array[int] = []
	var massnahmen: int = 0
	var investitionen: int = 0
	for n: int in mini(ids.size(), arten.size()):
		if ist_investition(arten[n]):
			if investitionen >= investitionen_nachweis_max:
				continue
			investitionen += 1
		else:
			if massnahmen >= eingriffe_nachweis_max:
				continue
			massnahmen += 1
		plan.append(ids[n])
	if plan.size() >= 2:
		plan.append(Kennungen.KEIN_EINGRIFF)
	return plan


## Rechnet alle geplanten Verläufe nacheinander bis [param halt], je auf einer frischen Kopie von
## [param zwischenstand], und gibt sie in Planreihenfolge zurück. Der Zwischenstand bleibt unberührt.
## Meldet nichts über [method NachweisPort.kontrolle_gestartet]: Der Aufruf gehört zu einem gezählten Versuch
## ([method KontrollVerwaltung.versuch_starten]), nicht zum Zurückstellen oder Planen (ADR-0015 Lücke 2).
func verlaeufe_rechnen(zwischenstand: KernFork, haupt_log: KommandoLog, halt: HaltMarke,
		ids: Array[int], arten: Array[StringName], nachweis: NachweisPort) -> Array[Kontrollverlauf]:
	var verlaeufe: Array[Kontrollverlauf] = []
	for eingriff_id: int in plaene(ids, arten):
		var fork: KernFork = KernFork.erzeugen(&"kontrolle", KernFork.KEIN_ERSATZ, zwischenstand.als_verlauf())
		var lauf: Kontrollverlauf = Kontrollverlauf.new(fork, haupt_log, eingriff_id, nachweis)
		lauf.rechnen(halt)
		verlaeufe.append(lauf)
	return verlaeufe
