## Fixture `WA-R`: wie `WA0`, nur ist `betriebskosten_tag` für K und H je 43 200; prüft die
## Rundung (Story 007, GDD "Testvoraussetzungen").
class_name RegeldatenWaR
extends RefCounted

## Betriebskosten je Tag für K und H (Rohzahl).
const BETRIEBSKOSTEN_TAG: int = 43_200


## Der Abschnitt `wirtschaft`; er gleicht dem von `WA0`.
static func abschnitt() -> Dictionary:
	return RegeldatenWa0.abschnitt()


## Geprüfte Regeldaten; gleich denen von `WA0`.
static func regeldaten() -> WirtschaftRegeldaten:
	return RegeldatenWa0.regeldaten()


## Betriebskosten je Tag der Klasse; 0 für eine unbekannte Klasse.
static func betriebskosten_tag(klasse: StringName) -> int:
	if klasse == RegeldatenWa0.KLASSE_K or klasse == RegeldatenWa0.KLASSE_H:
		return BETRIEBSKOSTEN_TAG
	return 0


## Kaufpreis der Klasse; wie in `WA0`.
static func kaufpreis(klasse: StringName) -> int:
	return RegeldatenWa0.kaufpreis(klasse)
