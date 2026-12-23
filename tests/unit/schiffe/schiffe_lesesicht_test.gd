## Prüft die Lesesicht von Schiffe und Reisen (Schiffe Story 030, GDD AC-46, ADR-0005 §3 und §7).
## Aufbau: `S1`, `W1`, Linie L über die Häfen 1, 2, 3 (Wendehäfen 1 und 3).
extends GdUnitTestSuite

const SPIELER: int = 1
const GEGNER: int = 2
const L: int = 100
const T: int = 1794200000
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const KLASSE_K: StringName = &"1"
const KLASSE_H: StringName = &"2"


class KeineQuelle extends UmlaufQuelle:
	func umlauf_s(_haefen: Array[int], _bezugsklasse: int) -> int:
		return UmlaufQuelle.KEINE


class Aufbau extends RefCounted:
	var abschnitt: SchiffeAbschnitt = SchiffeAbschnitt.new()
	var sicht: LiniennetzLesesicht
	var naechste_quelle: int = 1000


func _bauen() -> Aufbau:
	var a: Aufbau = Aufbau.new()
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	assert_bool(ln.ok()).is_true()
	var netz: Liniennetz = Liniennetz.new(KernEinstellungen.new(), ln.regeldaten,
			WeltLeser.aus_abschnitt(WeltMini.daten()))
	var haefen: Array[int] = [1, 2, 3]
	netz.zustand().setzen(Linie.new(L, SPIELER, haefen, 1))
	a.sicht = LiniennetzLesesicht.aufbauen(netz.zustand(), ln.regeldaten,
			KeineQuelle.new(), {} as Dictionary[int, int], T)
	return a


func _schiff(a: Aufbau, besitzer: int, klasse: StringName, hafen: int,
		zustand: SchiffZustand.Wert = SchiffZustand.Wert.UNZUGETEILT) -> Schiff:
	var s: Schiff = Schiff.new(a.naechste_quelle, besitzer, klasse, hafen)
	a.naechste_quelle += 1
	s.zustand = zustand
	if zustand != SchiffZustand.Wert.UNZUGETEILT:
		s.linie = L
	a.abschnitt.schiff_setzen(s)
	return s


func _lesen(a: Aufbau, zeit: int = T) -> SchiffeLesesicht:
	return SchiffeLesesicht.aufbauen(a.abschnitt, SchiffeFixture.welt_leser(), SchiffeFixture.regeldaten(),
			a.sicht, zeit, 7)


func _bytes(a: Aufbau) -> PackedByteArray:
	var w: AbschnittSchreiber = AbschnittSchreiber.new()
	a.abschnitt.schreiben(w)
	var k: WertbaumKodierer.Ergebnis = w.kodieren()
	assert_bool(k.ok).is_true()
	return k.bytes


# AC-46: H fährt von Hafen 2 nach 3, hin, 180 TEU.
func test_ac46_schiff_in_fahrt_traegt_alle_felder() -> void:
	var a: Aufbau = _bauen()
	var h: Schiff = _schiff(a, SPIELER, KLASSE_H, 2, SchiffZustand.Wert.FAEHRT)
	h.richtung = Linie.Richtung.HIN
	h.abschnitt = 1
	h.t_start = T
	h.t_ankunft = T + 20000
	var p: Posten = Posten.new()
	p.menge_teu = 180
	h.posten.append(p)
	var vorher: PackedByteArray = _bytes(a)
	var sicht: SchiffeLesesicht = _lesen(a)
	var s: SchiffeLesesicht.SchiffSicht = sicht.schiff(h.quelle)
	assert_object(s).is_not_null()
	assert_int(s.quelle).is_equal(h.quelle)
	assert_int(s.besitzer).is_equal(SPIELER)
	assert_str(String(s.klasse)).is_equal("2")
	assert_int(s.linie).is_equal(L)
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.FAEHRT)
	assert_bool(s.ausscheidend).is_false()
	assert_int(s.hafen).is_equal(2)
	assert_int(s.ziel_hafen).is_equal(3)
	assert_int(s.richtung).is_equal(Linie.Richtung.HIN)
	assert_int(s.t_start).is_equal(T)
	assert_int(s.t_ankunft).is_equal(T + 20000)
	assert_int(s.t_abfahrt).is_equal(Linie.KEINE)
	assert_int(s.ladung_teu).is_equal(180)
	assert_int(sicht.schiffe_zugeteilt(L)).is_equal(1)
	assert_int(sicht.flotte(SPIELER).get(KLASSE_H, 0)).is_equal(1)
	assert_int(sicht.wartezeit_kai_s(SPIELER)).is_equal(0)
	assert_int(sicht.snapshot_id).is_equal(7)
	assert_int(sicht.gueltig_ab_s).is_equal(T)
	assert_array(_bytes(a)).is_equal(vorher)


