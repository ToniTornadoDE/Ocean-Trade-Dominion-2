## Simulationskern Story 073: `Snapshot.sicht` für die Darstellung (ADR-0007 Key Interfaces `Snapshot`, `LesesichtPort`;
## ADR-0005 §3; GDD simulationskern Regel 23). Integrationstest: echter [Kern] aus [SzFabrik], echte [Wirtschaft] unter
## `wirtschaft`, ein schlankes Double unter `identitaet`. Regeldaten und Fixtures aus Dateien wie wirtschaft_kommando_log_test.
extends GdUnitTestSuite

const SPIELER: int = Wirtschaft.SPIELER_BESITZER
const KI: int = 2
## Snapshots je Lauf für S-3.
const SNAPSHOTS_S3: int = 5
## Betrag, um den der Test die Kasse nach dem Snapshot ändert (S-2).
const KASSE_DELTA: int = 1_000
const FARBE_ALT: StringName = &"farbe_test_alt"
const FARBE_NEU: StringName = &"farbe_test_neu"
const SCHLUESSEL_OHNE_MODUL: StringName = &"gibt_es_nicht"


## Trägt den Schlüssel `identitaet` und liefert eine Identitäts-Lesesicht mit der Hausfarbe als Wert beim Bauen.
class IdentitaetDouble extends TestSystemBasis:
	var farbe: StringName = FARBE_ALT

	func _init() -> void:
		super._init(&"identitaet")

	func lesesicht(_register: LesesichtRegister) -> Lesesicht:
		var sicht: IdentitaetLesesicht = IdentitaetLesesicht.new()
		sicht.hausfarbe_schluessel = farbe
		return sicht

	func kopieren() -> Fachsystem:
		var kopie: IdentitaetDouble = IdentitaetDouble.new()
		kopie.farbe = farbe
		return kopie


class Aufbau extends RefCounted:
	var sz: SzFabrik.SzAufbau
	var kern: Kern
	var wirtschaft: Wirtschaft
	var identitaet: IdentitaetDouble = IdentitaetDouble.new()


# Baut den Hauptverlauf live wie wirtschaft_kommando_log_test._aufbau, mit dem Identitäts-Double.
func _aufbau() -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.sz = SzFabrik.sz_bauen()
	a.kern = Kern.new(a.sz.uhr, a.sz.scheibe, a.sz.speicher, a.sz.regeln, null, KernEinstellungen.new())
	var text: String = FileAccess.get_file_as_string(SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)
	var block: Dictionary = (JSON.parse_string(text) as Dictionary)["klasse_b"] as Dictionary
	assert_bool(a.kern.klasse_b_uebernehmen(block)).is_true()
	var werte: Dictionary = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)
	a.kern.rueckstand_max_setzen(werte[&"live_rueckstand_max_s"] as int)
	a.kern.nachhol_sicherung_setzen(werte[&"nachhol_sicherung_s"] as int)
	a.kern.ereignisse_je_sekunde_setzen(7000)
	var besitzer: Array[int] = [SPIELER, KI]
	a.wirtschaft = Wirtschaft.new(KernEinstellungen.new(), RegeldatenWa0.regeldaten(), WeltdatenW1.new(),
			SrLesesichtDouble.new(), besitzer)
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(
			{&"wirtschaft": a.wirtschaft, &"identitaet": a.identitaet}):
		a.kern.modul_registrieren(system)
	assert_bool(a.kern.starten()).is_true()
	a.wirtschaft.startzustand_anlegen(Gruendung.new(), LesesichtRegister.new())
	a.kern.stand_uebernehmen(a.sz.uhr.jetzt_s())
	a.kern.zeit_pruefen()
	assert_str(String(a.kern.zustand())).is_equal("live")
	return a


# [Prüfsumme als Text, Fehlerzähler, Zufallsindex als Liste] des Hauptverlaufs.
func _stand(a: Aufbau) -> Array:
	var summe: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(a.kern.abschnitte_schreiben())
	assert_bool(summe.ok).is_true()
	return [summe.als_text(), a.kern.fehler_wert(), a.kern.zufall_zustand().als_liste()]


# S-1: angemeldete Sichten tragen snapshot_id und gueltig_ab_s des Snapshots; die Anmeldung gilt auch für eine
# spätere Port-Instanz (Kern.lesesicht_port liefert je Aufruf eine neue).
func test_s1_angemeldete_sichten_tragen_id_und_zeit_des_snapshots() -> void:
	# Arrange
	var a: Aufbau = _aufbau()
	var anmeldung: Array[StringName] = [&"wirtschaft", &"identitaet"]
	a.kern.lesesicht_port().sichten_anmelden(anmeldung)

	# Act: zwei Snapshots über neue Port-Instanzen
	var erster: Snapshot = a.kern.lesesicht_port().snapshot()
	var zweiter: Snapshot = a.kern.lesesicht_port().snapshot()

	# Assert
	for s: Snapshot in [erster, zweiter]:
		var w: Lesesicht = s.sicht(&"wirtschaft")
		assert_bool(w is WirtschaftLesesicht).is_true()
		assert_int(w.snapshot_id).is_equal(s.snapshot_id)
		assert_int(w.gueltig_ab_s).is_equal(s.spielzeit_s)
		assert_int((w as WirtschaftLesesicht).kasse).is_equal(a.wirtschaft.konto(SPIELER).kasse)
		var i: Lesesicht = s.sicht(&"identitaet")
		assert_bool(i is IdentitaetLesesicht).is_true()
		assert_int(i.snapshot_id).is_equal(s.snapshot_id)
		assert_int(i.gueltig_ab_s).is_equal(s.spielzeit_s)
	assert_int(erster.spielzeit_s).is_equal(a.kern.lesesicht_spielzeit_s())
	assert_int(zweiter.snapshot_id).is_greater(erster.snapshot_id)
	assert_int(zweiter.sicht(&"wirtschaft").snapshot_id).is_not_equal(erster.sicht(&"wirtschaft").snapshot_id)


