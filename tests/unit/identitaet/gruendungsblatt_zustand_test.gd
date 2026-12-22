## Prüft den Zustand des Gründungsblatts ohne Knoten (Reederei-Identität Story 008, AC-1 bis AC-4; GDD Regeln 2 bis 5
## und 7, AC-1, AC-5, Logikteil von AC-19; ADR-0014 V4). Die Daten entstehen über `IdentitaetGruendungsdaten.bauen` aus
## `RI-Daten`, ohne Host. Die Unicode-Tabellen kommen aus `UnicodeFixture`; die Texte aus einer Textkopie im Test.
extends GdUnitTestSuite

const SCHLUESSEL: Array[StringName] = [&"minze", &"blattgruen", &"himmel", &"kornblume", &"violett", &"orchidee", &"rose"]
const HAUSFARBEN_JSON: String = '{"hausfarben": {"minze": "#40D0B0", "violett": "#B884F0"}}'
const TEXTE: Dictionary = {
	"identitaet.titel": "Deine Reederei",
	"identitaet.platzhalter": "Name der Reederei",
	"identitaet.zaehler": "{n} / {max}",
	"identitaet.hinweis_leer": "Gib deiner Reederei einen Namen.",
	"identitaet.hinweis_ohne_buchstabe": "Der Name braucht mindestens einen Buchstaben oder eine Ziffer.",
	"identitaet.hinweis_gleich_ki": "So heißt schon eine andere Reederei.",
	"identitaet.hausfarbe_zeile": "Hausfarbe: {farbe}",
	"identitaet.heimathafen_zeile": "Heimathafen: {hafen}",
	"identitaet.kein_hafen": "—",
	"identitaet.endgueltig": "Endgültig.",
	"identitaet.knopf_gruenden": "Reederei gründen",
	"identitaet.knopf_wird_gegruendet": "Wird gegründet …",
	"identitaet.knopf_abbrechen": "Abbrechen",
	"identitaet.farbe.minze": "Minze",
	"identitaet.farbe.violett": "Violett",
	"hafen.mini_1": "Hamburg",
}

var _t: UnicodeTabellen = null


func before_test() -> void:
	_t = UnicodeFixture.tabellen()


func _daten(ki_namen: Array[String] = [], welt: WeltLeser = null) -> IdentitaetGruendungsdaten:
	var haefen: Array[int] = [1, 2, 3]
	var p: IdentitaetRegeldaten.Pruefung = IdentitaetRegeldaten.pruefen(1, haefen, SCHLUESSEL.duplicate())
	assert_bool(p.ok()).is_true()
	var protokoll: Array[Verstoss] = []
	var leser: HausfarbenLeser = HausfarbenLeser.aus_text(HAUSFARBEN_JSON, protokoll)
	var w: WeltLeser = welt if welt != null else WeltLeser.aus_abschnitt(WeltMini.daten())
	return IdentitaetGruendungsdaten.bauen(p.regeldaten, w, leser, 24, Namensregeln.ki_vergleichsformen(ki_namen, _t))


func _blatt(fall: GruendungsblattZustand.Fall = GruendungsblattZustand.Fall.LEER, ki: Array[String] = ["Südkreuz"]) \
		-> GruendungsblattZustand:
	var texte: GruendungsblattTexte = GruendungsblattTexte.aus_text(JSON.stringify(TEXTE))
	assert_object(texte).is_not_null()
	return GruendungsblattZustand.new(_daten(ki), texte, _t, fall)


# AC-1: Öffnen mit RI-Daten und leerem Speicher.
func test_ac1_oeffnen() -> void:
	var b: GruendungsblattZustand = _blatt()
	assert_str(b.feld_text()).is_equal("")
	assert_str(b.zaehler_text()).is_equal("0 / 24")
	assert_str(String(b.gewaehlter_tupfen())).is_equal("minze")
	assert_str(b.heimathafen_text()).is_equal("Hamburg")
	assert_bool(b.gruenden_frei()).is_false()
	assert_str(b.hinweis()).is_equal("")
	assert_str(b.knopf_text()).is_equal("Reederei gründen")


# AC-1: nur Antippen oder nur Verlassen zeigt noch keinen Hinweis.
func test_ac1_kein_hinweis_ohne_fokuswechsel() -> void:
	var b: GruendungsblattZustand = _blatt()
	b.feld_verlassen()
	assert_str(b.hinweis()).is_equal("")
	b.feld_angetippt()
	assert_str(b.hinweis()).is_equal("")


