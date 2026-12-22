## Logstreifen am echten Ereignisstrom des Kerns: Nach einem Lauf mit einer Ankunft eines Spielerschiffs steht auf dem
## Streifen ein Ankunftspunkt (GDD `zeitraffer-rueckkehr-logbuch.md`, Regel 6, AC-16 Teil Zeichen; ADR-0007 §3).
## Aufbau wie `zeitraffer_abnehmer_test.gd` (SZ, Fake-Uhr, Fake-Scheibe, Fake-Wanduhr); die Ereignisart-ID der Ankunft
## kommt aus den Regeldaten. Je Bild läuft derselbe Weg wie in [method Zeitraffer.bild_schritt]: Einträge aus
## [method ZeitrafferAbnehmer.bild] über [method StreifenZeichenQuelle.teilen] an [method Logstreifen.zeichen_anhaengen].
extends GdUnitTestSuite

const PFAD_REGELN: String = "res://assets/data/darstellung/zeitraffer_regeln.json"
const PFAD_REGELDATEN: String = "res://assets/data/regeldaten/regeldaten.json"
const BESUCH_PAUSE_S: int = 300
const JE_AUFRUF_US: int = 100
const ART_ZUG: StringName = &"test_zug"
const ABWESENHEIT_S: int = 90000
const BILD_MS: int = 16
const BILDER_MAX: int = 3000
## Ankunft des Spielerschiffs nach so vielen Sekunden ab dem geladenen Stand.
const ANKUNFT_NACH_S: int = 1000
const SPIELER: int = 1
const SCHIFF_LAUFNUMMER: int = 5

var _sz: SzFabrik.SzAufbau
var _kern: Kern
var _lesesicht: LesesichtPort
var _regeln: ZeitrafferRegeln
var _zustand: ZeitrafferZustand
var _lauf_uhr: LaufUhr
var _abnehmer: ZeitrafferAbnehmer
var _streifen: Logstreifen
var _ids: Dictionary
var _ms: Array[int] = [0]
var _letzt_s: Array[int] = [0]


func before_test() -> void:
	_ms = [0]
	_letzt_s = [0]
	_regeln = ZeitrafferRegeln.aus_text(FileAccess.get_file_as_string(PFAD_REGELN), BESUCH_PAUSE_S)
	assert_object(_regeln).is_not_null()
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PFAD_REGELDATEN)) as Dictionary
	_ids = {}
	for art: Dictionary in (daten["ereignisse"] as Dictionary)["ereignisarten"]:
		_ids[StringName(art["name"])] = int(art["id"])


# SZ mit echtem Kern; die Test-Art läuft im Strom unter der ID der Ankunft. Dazu eine Ankunft eines Spielerschiffs.
func _kern_oeffnen() -> int:
	_sz = SzFabrik.sz_bauen()
	_kern = Kern.new(_sz.uhr, _sz.scheibe, _sz.speicher, _sz.regeln, null, KernEinstellungen.new())
	_kern.nachweis_anmelden(TestNachweis.new())
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary
	var b: Dictionary = (daten["klasse_b"] as Dictionary).duplicate()
	b["puffer_max"] = "65536"
	b["ereignisse_pro_tag"] = "86400"
	assert_bool(_kern.klasse_b_uebernehmen(b)).is_true()
	_kern.ereignis_tabellen_setzen({ART_ZUG: _ids[&"ankunft"]}, {})
	var a: Dictionary = daten["klasse_a"] as Dictionary
	_kern.kontroll_grenzen_setzen(Ganzzahl.lesen(a["zwischenstand_max"]).wert,
			Ganzzahl.lesen(a["kontroll_versuche_max"]).wert)
	var vorgaben: Dictionary = {_sz.termine.schluessel(): _sz.termine}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		_kern.modul_registrieren(system)
	assert_bool(_kern.starten()).is_true()
	var t0: int = _sz.uhr.jetzt_s()
	_kern.stand_uebernehmen(t0)
	_kern.zeit_pruefen()
	var phase: int = _sz.phasen[ART_ZUG] as int
	for ereignis: Ereignis in _sz.termine.geplante_ereignisse():
		assert_bool(_kern.warteschlange().planen(ereignis, phase, Fehlerzaehler.new())).is_true()
	var ankunft: Ereignis = Ereignis.new()
	ankunft.art = ART_ZUG
	ankunft.zeit = t0 + ANKUNFT_NACH_S
	ankunft.quelle = Kennungen.quelle_bilden(SPIELER, SCHIFF_LAUFNUMMER)
	assert_bool(_kern.warteschlange().planen(ankunft, phase, Fehlerzaehler.new())).is_true()
	_sz.scheibe.zuwachs_setzen(JE_AUFRUF_US, 0)
	_sz.scheibe.budget_setzen(JE_AUFRUF_US)
	_kern.sichtbarkeit_setzen(false)
	_sz.uhr.vorwaerts(ABWESENHEIT_S)
	_kern.sichtbarkeit_setzen(true)
	_lesesicht = _kern.lesesicht_port()
	return t0


