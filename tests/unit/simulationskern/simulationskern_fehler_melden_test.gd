## Prüft Kern.fehler_melden als einzige Meldestelle (Story 046, ADR-0005 §8 und §13, GDD Regel 7).
## Weg zum Kern: Das System erhält bei der Registrierung den [FehlerPort] seines Verlaufs; ein Fork
## verdrahtet seine Kopien mit dem Port des eigenen Zählers.
extends GdUnitTestSuite

const ART: StringName = &"test_fehlaufruf"
const SCHLUESSEL_SYSTEME: String = "res://src/systeme"
## Bekannte Abweichungen von AC-7, die andere Stories lösen (siehe Completion Notes der Story 046).
const BEKANNT: Array[String] = ["fracht/fracht_zustand.gd", "wirtschaft/geld_rechnung.gd"]
const ERHOEHEN: String = "(?<![\\w])\\w+\\.erhoehen\\s*\\("
const EIGENER_ZAEHLER: String = "(?<![\\w.])_?fehler\\w*\\s*\\+=\\s*1"


func _kern() -> Kern:
	return Kern.new(FakeUhr.new(), FakeScheibe.new(), FakeSpeicher.new(), Regeldaten.new(), null,
			KernEinstellungen.new())


func _kern_mit_system() -> Array:
	var kern: Kern = _kern()
	var system: TestSystemBasis = TestSystemBasis.new(&"identitaet")
	kern.modul_registrieren(system)
	return [kern, system]


func _summe(kern: Kern) -> int:
	var kern_abschnitt: AbschnittSchreiber = AbschnittSchreiber.new()
	kern_abschnitt.schluessel = &"kern"
	kern_abschnitt.version = 1
	kern.fehler_schreiben(kern_abschnitt)
	var liste: Array[AbschnittSchreiber] = [kern_abschnitt]
	var ergebnis: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(liste)
	assert_bool(ergebnis.ok).is_true()
	return ergebnis.wert


func _verlauf() -> KernFork.Verlauf:
	var v: KernFork.Verlauf = KernFork.Verlauf.new()
	v.systeme = [TestSystemBasis.new(&"identitaet")]
	v.schlange = EreignisWarteschlange.new()
	v.spielzeit = Spielzeit.new(100)
	v.fehler = Fehlerzaehler.new()
	v.besitz = Besitz.new()
	v.log = KommandoLog.new()
	v.zufall = ZufallZustand.new()
	v.lauf = EreignisLauf.new(v.schlange, v.spielzeit, v.fehler, v.systeme, 100)
	return v


func test_system_meldet_ueber_kern_e_steigt_und_zustand_bleibt() -> void:
	var paar: Array = _kern_mit_system()
	var kern: Kern = paar[0]
	var system: TestSystemBasis = paar[1]
	var schreiber_vorher: AbschnittSchreiber = AbschnittSchreiber.new()
	system.abschnitt_schreiben(schreiber_vorher)

	system.fehler_melden(&"test_fehlaufruf", 42)

	var schreiber_nachher: AbschnittSchreiber = AbschnittSchreiber.new()
	system.abschnitt_schreiben(schreiber_nachher)
	assert_int(kern.fehler_wert()).is_equal(1)
	assert_array(schreiber_nachher.werte()).is_equal(schreiber_vorher.werte())


func test_zwei_meldungen_an_der_grenze_saettigen_ohne_ueberlauf() -> void:
	var kern: Kern = _kern()
	kern.fehler_port().zaehler().wert = Fehlerzaehler.GRENZE - 1

	kern.fehler_melden(ART, 1)
	kern.fehler_melden(ART, 2)

	assert_int(kern.fehler_wert()).is_equal(Fehlerzaehler.GRENZE)


func test_meldung_aendert_pruefsumme_ohne_meldung_gleich() -> void:
	var a: Kern = _kern()
	var b: Kern = _kern()
	assert_int(_summe(a)).is_equal(_summe(b))

	b.fehler_melden(ART, 42)

	assert_int(_summe(a)).is_not_equal(_summe(b))


