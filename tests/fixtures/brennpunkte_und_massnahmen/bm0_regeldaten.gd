## Regeldaten für die Tests von Brennpunkte und Maßnahmen (Brennpunkte Story 002, GDD Testvoraussetzungen):
## `BM0` als geprüftes Objekt, dazu die Testwerte von `R1`, `S1` und `E0` und `eingriffe_nachweis_max`.
## Nur Konstanten und Fabrikfunktionen, keine Dateien.
class_name Bm0Regeldaten
extends RefCounted

const BRENNPUNKT_MAX: int = 3
const MASSNAHMEN_JE_BRENNPUNKT: int = 3
const FRACHTBERG_PM: int = 1500
const LEER_SCHWELLE_PM: int = 250
const LEER_MIN_SCHIFFE: int = 2
const R1_TAKT_STUFEN_S: Array[int] = [86400, 43200, 28800, 21600]
const R1_LAGE_SCHWELLE_PM: int = 250
const R1_FENSTER: int = 6
const S1: Array[int] = SchiffeFixture.S1
const E0_ENGPASS_MAX: int = 3
const EINGRIFFE_NACHWEIS_MAX: int = 3


## `BM0` als [BrennpunkteRegeln].
static func regeln() -> BrennpunkteRegeln:
	return BrennpunkteRegeln.new(BRENNPUNKT_MAX, MASSNAHMEN_JE_BRENNPUNKT, FRACHTBERG_PM,
			LEER_SCHWELLE_PM, LEER_MIN_SCHIFFE)
