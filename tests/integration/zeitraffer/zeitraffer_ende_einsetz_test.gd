## Zeitraffer Story 013: Ende des Laufs und Einsetz-Folge (AC-17, AC-30). Echte Zustandsmaschine, Abnehmer, Lauf-Uhr,
## Besuchsgrenze, Logstreifen und Rückkehr-Halbblatt; Karte und Entscheidungs-Oberfläche als Doubles mit denselben
## Methoden und Signalen. Zeit über eine injizierte ms-Uhr. GDD `zeitraffer-rueckkehr-logbuch.md` Regeln 10 und 11,
## Edge Case „Fenster wird bei offenem Halbblatt Bereit“. AC-17 schließt erst mit der echten Karte im Web-Build.
extends GdUnitTestSuite

const KernDouble = preload("res://tests/unit/zeitraffer/doubles/zr_zustand_kern_double.gd")
const Z := ZeitrafferZustand.Zustand

const PFAD_REGELN: String = "res://assets/data/darstellung/zeitraffer_regeln.json"
const PFAD_KARTE: String = "res://assets/data/darstellung/ergebniskarte.json"
const SZENE_HB: String = "res://src/anzeige/zeitraffer/rueckkehr_halbblatt.tscn"
const BESUCH_PAUSE_S: int = 300
const T_S: int = 1_800_000_000
## Abwesenheit mit Lauf (über `lauf_min_s`).
const ABW_LAUF_S: int = 90_000
## Abwesenheit ohne Lauf (unter `lauf_min_s`).
const ABW_KURZ_S: int = 10
const BILD: Vector2i = Vector2i(390, 844)
const BILD_MS: int = 16
const BILDER_MAX: int = 3000
## Wartezeit ohne „Ende der Einsetz-Folge“: weit über der Grenze von 2 000 ms.
const OHNE_FOLGE_MS: int = 5000
const KENNUNG: int = 7


## Karten-Double: dieselben Methoden und Signale, die 16 an der Karte nutzt; schreibt in ein gemeinsames Protokoll.
class KarteDouble extends Node:
	signal tipp_im_lauf()
	signal einsetz_folge_beendet()
	var protokoll: Array[String] = []
	var enden: int = 0
	var oberkanten: Array[float] = []
	## Rufe `lauf(an)` und die Zeiten aus `t_lauf(t)` (Regel 3); nicht im gemeinsamen Protokoll.
	var laeufe: Array[bool] = []
	var zeiten: Array[int] = []

	func lauf(an: bool) -> void:
		laeufe.append(an)

	func t_lauf(t: int) -> void:
		zeiten.append(t)

	func ende() -> void:
		enden += 1
		protokoll.append("ende")

	func halbblatt_oberkante(dp: float) -> void:
		oberkanten.append(dp)
		protokoll.append("oberkante:%d" % int(dp))


## EO-Double: verbindet sich wie `Oberflaeche.zeitraffer_verbinden` und protokolliert den Beginn ihrer Folge.
class EoDouble extends RefCounted:
	var protokoll: Array[String] = []
	var rufe: int = 0

	func zeitraffer_verbinden(zeitraffer: Object) -> void:
		if zeitraffer.has_signal(&"ende_der_rueckkehr"):
			zeitraffer.connect(&"ende_der_rueckkehr", ende_der_rueckkehr)

	func ende_der_rueckkehr() -> void:
		rufe += 1
		protokoll.append("eo_folge")


class TestUhr extends UhrPort:
	var s: int = 0

	func jetzt_s() -> int:
		return s


class FesterStrom extends EreignisstromPort:
	## Einträge, die die nächste Entnahme liefert (6 Werte je Eintrag); danach leer.
	var vorrat: PackedInt64Array = PackedInt64Array()

	func abonnieren(_zeitraffer_us: int) -> bool:
		return true

	func t_lauf_melden(_t_lauf: int) -> void:
		pass

	func entnehmen(_max_n: int) -> PackedInt64Array:
		var teil: PackedInt64Array = vorrat
		vorrat = PackedInt64Array()
		return teil

	func abmelden() -> void:
		pass