func test_erster_fehler_bleibt_und_liegt_nicht_in_der_pruefsumme() -> void:
	var a: Kern = _kern()
	var b: Kern = _kern()
	a.fehler_melden(&"art_a", 1)
	a.fehler_melden(&"art_b", 2)
	a.fehler_melden(&"art_c", 3)
	b.fehler_melden(&"art_x", 9)
	b.fehler_melden(&"art_y", 8)
	b.fehler_melden(&"art_z", 7)

	assert_str(String(a.erster_fehler_art())).is_equal("art_a")
	assert_int(a.erster_fehler_schluessel()).is_equal(1)
	assert_int(_summe(a)).is_equal(_summe(b))


func test_ohne_meldung_ist_der_erste_fehler_leer() -> void:
	var kern: Kern = _kern()

	assert_str(String(kern.erster_fehler_art())).is_empty()
	assert_int(kern.erster_fehler_schluessel()).is_equal(0)


func test_zwei_kerne_zaehlen_unabhaengig() -> void:
	var a: Array = _kern_mit_system()
	var b: Array = _kern_mit_system()

	(b[1] as TestSystemBasis).fehler_melden(ART, 1)

	assert_int((a[0] as Kern).fehler_wert()).is_equal(0)
	assert_int((b[0] as Kern).fehler_wert()).is_equal(1)


func test_fork_system_meldet_nur_in_den_zaehler_des_forks() -> void:
	var v: KernFork.Verlauf = _verlauf()
	var haupt: FehlerPort = FehlerPort.new(v.fehler)
	v.systeme[0].fehler_port_setzen(haupt)
	var fork: KernFork = KernFork.erzeugen(&"prognose", KernFork.KEIN_ERSATZ, v)

	fork.systeme()[0].fehler_melden(ART, 5)

	assert_int(fork.fehler_wert()).is_equal(1)
	assert_int(v.fehler.wert).is_equal(0)
	assert_int(haupt.wert()).is_equal(0)
	assert_str(String(fork.fehler_port().erste_art())).is_equal(String(ART))
	assert_bool(haupt.hat_ersten_fehler()).is_false()


func test_systemzaehler_und_e_sind_einzeln_abfragbar() -> void:
	var paar: Array = _kern_mit_system()
	var kern: Kern = paar[0]
	var system: TestSystemBasis = paar[1]
	system.fehler_setzen(3)

	assert_int(system.fehlerzaehler()).is_equal(3)
	assert_int(kern.fehler_wert()).is_equal(0)


func test_architektur_scan_findet_keinen_eigenen_zaehler_ausser_bekannten() -> void:
	var treffer: Array[String] = []
	_scannen(SCHLUESSEL_SYSTEME, "", treffer)

	assert_array(treffer).is_empty()


func test_architektur_scan_gegenprobe_loest_beide_regeln_aus() -> void:
	var erhoehen: RegEx = RegEx.create_from_string(ERHOEHEN)
	var zaehler: RegEx = RegEx.create_from_string(EIGENER_ZAEHLER)

	assert_object(erhoehen.search("\tsenke.erhoehen()")).is_not_null()
	assert_object(zaehler.search("\t_fehler += 1")).is_not_null()
	assert_object(zaehler.search("\tfehler_zaehler += 1")).is_not_null()


# Sammelt Treffer unter [param pfad]; [param rel] ist der Pfad ab src/systeme.
func _scannen(pfad: String, rel: String, treffer: Array[String]) -> void:
	var erhoehen: RegEx = RegEx.create_from_string(ERHOEHEN)
	var zaehler: RegEx = RegEx.create_from_string(EIGENER_ZAEHLER)
	for ordner: String in DirAccess.get_directories_at(pfad):
		if ordner == "ereignisse" and rel.is_empty():
			continue
		_scannen(pfad + "/" + ordner, (rel + "/" if not rel.is_empty() else "") + ordner, treffer)
	for datei: String in DirAccess.get_files_at(pfad):
		var name_rel: String = (rel + "/" if not rel.is_empty() else "") + datei
		if not datei.ends_with(".gd") or BEKANNT.has(name_rel):
			continue
		var zeilen: PackedStringArray = FileAccess.get_file_as_string(pfad + "/" + datei).split("\n")
		for i: int in zeilen.size():
			var code: String = zeilen[i].split("#")[0]
			if erhoehen.search(code) != null or zaehler.search(code) != null:
				treffer.append("%s:%d" % [name_rel, i + 1])
