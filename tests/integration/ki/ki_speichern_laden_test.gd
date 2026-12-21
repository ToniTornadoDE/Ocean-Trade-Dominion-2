## Speichern, Laden und Migration des Abschnitts `ki` (KI Story ki/017, GDD Regel 11, Edge Case "Spielstand ohne Schlüssel
## `ki`", AC-43; ADR-0002 §8). Echter Kern mit Regeldaten `KI0`, Fake-Uhr und Fake-Speicher. Der Platz entsteht aus den
## Abschnitten des Kerns (`PlatzFormat`), läuft über Schritt 5 der Ladepipeline mit den [HostLaden.ModulAbschnitt] der
## Produktion und über [method Spielstand.lade_stand_bauen] in einen neuen Kern. Jeder Vergleich "gleich" oder "abgelehnt"
## hat einen Gegenlauf: der Platz ohne `ki` weicht ab, ein Platz ohne `identitaet` scheitert weiter, eine Welt mit KI-Konto
## plant ihre Züge.
extends GdUnitTestSuite

const Szenarien := preload("res://tests/fixtures/ki-reederei/ki_szenarien.gd")

const KI: int = 2
## Kai-Engpass an 5 von +25 000 bis +54 000 mit `kais` 4 (AC-20).
const SPEICHERN_S: int = 60_000
const RUECKNAHME_S: int = 111_600
const ERSTER_ZUG_NACH_LADEN_S: int = 61_200
const BEI_STAU_ABSOLUT: int = 1_794_121_200


## Ein Platz im Speicher, die Pipeline über ihn und der Kern, der ihn lädt.
class Geladen:
	extends RefCounted
	var ergebnis: LadePipeline.Ergebnis = null
	var lauf: Szenarien.Lauf = null


func _seams() -> Array[Dictionary]:
	return [
		{"offset": 25_000, "art": Szenarien.SEAM_ENGPASS_KAI, "besitzer": KI, "hafen": 5, "kais": 4},
		{"offset": 54_000, "art": Szenarien.SEAM_ENGPASS_ENTFERNEN, "besitzer": KI, "hafen": 5},
	]


## `KI-Lauf` ohne Aufkommen; mit [param seams] der Lauf aus AC-20, ohne sie die Fortsetzung (der Zustand steht im Platz).
func _szenario(seams: Array[Dictionary]) -> Szenarien.Szenario:
	var s: Szenarien.Szenario = Szenarien.ki_lauf()
	s.aufkommen = 0
	s.seams = seams
	return s


func _lauf(s: Szenarien.Szenario, bis_s: int) -> Szenarien.Lauf:
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	assert_array(l.a.startfehler).is_empty()
	Szenarien.laufen(l, s, bis_s)
	return l


## Platz aus den Abschnitten des Kerns von [param l]; [param ohne] nennt Schlüssel, die fehlen sollen.
## [param ohne_konto] > 0 schreibt den Abschnitt `wirtschaft` ohne das Konto dieses Besitzers (der Kern behält es).
func _platz(l: Szenarien.Lauf, ohne: Array[String] = [], ohne_konto: int = 0) -> PackedByteArray:
	var abschnitte: Dictionary = {}
	var log_ende: int = 0
	var wirtschaft: Wirtschaft = l.a.system(&"wirtschaft") as Wirtschaft
	var alle_konten: Array[Konto] = wirtschaft.konten.duplicate()
	if ohne_konto > 0:
		wirtschaft.konten = wirtschaft.konten.filter(func(k: Konto) -> bool: return k.besitzer != ohne_konto)
	var schreiber_liste: Array[AbschnittSchreiber] = l.a.kern.abschnitte_schreiben(true)
	wirtschaft.konten = alle_konten
	for schreiber: AbschnittSchreiber in schreiber_liste:
		if schreiber.schluessel == KernAbschnitt.SCHLUESSEL:
			log_ende = KernAbschnitt.lesen(schreiber.werte().duplicate(true)).log_ende
		if ohne.has(String(schreiber.schluessel)):
			continue
		abschnitte[String(schreiber.schluessel)] = PlatzFormat.Abschnitt.new(schreiber.version,
				schreiber.werte().duplicate(true))
	var kopf: PlatzFormat.Kopf = PlatzFormat.Kopf.new()
	kopf.schema_version = 1
	kopf.regeldaten_version = l.a.befund.regeln.version()
	kopf.generation = 1
	kopf.journal_basis = maxi(log_ende, 0)
	kopf.sicherungsnummer = 1
	kopf.spielzeit = l.a.kern.spielzeit_s()
	return PlatzFormat.bauen(kopf, abschnitte, l.a.uhr).bytes


