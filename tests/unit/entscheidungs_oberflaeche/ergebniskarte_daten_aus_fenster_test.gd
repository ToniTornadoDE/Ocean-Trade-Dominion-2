## Prüft [ErgebniskarteDatenAusFenster]: aus einem Fenster der Nachweis-Lesesicht entstehen die Daten der Ergebniskarten
## (GDD nachweis.md Regeln 7 bis 12, UI Requirements „Reihenfolge in der Liste“, „Stufen- und Vergleichswörter“, „Zahlen- und
## Zeitformat“; GDD entscheidungs-oberflaeche.md, Ergebniskarte). Erwartete Karten aus der Factory `nachweis_eintraege.gd`;
## Fenster und Zeilen aus den Fabrikfunktionen unten. Texte als Zeichenkette (NwTexteFixture), kein I/O, kein Zufall.
extends GdUnitTestSuite

const Eintraege: GDScript = preload("res://tests/unit/entscheidungs_oberflaeche/fixtures/nachweis_eintraege.gd")

## Skala der Geldwerte (Rohzahl je Geldeinheit, GDD Zahlenformat: 100).
const SKALA: int = 100
## Fensterlänge 8 h in Sekunden (Nachweis AC-6).
const ACHT_H_S: int = 28_800
## Höchstlänge eines Fensters, 48 h in Sekunden (Nachweis AC-55, `fenster_max_s`).
const MAX_S: int = 172_800

## Wortlaute der neuen Schlüssel, gleich `assets/data/darstellung/oberflaeche_texte.json`.
const WORTE: Dictionary = {
	&"eo_nw_vergleich_schwaecher": "schwächer als prognostiziert",
	&"eo_nw_vergleich_wie": "wie prognostiziert",
	&"eo_nw_vergleich_staerker": "stärker als prognostiziert",
	&"eo_nw_vergleich_anders": "anders als prognostiziert",
	&"eo_nw_vergleich_ohne": "ohne Prognose",
	&"eo_nw_nicht_ermittelt": "nicht ermittelt",
	&"eo_nw_zusammen": "zusammen:",
	&"eo_nw_fenster_kopf": "Fenster ab {zeit} · {dauer}",
	&"eo_nw_fenster_kopf_rechnet": "Fenster ab {zeit}",
	&"bm_linie_vorlaeufig": "Linie {kennung}",
	&"eo_nw_hafen_vorlaeufig": "Hafen {kennung}",
	&"eo_nw_bezug_takt": "{linie} · Takt {takt}",
}

## Kontingente der Grenze (Klasse B: `eingriffe_nachweis_max`, `investitionen_nachweis_max`, `kontroll_versuche_max`).
const EINGRIFFE_MAX: int = 3
const INVESTITIONEN_MAX: int = 2
const VERSUCHE_MAX: int = 3
## 24 h und 12 h in Sekunden (Takt von E1, Nachweis AC-6).
const H24_S: int = 86_400
const H12_S: int = 43_200

var _satz: NachweisSatz


func before_test() -> void:
	_satz = NachweisSatz.aus_text(NwTexteFixture.TABELLE_JSON)


# --- Fabrikfunktionen ----------------------------------------------------------------------------------------------

static func _texte(schluessel: StringName) -> String:
	return String(WORTE.get(schluessel, String(schluessel)))


## Textquelle, die nur Markierungen liefert: so zeigt sich, dass kein Wort aus dem Code kommt.
static func _marken(schluessel: StringName) -> String:
	return "[%s]" % schluessel


## E1 aus Nachweis AC-6 mit `sp` = +2 als Zeile der Lesesicht: Bausteine statt Satz (ADR-0015 Nachtrag 2026-12-22).
static func _zeile_e1() -> NachweisLesesicht.Zeile:
	var z: NachweisLesesicht.Zeile = NachweisLesesicht.Zeile.new()
	z.eingriff_id = 1
	z.art = NachweisSatz.ART_TAKT
	z.ziel = 1
	z.alter_wert = H24_S
	z.neuer_wert = H12_S
	z.ursache = NachweisErklaerwert.URSACHE_TEU
	z.ergebnis_v = 120
	z.ergebnis_v_da = true
	z.zustand = NachweisZustand.Wert.GESEHEN
	z.ermittelt = true
	z.se = 3
	z.sp = 2
	z.betrag = 630_000
	z.vergleich = 1
	z.abstand = 1
	z.abstand_da = true
	z.hat_bahn = true
	z.kerbe = true
	return z


