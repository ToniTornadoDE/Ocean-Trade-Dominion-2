## Formeln von Wirtschaft und Abrechnung: Erlös, nächster Stichtag, Periodennummer (Story 003,
## GDD Formulas, ADR-0005 §3, ADR-0001). Reine Funktionen ohne Zustand: Der Aufrufer liest
## Regeldaten und Weltdaten und übergibt sie als Parameter. Alles ist ganzzahlig. Die
## abrundende Division der Kernarithmetik steht in dieser Klasse an genau zwei Stellen:
## im Stichtagsindex und in der Periodennummer.
class_name WirtschaftFormeln
extends RefCounted

## Sekunden zwischen zwei Stichtagen (12 Stunden).
const STICHTAG_ABSTAND_S: int = 43200
## Versatz des ersten Stichtags eines Tages (06:00 Weltzeit).
const STICHTAG_VERSATZ_S: int = 21600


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
