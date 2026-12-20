## Prognose Story 016: Ablage im Spielstand sichern und laden (GDD prognose.md Regel 13 und 15, AC-38; ADR-0006 §2;
## ADR-0002 §15). Echter Ladeweg ([HostLaden], [LadePipeline], [FakeAdapter]) mit der Quelle [PrognoseAblageQuelle].
## Das Sichern ist hier der Wert der Quelle in `verwaltung` des Platzes (ein Produktions-Schreibweg für `verwaltung` fehlt noch).
extends GdUnitTestSuite

const ErsetzenAufbauKlasse: GDScript = preload("res://tests/support/ersetzen_aufbau.gd")
const ABLAGE_MAX: int = 128
const ART: int = 3
const ID_VOLL: int = 1
const ID_KURZ: int = 2
const ID_LAUFEND: int = 3

var _codes: Array[StringName] = []


func _quelle_mit_drei_eintraegen() -> PrognoseAblageQuelle:
	var q: PrognoseAblageQuelle = PrognoseAblageQuelle.new(ABLAGE_MAX)
	var a: PrognoseAblage = q.ablage()
	a.anlegen(ID_VOLL, ART, true)
	for i: int in 5:
		a.messpunkt_anfuegen(ID_VOLL, 100 * (i + 1), 1000 * (i + 1), i - 2, 0)
	a.vollstaendig_setzen(ID_VOLL, true)
	a.anlegen(ID_KURZ, ART, false)
	for i: int in 2:
		a.messpunkt_anfuegen(ID_KURZ, -50 * (i + 1), 500 * (i + 1), 1, -1)
	a.vollstaendig_setzen(ID_KURZ, true)
	# Läuft beim Sichern: r = 3, nicht vollständig.
	a.anlegen(ID_LAUFEND, ART, true)
	for i: int in 3:
		a.messpunkt_anfuegen(ID_LAUFEND, 7 * (i + 1), 70 * (i + 1), 2, 1 if i == 2 else -1)
	return q


## Lädt einen Platz mit [param verwaltung] (null: ohne den Abschnitt) über den HostLaden; liefert den Lader.
func _laden(quelle: PrognoseAblageQuelle, verwaltung: Variant) -> HostLaden:
	var adapter: FakeAdapter = FakeAdapter.new()
	var spielstand: Spielstand = Spielstand.new()
	var abschnitte: Dictionary = StFixture.abschnitte_mit_kern()
	abschnitte.erase("verwaltung")
	if verwaltung != null:
		abschnitte["verwaltung"] = PlatzFormat.Abschnitt.new(1, verwaltung)
	var platz: PackedByteArray = PlatzFormat.bauen(StFixture.kopf(), abschnitte, StFixture.uhr()).bytes
	adapter.schreiben(1, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(), platz, 0)
	var bruecke: SpeicherBruecke = SpeicherBruecke.new(spielstand, null, Callable())
	var module: Callable = func() -> Array[Fachsystem]:
		var liste: Array[Fachsystem] = [TestSystemBasis.new(&"alpha", 2), TestSystemBasis.new(&"beta", 1)]
		return liste
	var lader: HostLaden = HostLaden.new(spielstand, adapter, bruecke, module, {
			&"prognose": quelle,
			&"messung": ErsetzenAufbauKlasse.StubQuelle.new(&"messung"),
			&"logbuch": ErsetzenAufbauKlasse.StubQuelle.new(&"logbuch"),
			&"einstieg": ErsetzenAufbauKlasse.StubQuelle.new(&"einstieg")})
	bruecke.geladen.connect(func(le: LadeErgebnis) -> void: _codes.append(le.code))
	bruecke.laden_starten(null)
	_laufende_bruecken.append(bruecke)
	return lader


var _laufende_bruecken: Array[SpeicherBruecke] = []


func before_test() -> void:
	_codes = []
	_laufende_bruecken = []