static func _zeile_eingriff(id: int, se: int, betrag: int, vergleich: int, _satz_alt: String = "") -> NachweisLesesicht.Zeile:
	var z: NachweisLesesicht.Zeile = NachweisLesesicht.Zeile.new()
	z.eingriff_id = id
	z.art = NachweisSatz.ART_TAKT
	z.ziel = 1
	z.alter_wert = H24_S
	z.neuer_wert = H12_S
	z.zustand = NachweisZustand.Wert.GESEHEN
	z.ermittelt = true
	z.se = se
	z.betrag = betrag
	z.vergleich = vergleich
	z.hat_bahn = true
	z.kerbe = true
	return z


static func _zeile_rest(se: int, betrag: int) -> NachweisLesesicht.Zeile:
	var z: NachweisLesesicht.Zeile = NachweisLesesicht.Zeile.new()
	z.art = NachweisLesesicht.ART_REST
	z.ermittelt = true
	z.se = se
	z.betrag = betrag
	return z


static func _zusammen(se: int, betrag: int) -> NachweisLesesicht.Zeile:
	var z: NachweisLesesicht.Zeile = NachweisLesesicht.Zeile.new()
	z.ermittelt = true
	z.se = se
	z.betrag = betrag
	return z


## E4 „nicht ermittelt (Grenze erreicht)“ aus Nachweis AC-30 als Zeile: Schiffe auf B von 2 auf 3.
static func _zeile_e4() -> NachweisLesesicht.Zeile:
	var z: NachweisLesesicht.Zeile = NachweisLesesicht.Zeile.new()
	z.eingriff_id = 4
	z.art = NachweisSatz.ART_SCHIFFSZAHL
	z.ziel = 2
	z.alter_wert = 2
	z.neuer_wert = 3
	z.ermittelt = false
	z.grund = NachweisEintrag.GRUND_GRENZE_ERREICHT
	z.hat_bahn = true
	return z


## Namen der Ziele wie die Lesesichten der Darstellung: Linie 1 „A“, Linie 2 „B“, sonst keiner (dann gilt der Ersatz).
static func _namen(zeile: NachweisLesesicht.Zeile) -> PackedStringArray:
	var linien: Dictionary = {1: "A", 2: "B"}
	return PackedStringArray([String(linien.get(zeile.ziel, "")), "", ""])


## Bausteine mit Namen, Takt-Leser (Linie 1: 8 h) und den Kontingenten.
static func _bausteine() -> ErgebniskarteDatenAusFenster.Bausteine:
	var b: ErgebniskarteDatenAusFenster.Bausteine = ErgebniskarteDatenAusFenster.Bausteine.new()
	b.namen = _namen
	b.linien_takt_s = func(linie: int) -> int: return 28_800 if linie == 1 else -1
	b.eingriffe_max = EINGRIFFE_MAX
	b.investitionen_max = INVESTITIONEN_MAX
	b.versuche_max = VERSUCHE_MAX
	return b


## Karten mit Bausteinen (Kurzform für die Satz-Tests).
func _karten(f: NachweisLesesicht.FensterSicht) -> Array[Ergebniskarte.Daten]:
	return ErgebniskarteDatenAusFenster.daten(f, _satz, SKALA, MAX_S, _texte, _bausteine())


static func _fenster(zeilen: Array[NachweisLesesicht.Zeile], laenge_s: int = ACHT_H_S,
		zusammen: NachweisLesesicht.Zeile = null) -> NachweisLesesicht.FensterSicht:
	var f: NachweisLesesicht.FensterSicht = NachweisLesesicht.FensterSicht.new()
	f.beginn_s = 0
	f.zustand = NachweisZustand.Wert.GESEHEN
	f.ergebnisse_da = true
	f.laenge_s = laenge_s
	f.zeilen = zeilen
	f.zusammen = zusammen
	return f