func _aufbauen(t0: int) -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	_zustand = ZeitrafferZustand.new(_lesesicht, _sz.uhr, _regeln)
	_lauf_uhr = LaufUhr.new(_regeln, fehler, func() -> int: return _ms[0], func() -> int: return _letzt_s[0])
	_abnehmer = ZeitrafferAbnehmer.new(_kern.ereignisstrom(), _zustand, _lauf_uhr, _regeln, fehler)
	_streifen = auto_free(Logstreifen.new())
	_streifen.einrichten(ZeitrafferBildWerte.laden(), _regeln.punkt_abstand_dp)
	_streifen.size = Vector2(390, 844)
	var streifen: Logstreifen = _streifen
	var abw: int = ABWESENHEIT_S
	_zustand.zustand_geaendert.connect(func(alt: ZeitrafferZustand.Zustand, neu: ZeitrafferZustand.Zustand) -> void:
		if alt == ZeitrafferZustand.Zustand.RUHE and neu == ZeitrafferZustand.Zustand.LAUF:
			streifen.lauf_setzen(t0, abw, PackedInt64Array(), PackedInt64Array(), PackedInt64Array(),
					PackedInt64Array()))


func test_ankunft_des_spielers_wird_ankunftspunkt_auf_dem_streifen() -> void:
	# Arrange
	var t0: int = _kern_oeffnen()
	_aufbauen(t0)
	var gezeigt: PackedInt64Array = PackedInt64Array()
	# Act: Bilder bis Live und Läufer am Ziel, je Bild Einträge an den Streifen
	var bilder: int = 0
	while (String(_kern.zustand()) != String(KernZustand.LIVE) or _lauf_uhr.t_lauf() < t0 + ABWESENHEIT_S) \
			and bilder < BILDER_MAX:
		var snapshot: Snapshot = _lesesicht.snapshot()
		_letzt_s[0] = snapshot.spielzeit_s
		_ms[0] += BILD_MS
		var neu: PackedInt64Array = _abnehmer.bild(snapshot)
		gezeigt.append_array(neu)
		_streifen.zeichen_anhaengen(StreifenZeichenQuelle.teilen(neu, _ids))
		_streifen.stand_setzen(_lauf_uhr.t_lauf(), _lauf_uhr.wartet(), false)
		_kern.bild()
		bilder += 1
	# Assert
	assert_int(bilder).is_less(BILDER_MAX)
	var eigene: PackedInt64Array = StreifenZeichenQuelle.teilen(gezeigt, _ids).ankuenfte
	assert_bool(eigene.has(t0 + ANKUNFT_NACH_S)).is_true()
	assert_int(_streifen.bild()).is_equal(LogstreifenZeichen.Bild.LAUF)
	assert_int(LogstreifenZeichen.mit_rolle(_streifen.zeichen(), &"punkt").size()).is_greater_equal(1)