## Sichert über [SpeicherBruecke.platz_schreiben] (echter Schreibweg, FakeAdapter) mit [param quelle] als Verwaltungsquelle
## (null: ohne Quelle) und liefert den geschriebenen Platz-Block.
func _sichern(quelle: PrognoseAblageQuelle) -> PackedByteArray:
	var adapter: FakeAdapter = FakeAdapter.new()
	var spielstand: Spielstand = Spielstand.new()
	var uhr: FakeUhr = StFixture.uhr()
	spielstand.platz_schreiber_bauen(adapter, uhr, 5000, 1, SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG)
	var bruecke: SpeicherBruecke = SpeicherBruecke.new(spielstand, null, Callable(), 1, {"alpha": 2})
	if quelle != null:
		bruecke.verwaltung_quelle_setzen(func() -> Dictionary: return {"prognose": quelle.verwaltungs_eintrag()})
	var abschnitte: Dictionary = {}
	var vorlage: Dictionary = StFixture.abschnitte_mit_kern()
	for k: Variant in vorlage.keys():
		if k != "verwaltung":
			abschnitte[k] = (vorlage[k] as PlatzFormat.Abschnitt).inhalt
	var kopf: PlatzKopf = PlatzKopf.new()
	kopf.schema_version = 2
	kopf.regeldaten_version = 1
	assert_int(bruecke.platz_schreiben(abschnitte, kopf)).is_greater(0)
	adapter.vorruecken(10000)
	_gebaut = bruecke.zuletzt_gebaut()
	return adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer())


var _gebaut: Dictionary = {}


## Lädt den Platz-Block über den HostLaden in [param quelle].
func _block_laden(block: PackedByteArray, quelle: PrognoseAblageQuelle) -> HostLaden:
	var adapter: FakeAdapter = FakeAdapter.new()
	adapter.schreiben(1, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(), block, 0)
	var spielstand: Spielstand = Spielstand.new()
	var bruecke: SpeicherBruecke = SpeicherBruecke.new(spielstand, null, Callable())
	var module: Callable = func() -> Array[Fachsystem]:
		var liste: Array[Fachsystem] = [TestSystemBasis.new(&"alpha", 2), TestSystemBasis.new(&"beta", 1)]
		return liste
	var lader: HostLaden = HostLaden.new(spielstand, adapter, bruecke, module, {
			&"prognose": quelle,
			&"messung": ErsetzenAufbauKlasse.StubQuelle.new(&"messung"),
			&"logbuch": ErsetzenAufbauKlasse.StubQuelle.new(&"logbuch"),
			&"einstieg": ErsetzenAufbauKlasse.StubQuelle.new(&"einstieg")})
	bruecke.geladen.connect(func(le: LadeErgebnis) -> void: _codes.append(le.code))
	bruecke.laden_starten(null)
	_laufende_bruecken.append(bruecke)
	return lader


## AC-1: Der Schreibweg legt `quelle.verwaltungs_eintrag()` unter `verwaltung.prognose` mit der Version der Quelle in den
## Platz; nach dem Laden über den HostLaden liegt dieselbe Ablage vor.
func test_ac1_schreibweg_rundlauf_drei_eintraege_mit_eigener_version() -> void:
	var quelle: PrognoseAblageQuelle = _quelle_mit_drei_eintraegen()

	var block: PackedByteArray = _sichern(quelle)

	var verw: PlatzFormat.Abschnitt = _gebaut["verwaltung"] as PlatzFormat.Abschnitt
	assert_dict((verw.inhalt as Dictionary)["prognose"] as Dictionary).is_equal(quelle.verwaltungs_eintrag())
	assert_int(((verw.inhalt as Dictionary)["prognose"] as Dictionary)["version"] as int).is_equal(PrognoseAblageQuelle.VERSION)
	var geladen: PrognoseAblageQuelle = PrognoseAblageQuelle.new(ABLAGE_MAX)
	_block_laden(block, geladen)
	assert_array(_codes).is_equal([&"L1"])
	assert_int(geladen.ablage().groesse()).is_equal(3)
	assert_array(geladen.ablage().zu_liste()).is_equal(quelle.ablage().zu_liste())
	assert_array(geladen.ablage().zu_bytes()).is_equal(quelle.ablage().zu_bytes())


## AC-1: Ohne Verwaltungsquelle steht kein Abschnitt `verwaltung` im Platz, die Quelle erhält beim Laden die leere Ablage.
func test_ac1_ohne_quelle_kein_verwaltungsabschnitt_und_leere_ablage() -> void:
	var block: PackedByteArray = _sichern(null)
	assert_bool(_gebaut.has("verwaltung")).is_false()
	var geladen: PrognoseAblageQuelle = _quelle_mit_drei_eintraegen()
	_block_laden(block, geladen)
	assert_int(geladen.ablage().groesse()).is_equal(0)