func test_ziel_hafen_ueberfuehrung_und_ruhend() -> void:
	var a: Aufbau = _bauen()
	var ue: Schiff = _schiff(a, SPIELER, KLASSE_K, 6, SchiffZustand.Wert.UEBERFUEHRUNG)
	ue.richtung = Linie.Richtung.ZURUECK
	var kai: Schiff = _schiff(a, SPIELER, KLASSE_K, 2, SchiffZustand.Wert.AM_KAI)
	var sicht: SchiffeLesesicht = _lesen(a)
	assert_int(sicht.schiff(ue.quelle).ziel_hafen).is_equal(1)
	assert_int(sicht.schiff(kai.quelle).ziel_hafen).is_equal(2)


func test_flotte_je_klasse_und_besitzer() -> void:
	var a: Aufbau = _bauen()
	_schiff(a, SPIELER, KLASSE_K, 1)
	_schiff(a, SPIELER, KLASSE_K, 1, SchiffZustand.Wert.AM_KAI)
	_schiff(a, SPIELER, KLASSE_H, 1)
	_schiff(a, GEGNER, KLASSE_H, 1)
	var sicht: SchiffeLesesicht = _lesen(a)
	var f: Dictionary = sicht.flotte(SPIELER)
	assert_int(f.get(KLASSE_K, 0)).is_equal(2)
	assert_int(f.get(KLASSE_H, 0)).is_equal(1)
	assert_int(sicht.flotte(GEGNER).get(KLASSE_H, 0)).is_equal(1)
	assert_int(sicht.flotte(99).size()).is_equal(0)


func test_wartezeit_kai_s_zur_zeit_der_sicht() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _schiff(a, SPIELER, KLASSE_K, 2, SchiffZustand.Wert.WARTET_AUF_KAI)
	assert_bool(WartezeitZaehler.eintritt(a.abschnitt, SPIELER, T)).is_true()
	var sicht: SchiffeLesesicht = _lesen(a, T + 600)
	assert_int(sicht.wartezeit_kai_s(SPIELER)).is_equal(WartezeitZaehler.wartezeit_kai_s(a.abschnitt, SPIELER, T + 600))
	assert_int(sicht.wartezeit_kai_s(SPIELER)).is_greater(0)
	assert_int(s.quelle).is_greater(0)


# Schreiben in die Rückgabe ändert weder den Zustand noch eine zweite Lesung.
func test_schreiben_in_die_rueckgabe_aendert_nichts() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _schiff(a, SPIELER, KLASSE_K, 2, SchiffZustand.Wert.FAEHRT)
	var vorher: PackedByteArray = _bytes(a)
	var sicht: SchiffeLesesicht = _lesen(a)
	var f: Dictionary = sicht.flotte(SPIELER)
	f[KLASSE_K] = 99
	f[KLASSE_H] = 5
	var liste: Array[SchiffeLesesicht.SchiffSicht] = sicht.schiffe()
	liste.clear()
	sicht.schiff(s.quelle).ladung_teu = 777
	sicht.schiff(s.quelle).linie = 0
	assert_array(_bytes(a)).is_equal(vorher)
	assert_int(sicht.flotte(SPIELER).get(KLASSE_K, 0)).is_equal(1)
	assert_bool(sicht.flotte(SPIELER).has(KLASSE_H)).is_false()
	assert_int(sicht.schiffe().size()).is_equal(1)
	assert_int(sicht.schiff(s.quelle).ladung_teu).is_equal(0)
	assert_int(sicht.schiff(s.quelle).linie).is_equal(L)