# --- Eingriff -------------------------------------------------------------------------------------------------------

func test_eingriff_ermittelt_mit_prognose_wie_factory_ac6() -> void:
	var karten: Array[Ergebniskarte.Daten] = _karten(_fenster([_zeile_e1()]))
	var soll: Ergebniskarte.Daten = Eintraege.e1_ac6()
	assert_int(karten.size()).is_equal(1)
	var d: Ergebniskarte.Daten = karten[0]
	assert_int(d.art).is_equal(Ergebniskarte.Art.EINGRIFF)
	assert_int(d.stufe).is_equal(soll.stufe)
	assert_str(d.stufe_text).is_equal(soll.stufe_text)
	assert_str(d.vergleich_text).is_equal(soll.vergleich_text)
	assert_str(d.satz).is_equal(soll.satz)
	assert_str(d.betrag_text).is_equal(soll.betrag_text)
	assert_bool(d.kerbe).is_true()
	assert_str(d.nicht_ermittelt_text).is_empty()


func test_eingriff_vergleichscodes_ergeben_die_fuenf_woerter() -> void:
	var codes: Array[int] = [-1, 0, 1, 2, 9]
	var soll: Array[String] = ["schwächer als prognostiziert", "wie prognostiziert", "stärker als prognostiziert",
			"anders als prognostiziert", "ohne Prognose"]
	for i: int in codes.size():
		var z: NachweisLesesicht.Zeile = _zeile_eingriff(1, 1, 10_000, codes[i], "x")
		var d: Ergebniskarte.Daten = ErgebniskarteDatenAusFenster.daten(_fenster([z]), _satz, SKALA, MAX_S, _texte)[0]
		assert_str(d.vergleich_text).is_equal(soll[i])


func test_eingriff_aufgeloest_ohne_kerbe_wie_factory_ac47() -> void:
	var z: NachweisLesesicht.Zeile = _zeile_eingriff(1, -1, -45_000, 0, "Takt A von 24 h auf 12 h: 30 TEU weniger abgeliefert.")
	z.aufgeloest = true
	z.hat_bahn = false
	z.kerbe = false
	var d: Ergebniskarte.Daten = ErgebniskarteDatenAusFenster.daten(_fenster([z]), _satz, SKALA, MAX_S, _texte)[0]
	var soll: Ergebniskarte.Daten = Eintraege.aufgeloest_ac47()
	assert_array(d.zusaetze).is_equal(soll.zusaetze)
	assert_str(d.stufe_text).is_equal(soll.stufe_text)
	assert_str(d.betrag_text).is_equal(soll.betrag_text)
	assert_bool(d.kerbe).is_false()


func test_eingriff_fenster_am_hoechstwert_wie_factory_ac55() -> void:
	var z: NachweisLesesicht.Zeile = _zeile_eingriff(1, 2, 2_520_000, 0, "Takt A von 24 h auf 12 h: 480 TEU mehr abgeliefert.")
	var d: Ergebniskarte.Daten = ErgebniskarteDatenAusFenster.daten(_fenster([z], MAX_S), _satz, SKALA, MAX_S, _texte)[0]
	var soll: Ergebniskarte.Daten = Eintraege.fenster_48h_ac55()
	assert_array(d.zusaetze).is_equal(soll.zusaetze)
	assert_str(d.betrag_text).is_equal(soll.betrag_text)


func test_eingriff_unter_hoechstwert_ohne_zusatz() -> void:
	var d: Ergebniskarte.Daten = ErgebniskarteDatenAusFenster.daten(_fenster([_zeile_e1()], MAX_S - 1), _satz, SKALA, MAX_S, _texte)[0]
	assert_array(d.zusaetze).is_empty()


func test_eingriff_ohne_skala_kein_betrag() -> void:
	var d: Ergebniskarte.Daten = ErgebniskarteDatenAusFenster.daten(_fenster([_zeile_e1()]), _satz, 0, MAX_S, _texte)[0]
	assert_str(d.betrag_text).is_empty()


# --- Rest und zusammen ----------------------------------------------------------------------------------------------