# S-2: nicht angemeldet, ohne Modul oder ohne jede Anmeldung liefert sicht null.
func test_s2_nicht_angemeldet_oder_ohne_modul_liefert_null() -> void:
	# Arrange
	var a: Aufbau = _aufbau()
	var ohne: Snapshot = a.kern.lesesicht_port().snapshot()
	var anmeldung: Array[StringName] = [&"wirtschaft", SCHLUESSEL_OHNE_MODUL]
	a.kern.lesesicht_port().sichten_anmelden(anmeldung)

	# Act
	var mit: Snapshot = a.kern.lesesicht_port().snapshot()

	# Assert
	assert_object(ohne.sicht(&"wirtschaft")).is_null()
	assert_object(mit.sicht(&"wirtschaft")).is_not_null()
	assert_object(mit.sicht(&"identitaet")).is_null()
	assert_object(mit.sicht(SCHLUESSEL_OHNE_MODUL)).is_null()


# S-2: Ändert sich der Zustand nach snapshot(), bleibt die Sicht des alten Snapshots beim Wert des Bauens.
func test_s2_zustandswechsel_aendert_alte_sicht_nicht() -> void:
	# Arrange
	var a: Aufbau = _aufbau()
	var anmeldung: Array[StringName] = [&"wirtschaft", &"identitaet"]
	a.kern.lesesicht_port().sichten_anmelden(anmeldung)
	var alt: Snapshot = a.kern.lesesicht_port().snapshot()
	var kasse_alt: int = a.wirtschaft.konto(SPIELER).kasse

	# Act: Zustand ändern, neuen Snapshot bauen
	a.wirtschaft.konto(SPIELER).kasse += KASSE_DELTA
	a.wirtschaft.konto(KI).kasse += KASSE_DELTA
	a.identitaet.farbe = FARBE_NEU
	var neu: Snapshot = a.kern.lesesicht_port().snapshot()

	# Assert
	var w_alt: WirtschaftLesesicht = alt.sicht(&"wirtschaft") as WirtschaftLesesicht
	assert_int(w_alt.kasse).is_equal(kasse_alt)
	assert_int(w_alt.kassen[KI]).is_equal(a.wirtschaft.konto(KI).kasse - KASSE_DELTA)
	assert_str(String((alt.sicht(&"identitaet") as IdentitaetLesesicht).hausfarbe_schluessel)).is_equal(String(FARBE_ALT))
	assert_int(w_alt.snapshot_id).is_equal(alt.snapshot_id)
	assert_int((neu.sicht(&"wirtschaft") as WirtschaftLesesicht).kasse).is_equal(kasse_alt + KASSE_DELTA)
	assert_str(String((neu.sicht(&"identitaet") as IdentitaetLesesicht).hausfarbe_schluessel)).is_equal(String(FARBE_NEU))


# S-3: Prüfsumme, Fehlerzähler und Zufallsindex sind mit und ohne Anmeldung gleich.
func test_s3_anmeldung_aendert_pruefsumme_fehler_und_zufallsindex_nicht() -> void:
	# Arrange: zwei gleiche Hauptverläufe, nur einer meldet an
	var ohne: Aufbau = _aufbau()
	var mit: Aufbau = _aufbau()
	var vorher: Array = _stand(mit)
	var anmeldung: Array[StringName] = [&"wirtschaft", &"identitaet", SCHLUESSEL_OHNE_MODUL]
	mit.kern.lesesicht_port().sichten_anmelden(anmeldung)

	# Act
	for n: int in SNAPSHOTS_S3:
		ohne.kern.lesesicht_port().snapshot()
		var s: Snapshot = mit.kern.lesesicht_port().snapshot()
		assert_object(s.sicht(&"wirtschaft")).is_not_null()

	# Assert
	var stand_ohne: Array = _stand(ohne)
	var stand_mit: Array = _stand(mit)
	assert_str(stand_mit[0] as String).is_equal(stand_ohne[0] as String)
	assert_int(stand_mit[1] as int).is_equal(stand_ohne[1] as int)
	assert_array(stand_mit[2] as Array).is_equal(stand_ohne[2] as Array)
	assert_array(stand_mit).is_equal(vorher)
