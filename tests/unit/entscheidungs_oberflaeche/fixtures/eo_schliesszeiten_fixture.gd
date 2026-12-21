## Fabrik der Schließzeiten des Nachweises für EO-Tests (Story 010): Startwerte der Regeldatei von Nachweis, wie sie der
## Lader baut (ADR-0013 Entscheidung 3). Die EO liest die Datei nie selbst.
class_name EoSchliesszeitenFixture
extends RefCounted

## Haltezeit der Startwerte in ms.
const HALTEN_MS: int = 400
## Höchstzeit bei einem Fenster der Startwerte in ms.
const MAX_EIN_MS: int = 1000
## Höchstzeit bei zwei Fenstern der Startwerte in ms.
const MAX_ZWEI_MS: int = 1600


## Schließzeiten mit den Startwerten.
static func start() -> NachweisSchliesszeiten:
	return NachweisSchliesszeiten.new(HALTEN_MS, MAX_EIN_MS, MAX_ZWEI_MS)