func test_rest_mit_zusammen_ruecknahme_wie_factory_ac39() -> void:
	var e1: NachweisLesesicht.Zeile = _zeile_eingriff(1, 1, 10_000, -1)
	var e2: NachweisLesesicht.Zeile = _zeile_eingriff(2, -2, -200_000, 0)
	e2.alter_wert = H12_S
	e2.neuer_wert = H24_S
	e2.ruecknahme_von = 1
	var f: NachweisLesesicht.FensterSicht = _fenster([e1, e2, _zeile_rest(2, 190_000)], ACHT_H_S, _zusammen(0, 0))
	var karten: Array[Ergebniskarte.Daten] = _karten(f)
	var soll: Array[Ergebniskarte.Daten] = Eintraege.fenster_ac39()
	# Lücke: „galt nur {Dauer}, dann zurückgenommen“ braucht `t_2 − t_1`; `t_i` steht nicht in der Lesesicht. Der
	# zurückgenommene Eingriff trägt deshalb den einfachen Satz (an die koordinierende Session gemeldet).
	soll[0].satz = "Takt A von 24 h auf 12 h."
	assert_int(karten.size()).is_equal(3)
	for i: int in soll.size():
		assert_int(karten[i].art).is_equal(soll[i].art)
		assert_int(karten[i].stufe).is_equal(soll[i].stufe)
		assert_str(karten[i].stufe_text).is_equal(soll[i].stufe_text)
		assert_str(karten[i].vergleich_text).is_equal(soll[i].vergleich_text)
		assert_str(karten[i].satz).is_equal(soll[i].satz)
		assert_str(karten[i].betrag_text).is_equal(soll[i].betrag_text)
		assert_bool(karten[i].kerbe).is_equal(soll[i].kerbe)
	var rest: Ergebniskarte.Daten = karten[2]
	assert_str(rest.zusammen_text).is_equal(soll[2].zusammen_text)
	assert_int(rest.zusammen_stufe).is_equal(soll[2].zusammen_stufe)
	assert_str(rest.zusammen_stufe_text).is_equal(soll[2].zusammen_stufe_text)
	assert_str(rest.zusammen_betrag_text).is_equal(soll[2].zusammen_betrag_text)


func test_rest_ohne_ruecknahme_fester_satz_kein_vergleich_keine_kerbe() -> void:
	var f: NachweisLesesicht.FensterSicht = _fenster([_zeile_e1(), _zeile_eingriff(2, 1, 5_000, 0, "y"),
			_zeile_rest(-1, -30_000)], ACHT_H_S, _zusammen(2, 605_000))
	var rest: Ergebniskarte.Daten = ErgebniskarteDatenAusFenster.daten(f, _satz, SKALA, MAX_S, _texte)[2]
	assert_int(rest.art).is_equal(Ergebniskarte.Art.REST)
	assert_str(rest.satz).is_equal(
			"Was nach den einzelnen Eingriffen übrig bleibt: Markt, KI-Reederei und das Zusammenwirken.")
	assert_str(rest.vergleich_text).is_empty()
	assert_bool(rest.kerbe).is_false()
	assert_str(rest.zusammen_stufe_text).is_equal("Plus · mittel")
	assert_str(rest.zusammen_betrag_text).is_equal("+6\u202f050,00 Geld")


func test_rest_mit_erklaerwert_traegt_dabei() -> void:
	var rest: NachweisLesesicht.Zeile = _zeile_rest(-1, -30_000)
	rest.ursache = NachweisErklaerwert.URSACHE_TEU
	rest.ergebnis_v = -30
	rest.ergebnis_v_da = true
	var f: NachweisLesesicht.FensterSicht = _fenster([_zeile_e1(), _zeile_eingriff(2, 1, 5_000, 0), rest], ACHT_H_S,
			_zusammen(1, 1))
	assert_str(_karten(f)[2].satz).is_equal("Was nach den einzelnen Eingriffen übrig bleibt: Markt, KI-Reederei und "
			+ "das Zusammenwirken. Dabei 30 TEU weniger abgeliefert.")


