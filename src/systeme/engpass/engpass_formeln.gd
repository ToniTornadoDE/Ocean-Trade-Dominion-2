## Reine Ganzzahl-Formeln von Engpass und Grundsätze (Engpass Story 002, TR-engpass-005,
## TR-engpass-008; GDD Formulas `schwere_pm`, `kurz_teu`, `kai_last_pm und kais_noetig`).
## Alle Funktionen sind statisch, lesen keinen Zustand und ändern keinen. Divisionen laufen
## über `Festkomma.rund_div`; einzige Ausnahme ist `kais_noetig` mit abrundender Division
## nach Addition von `86400 − 1`. Regeldaten kommen als Parameter, nie als Literale.
class_name EngpassFormeln
extends RefCounted

## Sekunden je Tag (GDD Formel `kai_last_pm`); Bezugsgröße, kein Regeldatenwert.
const TAG_S: int = 86400
## Promille-Faktor aller Lastwerte.
const PROMILLE: int = 1000


## Rangwert eines Engpasses in Promille (GDD `schwere_pm`). `stau_alter_s` ist
## `jetzt − stau_seit`. Kai-Grund besteht bei nicht leerer Warteschlange und
## `stau_alter_s >= stau_dauer_s`; Umstieg-Grund bei `wartend_b >= umstieg_grenze_teu`.
## Ergebnis ist das Maximum beider Teile, 0 ohne Grund.
static func schwere_pm(stau_alter_s: int, warteschlange_nicht_leer: bool, wartend_b: int,
		regeldaten: EngpassRegeldaten, fehler: Fehlerzaehler) -> int:
	var kai: int = 0
	if warteschlange_nicht_leer and stau_alter_s >= regeldaten.stau_dauer_s:
		kai = Festkomma.rund_div(stau_alter_s * PROMILLE, regeldaten.stau_dauer_s, fehler)
	var umstieg: int = 0
	if wartend_b >= regeldaten.umstieg_grenze_teu:
		umstieg = Festkomma.rund_div(wartend_b * PROMILLE, regeldaten.umstieg_grenze_teu, fehler)
	return maxi(kai, umstieg)


## Geplante Kai-Auslastung in Promille (GDD `kai_last_pm`):
## `rund_div(anlaeufe_tag · halt_s · 1000, 86400 · kais)`.
static func kai_last_pm(anlaeufe_tag: int, halt_s: int, kais: int, fehler: Fehlerzaehler) -> int:
	return Festkomma.rund_div(anlaeufe_tag * halt_s * PROMILLE, TAG_S * kais, fehler)


## Kleinste Kaizahl mit höchstens 1000 ‰ (GDD `kais_noetig`): abrundende Division von
## `anlaeufe_tag · halt_s + 86400 − 1` durch 86400. Beide Operanden sind nicht negativ.
static func kais_noetig(anlaeufe_tag: int, halt_s: int) -> int:
	return _ab_div(anlaeufe_tag * halt_s + TAG_S - 1, TAG_S)


## Liegezeit bei `kurz_laden` in Sekunden (GDD `kurz_teu`):
## `grund_s + je_teu_s · (geloescht_teu + min(geladen_teu, kurz_teu))`.
static func liegezeit_kurz_s(geloescht_teu: int, geladen_teu: int, grund_s: int, je_teu_s: int,
		regeldaten: EngpassRegeldaten) -> int:
	return grund_s + je_teu_s * (geloescht_teu + mini(geladen_teu, regeldaten.kurz_teu))


# Abrundende Ganzzahldivision für a >= 0 und d > 0. Im Festkomma-Modul gibt es sie
# noch nicht; GDScript teilt Ganzzahlen von null weg, das ist hier Abrunden.
static func _ab_div(a: int, d: int) -> int:
	return a / d
