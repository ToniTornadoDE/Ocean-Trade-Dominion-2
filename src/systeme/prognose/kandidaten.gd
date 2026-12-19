## Kandidaten eines Laufs (GDD prognose.md, Regeln 1 und 2; TR-prognose-001; ADR-0006 §2). Die Prognose erzeugt und
## prüft keine Kandidaten: Die Oberfläche liefert sie geprüft und ungefiltert in Anzeigereihenfolge. Hier wird nur
## verworfen, was keine Prognose bekommt (Investitionen, `linie_aufloesen`, Kommandos fremder Besitzer, also die KI),
## und danach auf die ersten `massnahmen_je_brennpunkt` begrenzt. Reine Funktionen, kein `kommando_pruefen`, kein Fork.
## Das Filtern im Aufruf zählt nicht als Rechnen (ADR-0006 §2).
class_name PrognoseKandidaten
extends RefCounted

## Kommandoarten mit Prognose: die Maßnahmen von Brennpunkte und Maßnahmen (GDD Regel 1). Alles andere bekommt keine.
## Als Namen, nicht über die Klassen der Fachsysteme (ADR-0005 §8: Prognose liest nur Lesesichten).
const ARTEN_MIT_PROGNOSE: Array[StringName] = [&"takt_setzen", &"schiffszahl_setzen", &"grundsatz_setzen"]


## Die Kandidaten, die ein Lauf rechnet: aus [param geliefert] zuerst die Kommandos mit Prognose (Art aus
## [constant ARTEN_MIT_PROGNOSE], Besitzer [constant Prognose.BESITZER]), dann die ersten [param massnahmen_max] in
## Lieferreihenfolge. Eine neue Liste mit denselben Kommando-Objekten; die Eingabe bleibt unverändert. Leer heißt:
## Es startet kein Lauf. Ein Wert von [param massnahmen_max] unter 1 ergibt eine leere Liste.
static func filtern(geliefert: Array[Kommando], massnahmen_max: int) -> Array[Kommando]:
	var ergebnis: Array[Kommando] = []
	for k: Kommando in geliefert:
		if ergebnis.size() >= massnahmen_max:
			break
		if hat_prognose(k):
			ergebnis.append(k)
	return ergebnis


## Bekommt [param kommando] eine Prognose? Art in [constant ARTEN_MIT_PROGNOSE] und Besitzer Spieler.
static func hat_prognose(kommando: Kommando) -> bool:
	return kommando != null and kommando.besitzer == Prognose.BESITZER and ARTEN_MIT_PROGNOSE.has(kommando.art)


## Zahl der Forks, die ein Lauf für [param geliefert] anlegt: 0 ohne Kandidat, sonst einer je Kandidat plus der
## Basis-Fork (GDD Regel 3). Bei 3 Kandidaten sind es 4.
static func fork_anzahl(geliefert: Array[Kommando], massnahmen_max: int) -> int:
	var n: int = filtern(geliefert, massnahmen_max).size()
	return 0 if n == 0 else n + 1