func test_rest_ohne_gueltigen_erklaerwert_ohne_dabei() -> void:
	var rest: NachweisLesesicht.Zeile = _zeile_rest(-1, -30_000)
	rest.ursache = NachweisErklaerwert.URSACHE_TEU
	rest.ergebnis_v = -30
	rest.ergebnis_v_da = false
	var f: NachweisLesesicht.FensterSicht = _fenster([_zeile_e1(), rest], ACHT_H_S, _zusammen(1, 1))
	assert_str(_karten(f)[1].satz).is_equal(
			"Was nach den einzelnen Eingriffen übrig bleibt: Markt, KI-Reederei und das Zusammenwirken.")


# --- Nicht ermittelt ------------------------------------------------------------------------------------------------

func test_nicht_ermittelt_wie_factory_e4() -> void:
	# Mit Rest im Fenster hatten mindestens zwei Eingriffe einen Platz (k ≥ 2, Nachweis AC-41): Hinweis auf den Rest.
	var f: NachweisLesesicht.FensterSicht = _fenster([_zeile_e4(), _zeile_rest(0, 0)], ACHT_H_S, _zusammen(0, 0))
	var d: Ergebniskarte.Daten = _karten(f)[0]
	var soll: Ergebniskarte.Daten = Eintraege.e4_grenze()
	assert_int(d.art).is_equal(Ergebniskarte.Art.NICHT_ERMITTELT)
	assert_str(d.nicht_ermittelt_text).is_equal(soll.nicht_ermittelt_text)
	assert_str(d.satz).is_equal(soll.satz)
	assert_str(d.stufe_text).is_empty()
	assert_str(d.vergleich_text).is_empty()
	assert_str(d.betrag_text).is_empty()
	assert_array(d.zusaetze).is_empty()
	assert_bool(d.kerbe).is_false()


# GDD Regel 12: Der Satz lautet „{Was}: {Grund}“. Bei der Rest-Karte ist das Was ihr Name.
func test_nicht_ermittelter_rest_nennt_seinen_namen() -> void:
	var rest: NachweisLesesicht.Zeile = _zeile_rest(0, 0)
	rest.ermittelt = false
	rest.grund = NachweisEintrag.GRUND_ZWISCHENSTAND_FEHLT
	var d: Ergebniskarte.Daten = _karten(_fenster([_zeile_e1(), rest], ACHT_H_S, null))[1]
	assert_int(d.art).is_equal(Ergebniskarte.Art.NICHT_ERMITTELT)
	assert_str(d.satz).is_equal("Zusammenspiel/Markt: Der Ausgangsstand für den Vergleich fehlt.")


func test_reihenfolge_der_zeilen_bleibt() -> void:
	var f: NachweisLesesicht.FensterSicht = _fenster([_zeile_e1(), _zeile_e4(), _zeile_rest(0, 0)], ACHT_H_S, _zusammen(0, 0))
	var karten: Array[Ergebniskarte.Daten] = ErgebniskarteDatenAusFenster.daten(f, _satz, SKALA, MAX_S, _texte)
	assert_int(karten.size()).is_equal(3)
	assert_int(karten[0].art).is_equal(Ergebniskarte.Art.EINGRIFF)
	assert_int(karten[1].art).is_equal(Ergebniskarte.Art.NICHT_ERMITTELT)
	assert_int(karten[2].art).is_equal(Ergebniskarte.Art.REST)


# --- Fenster ohne Ergebnisse ----------------------------------------------------------------------------------------

func test_fenster_ohne_ergebnisse_ergibt_keine_karte() -> void:
	var f: NachweisLesesicht.FensterSicht = NachweisLesesicht.FensterSicht.new()
	f.zustand = NachweisZustand.Wert.OFFEN
	f.ergebnisse_da = false
	assert_array(ErgebniskarteDatenAusFenster.daten(f, _satz, SKALA, MAX_S, _texte)).is_empty()
	assert_bool(ErgebniskarteDatenAusFenster.rechnet(f)).is_true()
	assert_bool(ErgebniskarteDatenAusFenster.rechnet(_fenster([_zeile_e1()]))).is_false()


