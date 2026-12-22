## Zeitzeile oben (EO Story 033; GDD Regel 26, AC-49; UX-Spec `hauptbildschirm.md` HB-14 bis HB-17): Auswahl des
## nächsten Ereignisses, Wortlaut, Kürzung, Lage und Minutenwechsel.
extends GdUnitTestSuite

const SPIELER: int = 1
const GEGNER: int = 2
const TAG_S: int = 86400
## Dienstag 22:14:30 UTC (Tag 5 seit der Epoche).
const JETZT: int = 5 * TAG_S + 22 * 3600 + 14 * 60 + 30
const TEXTE: Dictionary = {
	"eo_zz_ab_jetzt": "{klasse} legt jetzt ab", "eo_zz_ab_min": "{klasse} legt in {n} min ab",
	"eo_zz_ab_uhr": "{klasse} legt um {zeit} ab", "eo_zz_ab_tag": "{klasse} legt {zeit} ab",
	"eo_zz_an_jetzt": "{klasse} jetzt in {hafen}", "eo_zz_an_min": "{klasse} in {n} min in {hafen}",
	"eo_zz_an_uhr": "{klasse} in {hafen} um {zeit}", "eo_zz_an_tag": "{klasse} in {hafen} {zeit}",
	"eo_zz_ab_jetzt_kurz": "Abfahrt jetzt", "eo_zz_ab_min_kurz": "Abfahrt in {n} min",
	"eo_zz_ab_uhr_kurz": "Abfahrt um {zeit}", "eo_zz_ab_tag_kurz": "Abfahrt {zeit}",
	"eo_zz_an_jetzt_kurz": "{hafen} jetzt", "eo_zz_an_min_kurz": "{hafen} in {n} min",
	"eo_zz_an_uhr_kurz": "{hafen} um {zeit}", "eo_zz_an_tag_kurz": "{hafen} {zeit}",
}
const WERTE: String = '{"grund": "#082C38", "kante": "#184C58", "kante_px": 1, "uhr_farbe": "#ECE4D4", ' \
		+ '"ereignis_farbe": "#C8C0B0", "schrift_groesse": 13, "halbfett": 0.5, "rand": 16, "luecke": 12, "hoehe": 24}'

var _bild_werte: ZeitrafferBildWerte
var _schiffe: Array[SchiffeLesesicht.SchiffSicht] = []
var _lesungen: int = 0


func before_test() -> void:
	_schiffe = []
	_lesungen = 0
	_bild_werte = ZeitrafferBildWerte.new()
	_bild_werte.wochentage = PackedStringArray(["Mo", "Di", "Mi", "Do", "Fr", "Sa", "So"])
	_bild_werte.texte = {ZeitrafferBildWerte.TEXT_ZEIT: "{tag} {hh}:{mm}", ZeitrafferBildWerte.TEXT_UHR: "{hh}:{mm}"}


func _schiff(quelle: int, zustand: SchiffZustand.Wert, ab: int, an: int, besitzer: int = SPIELER,
		hafen: int = 2) -> SchiffeLesesicht.SchiffSicht:
	var s: SchiffeLesesicht.SchiffSicht = SchiffeLesesicht.SchiffSicht.new()
	s.quelle = quelle
	s.besitzer = besitzer
	s.klasse = &"1"
	s.zustand = zustand
	s.t_abfahrt = ab
	s.t_ankunft = an
	s.ziel_hafen = hafen
	_schiffe.append(s)
	return s


func _quellen() -> ZeitzeileText.Quellen:
	var q: ZeitzeileText.Quellen = ZeitzeileText.Quellen.new()
	q.schiffe = func(_snapshot: Snapshot) -> Array[SchiffeLesesicht.SchiffSicht]:
		_lesungen += 1
		return _schiffe
	q.besitzer = SPIELER
	q.zeiten = _bild_werte
	q.texte = func(k: StringName) -> String: return TEXTE.get(String(k), "")
	q.klasse_name = func(_id: int) -> String: return "Küstenfrachter"
	q.hafen_name = func(id: int) -> String: return "Buenos Aires" if id == 9 else "Rotterdam"
	return q


