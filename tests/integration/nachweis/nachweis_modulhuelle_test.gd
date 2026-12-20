## Prüft die Modulhülle des Nachweises und seine Anmeldung durch den Host (Nachweis Story 003, ADR-0006 §3).
## Hülle: alle Port-Methoden, leere Fensterdaten, Rundlauf. Anmeldung: Der Produktionsstart bringt einen [Nachweis] mit
## und meldet ihn vor `laden_starten` an; eine zweite Anmeldung lässt den Start scheitern. Architektur-Scan: kein Kommando-
## Bezug und kein Schreibzugriff auf Abschnitte unter `src/systeme/nachweis/`.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const NACHWEIS_ORDNER: String = "res://src/systeme/nachweis/"


## Kern, der `nachweis_anmelden` und `laden_starten` in ein Protokoll schreibt.
class ProtokollKern extends Kern:
	var protokoll: Array[String] = []
	var nachweise: Array = []

	func _init(uhr: UhrPort, scheiben: ScheibenPort, speicher: SpeicherPort, regeln: Regeldaten,
			hausfarben: RefCounted, einstellungen: KernEinstellungen) -> void:
		super._init(uhr, scheiben, speicher, regeln, hausfarben, einstellungen)

	func nachweis_anmelden(port: NachweisPort) -> void:
		protokoll.append("nachweis")
		nachweise.append(port)

	func laden_starten(_stand_quelle: Callable) -> bool:
		protokoll.append("laden_starten")
		return true


func _kern_fabrik(uhr: UhrPort, scheiben: ScheibenPort, speicher: SpeicherPort, regeln: Regeldaten,
		hausfarben: RefCounted, einstellungen: KernEinstellungen) -> Kern:
	return ProtokollKern.new(uhr, scheiben, speicher, regeln, hausfarben, einstellungen)


func _host() -> Host:
	return auto_free(load(HOST_SZENE).instantiate())


# --- AC-1 Hülle ---

func test_ac1_huelle_ist_ein_port_und_kein_fachsystem() -> void:
	var n: Nachweis = Nachweis.new()
	assert_bool(n is NachweisPort).is_true()
	var als_variante: Variant = n
	assert_bool(als_variante is Fachsystem).is_false()


func test_ac1_ohne_fenster_sind_alle_antworten_leer() -> void:
	var n: Nachweis = Nachweis.new()
	assert_int(n.naechste_grenze_s()).is_equal(-1)
	assert_object(n.fensterdaten_lesen()).is_null()
	var kommando: Kommando = null
	var liste: Array[KontrollAuftrag] = n.kommando_angenommen(kommando, 0, 0, null, null)
	assert_array(liste).is_empty()


func test_ac1_alle_meldungen_ohne_fenster_sind_wirkungslos() -> void:
	var n: Nachweis = Nachweis.new()
	n.fensterende_erreicht(10, -1, null)
	n.zielzeit_bestaetigt(10)
	n.zwischenstand_angelegt(5, 0, null)
	n.kontrolle_gestartet(5, 0, 1)
	n.besuch_begonnen(100)
	n.kontrolle_am_halt(5, 0, 10, null)
	n.kontrolle_nicht_ermittelt(5, 0, &"zwischenstand_fehlt")
	assert_int(n.naechste_grenze_s()).is_equal(-1)
	assert_object(n.fensterdaten_lesen()).is_null()


# --- AC-3 Fensterdaten im Rundlauf ---

func test_ac3_rundlauf_liefert_denselben_wertbaum() -> void:
	var a: Nachweis = Nachweis.new()
	a.zuruecksetzen({"auftraege": [[100, 0], [100, 7]]})
	var gelesen: Variant = a.fensterdaten_lesen()
	var b: Nachweis = Nachweis.new()
	b.zuruecksetzen(gelesen)
	assert_that(b.fensterdaten_lesen()).is_equal(gelesen)
	assert_that((b.fensterdaten_lesen() as Dictionary)["auftraege"]).is_equal([[100, 0], [100, 7]])


func test_ac3_zuruecksetzen_null_leert() -> void:
	var n: Nachweis = Nachweis.new()
	n.zuruecksetzen({"auftraege": [[100, 0]]})
	n.zuruecksetzen(null)
	assert_object(n.fensterdaten_lesen()).is_null()