func _fachabschnitte(l: Szenarien.Lauf) -> Array[AbschnittMigration.Fachabschnitt]:
	var alle: Array[Fachsystem] = l.a.kern.module_in_ordnung()
	var liste: Array[AbschnittMigration.Fachabschnitt] = []
	for modul: Fachsystem in alle:
		liste.append(HostLaden.ModulAbschnitt.new(modul, alle))
	return liste


## Legt [param bytes] ab, lässt die Pipeline mit den Modulen des neuen Kerns [param neu] laufen und liefert das Ergebnis.
func _pipeline(neu: Szenarien.Lauf, bytes: PackedByteArray) -> LadePipeline.Ergebnis:
	var adapter: FakeAdapter = FakeAdapter.new()
	adapter.schreiben(1, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(), bytes, 0)
	var pipeline: LadePipeline = Spielstand.new().lade_pipeline_bauen(adapter, RegeldatenPruefer.new())
	pipeline.abschnitte_setzen(_fachabschnitte(neu), {})
	pipeline.starten()
	return pipeline.ergebnis()


## Speichert [param alt] (ohne [param ohne]), baut einen neuen Kern und lädt den Platz; die Uhr steht auf der Zeit des Platzes.
func _speichern_und_laden(alt: Szenarien.Lauf, s: Szenarien.Szenario, ohne: Array[String] = [], ohne_konto: int = 0) -> Geladen:
	var g: Geladen = Geladen.new()
	var neu: Szenarien.Lauf = Szenarien.aufbauen(s, false, alt.a.uhr.jetzt_s())
	assert_array(neu.a.startfehler).is_empty()
	g.ergebnis = _pipeline(neu, _platz(alt, ohne, ohne_konto))
	g.lauf = neu
	if g.ergebnis.status != LadePipeline.Status.GEWAEHLT or g.ergebnis.migration.status != AbschnittMigration.Status.OK:
		return g
	var stand: LadeStand = Spielstand.new().lade_stand_bauen(g.ergebnis, _fachabschnitte(neu))
	Laden.new(neu.a.speicher).platz_sichern({"x": [1]}, PlatzKopf.new(), 0)
	assert_bool(neu.a.kern.laden_starten(func() -> LadeStand: return stand)).is_true()
	neu.s0 = alt.s0
	neu.a.abarbeiten()
	assert_str(String(neu.a.kern.lade_grund())).is_empty()
	return g


## Grundsatzwechsel der KI im Log dieses Kerns: Offset zur Weltsekunde auf die gewählte Stufe.
func _grundsaetze(l: Szenarien.Lauf) -> Dictionary:
	var gesetzt: Dictionary = {}
	var ab: int = 0
	while true:
		var seite: Array[LogEintrag] = l.a.kern.lesesicht_port().log_lesen(ab, 500)
		if seite.is_empty():
			break
		for e: LogEintrag in seite:
			if e.besitzer == KI and e.art == Engpass.ART_GRUNDSATZ_SETZEN:
				gesetzt[e.zeit - l.s0] = String(e.nutzdaten[Engpass.NUTZ_WAHL])
		ab += seite.size()
	return gesetzt


func _ki(l: Szenarien.Lauf) -> KiReederei:
	return l.a.system(&"ki") as KiReederei


# AC-43 (a)