func _ereignis_text(jetzt: int = JETZT) -> String:
	return ZeitzeileText.bilden(_quellen(), null, jetzt).lang


func _knoten(safe_o: float = 47.0, b: float = 390.0) -> EoZeitzeile:
	var z: EoZeitzeile = auto_free(EoZeitzeile.new())
	add_child(z)
	z.einrichten(EoZeitzeile.Werte.aus_text(WERTE), _quellen())
	z.bild_setzen({"b": b, "h": 844.0, "safe_o": safe_o, "safe_u": 34.0})
	return z


# HB-14: Beispiel der UX-Spec.
func test_abfahrt_unter_einer_stunde_nennt_restminuten() -> void:
	_schiff(1, SchiffZustand.Wert.AM_KAI, JETZT + 12 * 60, Linie.KEINE)

	var t: ZeitzeileText = ZeitzeileText.bilden(_quellen(), null, JETZT)

	assert_str(t.uhr).is_equal("Di 22:14")
	assert_str(t.lang).is_equal("Küstenfrachter legt in 12 min ab")
	assert_str(t.kurz).is_equal("Abfahrt in 12 min")


func test_ankunft_nennt_hafen_und_zeit_je_abstand() -> void:
	var s: SchiffeLesesicht.SchiffSicht = _schiff(1, SchiffZustand.Wert.FAEHRT, Linie.KEINE, JETZT + 12 * 60)
	assert_str(_ereignis_text()).is_equal("Küstenfrachter in 12 min in Rotterdam")
	s.t_ankunft = 5 * TAG_S + 23 * 3600 + 40 * 60
	assert_str(_ereignis_text()).is_equal("Küstenfrachter in Rotterdam um 23:40")
	s.t_ankunft = 6 * TAG_S + 56 * 60
	assert_str(_ereignis_text()).is_equal("Küstenfrachter in Rotterdam Mi 00:56")
	s.t_ankunft = JETZT + 5
	assert_str(_ereignis_text()).is_equal("Küstenfrachter jetzt in Rotterdam")


func test_abfahrt_heute_und_an_anderem_tag_nennt_uhrzeit() -> void:
	var s: SchiffeLesesicht.SchiffSicht = _schiff(1, SchiffZustand.Wert.WARTET_AUF_ABFAHRT,
			5 * TAG_S + 23 * 3600 + 40 * 60, Linie.KEINE)
	assert_str(_ereignis_text()).is_equal("Küstenfrachter legt um 23:40 ab")
	s.t_abfahrt = 6 * TAG_S + 22 * 3600 + 26 * 60
	assert_str(_ereignis_text()).is_equal("Küstenfrachter legt Mi 22:26 ab")


# Der Tageswechsel folgt der Ortszeit: 23:40 UTC ist mit +1 h schon der nächste Tag.
func test_anderer_tag_folgt_der_ortszeit() -> void:
	_bild_werte.ortszeit = Ortszeit.new(func() -> int: return 3600)
	_schiff(1, SchiffZustand.Wert.WARTET_AUF_ABFAHRT, 5 * TAG_S + 23 * 3600 + 40 * 60, Linie.KEINE)

	var t: ZeitzeileText = ZeitzeileText.bilden(_quellen(), null, JETZT)

	assert_str(t.uhr).is_equal("Di 23:14")
	assert_str(t.lang).is_equal("Küstenfrachter legt Mi 00:40 ab")


func test_fruehestes_eigenes_ereignis_gewinnt_fremde_zaehlen_nicht() -> void:
	_schiff(4, SchiffZustand.Wert.AM_KAI, JETZT + 1200, Linie.KEINE)
	_schiff(3, SchiffZustand.Wert.UEBERFUEHRUNG, Linie.KEINE, JETZT + 600)
	_schiff(2, SchiffZustand.Wert.FAEHRT, Linie.KEINE, JETZT + 60, GEGNER)

	assert_str(_ereignis_text()).is_equal("Küstenfrachter in 10 min in Rotterdam")


func test_gleiche_zeit_nimmt_kleinere_quelle() -> void:
	_schiff(8, SchiffZustand.Wert.FAEHRT, Linie.KEINE, JETZT + 600)
	_schiff(7, SchiffZustand.Wert.FAEHRT, Linie.KEINE, JETZT + 600, SPIELER, 9)

	assert_str(_ereignis_text()).is_equal("Küstenfrachter in 10 min in Buenos Aires")