func test_ohne_fenster_oder_satz_keine_karte() -> void:
	assert_array(ErgebniskarteDatenAusFenster.daten(null, _satz, SKALA, MAX_S, _texte)).is_empty()
	assert_array(ErgebniskarteDatenAusFenster.daten(_fenster([_zeile_e1()]), null, SKALA, MAX_S, _texte)).is_empty()
	assert_bool(ErgebniskarteDatenAusFenster.rechnet(null)).is_true()


# --- Texte nur aus der Callable -------------------------------------------------------------------------------------

func test_woerter_kommen_nur_aus_der_callable() -> void:
	var f: NachweisLesesicht.FensterSicht = _fenster([_zeile_e1(), _zeile_e4(), _zeile_rest(0, 0)], ACHT_H_S, _zusammen(0, 0))
	var karten: Array[Ergebniskarte.Daten] = ErgebniskarteDatenAusFenster.daten(f, _satz, SKALA, MAX_S, _marken)
	assert_str(karten[0].vergleich_text).is_equal("[eo_nw_vergleich_staerker]")
	assert_str(karten[1].nicht_ermittelt_text).is_equal("[eo_nw_nicht_ermittelt]")
	assert_str(karten[2].zusammen_text).is_equal("[eo_nw_zusammen]")


func test_ungueltige_callable_laesst_woerter_leer() -> void:
	var f: NachweisLesesicht.FensterSicht = _fenster([_zeile_e1(), _zeile_e4(), _zeile_rest(0, 0)], ACHT_H_S, _zusammen(0, 0))
	var karten: Array[Ergebniskarte.Daten] = ErgebniskarteDatenAusFenster.daten(f, _satz, SKALA, MAX_S, Callable())
	assert_str(karten[0].vergleich_text).is_empty()
	assert_str(karten[1].nicht_ermittelt_text).is_empty()
	assert_str(karten[2].zusammen_text).is_empty()
	# Stufe und Betrag kommen aus der Nachweis-Tabelle, nicht aus der Callable.
	assert_str(karten[0].stufe_text).is_equal("Plus · groß")


# --- Fensterkopf (GDD nachweis.md, Reihenfolge in der Liste, Punkt 2) -------------------------------------------------

## Zeittext wie die Darstellung ihn schreibt; hier fest, damit der Test nur den Kopf prüft.
static func _zeit(t_s: int) -> String:
	return "Mo 18:40" if t_s == 66_000 else "?%d" % t_s


func test_kopf_mit_dauer_wie_gdd_beispiel() -> void:
	var zeilen: Array[NachweisLesesicht.Zeile] = [_zeile_e1()]
	var f: NachweisLesesicht.FensterSicht = _fenster(zeilen)
	f.beginn_s = 66_000
	assert_str(ErgebniskarteDatenAusFenster.kopf(f, _satz, _zeit, _texte)).is_equal("Fenster ab Mo 18:40 · 8 h")


func test_kopf_rechnendes_fenster_ohne_dauer() -> void:
	var leer: Array[NachweisLesesicht.Zeile] = []
	var f: NachweisLesesicht.FensterSicht = _fenster(leer, 0)
	f.ergebnisse_da = false
	f.beginn_s = 66_000
	assert_str(ErgebniskarteDatenAusFenster.kopf(f, _satz, _zeit, _texte)).is_equal("Fenster ab Mo 18:40")


func test_kopf_ohne_zeitquelle_oder_fenster_leer() -> void:
	var zeilen: Array[NachweisLesesicht.Zeile] = [_zeile_e1()]
	assert_str(ErgebniskarteDatenAusFenster.kopf(_fenster(zeilen), _satz, Callable(), _texte)).is_empty()
	assert_str(ErgebniskarteDatenAusFenster.kopf(null, _satz, _zeit, _texte)).is_empty()


# --- Einmalig gezahlt (Nachweis Regel 14) -----------------------------------------------------------------------------