func test_ac43_a_schluessel_ki_v1_haelt_grundsatz_seit_und_gehoert_zur_pruefsumme() -> void:
	var l: Szenarien.Lauf = _lauf(_szenario(_seams()), SPEICHERN_S)

	var g: Geladen = _speichern_und_laden(l, _szenario([] as Array[Dictionary]))

	assert_int(g.ergebnis.status).is_equal(LadePipeline.Status.GEWAEHLT)
	assert_int(g.ergebnis.versionen[&"ki"] as int).is_equal(1)
	# Besitzer 2: Beim Laden 0, Bei Stau 1 794 121 200 (= +25 200).
	assert_array(g.ergebnis.migration.abschnitte[&"ki"] as Array).is_equal([1, KI, 0, BEI_STAU_ABSOLUT])
	assert_int(l.s0 + 25_200).is_equal(BEI_STAU_ABSOLUT)
	assert_bool(Pruefsumme.ZAEHLENDE_ABSCHNITTE.has(&"ki")).is_true()
	# Gegenlauf: Die Summe hängt am Abschnitt. Derselbe Platz ohne `ki` lädt mit `grundsatz_seit` 0 und hat eine andere Summe.
	var ohne_ki: Geladen = _speichern_und_laden(l, _szenario([] as Array[Dictionary]), ["ki"] as Array[String])
	assert_str(ohne_ki.lauf.a.summe()).is_not_equal(g.lauf.a.summe())
	assert_str(g.lauf.a.summe()).is_equal(l.a.summe())


func test_ac43_a_ruecknahme_genau_bei_111600_und_summe_wie_im_ungeteilten_lauf() -> void:
	var ungeteilt: Szenarien.Lauf = _lauf(_szenario(_seams()), RUECKNAHME_S)
	var alt: Szenarien.Lauf = _lauf(_szenario(_seams()), SPEICHERN_S)

	var g: Geladen = _speichern_und_laden(alt, _szenario([] as Array[Dictionary]))
	Szenarien.laufen(g.lauf, _szenario([] as Array[Dictionary]), RUECKNAHME_S)

	# Der Lauf hat die Wahl bei +25 200 gesetzt; nach dem Laden nimmt sie nur +111 600 zurück (bei +108 000 erst 82 800 s).
	assert_dict(_grundsaetze(ungeteilt)).is_equal({25_200: "kurz_laden", 111_600: "voll_laden"})
	assert_dict(_grundsaetze(g.lauf)).is_equal({111_600: "voll_laden"})
	assert_int(g.lauf.a.kern.spielzeit_s() - g.lauf.s0).is_equal(RUECKNAHME_S)
	assert_str(g.lauf.a.summe()).is_equal(ungeteilt.a.summe())
	assert_int(_ki(g.lauf).grundsatz_seit(KI, KiReederei.FACH_BEI_STAU)).is_equal(g.lauf.s0 + RUECKNAHME_S)
	assert_int(g.lauf.a.kern.fehler_wert()).is_equal(ungeteilt.a.kern.fehler_wert())


# AC-43 (b)

func test_ac43_b_ohne_schluessel_ki_setzt_die_migration_0() -> void:
	var alt: Szenarien.Lauf = _lauf(_szenario(_seams()), SPEICHERN_S)

	var g: Geladen = _speichern_und_laden(alt, _szenario([] as Array[Dictionary]), ["ki"] as Array[String])

	assert_int(g.ergebnis.status).is_equal(LadePipeline.Status.GEWAEHLT)
	assert_array(g.ergebnis.migration.abschnitte[&"ki"] as Array).is_equal([1, KI, 0, 0])
	assert_int(_ki(g.lauf).grundsatz_seit(KI, KiReederei.FACH_BEI_STAU)).is_equal(0)


