## Formeln des Nachweises `fenster_delta`, Ergebnis je Eingriff und Rest je Messwert (GDD nachweis.md Formel
## „fenster_delta und Ergebnis je Messwert“, Story nachweis/010, TR-nachweis-003, TR-nachweis-011). Reine
## Ganzzahl-Funktionen ohne Zustand. Die Ergebnisformeln gehören dem Kern ([KontrollPlaner]); hier werden sie je
## Messwert angewandt. Der Nachweis schätzt nie einen Wert: Gültigkeit prüft Story 014, nicht diese Formeln.
class_name NachweisErgebnis
extends RefCounted

## Messwertarten, je Art ein `fenster_delta`.
const ART_BETRIEBSERGEBNIS: StringName = &"betriebsergebnis"
const ART_TEU: StringName = &"teu"
const ART_BETRIEBSKOSTEN: StringName = &"betriebskosten"
const ART_WARTEZEIT_KAI_S: StringName = &"wartezeit_kai_s"
const ART_FRACHT_WARTEND_TEU: StringName = &"fracht_wartend_teu"
## Fehlerart beim FehlerPort für eine unbekannte Messwertart.
const ART_UNBEKANNTE_MESSWERTART: StringName = &"nachweis_unbekannte_messwertart"
## Alle Arten in fester Reihenfolge.
const ARTEN: Array[StringName] = [
	ART_BETRIEBSERGEBNIS, ART_TEU, ART_BETRIEBSKOSTEN, ART_WARTEZEIT_KAI_S, ART_FRACHT_WARTEND_TEU,
]


## `fenster_delta(art, X)` eines Verlaufs: Flusswerte als `ende − zwischen`, `betriebsergebnis` als Differenz der
## Fensterdeltas von Erlös und Betrieb, `fracht_wartend_teu` als Bestand am Fensterende (der Wert am Zwischenstand
## geht nicht ein). Eine unbekannte [param art] gibt 0 und zählt einen Fehler in [param fehler].
static func fenster_delta(art: StringName, zwischen: Messwerte, ende: Messwerte, fehler: FehlerPort) -> int:
	match art:
		ART_BETRIEBSERGEBNIS:
			return (ende.erloes - zwischen.erloes) - (ende.betriebskosten - zwischen.betriebskosten)
		ART_TEU:
			return ende.teu_abgeliefert - zwischen.teu_abgeliefert
		ART_BETRIEBSKOSTEN:
			return ende.betriebskosten - zwischen.betriebskosten
		ART_WARTEZEIT_KAI_S:
			return ende.wartezeit_kai_s - zwischen.wartezeit_kai_s
		ART_FRACHT_WARTEND_TEU:
			return ende.fracht_wartend_teu
	fehler.melden(ART_UNBEKANNTE_MESSWERTART, 0)
	return 0


## `ergebnis_v,i = fenster_delta(v, Haupt) − fenster_delta(v, Kontrolle_i)` ([method KontrollPlaner.ergebnis]).
static func ergebnis(delta_haupt: int, delta_kontrolle: int) -> int:
	return KontrollPlaner.ergebnis(delta_haupt, delta_kontrolle)


## Ergebnisse je Kontrollverlauf in Reihenfolge von [param delta_kontrollen] ([method KontrollPlaner.ergebnisse]).
static func ergebnisse(delta_haupt: int, delta_kontrollen: Array[int]) -> Array[int]:
	return KontrollPlaner.ergebnisse(delta_haupt, delta_kontrollen)


## `rest_v = (fenster_delta(v, Haupt) − fenster_delta(v, OhneAlle)) − Σ ergebnis_v,i`; 0 bei weniger als zwei
## Ergebnissen ([method KontrollPlaner.rest]).
static func rest(delta_haupt: int, delta_ohne_alle: int, einzelergebnisse: Array[int]) -> int:
	return KontrollPlaner.rest(delta_haupt, delta_ohne_alle, einzelergebnisse)
