## Formeln von Wirtschaft und Abrechnung: Erlös, nächster Stichtag, Periodennummer (Story 003)
## und Betriebskosten der Periode (Story 004; GDD Formulas, ADR-0005 §3, ADR-0001). Reine
## Funktionen ohne Zustand: Der Aufrufer liest Regeldaten und Weltdaten und übergibt sie als
## Parameter. Alles ist ganzzahlig. Die
## abrundende Division der Kernarithmetik steht in dieser Klasse an genau zwei Stellen:
## im Stichtagsindex und in der Periodennummer. Die Betriebskosten runden mit `rund_div`.
class_name WirtschaftFormeln
extends RefCounted

## Sekunden zwischen zwei Stichtagen (12 Stunden).
const STICHTAG_ABSTAND_S: int = 43200
## Versatz des ersten Stichtags eines Tages (06:00 Weltzeit).
const STICHTAG_VERSATZ_S: int = 21600
## Sekunden eines Tages; Teiler der Betriebskosten.
const TAG_S: int = 86400
## Art der Fehlermeldung, wenn Flotte und Kaufmarken einer Klasse nicht zusammenpassen.
const ART_BETRIEB_MARKEN: StringName = &"betrieb_marken"


## Erlös je TEU: `grund + je_sm · distanz`. `distanz` ist 0, wenn Herkunft gleich Ziel ist oder
## das Paar fehlt; dann zählt nur der Grundanteil. Rein: ändert weder Zustand noch Fehlerzähler.
static func erloes_je_teu(grund: int, je_sm: int, distanz: int) -> int:
	return grund + je_sm * distanz


## Erlös einer Ablieferung: `menge · je_teu`. Rein, ohne Division.
static func erloes(menge: int, je_teu: int) -> int:
	return menge * je_teu


## Sekunde des nächsten Stichtags nach `t`: `k = ab_div(t + 21600, 43200)`, Ergebnis
## `43200 · k + 21600`. In der Stichtagssekunde selbst liefert sie den folgenden Stichtag.
static func naechster_stichtag(t: int, fehler: Fehlerzaehler) -> int:
	var k: int = Festkomma.ab_div(t + STICHTAG_VERSATZ_S, STICHTAG_ABSTAND_S, fehler)
	return STICHTAG_ABSTAND_S * k + STICHTAG_VERSATZ_S


## Nummer der Periode, die am Stichtag `t_stichtag` endet: Stichtagsindex plus 1.
static func periode_nr(t_stichtag: int, fehler: Fehlerzaehler) -> int:
	return Festkomma.ab_div(t_stichtag, STICHTAG_ABSTAND_S, fehler) + 1


## Betriebskosten der Periode `t_s` bis `t_e` (Rohzahl Geld). Je Klasse c gilt
## `sekunden_c = max(0, n_c · (t_e − t_s) − Σ (t_m − t_s))`; das Ergebnis ist
## `rund_div(Σ_c sekunden_c · betriebskosten_tag_c, 86400)`, einmal auf der Summe gerundet, daher
## unabhängig von der Reihenfolge der Klassen.
## [param flotte] bildet Klasse auf Schiffszahl `n_c` ab, [param kaufmarken] sind die Marken der
## Periode, [param betriebskosten_tag] bildet Klasse auf Kosten je Tag ab (fehlt sie, zählt 0).
## Passen Flotte und Kaufmarken einer Klasse nicht zusammen (mehr Marken als Schiffe oder negative
## Sekunden), gilt `sekunden_c = 0` und [param senke] meldet je betroffene Klasse einen Fehler.
static func betrieb_periode(flotte: Dictionary[StringName, int], kaufmarken: Array[Kaufmarke],
		t_s: int, t_e: int, betriebskosten_tag: Dictionary[StringName, int],
		senke: FehlerPort) -> int:
	var dauer: int = t_e - t_s
	var klassen: Array[StringName] = []
	var marken_anzahl: Dictionary[StringName, int] = {}
	var marken_summe: Dictionary[StringName, int] = {}
	for k: StringName in flotte:
		klassen.append(k)
	for m: Kaufmarke in kaufmarken:
		if not klassen.has(m.klasse):
			klassen.append(m.klasse)
		marken_anzahl[m.klasse] = marken_anzahl.get(m.klasse, 0) + 1
		marken_summe[m.klasse] = marken_summe.get(m.klasse, 0) + (m.kaufsekunde - t_s)
	var summe: int = 0
	for c: StringName in klassen:
		var n: int = flotte.get(c, 0)
		var sekunden: int = n * dauer - marken_summe.get(c, 0)
		if marken_anzahl.get(c, 0) > n or sekunden < 0:
			senke.melden(ART_BETRIEB_MARKEN, 0)
			sekunden = 0
		summe = GeldRechnung.geld_addieren(summe, sekunden * betriebskosten_tag.get(c, 0), senke)
	return Festkomma.rund_div(summe, TAG_S, senke.zaehler())


## Zinsen der Periode (Story 005): `zinsbasis = schuld + max(0, −kasse_nach_saldo)`, Ergebnis
## `min(rund_div(zinsbasis · zins_bp, 10000), rund_div(erloese_periode · zinsdeckel_pm, 1000))`.
## Der Deckel macht Leerlauf zinsfrei. Größtes Produkt 2 · 10^18 liegt unter 2^63.
static func zinsen(schuld: int, kasse_nach_saldo: int, erloese_periode: int, zins_bp: int,
		zinsdeckel_pm: int, fehler: Fehlerzaehler) -> int:
	var basis: int = schuld + maxi(0, -kasse_nach_saldo)
	var zins: int = Festkomma.rund_div(basis * zins_bp, 10000, fehler)
	var deckel: int = Festkomma.rund_div(erloese_periode * zinsdeckel_pm, 1000, fehler)
	return mini(zins, deckel)


## Automatische Tilgung (Story 005): 0 bei `saldo` ≤ 0, `schuld` = 0 oder `kasse_nach_zinsen` ≤ 0,
## sonst `min(rund_div(saldo · tilgung_pm, 1000), schuld, kasse_nach_zinsen)`. Kasse und Schuld
## bleiben damit nach der Tilgung ≥ 0.
static func tilgung(saldo: int, schuld: int, kasse_nach_zinsen: int, tilgung_pm: int,
		fehler: Fehlerzaehler) -> int:
	if saldo <= 0 or schuld <= 0 or kasse_nach_zinsen <= 0:
		return 0
	return mini(mini(Festkomma.rund_div(saldo * tilgung_pm, 1000, fehler), schuld),
			kasse_nach_zinsen)


## Flottenwert (Story 005): `Σ_c n_c · kaufpreis_c`. Eine Klasse ohne Kaufpreis zählt 0. Die
## Summe sättigt bei Überlauf und meldet über [param senke].
static func flottenwert(flotte: Dictionary[StringName, int],
		kaufpreis: Dictionary[StringName, int], senke: FehlerPort) -> int:
	var summe: int = 0
	for c: StringName in flotte:
		summe = GeldRechnung.geld_addieren(summe, flotte[c] * kaufpreis.get(c, 0), senke)
	return summe


## Kreditrahmen (Story 005): `rund_div(flottenwert · rahmen_pm, 1000)`, höchste erlaubte Schuld.
static func kreditrahmen(flottenwert_roh: int, rahmen_pm: int, fehler: Fehlerzaehler) -> int:
	return Festkomma.rund_div(flottenwert_roh * rahmen_pm, 1000, fehler)