func test_ac43_b_der_erste_zug_nach_dem_laden_nimmt_kurz_laden_zurueck() -> void:
	var ungeteilt: Szenarien.Lauf = _lauf(_szenario(_seams()), RUECKNAHME_S)
	var alt: Szenarien.Lauf = _lauf(_szenario(_seams()), SPEICHERN_S)
	var ohne_ki: Geladen = _speichern_und_laden(alt, _szenario([] as Array[Dictionary]), ["ki"] as Array[String])

	Szenarien.laufen(ohne_ki.lauf, _szenario([] as Array[Dictionary]), ERSTER_ZUG_NACH_LADEN_S)

	assert_dict(_grundsaetze(ohne_ki.lauf)).is_equal({ERSTER_ZUG_NACH_LADEN_S: "voll_laden"})
	assert_int(_ki(ohne_ki.lauf).grundsatz_seit(KI, KiReederei.FACH_BEI_STAU)).is_equal(ohne_ki.lauf.s0 + ERSTER_ZUG_NACH_LADEN_S)
	# Gegenlauf: Mit dem Schlüssel `ki` nimmt der Zug bei +61 200 nichts zurück, und die Läufe weichen bis +111 600 ab.
	var mit_ki: Geladen = _speichern_und_laden(alt, _szenario([] as Array[Dictionary]))
	Szenarien.laufen(mit_ki.lauf, _szenario([] as Array[Dictionary]), ERSTER_ZUG_NACH_LADEN_S)
	assert_dict(_grundsaetze(mit_ki.lauf)).is_empty()
	Szenarien.laufen(ohne_ki.lauf, _szenario([] as Array[Dictionary]), RUECKNAHME_S)
	assert_str(ohne_ki.lauf.a.summe()).is_not_equal(ungeteilt.a.summe())


func test_fehlender_abschnitt_eines_anderen_systems_scheitert_weiter() -> void:
	var alt: Szenarien.Lauf = _lauf(_szenario(_seams()), SPEICHERN_S)

	var g: Geladen = _speichern_und_laden(alt, _szenario([] as Array[Dictionary]), ["identitaet"] as Array[String])

	assert_int(g.ergebnis.status).is_equal(LadePipeline.Status.MIGRATION_GESCHEITERT)
	assert_str(g.ergebnis.migration.schluessel).is_equal("identitaet")
	assert_dict(g.ergebnis.migration.abschnitte).is_empty()


# AC-43 (c)

func test_ac43_c_migration_legt_ohne_ki_konto_keinen_besitzer_an() -> void:
	var alt: Szenarien.Lauf = _lauf(_szenario(_seams()), SPEICHERN_S)
	var neu: Szenarien.Lauf = Szenarien.aufbauen(_szenario([] as Array[Dictionary]), false, alt.a.uhr.jetzt_s())

	var ohne_konto: LadePipeline.Ergebnis = _pipeline(neu, _platz(alt, ["ki"] as Array[String], KI))
	var mit_konto: LadePipeline.Ergebnis = _pipeline(neu, _platz(alt, ["ki"] as Array[String]))

	# Echter Abschnitt `wirtschaft` ohne Konto 2: nur die Anzahl 0, kein Eintrag. Gegenlauf mit Konto: Eintrag für Besitzer 2.
	assert_int(ohne_konto.status).is_equal(LadePipeline.Status.GEWAEHLT)
	assert_array(ohne_konto.migration.abschnitte[&"ki"] as Array).is_equal([0])
	assert_array(mit_konto.migration.abschnitte[&"ki"] as Array).is_equal([1, KI, 0, 0])


