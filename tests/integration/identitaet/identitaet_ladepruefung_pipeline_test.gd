## Prüft die Ladeprüfung des Abschnitts `identitaet` über die echte `LadePipeline` (Reederei-Identität Story 002,
## TR-identitaet-008; ADR-0002 §8, §9 Schritt 5; ADR-0005 §2): fehlender Abschnitt, gültiger Abschnitt, Platz mit
## unlesbarem Namen. Gegen den `FakeAdapter`, mit der Modul-Sicht des Hosts (`HostLaden.ModulAbschnitt`).
extends GdUnitTestSuite

const DATEI: String = "res://assets/data/text/unicode_namen.json"


class StubPruefer extends RegeldatenPruefer:
	func klasse_a_gueltig() -> bool:
		return true


func _haus() -> Identitaet:
	var t: UnicodeTabellen.Pruefung = UnicodeTabellen.aus_text(FileAccess.get_file_as_string(DATEI))
	assert_bool(t.ok()).is_true()
	var haefen: Array[int] = [1, 2, 3]
	var p: IdentitaetRegeldaten.Pruefung = IdentitaetRegeldaten.pruefen(1, haefen, [&"minze"] as Array[StringName])
	assert_bool(p.ok()).is_true()
	return Identitaet.new(p.regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()), t.tabellen)


# Lädt einen Platz mit den [param abschnitte] und gibt die Pipeline nach dem Lauf zurück.
func _laden(abschnitte: Dictionary, haus: Identitaet) -> LadePipeline:
	var adapter: FakeAdapter = FakeAdapter.new()
	var bytes: PackedByteArray = PlatzFormat.bauen(StFixture.kopf(), abschnitte, StFixture.uhr()).bytes
	adapter.schreiben(1001, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(), bytes, 0)
	var systeme: Array[AbschnittMigration.Fachabschnitt] = [HostLaden.ModulAbschnitt.new(haus)]
	var pipeline: LadePipeline = LadePipeline.new(adapter, StubPruefer.new())
	pipeline.abschnitte_setzen(systeme, {})
	pipeline.starten()
	return pipeline


func _platz(identitaet: Variant) -> Dictionary:
	var d: Dictionary = {
		"kern": StFixture.kern_abschnitt(),
		"verwaltung": PlatzFormat.Abschnitt.new(1, {"prognose": {"version": 1, "inhalt": {"eintraege": [1]}}}),
	}
	if identitaet != null:
		d["identitaet"] = PlatzFormat.Abschnitt.new(1, identitaet)
	return d


# AC-1: Platz ohne Abschnitt `identitaet` scheitert in Schritt 5, ohne Startzustand.
func test_ac1_platz_ohne_identitaet_endet_mit_migration_gescheitert() -> void:
	# Arrange / Act
	var pipeline: LadePipeline = _laden(_platz(null), _haus())

	# Assert
	var e: LadePipeline.Ergebnis = pipeline.ergebnis()
	assert_int(e.status).is_equal(LadePipeline.Status.MIGRATION_GESCHEITERT)
	assert_str(e.migration.schluessel).is_equal("identitaet")
	assert_dict(e.migration.abschnitte).is_empty()


# AC-1: Identität sieht keinen Startzustand für das Laden vor.
func test_ac1_identitaet_sieht_keinen_startzustand_beim_laden_vor() -> void:
	var system: HostLaden.ModulAbschnitt = HostLaden.ModulAbschnitt.new(_haus())

	assert_bool(system.startzustand_vorgesehen(1)).is_false()


# Produktweg: Ein gültiger Abschnitt übersteht die Pipeline; das System liest ihn danach unverändert.
func test_gueltiger_abschnitt_laedt_ueber_die_pipeline_und_liest_sich_unveraendert() -> void:
	# Arrange
	var haus: Identitaet = _haus()
	var werte: Array = ["Nordlicht", "violett", 2]

	# Act
	var pipeline: LadePipeline = _laden(_platz(werte), haus)

	# Assert
	var e: LadePipeline.Ergebnis = pipeline.ergebnis()
	assert_int(e.status).is_equal(LadePipeline.Status.GEWAEHLT)
	var gelesen: Variant = e.migration.abschnitte[&"identitaet"]
	assert_bool(haus.abschnitt_lesen(AbschnittLeser.new(gelesen as Array), Identitaet.VERSION)).is_true()
	assert_str(haus.api().identitaet_lesen().name).is_equal("Nordlicht")
	assert_int(haus.heimathafen).is_equal(2)
