## Prüft die Kürzung langer Bilder auf der Journal-Frist (ADR-0003 §6, Nachtrag „Lange Bilder“ vom 2026-12-22; GDD
## simulationskern.md AC-73): Je Meldung zählen höchstens `frist_bild_max_ms`. Alle Zeiten sind feste Werte.
extends GdUnitTestSuite

const FRIST_MS: int = 2000
const BILD_MAX_MS: int = 100
const LANGES_BILD_MS: int = 700
const KURZES_BILD_MS: int = 16

var _speicher: FakeSpeicher
var _zustand: KernZustand
var _frist: JournalFrist
var _ms: int = 0


func before_test() -> void:
	_ms = 0
	_speicher = FakeSpeicher.new()
	_speicher.modus_setzen(FakeSpeicher.Aufruf.KLEIN, FakeSpeicher.Modus.NIE_ANTWORTEN)
	_zustand = KernZustand.new(KernStatus.new())
	_zustand.geladen()
	_frist = JournalFrist.new(FRIST_MS, _zustand, null, _speicher)
	_frist.zeit_setzen(0)


# Meldet `anzahl` Bilder der Länge `bild_ms`.
func _bilder(anzahl: int, bild_ms: int) -> void:
	for i: int in anzahl:
		_ms += bild_ms
		_frist.zeit_setzen(_ms)


func test_lange_bilder_zaehlen_hoechstens_mit_dem_hoechstwert() -> void:
	# Arrange
	_frist.bild_max_setzen(BILD_MAX_MS)
	_frist.klein_schreiben(&"zielzeit", 1)

	# Act: 20 Bilder zu 700 ms sind 14 s, gezählt 2000 ms
	_bilder(FRIST_MS / BILD_MAX_MS, LANGES_BILD_MS)

	# Assert
	assert_bool(_frist.haengt()).is_false()
	assert_bool(_frist.offen()).is_true()


func test_echter_ausfall_sperrt_auch_bei_langen_bildern() -> void:
	_frist.bild_max_setzen(BILD_MAX_MS)
	_frist.klein_schreiben(&"zielzeit", 1)
	_bilder(FRIST_MS / BILD_MAX_MS + 1, LANGES_BILD_MS)
	assert_bool(_frist.haengt()).is_true()


func test_kurze_bilder_zaehlen_voll() -> void:
	_frist.bild_max_setzen(BILD_MAX_MS)
	_frist.klein_schreiben(&"zielzeit", 1)
	_bilder(FRIST_MS / KURZES_BILD_MS, KURZES_BILD_MS)
	assert_bool(_frist.haengt()).is_false()
	_bilder(1, KURZES_BILD_MS)
	assert_bool(_frist.haengt()).is_true()


func test_ein_bild_genau_am_hoechstwert_zaehlt_voll() -> void:
	_frist.bild_max_setzen(BILD_MAX_MS)
	_frist.klein_schreiben(&"zielzeit", 1)
	_bilder(FRIST_MS / BILD_MAX_MS, BILD_MAX_MS)
	assert_bool(_frist.haengt()).is_false()
	_bilder(1, 1)
	assert_bool(_frist.haengt()).is_true()


func test_ohne_hoechstwert_zaehlt_jedes_bild_voll() -> void:
	_frist.klein_schreiben(&"zielzeit", 1)
	_bilder(3, LANGES_BILD_MS)
	assert_bool(_frist.haengt()).is_true()
