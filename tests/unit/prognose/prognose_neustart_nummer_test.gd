## Prognose Story 011: Anforderungsnummer, doppelter Neustart und Auswertung von `kommando_angenommen` ohne Kern
## (GDD AC-4 Teil Nummer, AC-28 Teil Bestätigen; ADR-0006 §2). Die Prognose steht allein; die Anforderungen warten.
extends GdUnitTestSuite

const EINSTELLUNGEN: GDScript = preload("res://tests/fixtures/prognose/prognose_einstellungen_fixture.gd")
const OBERFLAECHE: GDScript = preload("res://tests/fixtures/prognose/prognose_oberflaechen_double.gd")


func _kandidaten(anzahl: int = 3) -> Array[Kommando]:
	var k: Array[Kommando] = []
	for i: int in anzahl:
		k.append(OBERFLAECHE.kommando(&"takt_setzen", 1, i + 1))
	return k


func _prognose() -> Prognose:
	var p: Prognose = Prognose.new(Callable())
	EINSTELLUNGEN.verdrahten(p)
	return p


# Die Prognose nach dem Bestätigen von Kandidat 1 (3 Kandidaten), noch ohne Lauf.
func _nach_bestaetigen(p: Prognose) -> int:
	p.lauf_anfordern(&"brennpunkt", _kandidaten(), &"oeffnen")
	p.kommando_angenommen(OBERFLAECHE.kommando(&"takt_setzen", 1, 1))
	return p.lesesicht().anforderungsnummer


# AC-4: Jede neu vergebene Nummer ist größer als jede frühere.
func test_nummern_steigen_streng() -> void:
	var p: Prognose = _prognose()
	var n1: int = p.lauf_anfordern(&"brennpunkt", _kandidaten(), &"oeffnen")
	var n2: int = p.lauf_anfordern(&"brennpunkt", _kandidaten(), &"wahl")
	var n3: int = p.lauf_anfordern(&"linie", _kandidaten(), &"zurueck")
	assert_bool(n1 < n2 and n2 < n3).is_true()


# AC-4: Die Nummer des selbst gestarteten Laufs ist die nächste aus demselben Zähler.
func test_selbst_gestarteter_lauf_erhaelt_die_naechste_nummer() -> void:
	var p: Prognose = _prognose()
	var n1: int = p.lauf_anfordern(&"brennpunkt", _kandidaten(), &"oeffnen")
	p.kommando_angenommen(OBERFLAECHE.kommando(&"takt_setzen", 1, 1))
	assert_int(p.lesesicht().anforderungsnummer).is_equal(n1 + 1)
	assert_str(String(p.lesesicht().zustand)).is_equal(String(PrognoseLesesicht.ZUSTAND_WARTET))
	assert_int(p.lesesicht().kandidaten.size()).is_equal(2)
	var danach: int = p.lauf_anfordern(&"brennpunkt", _kandidaten(), &"oeffnen")
	assert_int(danach).is_equal(n1 + 2)


# AC-3: Die 2 offenen Kandidaten bleiben, in Reihenfolge, ohne den bestätigten.
func test_bestaetigen_stellt_die_offenen_kandidaten_ein() -> void:
	var p: Prognose = _prognose()
	p.lauf_anfordern(&"brennpunkt", _kandidaten(), &"oeffnen")
	p.kommando_angenommen(OBERFLAECHE.kommando(&"takt_setzen", 1, 2))
	assert_bool(p.anforderungen_offen()).is_true()
	assert_int(p.lesesicht().kandidaten.size()).is_equal(2)


# AC-3: Ein Kommando, das keinen Kandidaten trifft (anderes Ziel, anderer Besitzer, andere Art), ändert nichts.
func test_fremdes_kommando_aendert_nichts() -> void:
	var p: Prognose = _prognose()
	var n: int = p.lauf_anfordern(&"brennpunkt", _kandidaten(), &"oeffnen")
	p.kommando_angenommen(OBERFLAECHE.kommando(&"takt_setzen", 1, 99))
	p.kommando_angenommen(OBERFLAECHE.kommando(&"takt_setzen", 2, 1))
	p.kommando_angenommen(OBERFLAECHE.kommando(&"grundsatz_setzen", 1, 1))
	assert_int(p.lesesicht().anforderungsnummer).is_equal(n)
	assert_int(p.lesesicht().kandidaten.size()).is_equal(3)
	assert_int(p.lauf_anfordern(&"brennpunkt", _kandidaten(), &"oeffnen")).is_equal(n + 1)


# Der Kern ergänzt `nutzdaten` um eigene Schlüssel; der Abgleich bleibt ein Treffer.
func test_zusaetzliche_nutzdaten_des_kerns_stoeren_den_abgleich_nicht() -> void:
	var p: Prognose = _prognose()
	var n: int = p.lauf_anfordern(&"brennpunkt", _kandidaten(), &"oeffnen")
	var angenommen: Kommando = OBERFLAECHE.kommando(&"takt_setzen", 1, 1)
	angenommen.nutzdaten["kern_marke"] = 7
	p.kommando_angenommen(angenommen)
	assert_int(p.lesesicht().anforderungsnummer).is_equal(n + 1)