var _kern: Variant
var _uhr: TestUhr
var _zustand: ZeitrafferZustand
var _lauf_uhr: LaufUhr
var _abnehmer: ZeitrafferAbnehmer
var _strom: FesterStrom
var _quelle: LogbuchQuelle
var _grenze: Besuchsgrenze
var _streifen: Logstreifen
var _hb: RueckkehrHalbblatt
var _karte: KarteDouble
var _eo: EoDouble
var _zr: Zeitraffer
var _ms: Array[int] = [0]
var _eintraege: Array[bool] = [true]
var _protokoll: Array[String] = []
var _hb_erschienen: int = 0


func _aufbau(kern_zustand: StringName = &"live", bewegung_reduziert: bool = false) -> void:
	_ms = [1000]
	_eintraege = [true]
	_protokoll = []
	_hb_erschienen = 0
	var regeln: ZeitrafferRegeln = ZeitrafferRegeln.aus_text(FileAccess.get_file_as_string(PFAD_REGELN), BESUCH_PAUSE_S)
	assert_object(regeln).is_not_null()
	_kern = auto_free(KernDouble.new(kern_zustand))
	_uhr = auto_free(TestUhr.new())
	_uhr.s = T_S
	_zustand = auto_free(ZeitrafferZustand.new(_kern, _uhr, regeln))
	_zustand.bewegung_reduziert_setzen(bewegung_reduziert)
	var ms: Array[int] = _ms
	var kern: Variant = _kern
	_lauf_uhr = auto_free(LaufUhr.new(regeln, Fehlerzaehler.new(), func() -> int: return ms[0],
			func() -> int: return kern.spielzeit_s))
	_strom = auto_free(FesterStrom.new())
	_abnehmer = auto_free(ZeitrafferAbnehmer.new(_strom, _zustand, _lauf_uhr, regeln,
			Fehlerzaehler.new()))
	_quelle = auto_free(LogbuchQuelle.new())
	_quelle.laden(_quelle.leer())
	_grenze = auto_free(Besuchsgrenze.new(_quelle, _zustand, func(_s: Snapshot) -> Lesesicht: return null))
	_streifen = auto_free(Logstreifen.new())
	_streifen.einrichten(ZeitrafferBildWerte.laden(), regeln.punkt_abstand_dp)
	_hb = (load(SZENE_HB) as PackedScene).instantiate() as RueckkehrHalbblatt
	add_child(auto_free(_hb))
	_hb.einrichten(ZeitrafferBildWerte.laden(), ErgebniskarteWerte.aus_text(FileAccess.get_file_as_string(PFAD_KARTE)),
			regeln.blatt_hoehe_max, BILD)
	_hb.visibility_changed.connect(func() -> void:
		if _hb.visible:
			_hb_erschienen += 1)
	_karte = auto_free(KarteDouble.new())
	_karte.protokoll = _protokoll
	_eo = auto_free(EoDouble.new())
	_eo.protokoll = _protokoll
	_zr = auto_free(Zeitraffer.new())
	var eintraege: Array[bool] = _eintraege
	var protokoll: Array[String] = _protokoll
	_zr.einrichten(_kern, _zustand, _abnehmer, _lauf_uhr, _grenze, _streifen, _hb, _karte, BILD.y,
			func() -> int: return ms[0], func() -> bool: return eintraege[0],
			func(k: int) -> void: protokoll.append("folge:%d" % k))
	_eo.zeitraffer_verbinden(_zr)


func _schritt() -> void:
	_zr.bild_schritt(_kern.snapshot())


# Öffnet nach [param abw_s] s Abwesenheit: geladener Stand `T_S − abw_s`, Uhr `T_S`.
func _oeffnen(abw_s: int) -> void:
	_kern.spielzeit_s = T_S - abw_s
	_kern.oeffnen_setzen(T_S)
	_schritt()


# Lauf bis zum Ende: der Kern hat aufgeholt, Bilder zu 16 ms bis EINSETZEN.
func _lauf_bis_ende() -> void:
	assert_int(_zustand.zustand()).is_equal(Z.LAUF)
	_kern.spielzeit_s = T_S
	for i: int in BILDER_MAX:
		_ms[0] += BILD_MS
		_schritt()
		if _zustand.zustand() != Z.LAUF:
			break
	assert_int(_zustand.zustand()).is_equal(Z.EINSETZEN)


func _rechnet() -> Dictionary:
	return {"daten": null, "rechnet": true}


func _fertig() -> Dictionary:
	var d: Ergebniskarte.Daten = Ergebniskarte.Daten.new()
	d.stufe = 2
	d.stufe_text = "Plus · mittel"
	d.satz = "Mehr Abfahrten, weniger Ladung blieb liegen."
	d.betrag_text = "+6 300,00 Geld"
	return {"daten": d, "rechnet": false}


