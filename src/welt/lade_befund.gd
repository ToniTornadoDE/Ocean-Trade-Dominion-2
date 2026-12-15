## Ergebnis von `RegeldatenLader.laden` (ADR-0004 Key Interfaces).
## Bei einem Verstoß in Klasse A ist `regeln` null und `verstoss_a` gesetzt.
## Stellschrauben und Darstellung kommen mit den Stories der Stufen 4 bis 6 hinzu.
class_name LadeBefund
extends RefCounted

## Geprüfte Regeldaten; `null` bei einem Verstoß in Klasse A.
var regeln: Regeldaten = null
## Erster Verstoß in Klasse A; `null`, wenn die Regeldaten gültig sind.
var verstoss_a: Verstoss = null
## Geltende Stellschrauben von Brennpunkte und Maßnahmen (Klasse B): die der aktiven Datei, sonst die der
## Vorgaben. `null`, wenn kein Text der Klasse B übergeben wurde oder die Regeldaten ungültig sind.
var brennpunkte_regeln: BrennpunkteRegeln = null
## Geprüfte Regeldaten von Ereignisse (Abschnitt `ereignisse`). `null`, wenn das Bündel den Abschnitt nicht
## trägt oder ungültig ist.
var ereignis_regeln: EreignisRegeln = null
## Geprüfte Regeldaten der Fachsysteme (Story 030, Abschnitte `schiffe`, `engpass`, `fracht`, `liniennetz`,
## `wirtschaft`). Je `null`, wenn das Bündel den Abschnitt nicht trägt oder die Regeldaten ungültig sind.
var schiffe_regeldaten: SchiffeRegeldaten = null
var engpass_regeldaten: EngpassRegeldaten = null
var fracht_regeln: FrachtRegeln = null
var liniennetz_regeldaten: LiniennetzRegeldaten = null
var wirtschaft_regeldaten: WirtschaftRegeldaten = null
## Geprüfte Regeldaten von Reederei-Identität (Abschnitt `identitaet`, `spieler_heimathafen`); `null` wie die übrigen.
var identitaet_regeldaten: IdentitaetRegeldaten = null
## Meldungen, die den Start nicht blockieren (Stufen 5 und 6).
var protokoll: Array[Verstoss] = []


## true, wenn die Regeldaten gültig sind und ein `Regeldaten`-Objekt vorliegt.
func ist_gueltig() -> bool:
	return verstoss_a == null and regeln != null