# Implementation Notes: Ist kein Kandidat mehr offen, geht der Lauf nach Ruht, ohne neue Nummer.
func test_letzter_kandidat_bestaetigt_ergibt_ruht_ohne_neue_nummer() -> void:
	var p: Prognose = _prognose()
	var n: int = p.lauf_anfordern(&"brennpunkt", _kandidaten(1), &"oeffnen")
	p.kommando_angenommen(OBERFLAECHE.kommando(&"takt_setzen", 1, 1))
	assert_bool(p.anforderungen_offen()).is_false()
	assert_str(String(p.lesesicht().zustand)).is_equal(String(PrognoseLesesicht.ZUSTAND_RUHT))
	assert_int(p.lesesicht().anforderungsnummer).is_equal(n)
	assert_int(p.lauf_anfordern(&"brennpunkt", _kandidaten(), &"oeffnen")).is_equal(n + 1)


# AC-4: katalog_neu mit gleicher gefilterter Liste: keine Nummer, kein weiterer Lauf, Nummer des selbst gestarteten Laufs.
func test_katalog_neu_mit_gleicher_liste_wird_unterdrueckt() -> void:
	var p: Prognose = _prognose()
	var selbst: int = _nach_bestaetigen(p)
	var offen: Array[Kommando] = [OBERFLAECHE.kommando(&"takt_setzen", 1, 2), OBERFLAECHE.kommando(&"takt_setzen", 1, 3)]
	assert_int(p.lauf_anfordern(&"brennpunkt", offen, &"katalog_neu")).is_equal(selbst)
	assert_int(p.lesesicht().anforderungsnummer).is_equal(selbst)
	assert_int(p.lauf_anfordern(&"brennpunkt", _kandidaten(), &"oeffnen")).is_equal(selbst + 1)


# AC-4: Die Liste wird nach dem Filtern verglichen (ein Kommando ohne Prognose fällt weg).
func test_katalog_neu_vergleicht_die_gefilterte_liste() -> void:
	var p: Prognose = _prognose()
	var selbst: int = _nach_bestaetigen(p)
	var geliefert: Array[Kommando] = [OBERFLAECHE.kommando(&"takt_setzen", 1, 2), OBERFLAECHE.kommando(&"takt_setzen", 1, 3),
			OBERFLAECHE.kommando(&"linie_aufloesen", 1, 4)]
	assert_int(p.lauf_anfordern(&"brennpunkt", geliefert, &"katalog_neu")).is_equal(selbst)


# AC-4: Mit Anlass oeffnen und gleicher Liste ersetzt die Anforderung den Lauf mit neuer Nummer.
func test_oeffnen_mit_gleicher_liste_ersetzt_mit_neuer_nummer() -> void:
	var p: Prognose = _prognose()
	var selbst: int = _nach_bestaetigen(p)
	var offen: Array[Kommando] = [OBERFLAECHE.kommando(&"takt_setzen", 1, 2), OBERFLAECHE.kommando(&"takt_setzen", 1, 3)]
	assert_int(p.lauf_anfordern(&"brennpunkt", offen, &"oeffnen")).is_equal(selbst + 1)
	assert_int(p.lesesicht().anforderungsnummer).is_equal(selbst + 1)


# AC-4: katalog_neu mit geänderter Liste ist keine Unterdrückung.
func test_katalog_neu_mit_anderer_liste_ersetzt() -> void:
	var p: Prognose = _prognose()
	var selbst: int = _nach_bestaetigen(p)
	var anders: Array[Kommando] = [OBERFLAECHE.kommando(&"takt_setzen", 1, 2)]
	assert_int(p.lauf_anfordern(&"brennpunkt", anders, &"katalog_neu")).is_equal(selbst + 1)


# AC-4: Ohne einen selbst gestarteten Lauf unterdrückt katalog_neu nie.
func test_katalog_neu_ohne_selbst_gestarteten_lauf_ersetzt() -> void:
	var p: Prognose = _prognose()
	var n: int = p.lauf_anfordern(&"brennpunkt", _kandidaten(), &"oeffnen")
	assert_int(p.lauf_anfordern(&"brennpunkt", _kandidaten(), &"katalog_neu")).is_equal(n + 1)


# Implementation Notes: lauf_verwerfen vergibt keine Nummer.
func test_lauf_verwerfen_vergibt_keine_nummer() -> void:
	var p: Prognose = _prognose()
	var n: int = p.lauf_anfordern(&"brennpunkt", _kandidaten(), &"oeffnen")
	p.lauf_verwerfen(&"schliessen")
	assert_int(p.lesesicht().anforderungsnummer).is_equal(n)
	assert_str(String(p.lesesicht().zustand)).is_equal(String(PrognoseLesesicht.ZUSTAND_RUHT))
	assert_int(p.lauf_anfordern(&"brennpunkt", _kandidaten(), &"oeffnen")).is_equal(n + 1)
