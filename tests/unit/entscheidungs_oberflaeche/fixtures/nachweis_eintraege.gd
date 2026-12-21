## Factory für Einträge der Nachweis-Lesesicht als [Ergebniskarte.Daten] (Entscheidungs-Oberfläche Stories 029 und 030).
## Die Texte stehen hier so, wie die String-Tabelle `nachweis.*` (`assets/data/darstellung/nachweis_texte.json`) und
## [NachweisSatz] sie für die Fälle der Nachweis-ACs liefern; die Grenzwerte der Akzeptanzkriterien („Plus · groß“,
## „120 TEU“, „+6 300,00 Geld in 8 h“, „Fenster 48 h“, „aufgelöst“) sind der Prüfgegenstand. Kein I/O, kein Zufall.
## Die Werte der Karte ([method werte_json]) folgen GDD nachweis.md Visual/Audio „Die Ergebniskarte“ und der Art Bible.
extends RefCounted

## Schmales Leerzeichen als Tausendertrenner (`nachweis.geld_tausender`).
const TAUSENDER: String = "\u202f"
## Echtes Minuszeichen U+2212 (`nachweis.geld_minus`).
const MINUS: String = "\u2212"


## Darstellungswerte der Karte als JSON-Text (Schema in [ErgebniskarteWerte]).
static func werte_json() -> String:
	return JSON.stringify({
		"grund": "#184C58", "schrift": "#ECE4D4", "schrift_leise": "#C8C0B0", "schrift_auf_pille": "#0C3440",
		"radius": 12, "rand": 16, "abstand": 8, "spalt": 8, "pille_umriss": 2, "pille_innen": 10,
		"pille_hoehe": 24, "pille_klein_hoehe": 20, "pille_breite": 128,
		"groesse_satz": 16, "groesse_pille": 14, "groesse_klein": 13,
		"rest_strich": 1.5, "rest_an": 3, "rest_aus": 3,
	})


## Die geprüften Darstellungswerte.
static func werte() -> ErgebniskarteWerte:
	return ErgebniskarteWerte.aus_text(werte_json())


## E1 aus Nachweis AC-6 mit `sp` = +2 (AC-63): `takt_setzen(A, 24 h → 12 h)`, Fenster 8 h, Umlauf 12 h, `ergebnis_BE` 630 000,
## `ursache` 1 (Δteu = +120, AC-19), Stufe +3 und damit „stärker als prognostiziert“. Mit Kerbe.
static func e1_ac6() -> Ergebniskarte.Daten:
	var d: Ergebniskarte.Daten = Ergebniskarte.Daten.new()
	d.art = Ergebniskarte.Art.EINGRIFF
	d.stufe = 3
	d.stufe_text = "Plus · groß"
	d.vergleich_text = "stärker als prognostiziert"
	d.satz = "Takt A von 24 h auf 12 h: 120 TEU mehr abgeliefert."
	d.zusaetze = ["Das Fenster war kürzer als ein Umlauf (8 h von 12 h); spätere Wirkung fehlt."]
	d.betrag_text = "+6" + TAUSENDER + "300,00 Geld in 8 h"
	d.kerbe = true
	return d


## Ein Ergebnis mit Stufe −2 (AC-63b).
static func minus_mittel() -> Ergebniskarte.Daten:
	var d: Ergebniskarte.Daten = Ergebniskarte.Daten.new()
	d.art = Ergebniskarte.Art.EINGRIFF
	d.stufe = -2
	d.stufe_text = "Minus · mittel"
	d.vergleich_text = "anders als prognostiziert"
	d.satz = "Schiffe auf B von 3 auf 2: 60 TEU weniger abgeliefert."
	d.betrag_text = MINUS + "1" + TAUSENDER + "200,00 Geld in 8 h"
	d.kerbe = true
	return d


## Ein Ergebnis mit Stufe 0 (AC-63b).
static func kaum_wirkung() -> Ergebniskarte.Daten:
	var d: Ergebniskarte.Daten = Ergebniskarte.Daten.new()
	d.art = Ergebniskarte.Art.EINGRIFF
	d.stufe = 0
	d.stufe_text = "kaum Wirkung"
	d.vergleich_text = "wie prognostiziert"
	d.satz = "Takt C von 12 h auf 10 h."
	d.betrag_text = "+40,00 Geld in 8 h"
	d.kerbe = true
	return d


