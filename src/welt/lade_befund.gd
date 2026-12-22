## Ergebnis von `RegeldatenLader.laden` (ADR-0004 Key Interfaces).
## Bei einem Verstoß in Klasse A ist `regeln` null und `verstoss_a` gesetzt.
## Die Stellschrauben der Stufen 4 und 5 stehen in `brennpunkte_regeln`; die Darstellung (Stufe 6) gehört
## nicht zum Befund, sie liest `Darstellung.aus_text`.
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
## Geprüfte Regeldaten von Investitionen und Netzstile (Abschnitt `investitionen`, Story investitionen/002); `null` wie die
## übrigen. Der Host reicht sie an das System und `kais_max` an Engpass.
var investitionen_regeldaten: InvestitionenRegeldaten = null
## Geprüfte Regeldaten der KI-Reederei (Abschnitt `ki`, Story ki/003); `null` wie die übrigen. `ki_name` (Klasse B) steht in
## [member ki_name].
var ki_regeldaten: KiRegeldaten = null
## Name der KI-Reederei (`ki_name`, Klasse B; KI-Reederei, UI Requirements): der aktiven Datei, sonst der Vorgaben. Nur
## Anzeige; fehlt er, bleibt er leer und ist kein Verstoß (weiche Abhängigkeit, ADR-0014 Entscheidung 3).
var ki_name: String = ""
## Geltende Klasse-B-Werte von Reederei-Identität (`name_max`): die der aktiven Datei, sonst die der Vorgaben. `null`
## wie [member brennpunkte_regeln].
var identitaet_stellschrauben: IdentitaetStellschrauben = null
## Geltende Klasse-B-Werte der Prognose (Story prognose/002): die der aktiven Datei, sonst die der Vorgaben. `null` wie
## [member brennpunkte_regeln].
var prognose_einstellungen: PrognoseEinstellungen = null
## Geltende Schließzeiten des Nachweises für die Darstellung (Story nachweis/001, ADR-0013): die der aktiven Datei, sonst die der
## Vorgaben. Nur der Host reicht sie an Einstieg und Karte. `null` wie [member brennpunkte_regeln].
var nachweis_schliesszeiten: NachweisSchliesszeiten = null
## Geltende übrige Klasse-B-Werte des Nachweises (Story nachweis/004): die der aktiven Datei, sonst die der Vorgaben. Der Host
## reicht sie mit den Schwellen der Prognose an den Nachweis. `null` wie [member brennpunkte_regeln].
var nachweis_stellschrauben: NachweisStellschrauben = null
## Geltende Klasse-B-Werte der Test-Messung (Story messung/002): die der aktiven Datei, sonst die der Vorgaben. `null` wie
## [member brennpunkte_regeln].
var messung_einstellungen: MessungEinstellungen = null
## Meldungen, die den Start nicht blockieren (Stufen 5 und 6).
var protokoll: Array[Verstoss] = []


## true, wenn die Regeldaten gültig sind und ein `Regeldaten`-Objekt vorliegt.
func ist_gueltig() -> bool:
	return verstoss_a == null and regeln != null
