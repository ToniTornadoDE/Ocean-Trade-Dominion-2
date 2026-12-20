## Gescheiterte Gründung am echten Kern (ADR-0001 Entscheidung 7, ADR-0002 §16, ADR-0014 Zeile 69 und 78):
## Bei `gescheitert` verwirft der Kern den Startzustand; die Lesesicht der Identität bleibt leer, bis ein
## späteres Laden oder eine erfolgreiche Gründung sie neu füllt.
extends GdUnitTestSuite

const WELT_SEED: int = 20261219
const NAME: String = "Nordlicht"


class Aufbau extends RefCounted:
	var sz: SzFabrik.SzAufbau
	var kern: Kern
	var haus: Identitaet


func _haus(hafen: int = 1) -> Identitaet:
	var haefen: Array[int] = [1, 2, 3]
	var p: IdentitaetRegeldaten.Pruefung = IdentitaetRegeldaten.pruefen(hafen, haefen, [&"minze"] as Array[StringName])
	assert_bool(p.ok()).is_true()
	return Identitaet.new(p.regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()), _tabellen())

# Die Unicode-Tabellen der Namenslänge (ADR-0011); Identität misst damit beim Laden.
func _tabellen() -> UnicodeTabellen:
	var p: UnicodeTabellen.Pruefung = UnicodeTabellen.aus_text(
			FileAccess.get_file_as_string("res://assets/data/text/unicode_namen.json"))
	assert_bool(p.ok()).is_true()
	return p.tabellen



func _gruendung(name_: String, farbe: StringName = &"violett") -> Gruendung:
	var g: Gruendung = Gruendung.new()
	g.name = name_
	g.hausfarbe = farbe
	g.welt_seed = WELT_SEED
	return g


# Baut einen gestarteten Kern mit echter Identität; die übrigen Fachsysteme sind Testsysteme.
func _bauen(hafen: int = 1) -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.haus = _haus(hafen)
	a.sz = SzFabrik.sz_bauen()
	a.kern = Kern.new(a.sz.uhr, a.sz.scheibe, a.sz.speicher, a.sz.regeln, null, KernEinstellungen.new())
	var klasse_b: Dictionary = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)
	a.kern.rueckstand_max_setzen(klasse_b[&"live_rueckstand_max_s"] as int)
	a.kern.nachhol_sicherung_setzen(klasse_b[&"nachhol_sicherung_s"] as int)
	a.kern.ereignisse_je_sekunde_setzen(7000)
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary
	var kb: Dictionary = (daten["klasse_b"] as Dictionary).duplicate()
	kb["puffer_max"] = "65536"
	kb["ereignisse_pro_tag"] = "86400"
	assert_bool(a.kern.klasse_b_uebernehmen(kb)).is_true()
	a.kern.ereignis_tabellen_setzen({}, {})
	var ka: Dictionary = daten["klasse_a"] as Dictionary
	a.kern.kontroll_grenzen_setzen(Ganzzahl.lesen(ka["zwischenstand_max"]).wert,
			Ganzzahl.lesen(ka["kontroll_versuche_max"]).wert)
	var vorgaben: Dictionary = {
		&"identitaet": a.haus,
		&"wirtschaft": TestSystemKommandos.new(&"wirtschaft"),
		a.sz.termine.schluessel(): a.sz.termine,
	}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		a.kern.modul_registrieren(system)
	assert_bool(a.kern.starten()).is_true()
	return a


func _pruefe_leer(a: Aufbau) -> void:
	assert_str(a.haus.api().identitaet_lesen().name).is_empty()
	assert_str(String(a.haus.api().identitaet_lesen().hausfarbe_schluessel)).is_empty()
	assert_int(a.haus.api().identitaet_lesen().heimathafen).is_equal(0)
	assert_bool(a.haus.ist_angelegt()).is_false()
	assert_str(a.kern.zustand()).is_equal(KernZustand.LADEN)
	assert_str(String(a.kern.kern_status().grund)).is_equal(String(GruendungAblauf.GRUND_GESCHEITERT))


# Das Speichern scheitert schon im Aufruf (Antwort kommt vor der Rückkehr).
func test_gescheitert_im_aufruf_verwirft_den_startzustand() -> void:
	var a: Aufbau = _bauen()
	a.sz.speicher.modus_setzen(FakeSpeicher.Aufruf.ANLEGEN, FakeSpeicher.Modus.SCHEITERN)
	a.kern.welt_gruenden(_gruendung(NAME))
	_pruefe_leer(a)


# Das Speichern scheitert erst später (Antwort über das Signal).
func test_gescheitert_spaeter_verwirft_den_startzustand() -> void:
	var a: Aufbau = _bauen()
	a.sz.speicher.modus_setzen(FakeSpeicher.Aufruf.ANLEGEN, FakeSpeicher.Modus.VERSPAETET)
	a.kern.welt_gruenden(_gruendung(NAME))
	assert_str(a.haus.api().identitaet_lesen().name).is_equal(NAME)
	a.sz.speicher.ausliefern_mit_fehler(&"gescheitert")
	_pruefe_leer(a)


# Erfolgreiche Gründung lässt den Startzustand stehen (Gegenprobe).
func test_ok_behaelt_den_startzustand() -> void:
	var a: Aufbau = _bauen()
	a.kern.welt_gruenden(_gruendung(NAME))
	assert_str(a.haus.api().identitaet_lesen().name).is_equal(NAME)
	assert_bool(a.haus.ist_angelegt()).is_true()