func test_ac3_lesen_aendert_nichts_und_gibt_eine_kopie() -> void:
	var n: Nachweis = Nachweis.new()
	n.zuruecksetzen({"auftraege": [[100, 0]]})
	var vorher: Variant = n.fensterdaten_lesen()
	((vorher as Dictionary)["auftraege"] as Array).append([1, 1])
	assert_that(n.fensterdaten_lesen()).is_equal({"auftraege": [[100, 0]]})


func test_ac3_unbrauchbare_daten_leeren_und_unbrauchbare_paare_entfallen() -> void:
	var n: Nachweis = Nachweis.new()
	n.zuruecksetzen({"auftraege": [[100, 0]]})
	n.zuruecksetzen("kein Wertbaum")
	assert_object(n.fensterdaten_lesen()).is_null()
	n.zuruecksetzen({"auftraege": [[100, 0], [1], "x", [2, "y"]]})
	assert_that((n.fensterdaten_lesen() as Dictionary)["auftraege"]).is_equal([[100, 0]])


# --- AC-2 Anmeldung ---

func test_ac2_produktionseingaben_bringen_einen_nachweis_mit() -> void:
	var e: Host.Eingaben = _host().produktions_eingaben()
	assert_bool(e.nachweis is Nachweis).is_true()


func test_ac2_produktionsstart_meldet_den_nachweis_vor_dem_laden_an() -> void:
	var host: Host = _host()
	var eingaben: Host.Eingaben = host.produktions_eingaben()
	eingaben.kern_fabrik = _kern_fabrik
	var e: Host.Ergebnis = host.starten(eingaben)
	assert_str(String(e.fehler)).is_equal("")
	assert_bool(host.laden_beginnen(e, Callable())).is_true()
	var kern: ProtokollKern = e.kern as ProtokollKern
	assert_array(kern.protokoll).is_equal(["nachweis", "laden_starten"])
	assert_bool(kern.nachweise[0] is Nachweis).is_true()


func test_ac2_produktionsstart_schreibt_ohne_fenster_keinen_fenster_abschnitt() -> void:
	var host: Host = _host()
	var eingaben: Host.Eingaben = host.produktions_eingaben()
	var e: Host.Ergebnis = host.starten(eingaben)
	assert_str(String(e.fehler)).is_equal("")
	var abschnitte: Dictionary = {}
	e.kern._fenster_abschnitt_anhaengen(abschnitte)
	assert_bool(abschnitte.has(String(Kern.FENSTER_SCHLUESSEL))).is_false()


func test_ac2_zweite_anmeldung_laesst_den_start_scheitern() -> void:
	var host: Host = _host()
	var eingaben: Host.Eingaben = host.produktions_eingaben()
	eingaben.kern_fabrik = _kern_fabrik
	var e: Host.Ergebnis = host.starten(eingaben)
	assert_bool(host.nachweis_anmelden(e, Nachweis.new())).is_false()
	assert_str(String(e.fehler)).is_equal(String(Host.FEHLER_NACHWEIS))
	assert_bool(host.laden_beginnen(e, Callable())).is_false()
	assert_int((e.kern as ProtokollKern).nachweise.size()).is_equal(1)


# --- AC-4 Architektur-Scan ---

func test_ac4_kein_kommandobezug_und_kein_abschnittsschreiben() -> void:
	var verboten: Array[String] = ["KommandoPort", "kommando_senden", "kommando_pruefen", "Fachsystem",
			"SpeicherPort", "platz_schreiben", "welt_anlegen"]
	var dateien: PackedStringArray = DirAccess.get_files_at(NACHWEIS_ORDNER)
	var gescannt: int = 0
	for datei: String in dateien:
		if not datei.ends_with(".gd"):
			continue
		gescannt += 1
		var text: String = FileAccess.get_file_as_string(NACHWEIS_ORDNER + datei)
		for zeile: String in text.split("\n"):
			if zeile.strip_edges().begins_with("##"):
				continue
			for wort: String in verboten:
				assert_bool(zeile.contains(wort)).override_failure_message("%s: %s" % [datei, wort]).is_false()
	assert_int(gescannt).is_greater(0)