func test_ausscheidende_zaehlen_nicht_zu_schiffe_zugeteilt() -> void:
	var a: Aufbau = _bauen()
	_schiff(a, SPIELER, KLASSE_K, 2, SchiffZustand.Wert.FAEHRT)
	var aus: Schiff = _schiff(a, SPIELER, KLASSE_K, 2, SchiffZustand.Wert.FAEHRT)
	aus.ausscheidend = true
	var sicht: SchiffeLesesicht = _lesen(a)
	assert_int(sicht.schiffe_zugeteilt(L)).is_equal(1)
	assert_bool(sicht.schiff(aus.quelle).ausscheidend).is_true()
	assert_int(sicht.schiffe_zugeteilt(999)).is_equal(0)


# TD-006: Der eine Durchgang zählt je Linie wie die einzelne Frage; freie und ausscheidende Schiffe zählen nicht.
func test_zugeteilt_je_linie_gleicht_der_einzelnen_frage() -> void:
	var a: Aufbau = _bauen()
	_schiff(a, SPIELER, KLASSE_K, 2, SchiffZustand.Wert.FAEHRT)
	_schiff(a, SPIELER, KLASSE_K, 2, SchiffZustand.Wert.FAEHRT)
	_schiff(a, SPIELER, KLASSE_K, 2, SchiffZustand.Wert.FAEHRT).ausscheidend = true
	_schiff(a, SPIELER, KLASSE_K, 2, SchiffZustand.Wert.FAEHRT).linie = Schiff.KEINE_LINIE
	_schiff(a, SPIELER, KLASSE_K, 2, SchiffZustand.Wert.FAEHRT).linie = L + 1
	var sicht: SchiffeLesesicht = _lesen(a)
	assert_dict(sicht.zugeteilt_je_linie()).is_equal({L: 2, L + 1: 1})
	assert_int(sicht.schiffe_zugeteilt(L)).is_equal(2)
	assert_int(sicht.schiffe_zugeteilt(L + 1)).is_equal(1)


# Die Vorschau ist Methode der Sicht und liefert dasselbe wie ZuteilungVorschau.lesen (Story 014).
func test_zuteilung_vorschau_als_methode_der_sicht() -> void:
	var a: Aufbau = _bauen()
	_schiff(a, SPIELER, KLASSE_K, 6)
	_schiff(a, SPIELER, KLASSE_K, 4)
	var vorher: PackedByteArray = _bytes(a)
	var v: ZuteilungVorschau = _lesen(a).zuteilung_vorschau(L, 2)
	assert_int(v.betroffene).is_equal(2)
	assert_int(v.fruehste_ankunft).is_equal(T + 9000)
	assert_array(_bytes(a)).is_equal(vorher)


# Eine spätere Änderung des Zustands erreicht die schon gebaute Sicht nicht.
func test_sicht_ist_von_spaeterem_zustand_entkoppelt() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _schiff(a, SPIELER, KLASSE_K, 2, SchiffZustand.Wert.FAEHRT)
	_schiff(a, SPIELER, KLASSE_K, 1)
	var sicht: SchiffeLesesicht = _lesen(a)
	s.linie = 0
	_schiff(a, SPIELER, KLASSE_K, 6)
	assert_int(sicht.schiffe_zugeteilt(L)).is_equal(1)
	assert_int(sicht.schiffe().size()).is_equal(2)
	assert_int(sicht.zuteilung_vorschau(L, 2).betroffene).is_equal(1)


