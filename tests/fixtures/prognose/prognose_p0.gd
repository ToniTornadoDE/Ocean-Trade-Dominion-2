## Fixture `P0` und `PG-1` der Prognose (GDD prognose.md, Doubles und Fixtures): Stellschrauben der Klasse B,
## `bk_min` aus den Regeldaten (Klasse A). Nur Werte aus der GDD. `P0-128` ist `P0` mit `ABLAGE_MAX_128`.
extends RefCounted

const MESSPUNKTE_S: Array[int] = [3600, 14400, 43200, 86400, 172800]
const HORIZONT_S: int = 172800
const SCHWELLEN_PM: Array[int] = [20, 80, 200]
const ABLAGE_MAX: int = 256
const ABLAGE_MAX_128: int = 128
const ABSCHLUESSE_MAX: int = 3
const BK_MIN: int = 800_000
const MASSNAHMEN_JE_BRENNPUNKT: int = 3
const EINGRIFFE_NACHWEIS_MAX: int = 3
const ART_PROGNOSE_SEED: int = 65535
## `PG-1`: im Tagesmittel roh (`skala_geld` 100) bei 1 Küstenfrachter, 65 sm, Füllung 50 %.
const ERLOES_TAG: int = 2_332_000
const BETRIEB_TAG: int = 800_000