func _verlauf() -> Array[LogbuchListe.Eintrag]:
	var e: LogbuchListe.Eintrag = LogbuchListe.Eintrag.new()
	e.zeile = LogbuchQuelle.Zeile.new(T_S - 100, 1, 0, 0)
	var liste: Array[LogbuchListe.Eintrag] = [e]
	return liste


# AC-17: Ende → Streifen nach 150 ms draußen, Halbblatt erst nach „Ende der Einsetz-Folge“. Gegenprobe: ohne das Warten
# stünde das Halbblatt schon nach `karte.ende()`.
func test_ac17_zeitfolge_streifen_dann_folge_dann_halbblatt() -> void:
	_aufbau()
	_oeffnen(ABW_LAUF_S)
	_lauf_bis_ende()
	var ende: int = _ms[0]
	assert_int(_karte.enden).is_equal(1)
	assert_int(_zr.ende_ms()).is_equal(ende)
	assert_bool(_streifen.faehrt_hinaus()).is_true()
	var aus_ms: int = ZeitrafferBildWerte.laden().streifen_aus_ms
	assert_int(aus_ms).is_equal(150)
	_ms[0] = ende + aus_ms - 1
	_schritt()
	assert_bool(_streifen.faehrt_hinaus()).is_true()
	_ms[0] = ende + aus_ms
	_schritt()
	assert_bool(_streifen.faehrt_hinaus()).is_false()
	assert_int(_streifen.bild()).is_equal(LogstreifenZeichen.Bild.AUS)
	assert_bool(_hb.visible).is_false()
	_ms[0] = ende + OHNE_FOLGE_MS
	_schritt()
	assert_bool(_hb.visible).is_false()
	assert_int(_zustand.zustand()).is_equal(Z.EINSETZEN)
	_karte.einsetz_folge_beendet.emit()
	assert_bool(_hb.visible).is_true()
	assert_int(_zustand.zustand()).is_equal(Z.RUECKKEHR)
	assert_int(_zr.halbblatt_ms() - ende).is_greater_equal(aus_ms)
	assert_int(_hb_erschienen).is_equal(1)
	assert_int(_karte.enden).is_equal(1)


# AC-17: Halbblatt steht spätestens 2 000 ms nach Lauf-Ende, wenn die Folge der Karte rechtzeitig endet.
func test_ac17_halbblatt_innerhalb_2000ms() -> void:
	_aufbau()
	_oeffnen(ABW_LAUF_S)
	_lauf_bis_ende()
	var ende: int = _ms[0]
	_ms[0] = ende + 1200
	_schritt()
	_karte.einsetz_folge_beendet.emit()
	assert_int(_zr.halbblatt_ms() - ende).is_less_equal(2000)


# Regel 10: „Ende“ auch ohne Lauf (Kern Live, Abwesenheit unter `lauf_min_s`); kein Hinausfahren.
func test_ende_ohne_lauf() -> void:
	_aufbau()
	_oeffnen(ABW_KURZ_S)
	assert_int(_zustand.zustand()).is_equal(Z.EINSETZEN)
	assert_int(_karte.enden).is_equal(1)
	assert_bool(_streifen.faehrt_hinaus()).is_false()
	assert_bool(_hb.visible).is_false()
	_karte.einsetz_folge_beendet.emit()
	assert_bool(_hb.visible).is_true()


# Regel 10: „Ende“ nach dem Aufholen, sobald der Kern Live meldet, nicht früher.
func test_ende_nach_aufholen_erst_bei_live() -> void:
	_aufbau(&"nachholen")
	_oeffnen(ABW_KURZ_S)
	assert_int(_zustand.zustand()).is_equal(Z.AUFHOLEN)
	assert_int(_karte.enden).is_equal(0)
	_schritt()
	assert_int(_karte.enden).is_equal(0)
	_kern.zustand_setzen(&"live")
	_schritt()
	assert_int(_zustand.zustand()).is_equal(Z.EINSETZEN)
	assert_int(_karte.enden).is_equal(1)