## Das Fenster aus Nachweis AC-39 in Log-Reihenfolge, Rest zuletzt (AC-64): E1 `takt_setzen(A, 24 h → 12 h)` +10 000,
## 1 800 s später E2 als Rücknahme −200 000, Rest +190 000, „zusammen“ 0 mit Stufe 0. Die Stufen von E1, E2 und Rest legt
## AC-39 nicht fest; hier gewählt.
static func fenster_ac39() -> Array[Ergebniskarte.Daten]:
	var e1: Ergebniskarte.Daten = Ergebniskarte.Daten.new()
	e1.art = Ergebniskarte.Art.EINGRIFF
	e1.stufe = 1
	e1.stufe_text = "Plus · klein"
	e1.vergleich_text = "schwächer als prognostiziert"
	e1.satz = "Takt A von 24 h auf 12 h: galt nur 30 min, dann zurückgenommen."
	e1.betrag_text = "+100,00 Geld in 8 h"
	e1.kerbe = true
	var e2: Ergebniskarte.Daten = Ergebniskarte.Daten.new()
	e2.art = Ergebniskarte.Art.EINGRIFF
	e2.stufe = -2
	e2.stufe_text = "Minus · mittel"
	e2.vergleich_text = "wie prognostiziert"
	e2.satz = "Takt A von 12 h auf 24 h, Rücknahme."
	e2.betrag_text = MINUS + "2" + TAUSENDER + "000,00 Geld in 8 h"
	e2.kerbe = true
	var rest: Ergebniskarte.Daten = Ergebniskarte.Daten.new()
	rest.art = Ergebniskarte.Art.REST
	rest.stufe = 2
	rest.stufe_text = "Plus · mittel"
	rest.satz = "Die Rücknahme hob den ersten Eingriff auf."
	rest.betrag_text = "+1" + TAUSENDER + "900,00 Geld in 8 h"
	rest.zusammen_text = "zusammen:"
	rest.zusammen_stufe = 0
	rest.zusammen_stufe_text = "kaum Wirkung"
	rest.zusammen_betrag_text = "0,00 Geld"
	return [e1, e2, rest]


## E4 „nicht ermittelt (Grenze erreicht)“ aus Nachweis AC-30/AC-64, `eingriffe_nachweis_max` = 3, k = 3.
static func e4_grenze() -> Ergebniskarte.Daten:
	var d: Ergebniskarte.Daten = Ergebniskarte.Daten.new()
	d.art = Ergebniskarte.Art.NICHT_ERMITTELT
	d.nicht_ermittelt_text = "nicht ermittelt"
	d.satz = ("Schiffe auf B von 2 auf 3: In diesem Fenster hatten schon 3 Maßnahmen einen Nachweis. "
			+ "Die Wirkung steckt in Zusammenspiel/Markt.")
	return d


## Der Eintrag aus Nachweis AC-47 (AC-67): E1 `takt_setzen(A, …)`, A im selben Fenster aufgelöst; Stufe und Betrag, keine
## Bahn, keine Kerbe, Zusatz „aufgelöst“.
static func aufgeloest_ac47() -> Ergebniskarte.Daten:
	var d: Ergebniskarte.Daten = Ergebniskarte.Daten.new()
	d.art = Ergebniskarte.Art.EINGRIFF
	d.stufe = -1
	d.stufe_text = "Minus · klein"
	d.vergleich_text = "wie prognostiziert"
	d.satz = "Takt A von 24 h auf 12 h: 30 TEU weniger abgeliefert."
	d.zusaetze = ["aufgelöst"]
	d.betrag_text = MINUS + "450,00 Geld in 8 h"
	d.kerbe = false
	return d


## Der Eintrag aus Nachweis AC-55 (AC-67): E1 nach 9 Tagen Abwesenheit, Fensterlänge 172 800 s am Höchstwert („Fenster 48 h“).
static func fenster_48h_ac55() -> Ergebniskarte.Daten:
	var d: Ergebniskarte.Daten = Ergebniskarte.Daten.new()
	d.art = Ergebniskarte.Art.EINGRIFF
	d.stufe = 2
	d.stufe_text = "Plus · mittel"
	d.vergleich_text = "wie prognostiziert"
	d.satz = "Takt A von 24 h auf 12 h: 480 TEU mehr abgeliefert."
	d.zusaetze = ["Fenster 48 h"]
	d.betrag_text = "+25" + TAUSENDER + "200,00 Geld in 48 h"
	d.kerbe = true
	return d