# Netz mit `letzte_abfahrt` je Richtung (Takt 43200 s), damit der Wendehafen eine spätere freie Abfahrt hat.
func _letzte_abfahrt_setzen(a: Aufbau, hin: int, zurueck: int) -> void:
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	var netz: Liniennetz = Liniennetz.new(KernEinstellungen.new(), ln.regeldaten,
			WeltLeser.aus_abschnitt(WeltMini.daten()))
	var haefen: Array[int] = [1, 2, 3]
	var linie: Linie = Linie.new(L, SPIELER, haefen, 1)
	linie.richtung(Linie.Richtung.HIN).letzte_abfahrt = hin
	linie.richtung(Linie.Richtung.ZURUECK).letzte_abfahrt = zurueck
	netz.zustand().setzen(linie)
	a.sicht = LiniennetzLesesicht.aufbauen(netz.zustand(), ln.regeldaten,
			KeineQuelle.new(), {} as Dictionary[int, int], T)


func _am_kai(a: Aufbau, hafen: int, abschnitt: int, richtung: Linie.Richtung) -> Schiff:
	var s: Schiff = _schiff(a, SPIELER, KLASSE_K, hafen, SchiffZustand.Wert.AM_KAI)
	s.abschnitt = abschnitt
	s.richtung = richtung
	s.t_abfahrt = T + 1200
	return s


# AC-46: Am Kai steht im Zustand das Ende der Liegezeit; am Wendehafen fährt das Schiff erst mit dem Takt der neuen Richtung.
func test_t_abfahrt_am_kai_im_wendehafen_nennt_naechste_freie_abfahrt() -> void:
	var a: Aufbau = _bauen()
	_letzte_abfahrt_setzen(a, T - 13200, T - 3200)
	var ende: Schiff = _am_kai(a, 3, 2, Linie.Richtung.HIN)
	var anfang: Schiff = _am_kai(a, 1, 0, Linie.Richtung.ZURUECK)

	var sicht: SchiffeLesesicht = _lesen(a)

	assert_int(sicht.schiff(ende.quelle).t_abfahrt).is_equal(T + 40000)
	assert_int(sicht.schiff(anfang.quelle).t_abfahrt).is_equal(T + 30000)


func test_t_abfahrt_am_kai_im_wendehafen_mit_freiem_takt_nennt_ende_der_liegezeit() -> void:
	var a: Aufbau = _bauen()
	var s: Schiff = _am_kai(a, 3, 2, Linie.Richtung.HIN)

	assert_int(_lesen(a).schiff(s.quelle).t_abfahrt).is_equal(T + 1200)


func test_t_abfahrt_im_zwischenhafen_nennt_ende_der_liegezeit() -> void:
	var a: Aufbau = _bauen()
	_letzte_abfahrt_setzen(a, T - 13200, T - 3200)
	var s: Schiff = _am_kai(a, 2, 1, Linie.Richtung.HIN)

	assert_int(_lesen(a).schiff(s.quelle).t_abfahrt).is_equal(T + 1200)


func test_t_abfahrt_wartet_auf_abfahrt_nennt_reservierte_zeit() -> void:
	var a: Aufbau = _bauen()
	_letzte_abfahrt_setzen(a, T - 13200, T + 9000)
	var s: Schiff = _schiff(a, SPIELER, KLASSE_K, 3, SchiffZustand.Wert.WARTET_AUF_ABFAHRT)
	s.abschnitt = 2
	s.richtung = Linie.Richtung.ZURUECK
	s.t_abfahrt = T + 9000

	assert_int(_lesen(a).schiff(s.quelle).t_abfahrt).is_equal(T + 9000)


func test_t_abfahrt_ohne_abfahrt_bleibt_keine_zeit() -> void:
	var a: Aufbau = _bauen()
	var aus: Schiff = _am_kai(a, 2, 1, Linie.Richtung.HIN)
	aus.ausscheidend = true
	var kai: Schiff = _schiff(a, SPIELER, KLASSE_K, 2, SchiffZustand.Wert.WARTET_AUF_KAI)
	var frei: Schiff = _schiff(a, SPIELER, KLASSE_K, 1)

	var sicht: SchiffeLesesicht = _lesen(a)

	for s: Schiff in [aus, kai, frei]:
		assert_int(sicht.schiff(s.quelle).t_abfahrt).is_equal(Linie.KEINE)
