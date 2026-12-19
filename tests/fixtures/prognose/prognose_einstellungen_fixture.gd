## Fixture der Klasse-B-Einstellungen der Prognose für Tests, die einen Lauf brauchen (GDD prognose.md, Start-Werte aus
## `P0`). Baut [PrognoseEinstellungen] aus Werten, ohne Datei-I/O. Die Werte der Messpunkte sind ersetzbar (kurze Läufe).
extends RefCounted

const P0: GDScript = preload("res://tests/fixtures/prognose/prognose_p0.gd")
const WA: GDScript = preload("res://tests/fixtures/prognose/prognose_wa_double.gd")
const SCHLUESSEL: Array[String] = ["prognose.lohnt.sofort", "prognose.lohnt.bald", "prognose.lohnt.halber_tag",
		"prognose.lohnt.morgen", "prognose.lohnt.uebermorgen", "prognose.lohnt.sechs", "prognose.lohnt.sieben"]


## Einstellungen mit [param messpunkte_s] (Vorgabe: die fünf des GDD); der Horizont ist der letzte Messpunkt.
static func einstellungen(messpunkte_s: Array[int] = []) -> PrognoseEinstellungen:
	var m: Array[int] = messpunkte_s if not messpunkte_s.is_empty() else P0.MESSPUNKTE_S.duplicate()
	var lohnt: Array[StringName] = []
	for i: int in m.size():
		lohnt.append(StringName(SCHLUESSEL[i]))
	return PrognoseEinstellungen.aus_werten({
		&"horizont_s": m[m.size() - 1],
		&"messpunkte_s": m,
		&"messpunkte_lohnt": lohnt,
		&"stufe_klein_pm": P0.SCHWELLEN_PM[0],
		&"stufe_mittel_pm": P0.SCHWELLEN_PM[1],
		&"stufe_gross_pm": P0.SCHWELLEN_PM[2],
		&"ablage_max": P0.ABLAGE_MAX,
		&"abschluesse_max": P0.ABSCHLUESSE_MAX,
	})


## Verdrahtet [param p] vollständig: Einstellungen, `bk_min` aus `P0` und eine Quelle-Fabrik (Vorgabe: Basis und Kandidaten
## ohne Wirkung, also `delta` 0) mit einer Uhr, die je Aufruf 1 000 µs zählt.
static func verdrahten(p: Prognose, messpunkte_s: Array[int] = [], quelle_fabrik: Callable = Callable(),
		uhr: Callable = Callable()) -> void:
	p.einstellungen_setzen(einstellungen(messpunkte_s))
	p.bk_min_setzen(P0.BK_MIN)
	p.messung_verdrahten(quelle_fabrik if quelle_fabrik.is_valid() else _ohne_wirkung, uhr)


static func _ohne_wirkung(_fork: KernFork) -> PrognoseWertQuelle:
	return WA.linear(0, 0, 0)