# AC-1: nach Antippen und Fokuswechsel ohne Eingabe steht der erste Hinweis da.
func test_ac1_hinweis_leer_nach_antippen_und_verlassen() -> void:
	var b: GruendungsblattZustand = _blatt()
	b.feld_angetippt()
	b.feld_verlassen()
	assert_str(b.hinweis()).is_equal("Gib deiner Reederei einen Namen.")
	assert_bool(b.gruenden_frei()).is_false()


# AC-1: Hafen fehlt in den Weltdaten, der Text lautet „—“.
func test_ac1_hafen_ohne_name_zeigt_strich() -> void:
	var daten: Dictionary = WeltMini.daten()
	(daten["haefen"] as Array).remove_at(0)
	var texte: GruendungsblattTexte = GruendungsblattTexte.aus_text(JSON.stringify(TEXTE))
	var b: GruendungsblattZustand = GruendungsblattZustand.new(_daten([], WeltLeser.aus_abschnitt(daten)), texte, _t,
			GruendungsblattZustand.Fall.LEER)
	assert_str(b.heimathafen_text()).is_equal("—")


# AC-2: genau ein Hinweis; der Knopf bleibt gesperrt.
func test_ac2_ein_hinweis_je_ungueltigem_namen() -> void:
	var b: GruendungsblattZustand = _blatt()
	b.text_eingeben("---")
	assert_str(b.hinweis()).is_equal("Der Name braucht mindestens einen Buchstaben oder eine Ziffer.")
	assert_bool(b.gruenden_frei()).is_false()
	var c: GruendungsblattZustand = _blatt()
	c.text_eingeben("südkreuz")
	assert_str(c.hinweis()).is_equal("So heißt schon eine andere Reederei.")
	assert_bool(c.gruenden_frei()).is_false()


# AC-2: gültiger Name, Knopf frei, kein Hinweis; Zähler zählt mit.
func test_ac2_gueltiger_name_gibt_den_knopf_frei() -> void:
	var b: GruendungsblattZustand = _blatt()
	b.text_eingeben("Nordlicht")
	assert_bool(b.gruenden_frei()).is_true()
	assert_str(b.hinweis()).is_equal("")
	assert_str(b.zaehler_text()).is_equal("9 / 24")


# AC-5 / V4: mit leerer Liste der KI-Vergleichsformen ist „südkreuz“ gültig.
func test_v4_ohne_ki_namen_ist_suedkreuz_gueltig() -> void:
	var b: GruendungsblattZustand = _blatt(GruendungsblattZustand.Fall.LEER, [] as Array[String])
	b.text_eingeben("südkreuz")
	assert_bool(b.gruenden_frei()).is_true()
	assert_str(b.hinweis()).is_equal("")


# Feld folgt name_live: unerlaubtes Zeichen, Höchstlänge, Löschen.
func test_feld_folgt_name_live() -> void:
	var b: GruendungsblattZustand = _blatt()
	b.text_eingeben("A\n🚢")
	assert_str(b.feld_text()).is_equal("A")
	b.text_eingeben("b".repeat(40))
	assert_str(b.zaehler_text()).is_equal("24 / 24")
	b.letztes_zeichen_loeschen()
	assert_str(b.zaehler_text()).is_equal("23 / 24")


# AC-3: Tupfen wählen; immer genau einer; Zeile mit Farbname.
func test_ac3_tupfen_waehlen() -> void:
	var b: GruendungsblattZustand = _blatt()
	assert_str(b.hausfarbe_zeile()).is_equal("Hausfarbe: Minze")
	assert_bool(b.tupfen_waehlen(&"violett")).is_true()
	assert_str(String(b.gewaehlter_tupfen())).is_equal("violett")
	assert_str(b.hausfarbe_zeile()).is_equal("Hausfarbe: Violett")
	assert_bool(b.tupfen_waehlen(&"gold")).is_false()
	assert_str(String(b.gewaehlter_tupfen())).is_equal("violett")
	assert_array(b.tupfen_schluessel()).is_equal(SCHLUESSEL)
	assert_str(b.tupfen_hex(&"violett")).is_equal("#B884F0")
	assert_str(b.tupfen_hex(&"rose")).is_equal("#40D0B0")


