## Ergebnis von `RegeldatenLader.laden` (ADR-0004 Key Interfaces).
## Bei einem Verstoß in Klasse A ist `regeln` null und `verstoss_a` gesetzt.
## Stellschrauben und Darstellung kommen mit den Stories der Stufen 4 bis 6 hinzu.
class_name LadeBefund
extends RefCounted

## Geprüfte Regeldaten; `null` bei einem Verstoß in Klasse A.
var regeln: Regeldaten = null
## Erster Verstoß in Klasse A; `null`, wenn die Regeldaten gültig sind.
var verstoss_a: Verstoss = null
## Meldungen, die den Start nicht blockieren (Stufen 5 und 6).
var protokoll: Array[Verstoss] = []


## true, wenn die Regeldaten gültig sind und ein `Regeldaten`-Objekt vorliegt.
func ist_gueltig() -> bool:
	return verstoss_a == null and regeln != null