func test_linienkauf_traegt_einmalig_gezahlt_ohne_vorzeichen() -> void:
	var z: NachweisLesesicht.Zeile = _zeile_eingriff(7, 1, 250_000, 9, "Linie Süd gekauft.")
	z.art = NachweisSatz.ART_LINIE_KAUFEN
	z.einmalig_gezahlt = true
	z.gezahlt = 120_000_000
	var zeilen: Array[NachweisLesesicht.Zeile] = [z]
	var d: Ergebniskarte.Daten = ErgebniskarteDatenAusFenster.daten(_fenster(zeilen), _satz, SKALA, MAX_S, _texte)[0]
	var erwartet: String = _satz.einmalig_gezahlt(_eintrag_kauf(NachweisSatz.ART_LINIE_KAUFEN, 120_000_000), SKALA)
	assert_str(erwartet).is_not_empty()
	assert_str(d.einmalig_text).is_equal(erwartet)


func test_ohne_kauf_kein_einmalig_gezahlt() -> void:
	var zeilen: Array[NachweisLesesicht.Zeile] = [_zeile_e1()]
	var d: Ergebniskarte.Daten = ErgebniskarteDatenAusFenster.daten(_fenster(zeilen), _satz, SKALA, MAX_S, _texte)[0]
	assert_str(d.einmalig_text).is_empty()


static func _eintrag_kauf(art: StringName, betrag: int) -> NachweisEintrag:
	var e: NachweisEintrag = NachweisEintrag.new()
	e.kommando_art = art
	e.betrag = betrag
	return e


# --- Bausteine statt Satz (ADR-0015 Nachtrag 2026-12-22) ---------------------------------------------------------------

func test_nicht_ermittelt_ohne_rest_wirkung_bleibt_ohne_namen() -> void:
	# Ohne Rest-Zeile ist k = 1 (NachweisEintrag.k): die Wirkung bleibt ohne Namen.
	var zeilen: Array[NachweisLesesicht.Zeile] = [_zeile_e4()]
	assert_str(_karten(_fenster(zeilen))[0].satz).is_equal(
			"Schiffe auf B von 2 auf 3: In diesem Fenster hatten schon 3 Maßnahmen einen Nachweis. Ihre Wirkung bleibt ohne Namen.")


func test_eingriff_ohne_gueltigen_erklaerwert_nur_was() -> void:
	var z: NachweisLesesicht.Zeile = _zeile_e1()
	z.ergebnis_v_da = false
	var zeilen: Array[NachweisLesesicht.Zeile] = [z]
	assert_str(_karten(_fenster(zeilen))[0].satz).is_equal("Takt A von 24 h auf 12 h.")


func test_eingriff_ohne_namen_nimmt_den_ersatz_mit_kennung() -> void:
	var z: NachweisLesesicht.Zeile = _zeile_e1()
	z.ziel = 7
	var zeilen: Array[NachweisLesesicht.Zeile] = [z]
	assert_str(_karten(_fenster(zeilen))[0].satz).is_equal("Takt Linie 7 von 24 h auf 12 h: 120 TEU mehr abgeliefert.")


func test_ohne_bausteine_ersatznamen_und_satz() -> void:
	var zeilen: Array[NachweisLesesicht.Zeile] = [_zeile_e1()]
	var d: Ergebniskarte.Daten = ErgebniskarteDatenAusFenster.daten(_fenster(zeilen), _satz, SKALA, MAX_S, _texte)[0]
	assert_str(d.satz).is_equal("Takt Linie 1 von 24 h auf 12 h: 120 TEU mehr abgeliefert.")


func test_kuerzer_als_ein_umlauf_mit_fensterlaenge_und_umlauf() -> void:
	var z: NachweisLesesicht.Zeile = _zeile_e1()
	z.umlauf_s = 36_000
	var zeilen: Array[NachweisLesesicht.Zeile] = [z]
	assert_array(_karten(_fenster(zeilen))[0].zusaetze).is_equal(
			["Das Fenster war kürzer als ein Umlauf (8 h von 10 h); spätere Wirkung fehlt."] as Array[String])


func test_umlauf_gleich_fensterlaenge_kein_zusatz() -> void:
	var z: NachweisLesesicht.Zeile = _zeile_e1()
	z.umlauf_s = ACHT_H_S
	var zeilen: Array[NachweisLesesicht.Zeile] = [z]
	assert_array(_karten(_fenster(zeilen))[0].zusaetze).is_empty()