## AC-1: Die Prüfsumme P des Simulationszustands ist mit und ohne Ablage gleich (`verwaltung` zählt nicht, Kern Regel 26).
func test_ac1_pruefsumme_p_gleich_mit_und_ohne_ablage() -> void:
	var kern: AbschnittSchreiber = AbschnittSchreiber.new()
	kern.schluessel = &"kern"
	kern.version = KernAbschnitt.VERSION
	kern.ganzzahl(42)
	var quelle: PrognoseAblageQuelle = _quelle_mit_drei_eintraegen()
	var verwaltung: AbschnittSchreiber = AbschnittSchreiber.new()
	verwaltung.schluessel = &"verwaltung"
	verwaltung.version = 1
	verwaltung.tabelle({"prognose": quelle.verwaltungs_eintrag()})

	var ohne: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte([kern])
	var mit: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte([kern, verwaltung])

	assert_bool(ohne.ok and mit.ok).is_true()
	assert_int(mit.wert).is_equal(ohne.wert)
	assert_bool(Pruefsumme.ZAEHLENDE_ABSCHNITTE.has(&"verwaltung")).is_false()


## AC-1: Der JSON-Rundlauf (Zahlen als Fließkomma) ergibt dieselbe Ablage.
func test_ac1_json_rundlauf_ergibt_dieselbe_ablage() -> void:
	var quelle: PrognoseAblageQuelle = _quelle_mit_drei_eintraegen()
	var text: String = JSON.stringify(quelle.wert_lesen())
	var geladen: PrognoseAblageQuelle = PrognoseAblageQuelle.new(ABLAGE_MAX)

	geladen.laden(JSON.parse_string(text))

	assert_array(geladen.ablage().zu_bytes()).is_equal(quelle.ablage().zu_bytes())


## AC-2: Nach dem Laden steht der Eintrag mit r = 3 als unvollständig; vollständige bleiben vollständig.
func test_ac2_laufender_eintrag_ist_unvollstaendig_vermerkt() -> void:
	var quelle: PrognoseAblageQuelle = _quelle_mit_drei_eintraegen()
	var geladen: PrognoseAblageQuelle = PrognoseAblageQuelle.new(ABLAGE_MAX)

	_laden(geladen, {"prognose": quelle.verwaltungs_eintrag()})

	var e: PrognoseAblage.Eintrag = geladen.ablage().eintrag(ID_LAUFEND)
	assert_int(e.erreicht).is_equal(3)
	assert_bool(e.vollstaendig).is_false()
	assert_bool(geladen.ablage().eintrag(ID_VOLL).vollstaendig).is_true()


## AC-2: Ohne Eintrag `prognose` (kein Abschnitt `verwaltung`) ist die Ablage leer; die Quelle erhielt `laden`.
func test_ac2_fehlender_eintrag_ergibt_leere_ablage() -> void:
	var geladen: PrognoseAblageQuelle = _quelle_mit_drei_eintraegen()

	_laden(geladen, null)

	assert_array(_codes).is_equal([&"L1"])
	assert_int(geladen.ablage().groesse()).is_equal(0)


## AC-2: Auch ein Abschnitt `verwaltung` ohne `prognose` ergibt eine leere Ablage.
func test_ac2_verwaltung_ohne_prognose_ergibt_leere_ablage() -> void:
	var geladen: PrognoseAblageQuelle = _quelle_mit_drei_eintraegen()

	_laden(geladen, {"anderes": 1})

	assert_int(geladen.ablage().groesse()).is_equal(0)


## Eine neuere Version im Platz ergibt L4 und lässt die Quelle unberührt (ADR-0002 §8).
func test_neuere_version_ergibt_l4_ohne_laden() -> void:
	var geladen: PrognoseAblageQuelle = _quelle_mit_drei_eintraegen()

	_laden(geladen, {"prognose": {"version": 2, "inhalt": {"eintraege": []}}})

	assert_array(_codes).is_equal([&"L4"])
	assert_int(geladen.ablage().groesse()).is_equal(3)