# Regel 10, AC-12: Der Kern fiel im Lauf von Live nach Nachholen. Vor dem Ziel läuft der Lauf weiter, am Ziel folgt
# Aufholen ohne „Ende“, bei Live dann Einsetzen.
func test_rueckfall_im_lauf_fuehrt_am_ziel_nach_aufholen() -> void:
	_aufbau()
	_oeffnen(ABW_LAUF_S)
	_kern.spielzeit_s = T_S
	_kern.zustand_setzen(&"nachholen")
	_ms[0] += BILD_MS
	_schritt()
	assert_int(_zustand.zustand()).is_equal(Z.LAUF)
	for i: int in BILDER_MAX:
		if _zustand.zustand() != Z.LAUF:
			break
		assert_int(_lauf_uhr.t_lauf()).is_less(T_S)
		_ms[0] += BILD_MS
		_schritt()
	assert_int(_zustand.zustand()).is_equal(Z.AUFHOLEN)
	assert_int(_lauf_uhr.t_lauf()).is_equal(T_S)
	assert_bool(_abnehmer.angemeldet()).is_false()
	assert_int(_karte.enden).is_equal(0)
	_kern.zustand_setzen(&"live")
	_schritt()
	assert_int(_zustand.zustand()).is_equal(Z.EINSETZEN)
	assert_int(_karte.enden).is_equal(1)


# Regel 5: Ist der Kern beim ersten Nachholen noch nicht am Ziel, wartet der Läufer beliebig lange; kein Aufholen.
func test_erstes_nachholen_vor_dem_ziel_wartet_ohne_aufholen() -> void:
	_aufbau(&"nachholen")
	_oeffnen(ABW_LAUF_S)
	_kern.spielzeit_s = T_S - 1
	for i: int in BILDER_MAX:
		_ms[0] += BILD_MS
		_schritt()
	assert_int(_zustand.zustand()).is_equal(Z.LAUF)
	assert_bool(_lauf_uhr.wartet()).is_true()
	assert_bool(_abnehmer.angemeldet()).is_true()
	_kern.spielzeit_s = T_S
	_kern.zustand_setzen(&"live")
	_schritt()
	assert_int(_zustand.zustand()).is_equal(Z.EINSETZEN)


# Tab am Ziel versteckt: Pausiert ist kein Rückfall, der Lauf bleibt stehen.
func test_pausiert_am_ziel_kein_aufholen() -> void:
	_aufbau()
	_oeffnen(ABW_LAUF_S)
	_kern.spielzeit_s = T_S
	_kern.zustand_setzen(&"nachholen")
	while _lauf_uhr.t_lauf() < T_S - ABW_LAUF_S / 100:
		_ms[0] += BILD_MS
		_schritt()
	_kern.zustand_setzen(&"pausiert")
	for i: int in 100:
		_ms[0] += BILD_MS
		_schritt()
	assert_int(_zustand.zustand()).is_equal(Z.LAUF)


# Regel 7/10: Tipp im Lauf bei Live führt nach Einsetzen; auch dann genau ein „Ende“.
func test_ende_nach_tipp_im_lauf() -> void:
	_aufbau()
	_oeffnen(ABW_LAUF_S)
	assert_bool(_abnehmer.tipp()).is_true()
	assert_int(_zustand.zustand()).is_equal(Z.EINSETZEN)
	assert_int(_karte.enden).is_equal(1)
	assert_bool(_streifen.faehrt_hinaus()).is_true()


# Reduzierte Bewegung: der Streifen ist sofort aus.
func test_reduzierte_bewegung_streifen_sofort_aus() -> void:
	_aufbau()
	_streifen.reduzierte_bewegung = true
	_oeffnen(ABW_LAUF_S)
	_lauf_bis_ende()
	assert_bool(_streifen.faehrt_hinaus()).is_false()
	assert_int(_streifen.bild()).is_equal(LogstreifenZeichen.Bild.AUS)


# Regel 11: Tipp auf die Karte während der Folge → Halbblatt direkt; ein späteres „Ende der Einsetz-Folge“ wirkt nicht
# doppelt.
func test_tipp_waehrend_folge_zeigt_halbblatt_direkt() -> void:
	_aufbau()
	_oeffnen(ABW_KURZ_S)
	_karte.tipp_im_lauf.emit()
	assert_bool(_hb.visible).is_true()
	assert_int(_zustand.zustand()).is_equal(Z.RUECKKEHR)
	_karte.einsetz_folge_beendet.emit()
	assert_int(_hb_erschienen).is_equal(1)
	assert_int(_zustand.zustand()).is_equal(Z.RUECKKEHR)