func test_ac43_c_ohne_lesbaren_abschnitt_wirtschaft_gibt_es_keinen_startzustand() -> void:
	var alt: Szenarien.Lauf = _lauf(_szenario(_seams()), SPEICHERN_S)
	var neu: Szenarien.Lauf = Szenarien.aufbauen(_szenario([] as Array[Dictionary]), false, alt.a.uhr.jetzt_s())
	var ki_abschnitt: AbschnittMigration.Fachabschnitt = null
	for f: AbschnittMigration.Fachabschnitt in _fachabschnitte(neu):
		if f.schluessel() == &"ki":
			ki_abschnitt = f
	var intakt: Dictionary = _pipeline(neu, _platz(alt, ["ki"] as Array[String])).migration.abschnitte.duplicate(true)
	assert_array(ki_abschnitt.startzustand_mit(intakt) as Array).is_equal([1, KI, 0, 0])

	# Der Abschnitt `wirtschaft` fehlt im Platz: Das Laden scheitert an `wirtschaft` (kein vorgesehener Startzustand).
	var fehlt: Geladen = _speichern_und_laden(alt, _szenario([] as Array[Dictionary]), ["ki", "wirtschaft"] as Array[String])
	assert_int(fehlt.ergebnis.status).is_equal(LadePipeline.Status.MIGRATION_GESCHEITERT)
	assert_str(fehlt.ergebnis.migration.schluessel).is_equal("wirtschaft")
	# Der Startzustand der KI selbst verweigert sich, wenn der Abschnitt fehlt, zu kurz oder von anderer Länge ist.
	var ohne: Dictionary = intakt.duplicate(true)
	ohne.erase(&"wirtschaft")
	assert_object(ki_abschnitt.startzustand_mit(ohne)).is_null()
	var kaputt: Dictionary = intakt.duplicate(true)
	(kaputt[&"wirtschaft"] as Array).append(7)
	assert_object(ki_abschnitt.startzustand_mit(kaputt)).is_null()
	var kurz: Dictionary = intakt.duplicate(true)
	kurz[&"wirtschaft"] = [2, 1]
	assert_object(ki_abschnitt.startzustand_mit(kurz)).is_null()
	assert_object(ki_abschnitt.startzustand()).is_null()
	# Ohne Wirtschaftsmodul im Build ebenso.
	var ohne_modul: AbschnittMigration.Fachabschnitt = HostLaden.ModulAbschnitt.new(_ki(neu), [] as Array[Fachsystem])
	assert_object(ohne_modul.startzustand_mit(intakt)).is_null()


## Eine Welt, die ohne KI gegründet wurde (leere Besitzerliste der Gründung; Wirtschaft und Investitionen halten Besitzer 2
## weiter, die Bauart des Hosts ist fest), gespeichert ohne Schlüssel `ki` und ohne Konto 2, lädt über die Migration ohne KI.
func test_ac43_c_geladene_welt_ohne_ki_konto_plant_in_24_h_keinen_zug() -> void:
	var s: Szenarien.Szenario = _szenario([] as Array[Dictionary])
	s.ohne_ki_konto = true
	var alt: Szenarien.Lauf = _lauf(s, 3000)
	assert_array(_ki(alt).besitzer()).is_empty()

	var g: Geladen = _speichern_und_laden(alt, s, ["ki"] as Array[String], KI)

	assert_int(g.ergebnis.status).is_equal(LadePipeline.Status.GEWAEHLT)
	assert_array(g.ergebnis.migration.abschnitte[&"ki"] as Array).is_equal([0])
	var zuege: Array[int] = [0]
	_ki(g.lauf).lage_beobachter = func(_b: int, _lage: KiLage) -> void: zuege[0] += 1
	Szenarien.laufen(g.lauf, s, 3000 + 86_400)

	assert_int(zuege[0]).is_equal(0)
	assert_array(_ki(g.lauf).besitzer()).is_empty()
	assert_array(_ki(g.lauf).geplante_ereignisse()).is_empty()
	assert_dict(_grundsaetze(g.lauf)).is_empty()
	# Kein Zug ohne Besitzer: die KI meldet nichts. (Der Kern-Zähler E steigt um 1: Der geladene Termin des entfernten Kontos 2 ist
	# Sache von Wirtschaft, nicht der KI.)
	assert_int(_ki(g.lauf).fehlerzaehler()).is_equal(0)
	# Gegenlauf: Dieselbe Welt mit KI-Konto plant ihre 24 Züge und führt Besitzer 2.
	var mit: Szenarien.Lauf = Szenarien.aufbauen(_szenario([] as Array[Dictionary]))
	var zuege_mit: Array[int] = [0]
	_ki(mit).lage_beobachter = func(_b: int, _lage: KiLage) -> void: zuege_mit[0] += 1
	Szenarien.laufen(mit, _szenario([] as Array[Dictionary]), 86_400)
	assert_int(zuege_mit[0]).is_equal(24)
	assert_array(_ki(mit).besitzer()).is_equal([KI])
