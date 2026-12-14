## Grund der Lage einer Linie (Liniennetz Story 020, GDD Formulas `lage`, Output Range,
## TR-liniennetz-008, ADR-0005 §3).
##
## Reine Funktion wie [LageUrteil]: Der Grund wird gelesen, nie gespeichert, und die Funktion
## schreibt nirgends. Bei `HINKT` und `UNTERBESETZT` ist er `ABSTAENDE`, wenn die Fenster- oder
## die Frühurteil-Bedingung einer Richtung gilt, sonst `STILLSTAND`; bei allen anderen Lagen `KEINE`.
class_name LageGrund
extends RefCounted

## Gründe der Lage. `KEINE` steht für „kein Grund“ und ist ein Aufzählungswert, kein Zeitwert.
enum Grund { KEINE, ABSTAENDE, STILLSTAND }


## Liefert den Grund zur bereits berechneten [param lage] ([method LageUrteil.lage]). Die übrigen
## Parameter sind dieselben wie dort; [param t_jetzt] braucht der Grund nicht, weil der
## Stillstand nur übrig bleibt, wenn keine Abstandsbedingung gilt.
static func grund(lage: LageUrteil.Lage, hin: RichtungZustand, zurueck: RichtungZustand,
		takt_s: int, fenster_n: int, schwelle_pm: int) -> Grund:
	if lage != LageUrteil.Lage.HINKT and lage != LageUrteil.Lage.UNTERBESETZT:
		return Grund.KEINE
	if LageUrteil.abstaende_zu_langsam(hin.abstaende, takt_s, fenster_n, schwelle_pm) \
			or LageUrteil.abstaende_zu_langsam(zurueck.abstaende, takt_s, fenster_n, schwelle_pm):
		return Grund.ABSTAENDE
	return Grund.STILLSTAND