# Ein wartendes Schiff trägt noch die Ankunft der letzten Reise; sie ist kein kommendes Ereignis.
func test_alte_ankunft_eines_liegenden_schiffs_zaehlt_nicht() -> void:
	_schiff(1, SchiffZustand.Wert.WARTET_AUF_KAI, Linie.KEINE, JETZT - 500)

	var t: ZeitzeileText = ZeitzeileText.bilden(_quellen(), null, JETZT)

	assert_str(t.uhr).is_equal("Di 22:14")
	assert_str(t.lang).is_empty()


# HB-16: Uhrzeit und Restzeit wechseln im selben Bild, dazwischen wird nicht einmal gelesen.
func test_text_wechselt_hoechstens_einmal_je_minute() -> void:
	_schiff(1, SchiffZustand.Wert.AM_KAI, JETZT + 12 * 60, Linie.KEINE)
	var z: EoZeitzeile = _knoten()

	z.aktualisieren(null, JETZT, true)
	z.aktualisieren(null, JETZT + 29, true)
	assert_int(_lesungen).is_equal(1)
	assert_str(z.ereignis_text()).is_equal("Küstenfrachter legt in 12 min ab")
	z.aktualisieren(null, JETZT + 30, true)

	assert_int(_lesungen).is_equal(2)
	assert_str(z.uhr_text()).is_equal("Di 22:15")
	assert_str(z.ereignis_text()).is_equal("Küstenfrachter legt in 11 min ab")


func test_wieder_sichtbar_liest_sofort_neu() -> void:
	var z: EoZeitzeile = _knoten()
	z.aktualisieren(null, JETZT, true)
	z.aktualisieren(null, JETZT + 1, false)
	assert_bool(z.visible).is_false()
	_schiff(1, SchiffZustand.Wert.AM_KAI, JETZT + 12 * 60, Linie.KEINE)

	z.aktualisieren(null, JETZT + 2, true)

	assert_bool(z.visible).is_true()
	assert_str(z.ereignis_text()).is_equal("Küstenfrachter legt in 12 min ab")


# HB-15: deckende Fläche über Safe Area und Rand, der Text nur im Rand.
func test_lage_deckt_safe_area_und_rand_ohne_eingabe() -> void:
	var z: EoZeitzeile = _knoten()

	assert_that(z.get_rect()).is_equal(Rect2(0.0, 0.0, 390.0, 71.0))
	assert_float(z.text_rechteck().position.y).is_greater_equal(47.0)
	assert_float(z.text_rechteck().end.y).is_less_equal(71.0)
	assert_int(z.mouse_filter).is_equal(Control.MOUSE_FILTER_IGNORE)
	assert_float(EoZeitzeile.Werte.aus_text(WERTE).grund.a).is_equal(1.0)


# 320 dp: erst entfällt die Klasse, dann kürzt der Hafen; die Zeit bleibt ganz.
func test_schmales_bild_kuerzt_ohne_die_zeit_zu_verlieren() -> void:
	_schiff(1, SchiffZustand.Wert.FAEHRT, Linie.KEINE, 6 * TAG_S + 56 * 60, SPIELER, 9)
	var schmal: EoZeitzeile = _knoten(20.0, 320.0)
	schmal.aktualisieren(null, JETZT, true)
	assert_str(schmal.ereignis_text()).is_equal("Buenos Aires Mi 00:56")
	var eng: EoZeitzeile = _knoten(20.0, 210.0)

	eng.aktualisieren(null, JETZT, true)

	assert_str(eng.ereignis_text()).ends_with("… Mi 00:56")
	assert_float(eng.ereignis_breite()).is_less_equal(eng.ereignis_platz())


func test_ungueltige_werte_liefern_null() -> void:
	assert_object(EoZeitzeile.Werte.aus_text("{}")).is_null()
	assert_object(EoZeitzeile.Werte.aus_text(WERTE.replace("#082C38", "blau"))).is_null()
	assert_object(EoZeitzeile.Werte.aus_text(WERTE)).is_not_null()
