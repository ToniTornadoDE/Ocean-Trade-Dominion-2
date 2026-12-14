## Behandlung des Ereignisses `fracht_entsteht` (Fracht Story 012, GDD Regeln 3 bis 5, Formulas
## `ziel`, `menge`, `abstand_s`, AC-3, AC-5, AC-11 bis AC-13; ADR-0005 §5, Phase 10).
##
## Je Hafen eintritt das Ereignis mit der `quelle` des Hafens. Es zieht bis zu drei Werte über
## `zufall_wert` mit den Indizes 3n, 3n + 1 und 3n + 2: `w0` (Ziel), `w1` (Menge) und `w2`
## (Abstand zum nächsten Ereignis). Gibt es kein Ziel (W = 0), bleiben `w0` und `w1` ungezogen; der
## Index n steigt trotzdem um 1. Nur Ganzzahlen; Divisionen über [Festkomma] in den Formeln.
class_name FrachtEntsteht
extends RefCounted

## Ereignisart-ID im Zufall und im Ereignisstrom (ADR-0005 §5, Liste der Arten).
const ART_ID: int = 2
## Rückgabe von [method behandeln], wenn kein Folgeereignis geplant wird.
const KEIN_FOLGEEREIGNIS: int = 0


## Behandelt ein `fracht_entsteht` von [param hafen] zur Weltzeit [param zeit_s] und gibt die Zeit
## des nächsten Ereignisses zurück, [constant KEIN_FOLGEEREIGNIS] bei wirksamem Aufkommen 0.
## [param zufall] ist `Callable(quelle: int, art: int, index: int) -> int`, [param regionen] die
## Region je Hafenkennung. Rechenfehler zählen in [param fehler].
static func behandeln(zustand: FrachtZustand, regeln: FrachtRegeln, regionen: Dictionary[int, int],
		hafen: int, zeit_s: int, zufall: Callable, fehler: Fehlerzaehler) -> int:
	var n: int = zustand.index_n(hafen)
	zustand.index_n_setzen(hafen, n + 1)
	var basis: int = 3 * n
	var anz_eff: Dictionary[int, int] = {}
	for h: int in regeln.haefen():
		anz_eff[h] = NachfrageFaktor.anz_eff(zustand, h, zeit_s, fehler)
	var wartend: Dictionary[int, int] = MengeRechnung.wartend_je_ziel(zustand, hafen)
	var faktor: int = regeln.wert(&"region_faktor")
	var deckel: int = regeln.wert(&"deckel_teu")
	# Vorprobe ohne Ziehung: W = 0 ruft `zufall_bereich` nicht auf, `w0` bleibt dann ungezogen.
	var probe: ZielWahl.Ergebnis = ZielWahl.waehlen(hafen, 0, anz_eff, regionen, wartend, faktor,
			deckel, Fehlerzaehler.new())
	if probe.gesamt > 0:
		var w0: int = int(zufall.call(hafen, ART_ID, basis))
		var wahl: ZielWahl.Ergebnis = ZielWahl.waehlen(hafen, w0, anz_eff, regionen, wartend, faktor,
				deckel, fehler)
		if wahl.hat_ziel():
			var w1: int = int(zufall.call(hafen, ART_ID, basis + 1))
			var menge: int = MengeRechnung.menge(w1, wartend.get(wahl.ziel, 0), regeln, fehler)
			if menge >= 1:
				zustand.ladung_anlegen(hafen, wahl.ziel, menge, 0, hafen, zeit_s)
	var auf_eff: int = NachfrageFaktor.auf_eff(zustand, hafen, zeit_s, fehler)
	if auf_eff <= 0:
		return KEIN_FOLGEEREIGNIS
	var w2: int = int(zufall.call(hafen, ART_ID, basis + 2))
	return zeit_s + AbstandRechnung.abstand_s(auf_eff, w2, regeln, fehler)