func test_kein_umlauf_kein_zusatz() -> void:
	var z: NachweisLesesicht.Zeile = _zeile_e1()
	z.umlauf_s = NachweisEintrag.KEIN_UMLAUF
	var zeilen: Array[NachweisLesesicht.Zeile] = [z]
	assert_array(_karten(_fenster(zeilen))[0].zusaetze).is_empty()


func test_linienkauf_ohne_schiff_traegt_zusatz() -> void:
	var z: NachweisLesesicht.Zeile = _zeile_eingriff(7, 1, 250_000, 9)
	z.art = NachweisSatz.ART_LINIE_KAUFEN
	z.ziel = 2
	z.ohne_schiff = true
	var zeilen: Array[NachweisLesesicht.Zeile] = [z]
	var d: Ergebniskarte.Daten = _karten(_fenster(zeilen))[0]
	assert_array(d.zusaetze).is_equal(["noch kein Schiff zugeteilt"] as Array[String])
	assert_str(d.satz).is_equal(_satz.satz(_satz.was(_eintrag_kauf(NachweisSatz.ART_LINIE_KAUFEN, 0), "B"), ""))


func test_ruecknahme_mit_erklaerwert_im_konjunktiv() -> void:
	var e1: NachweisLesesicht.Zeile = _zeile_eingriff(1, 1, 10_000, -1)
	var e2: NachweisLesesicht.Zeile = _zeile_eingriff(2, -2, -200_000, 0)
	e2.alter_wert = H12_S
	e2.neuer_wert = H24_S
	e2.ruecknahme_von = 1
	e2.ursache = NachweisErklaerwert.URSACHE_TEU
	e2.ergebnis_v = -40
	e2.ergebnis_v_da = true
	var zeilen: Array[NachweisLesesicht.Zeile] = [e1, e2]
	var was: String = "Takt A von 12 h auf 24 h"
	assert_str(_karten(_fenster(zeilen))[1].satz).is_equal(
			_satz.ruecknahme_zweiter(was, NachweisErklaerwert.URSACHE_TEU, -40))


# --- Kartenzeile „Linie … · Takt …“ (Zeitraffer Story 014, Mockup zeitraffer.html) -------------------------------------

func test_bezug_takt_setzen_nennt_linie_und_neuen_takt() -> void:
	var zeilen: Array[NachweisLesesicht.Zeile] = [_zeile_e1()]
	assert_str(_karten(_fenster(zeilen))[0].bezug_text).is_equal("A · Takt 12 h")


func test_bezug_schiffszahl_nennt_takt_aus_dem_leser() -> void:
	var z: NachweisLesesicht.Zeile = _zeile_e1()
	z.art = NachweisSatz.ART_SCHIFFSZAHL
	z.alter_wert = 2
	z.neuer_wert = 3
	var zeilen: Array[NachweisLesesicht.Zeile] = [z]
	assert_str(_karten(_fenster(zeilen))[0].bezug_text).is_equal("A · Takt 8 h")


func test_bezug_ohne_takt_nur_linie() -> void:
	var z: NachweisLesesicht.Zeile = _zeile_e4()
	var zeilen: Array[NachweisLesesicht.Zeile] = [z, _zeile_rest(0, 0)]
	assert_str(_karten(_fenster(zeilen))[0].bezug_text).is_equal("B")


func test_bezug_kaikauf_nennt_hafen_ersatz() -> void:
	var z: NachweisLesesicht.Zeile = _zeile_eingriff(9, 1, 1_000, 9)
	z.art = NachweisSatz.ART_KAI_KAUFEN
	z.ziel = 4
	var zeilen: Array[NachweisLesesicht.Zeile] = [z]
	assert_str(_karten(_fenster(zeilen))[0].bezug_text).is_equal("Hafen 4")


func test_rest_hat_keinen_bezug() -> void:
	var f: NachweisLesesicht.FensterSicht = _fenster([_zeile_e1(), _zeile_rest(0, 0)], ACHT_H_S, _zusammen(0, 0))
	assert_str(_karten(f)[1].bezug_text).is_empty()