# Signale der Karte außerhalb von Einsetzen bleiben ohne Wirkung.
func test_folge_signal_ausserhalb_einsetzen_ohne_wirkung() -> void:
	_aufbau()
	_karte.einsetz_folge_beendet.emit()
	_karte.tipp_im_lauf.emit()
	assert_bool(_hb.visible).is_false()
	assert_int(_zustand.zustand()).is_equal(Z.RUHE)


# Story 015 vorweg, nur so weit nötig: ohne Einträge kein Halbblatt; die Rückkehr-Ansicht gilt als erschienen.
func test_ohne_eintraege_kein_halbblatt() -> void:
	_aufbau()
	_eintraege[0] = false
	_oeffnen(ABW_KURZ_S)
	_karte.einsetz_folge_beendet.emit()
	assert_int(_hb_erschienen).is_equal(0)
	assert_int(_zustand.zustand()).is_equal(Z.RUHE)
	assert_int(_quelle.gesehen_bis_s()).is_equal(_zustand.zielzeit_s)
	assert_array(_karte.oberkanten).is_empty()


# Halbblatt-Oberkante geht an `karte.halbblatt_oberkante(dp)`; beim Schließen die Bildhöhe.
func test_oberkante_an_die_karte() -> void:
	_aufbau()
	_hb.inhalt_setzen(T_S - ABW_KURZ_S, ABW_KURZ_S, [_fertig()], _verlauf())
	for i: int in 4:
		await get_tree().process_frame
	_oeffnen(ABW_KURZ_S)
	assert_array(_karte.oberkanten).is_empty()
	_karte.einsetz_folge_beendet.emit()
	assert_int(_hb.oberkante()).is_greater(0)
	assert_float(_karte.oberkanten.back()).is_equal(float(_hb.oberkante()))
	_hb.inhalt_setzen(T_S - ABW_KURZ_S, ABW_KURZ_S, [], _verlauf())
	for i: int in 4:
		await get_tree().process_frame
	assert_float(_karte.oberkanten.back()).is_equal(float(_hb.oberkante()))
	_zustand.ereignis(ZeitrafferZustand.E_SCHLIESSEN)
	assert_float(_karte.oberkanten.back()).is_equal(float(BILD.y))


# AC-30: Zeile wechselt ohne Animation; die Kartenfolge wartet bis zum Schließen und läuft vor der Folge der EO.
func test_ac30_folge_zurueckgehalten_bis_schliessen_vor_eo() -> void:
	_aufbau()
	_hb.inhalt_setzen(T_S - ABW_KURZ_S, ABW_KURZ_S, [_rechnet()], _verlauf())
	_oeffnen(ABW_KURZ_S)
	_karte.einsetz_folge_beendet.emit()
	assert_bool(_zr.halbblatt_offen()).is_true()
	assert_object(_hb.find_child("Fenster0", true, false)).is_not_instanceof(Ergebniskarte)
	# Fenster wird Bereit: Zeile im selben Bild ersetzt, kein Tween.
	_zr.fenster_bereit(KENNUNG)
	_hb.inhalt_setzen(T_S - ABW_KURZ_S, ABW_KURZ_S, [_fertig()], _verlauf())
	assert_object(_hb.find_child("Fenster0", true, false)).is_instanceof(Ergebniskarte)
	assert_array(get_tree().get_processed_tweens()).is_empty()
	assert_array(_zr.zurueckgehalten()).contains_exactly([KENNUNG])
	assert_array(_protokoll.filter(func(p: String) -> bool: return p.begins_with("folge"))).is_empty()
	_protokoll.clear()
	_zustand.ereignis(ZeitrafferZustand.E_SCHLIESSEN)
	assert_array(_protokoll).contains_exactly(["oberkante:%d" % BILD.y, "folge:%d" % KENNUNG])
	assert_int(_eo.rufe).is_equal(0)
	# Stellvertretend für Story 015: erst danach beginnt die Folge der EO.
	_zr.ende_der_rueckkehr.emit()
	assert_array(_protokoll).contains_exactly(["oberkante:%d" % BILD.y, "folge:%d" % KENNUNG, "eo_folge"])


