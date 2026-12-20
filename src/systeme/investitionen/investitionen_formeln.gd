## Reine Formeln von Investitionen und Netzstile (Story investitionen/003, GDD Formulas „Preis je Kaufart“,
## „Regionspreis“ und „Stilmaß“, AC-1, AC-2, AC-5, TR-investitionen-011 und -013, ADR-0005 Abschnitt 3, ADR-0001).
##
## Nur statische Funktionen über Ganzzahlen: kein Zustand, kein Fließkomma, keine Wirkung auf Zähler oder Fehlerzähler
## des Kerns. Die einzige Division ist [method Festkomma.rund_div] mit einem lokalen Fehlerzähler; Divisor und
## Überlaufgrenze sind durch die Ladeprüfung der [InvestitionenRegeldaten] gesichert. Werte anderer Systeme (Schiffspreis
## der Klasse, `aktuell` der Kais, Hafenfolgen der aktiven eigenen Linien) kommen als Argumente herein.
class_name InvestitionenFormeln
extends RefCounted

## Teiler der Promille-Skala.
const PROMILLE: int = 1000
## Kennung „kein Preis“: Rückgabe von [method kaufpreis_kai], wenn die Vorbedingung `zahl > aktuell` verletzt ist.
## Gültige Preise sind immer größer als 0.
const PREIS_UNGUELTIG: int = -1
## Etikett des Stilmaßes unterhalb der Mindestgrößen.
const ETIKETT_ZU_KLEIN: String = "zu klein"
## Etikett unter `stil_direkt_max_pm`.
const ETIKETT_DIREKT: String = "Direkt"
## Etikett zwischen den beiden Grenzen.
const ETIKETT_GEMISCHT: String = "gemischt"
## Etikett ab `stil_hub_min_pm`.
const ETIKETT_HUB: String = "Hub"


## `kaufpreis_von(schiff, klasse)`: der Preis der Klasse aus den Weltdaten, unverändert.
static func kaufpreis_schiff(preis_klasse: int) -> int:
	return preis_klasse


## `kaufpreis_von(linie)`: `linie_preis`, unabhängig von der Hafenfolge.
static func kaufpreis_linie(regeldaten: InvestitionenRegeldaten) -> int:
	return regeldaten.linie_preis()


## `kaufpreis_von(kai, hafen, zahl)` = `kai_preis · (zahl − aktuell)`. Vorbedingung: `zahl > aktuell`; die Prüfung der
## Kommandos lehnt sonst vorher mit `kein_rueckbau` ab. Bei verletzter Vorbedingung liefert die Funktion
## [constant PREIS_UNGUELTIG] statt eines Preises, nie 0.
static func kaufpreis_kai(regeldaten: InvestitionenRegeldaten, aktuell: int, zahl: int) -> int:
	if zahl <= aktuell:
		return PREIS_UNGUELTIG
	return regeldaten.kai_preis() * (zahl - aktuell)


## `kaufpreis_von(region)` = [method region_preis] für `n` schon erschlossene Regionen.
static func kaufpreis_region(regeldaten: InvestitionenRegeldaten, n: int) -> int:
	return region_preis(regeldaten, n)


## `region_preis(n)`: `region_basis` für n = 1, danach `rund_div(vorher · region_faktor_pm, 1000)` je Schritt. Ein `n`
## unter 1 gilt als 1 (entfernte Heimatregion, GDD Formulas). Vorbedingung: `n` höchstens `regionen_zahl − 1`; das
## prüft der Aufrufer (Story 007, „region_erschlossen“), die Funktion kennt die Regionenzahl nicht. Die Ladeprüfung
## sichert, dass bis dahin kein Glied 10^13 übersteigt.
static func region_preis(regeldaten: InvestitionenRegeldaten, n: int) -> int:
	# Lokaler Zähler: Divisor 1000 ist nie 0 und die Glieder laufen nicht über; er bleibt 0 und wird verworfen,
	# damit eine Lesung den Fehlerzähler E des Kerns nicht berührt.
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var preis: int = regeldaten.region_basis()
	for _schritt: int in maxi(n - 1, 0):
		preis = Festkomma.rund_div(preis * regeldaten.region_faktor_pm(), PROMILLE, fehler)
	return preis


## `hub_pm` über den Hafenfolgen der aktiven eigenen Linien (auch ohne Schiffe). Ein Hafen zählt je Linie einmal, auch
## wenn er doppelt in der Folge steht. Ungültig (L unter `stil_min_linien` oder P unter `stil_min_haefen`) ergibt 0,
## sonst `rund_div(1000 · T, L)` mit T als größtem Hafengrad.
static func hub_pm(regeldaten: InvestitionenRegeldaten, folgen: Array[PackedInt32Array]) -> int:
	var linien: int = folgen.size()
	var grad: Dictionary = {}
	for folge: PackedInt32Array in folgen:
		var in_linie: Dictionary = {}
		for hafen: int in folge:
			if not in_linie.has(hafen):
				in_linie[hafen] = true
				grad[hafen] = int(grad.get(hafen, 0)) + 1
	if linien < regeldaten.stil_min_linien() or linien == 0 or grad.size() < regeldaten.stil_min_haefen():
		return 0
	var t: int = 0
	for hafen: int in grad:
		t = maxi(t, grad[hafen] as int)
	# Lokaler Zähler verworfen: `linien` ist hier größer als 0, E des Kerns bleibt unberührt.
	return Festkomma.rund_div(PROMILLE * t, linien, Fehlerzaehler.new())


## Etikett zur Zahl `hub_pm`: 0 heißt „zu klein“, unter `stil_direkt_max_pm` „Direkt“, ab `stil_hub_min_pm` „Hub“,
## sonst „gemischt“.
static func stil_etikett(regeldaten: InvestitionenRegeldaten, hub_pm_wert: int) -> String:
	if hub_pm_wert == 0:
		return ETIKETT_ZU_KLEIN
	if hub_pm_wert < regeldaten.stil_direkt_max_pm():
		return ETIKETT_DIREKT
	if hub_pm_wert >= regeldaten.stil_hub_min_pm():
		return ETIKETT_HUB
	return ETIKETT_GEMISCHT