# AC-3: der freie Knopf liefert genau einmal die Parameter und sperrt sich.
func test_ac3_gruenden_liefert_einmal() -> void:
	var b: GruendungsblattZustand = _blatt()
	b.tupfen_waehlen(&"violett")
	b.text_eingeben("Nordlicht ")
	var p: GruendungsblattZustand.Parameter = b.gruenden()
	assert_object(p).is_not_null()
	assert_str(p.name).is_equal("Nordlicht")
	assert_str(String(p.hausfarbe)).is_equal("violett")
	assert_int(p.heimathafen).is_equal(1)
	assert_bool(b.gruenden_frei()).is_false()
	assert_str(b.knopf_text()).is_equal("Wird gegründet …")
	assert_object(b.gruenden()).is_null()
	b.text_eingeben("x")
	assert_str(b.feld_text()).is_equal("Nordlicht ")
	assert_bool(b.tupfen_waehlen(&"minze")).is_false()


# AC-3: ein gesperrter Knopf liefert nichts.
func test_ac3_gesperrter_knopf_liefert_nichts() -> void:
	var b: GruendungsblattZustand = _blatt()
	b.text_eingeben("---")
	assert_object(b.gruenden()).is_null()
	assert_str(b.knopf_text()).is_equal("Reederei gründen")


# AC-4: Fall „leer“ ohne Abbrechen.
func test_ac4_leer_hat_kein_abbrechen() -> void:
	var b: GruendungsblattZustand = _blatt(GruendungsblattZustand.Fall.LEER)
	b.text_eingeben("Nordlicht")
	assert_bool(b.abbrechen_sichtbar()).is_false()
	assert_bool(b.abbrechen()).is_false()
	assert_str(b.feld_text()).is_equal("Nordlicht")


# AC-4: bestehende Welt und Laden gescheitert haben Abbrechen; es verwirft die Eingabe ohne Parameter.
func test_ac4_abbrechen_verwirft_die_eingabe() -> void:
	for fall: GruendungsblattZustand.Fall in [GruendungsblattZustand.Fall.BESTEHENDE_WELT,
			GruendungsblattZustand.Fall.LADEN_GESCHEITERT]:
		var b: GruendungsblattZustand = _blatt(fall)
		assert_bool(b.abbrechen_sichtbar()).is_true()
		assert_str(b.abbrechen_text()).is_equal("Abbrechen")
		b.text_eingeben("Nordlicht")
		b.tupfen_waehlen(&"violett")
		assert_bool(b.abbrechen()).is_true()
		assert_str(b.feld_text()).is_equal("")
		assert_str(String(b.gewaehlter_tupfen())).is_equal("minze")
		assert_object(b.gruenden()).is_null()


# Nach der Gründung gibt es kein Abbrechen mehr (GDD Regel 7).
func test_nach_der_gruendung_kein_abbrechen() -> void:
	var b: GruendungsblattZustand = _blatt(GruendungsblattZustand.Fall.BESTEHENDE_WELT)
	b.text_eingeben("Nordlicht")
	assert_object(b.gruenden()).is_not_null()
	assert_bool(b.abbrechen_sichtbar()).is_false()
	assert_bool(b.abbrechen()).is_false()


# GDD AC-13, zweiter Teil: „Abbrechen“ im Streifen „Neue Welt“ bringt das Blatt mit den Eingaben zurück.
func test_ac13_zurueckgenommene_gruendung_laesst_das_blatt_mit_eingaben_wieder_frei() -> void:
	var blatt: GruendungsblattZustand = _blatt(GruendungsblattZustand.Fall.BESTEHENDE_WELT)
	blatt.text_eingeben("Nordsee Linie")
	var farbe: StringName = blatt.gewaehlter_tupfen()
	assert_object(blatt.gruenden()).is_not_null()
	assert_bool(blatt.gruenden_frei()).is_false()

	blatt.gruenden_zuruecknehmen()

	assert_bool(blatt.gruenden_frei()).is_true()
	assert_bool(blatt.abbrechen_sichtbar()).is_true()
	assert_str(blatt.feld_text()).is_equal("Nordsee Linie")
	assert_str(String(blatt.gewaehlter_tupfen())).is_equal(String(farbe))
	assert_object(blatt.gruenden()).is_not_null()