# AC-30, Gegenfall: ohne offenes Halbblatt läuft die Folge sofort; ein neues „Öffnen“ verwirft Zurückgehaltenes.
func test_ac30_ohne_halbblatt_sofort_und_oeffnen_verwirft() -> void:
	_aufbau()
	_zr.fenster_bereit(KENNUNG)
	assert_array(_protokoll).contains_exactly(["folge:%d" % KENNUNG])
	_protokoll.clear()
	_oeffnen(ABW_KURZ_S)
	_karte.einsetz_folge_beendet.emit()
	_zr.fenster_bereit(KENNUNG)
	_kern.oeffnen_setzen(T_S + 1000)
	_uhr.s = T_S + 1000
	_schritt()
	assert_bool(_zr.halbblatt_offen()).is_false()
	assert_array(_zr.zurueckgehalten()).is_empty()
	assert_array(_protokoll.filter(func(p: String) -> bool: return p.begins_with("folge"))).is_empty()


# Regel 6, AC-16 Teil Zeichen: bild_schritt gibt die Einträge des Abnehmers mit der Tabelle aus zeichen_ids_setzen an den
# Streifen; eine Ankunft des Spielers wird Ankunftspunkt. Die ID kommt aus den Regeldaten.
func test_bild_schritt_haengt_ankunft_aus_dem_strom_an_den_streifen() -> void:
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			"res://assets/data/regeldaten/regeldaten.json")) as Dictionary
	var ids: Dictionary = {}
	for art: Dictionary in (daten["ereignisse"] as Dictionary)["ereignisarten"]:
		ids[StringName(art["name"])] = int(art["id"])
	_aufbau()
	_zr.zeichen_ids_setzen(ids)
	_oeffnen(ABW_LAUF_S)
	assert_int(_zustand.zustand()).is_equal(Z.LAUF)
	var t0: int = T_S - ABW_LAUF_S
	_streifen.size = Vector2(BILD)
	_streifen.lauf_setzen(t0, ABW_LAUF_S, PackedInt64Array(), PackedInt64Array(), PackedInt64Array(),
			PackedInt64Array())
	_strom.vorrat = PackedInt64Array([t0, ids[StreifenZeichenQuelle.ART_ANKUNFT], 0, 1, 0, 0])
	_kern.spielzeit_s = T_S
	for i: int in 10:
		_ms[0] += BILD_MS
		_schritt()
		_streifen.stand_von(_lauf_uhr)
	assert_int(_streifen.bild()).is_equal(LogstreifenZeichen.Bild.LAUF)
	assert_int(LogstreifenZeichen.mit_rolle(_streifen.zeichen(), &"punkt").size()).is_equal(1)


# Regel 3 und Interactions „Lauf, `t_lauf`, Ende“: 16 ruft die Karte einmal in die Darstellung Lauf und meldet ihr je Bild
# die gezeigte Zeit. Befund im Web-Testbau 2026-12-22: ohne den Ruf meldete die Karte keinen „Tipp im Lauf“.
func test_regel3_lauf_ruft_die_karte_einmal_in_den_lauf_und_meldet_die_zeit() -> void:
	_aufbau()
	_oeffnen(ABW_LAUF_S)
	assert_array(_karte.laeufe).is_equal([true] as Array[bool])
	_lauf_bis_ende()
	assert_array(_karte.laeufe).is_equal([true] as Array[bool])
	assert_int(_karte.zeiten.size()).is_greater(1)
	assert_int(_karte.zeiten[0]).is_between(T_S - ABW_LAUF_S, T_S)
	assert_int(_karte.zeiten[-1]).is_greater(_karte.zeiten[0])


# Warten → Lauf ist derselbe Lauf: ein zweites `lauf(true)` begänne auf der Karte einen neuen Besuch.
func test_regel3_warten_und_weiterlaufen_ruft_lauf_nicht_erneut() -> void:
	_aufbau()
	_oeffnen(ABW_LAUF_S)
	_zustand.ereignis(ZeitrafferZustand.E_SCHEIBE_FEHLT)
	_zustand.ereignis(ZeitrafferZustand.E_SCHEIBE_FERTIG)
	assert_int(_zustand.zustand()).is_equal(Z.LAUF)
	assert_array(_karte.laeufe).is_equal([true] as Array[bool])


func test_regel3_ohne_lauf_kein_ruf_lauf() -> void:
	_aufbau()
	_oeffnen(ABW_KURZ_S)
	assert_array(_karte.laeufe).is_empty()
	assert_array(_karte.zeiten).is_empty()
