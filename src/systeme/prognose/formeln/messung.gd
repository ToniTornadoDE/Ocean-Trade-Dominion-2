## Formeln der Prognose am Messpunkt (GDD prognose.md: `erl`/`be`, `delta`, `basis_m`; TR-prognose-004). Reine
## Ganzzahl-Funktionen über `wert_kumuliert` im Fork ([PrognoseWertQuelle]); kein Fließkomma, Divisionen über
## [method Festkomma.rund_div]. Eine Quelle gehört zu einem Fork; `start_s` ist die Startsekunde des Laufs, `m` der
## Messpunkt in Sekunden ab Start. Gemessen wird in der Sekunde `start_s + m` nach allen Ereignissen (Story 009).
class_name PrognoseMessung
extends RefCounted

## Klemme von `delta` und `basis_m`, unter 2^53 (wie im Nachweis).
const DECKEL: int = 9_000_000_000_000_000
## Sekunden je Tag (Nenner der Betriebsrechnung in `basis_m`).
const SEKUNDEN_JE_TAG: int = 86_400
const _INT_MAX: int = 9_223_372_036_854_775_807
const _INT_MIN: int = -9_223_372_036_854_775_807 - 1


## Erlöse seit Laufstart: `wert_kumuliert(erloes, start_s + m) − wert_kumuliert(erloes, start_s)`.
static func erl(quelle: PrognoseWertQuelle, start_s: int, m: int) -> int:
	return _differenz(quelle.wert_kumuliert(PrognoseWertQuelle.ART_ERLOES, start_s + m),
			quelle.wert_kumuliert(PrognoseWertQuelle.ART_ERLOES, start_s))


## Betriebsergebnis seit Laufstart, wie [method erl] mit der Art `betriebsergebnis`.
static func be(quelle: PrognoseWertQuelle, start_s: int, m: int) -> int:
	return _differenz(quelle.wert_kumuliert(PrognoseWertQuelle.ART_BETRIEBSERGEBNIS, start_s + m),
			quelle.wert_kumuliert(PrognoseWertQuelle.ART_BETRIEBSERGEBNIS, start_s))


## Ist der Messpunkt [param m] gültig (GDD Edge Case „Wert an einem Messpunkt ungültig“)? Falsch, sobald `wert_gueltig` einer
## Art (`erloes`, `betriebsergebnis`) in der Messsekunde `start_s + m` für Basis oder Kandidat falsch meldet (gesättigter
## Summand). Kumulierte Summen fallen nie: Ist ein Messpunkt ungültig, sind es alle späteren auch. Der Rechner schätzt nie einen Wert.
static func messpunkt_gueltig(kandidat: PrognoseWertQuelle, basis: PrognoseWertQuelle, start_s: int, m: int) -> bool:
	for quelle: PrognoseWertQuelle in [basis, kandidat]:
		for art: StringName in [PrognoseWertQuelle.ART_ERLOES, PrognoseWertQuelle.ART_BETRIEBSERGEBNIS]:
			if not quelle.wert_gueltig(art, start_s + m):
				return false
	return true


## Wirkung des Kandidaten am Messpunkt: `clamp(be(k, m) − be(Basis, m), −DECKEL, +DECKEL)`, ohne Überlauf.
static func delta(kandidat: PrognoseWertQuelle, basis: PrognoseWertQuelle, start_s: int, m: int) -> int:
	return clampi(_differenz(be(kandidat, start_s, m), be(basis, start_s, m)), -DECKEL, DECKEL)


## Bezug der Stufe: `max(min(erl, DECKEL), max(1, rund_div(m · bk_min, 86 400)))`. Nie 0; `erl` unter 0 zählt
## nicht (Erlöse sind nie negativ). [param fehler] zählt eine Division durch 0 (hier nie).
static func basis_m(m: int, erl_basis: int, bk_min: int, fehler: Fehlerzaehler) -> int:
	var betrieb: int = maxi(1, Festkomma.rund_div(m * bk_min, SEKUNDEN_JE_TAG, fehler))
	return maxi(mini(erl_basis, DECKEL), betrieb)


# a − b, bei Überlauf aus int64 auf den größten oder kleinsten Wert gesättigt (die Klemme folgt danach).
static func _differenz(a: int, b: int) -> int:
	if b < 0 and a > _INT_MAX + b:
		return _INT_MAX
	if b > 0 and a < _INT_MIN + b:
		return _INT_MIN
	return a - b
