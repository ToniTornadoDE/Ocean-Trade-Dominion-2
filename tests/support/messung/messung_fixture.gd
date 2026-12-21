## Hilfen der Tests zur Test-Messung (Epic `messung`).
class_name MessungFixture
extends RefCounted


## Regeldatenprüfer, der die Klasse A immer gelten lässt (Ladepipeline ohne echte Regeldaten).
class StubPruefer extends RegeldatenPruefer:
	func klasse_a_gueltig() -> bool:
		return true


## Grenzen mit den Startwerten der Klasse B (512, 512, 16, 16); `messung_klasse_b_test` gleicht sie mit den Dateien ab.
static func grenzen_start() -> MessungGrenzen:
	return MessungGrenzen.new(512, 512, 16, 16)
