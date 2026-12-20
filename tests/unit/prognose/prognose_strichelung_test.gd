## Prognose Story 017, GDD Regel 14, Formel `strich_m`, AC-51, AC-48, AC-33, AC-34, AC-50 (je Strichteil) und AC-45 (Audio-Teil):
## Die Lesesicht der Prognose meldet die stehende Strichelung. Ohne Kern und ohne Datei: Lauf und Abschlüsse sind von Hand
## gebaut, t_i und t_ende liefert eine Ableitung von [PrognoseStrichQuelle] (der Nachweis-Epic fehlt noch).
extends GdUnitTestSuite

const EINSTELLUNGEN: GDScript = preload("res://tests/fixtures/prognose/prognose_einstellungen_fixture.gd")
const P0: GDScript = preload("res://tests/fixtures/prognose/prognose_p0.gd")
const KARTE: GDScript = preload("res://tests/support/prognose/karte_double.gd")
const AUDIO: GDScript = preload("res://tests/support/fracht/audio_bus_protokoll.gd")

const MESSPUNKTE_S: Array[int] = [3600, 14400, 43200, 86400, 172800]
const STUFEN: Array[int] = [-3, -2, 2, 3, 3]
const T_I: int = 100_000
const ERL: int = 10_000_000
const OFFEN: int = PrognoseStrichM.FENSTER_OFFEN


# Nachweis-Ersatz: feste t_i und t_ende je Eingriffs-ID, Spielzeit einstellbar.
class StrichFensterDouble extends PrognoseStrichQuelle:
	var jetzt_s: int = 0
	var fenster: Dictionary = {}

	func setzen(eingriffs_id: int, t_i_s: int, t_ende_s: int = PrognoseStrichM.FENSTER_OFFEN) -> void:
		fenster[eingriffs_id] = [t_i_s, t_ende_s]

	func spielzeit_s() -> int:
		return jetzt_s

	func eingriffs_ids() -> Array[int]:
		var ids: Array[int] = []
		for id: int in fenster:
			ids.append(id)
		return ids

	func annahme_s(eingriffs_id: int) -> int:
		return (fenster[eingriffs_id] as Array)[0] as int

	func fensterende_s(eingriffs_id: int) -> int:
		return (fenster[eingriffs_id] as Array)[1] as int


func _prognose(fenster: StrichFensterDouble) -> Prognose:
	var p: Prognose = Prognose.new()
	EINSTELLUNGEN.verdrahten(p, MESSPUNKTE_S.duplicate())
	p.strich_quelle_verdrahten(fenster)
	return p


# `delta`, das bei Bezug ERL die Stufe [param stufe] ergibt (Schwellen aus P0).
func _delta(stufe: int) -> int:
	if stufe == 0:
		return 0
	return signi(stufe) * P0.SCHWELLEN_PM[absi(stufe) - 1] * ERL / 1000


# Ein Lauf mit einem Kandidaten und den ersten [param erreicht] Stufen aus STUFEN.
func _lauf(erreicht: int, stufen: Array[int] = STUFEN) -> Prognose.Lauf:
	var lauf: Prognose.Lauf = Prognose.Lauf.new()
	lauf.fork = KernFork.new()
	lauf.kandidaten_forks.append(KernFork.new())
	lauf.messpunkte_s = MESSPUNKTE_S.duplicate()
	lauf.erreicht = erreicht
	var s: Array = []
	var d: Array = []
	for i: int in erreicht:
		s.append(stufen[i])
		d.append(_delta(stufen[i]))
		lauf.erl_basis.append(ERL)
	lauf.stufen.append(s)
	lauf.deltas.append(d)
	return lauf


# Eintrag und laufender Abschluss (eigener Nachweis) mit [param erreicht] Messpunkten.
func _laufend(p: Prognose, id: int, erreicht: int, stufen: Array[int] = STUFEN) -> PrognoseAbschluss:
	var lauf: Prognose.Lauf = _lauf(erreicht, stufen)
	assert_bool(PrognoseAbschluss.eintrag_aus_lauf(p.ablage(), lauf, 0, id, 0, true)).is_true()
	var a: PrognoseAbschluss = PrognoseAbschluss.aus_lauf(p, lauf, 0, id)
	p.abschluss_aufnehmen(a)
	return a


# Eintrag eines vollständig abgelegten Abschlusses (alle fünf Messpunkte, eigener Nachweis).
func _vollstaendig(p: Prognose, id: int) -> void:
	var a: PrognoseAbschluss = _laufend(p, id, 5)
	assert_str(String(a.zustand())).is_equal(String(PrognoseAbschluss.ABGELEGT_VOLLSTAENDIG))


func _strich_stufe(p: Prognose, id: int) -> int:
	var s: PrognoseLesesicht.Strich = (p.lesesicht() as PrognoseLesesicht).strich(id)
	return 0 if s == null else s.stufe_idx


func _hat_strich(p: Prognose, id: int) -> bool:
	return (p.lesesicht() as PrognoseLesesicht).strich(id) != null


# --- Formel strich_m -------------------------------------------------------------------------------------------------

func test_formel_waehlt_den_spaetesten_erreichten_messpunkt_bis_zur_vergangenen_zeit() -> void:
	var m: Array[int] = MESSPUNKTE_S
	assert_int(PrognoseStrichM.messpunkt_idx(m, 5, 1800, 0, OFFEN)).is_equal(PrognoseStrichM.KEIN_STRICH)
	assert_int(PrognoseStrichM.messpunkt_idx(m, 5, 3600, 0, OFFEN)).is_equal(0)
	assert_int(PrognoseStrichM.messpunkt_idx(m, 5, 36000, 0, OFFEN)).is_equal(1)
	assert_int(PrognoseStrichM.messpunkt_idx(m, 5, 172800, 0, OFFEN)).is_equal(4)
	# Nur erreichte Messpunkte zählen.
	assert_int(PrognoseStrichM.messpunkt_idx(m, 2, 172800, 0, OFFEN)).is_equal(1)
	assert_int(PrognoseStrichM.messpunkt_idx(m, 0, 172800, 0, OFFEN)).is_equal(PrognoseStrichM.KEIN_STRICH)
	# Vor der Annahme steht nichts.
	assert_int(PrognoseStrichM.messpunkt_idx(m, 5, 50, 100, OFFEN)).is_equal(PrognoseStrichM.KEIN_STRICH)


func test_formel_zaehlt_nach_dem_fensterende_nur_bis_zu_dessen_ende() -> void:
	var m: Array[int] = MESSPUNKTE_S
	assert_int(PrognoseStrichM.messpunkt_idx(m, 5, 172800, 0, 36000)).is_equal(1)
	# Fenster kürzer als der erste Messpunkt: nach dem Ende gilt der erste, sobald er in der Ablage liegt (`sp`).
	assert_int(PrognoseStrichM.messpunkt_idx(m, 1, 5000, 0, 1800)).is_equal(0)
	assert_int(PrognoseStrichM.messpunkt_idx(m, 0, 5000, 0, 1800)).is_equal(PrognoseStrichM.KEIN_STRICH)
	assert_int(PrognoseStrichM.messpunkt_idx(m, 1, 1700, 0, 1800)).is_equal(PrognoseStrichM.KEIN_STRICH)


# --- AC-1 (GDD AC-51) ------------------------------------------------------------------------------------------------

func test_ac1_strich_folgt_der_spielzeit_seit_der_annahme() -> void:
	var f: StrichFensterDouble = StrichFensterDouble.new()
	f.setzen(5, T_I)
	var p: Prognose = _prognose(f)
	_vollstaendig(p, 5)
	f.jetzt_s = T_I + 1800
	assert_bool(_hat_strich(p, 5)).is_false()
	f.jetzt_s = T_I + 3600
	assert_int(_strich_stufe(p, 5)).is_equal(-3)
	f.jetzt_s = T_I + 36000
	assert_int(_strich_stufe(p, 5)).is_equal(-2)
	f.jetzt_s = T_I + 172800
	assert_int(_strich_stufe(p, 5)).is_equal(3)


func test_ac1_nach_dem_fensterende_bleibt_die_stufe_sp() -> void:
	var f: StrichFensterDouble = StrichFensterDouble.new()
	f.setzen(5, T_I, T_I + 36000)
	var p: Prognose = _prognose(f)
	_vollstaendig(p, 5)
	f.jetzt_s = T_I + 36000
	assert_int(_strich_stufe(p, 5)).is_equal(-2)
	f.jetzt_s = T_I + 172800
	assert_int(_strich_stufe(p, 5)).is_equal(-2)


func test_ac1_annahme_kurz_vor_dem_fensterende_zeigt_erst_danach_den_ersten_messpunkt() -> void:
	var f: StrichFensterDouble = StrichFensterDouble.new()
	f.setzen(5, T_I, T_I + 1800)
	var p: Prognose = _prognose(f)
	var a: PrognoseAbschluss = _laufend(p, 5, 0)
	f.jetzt_s = T_I + 1799
	assert_bool(_hat_strich(p, 5)).is_false()
	# Fensterende erreicht, Messpunkt 1 h noch nicht in der Ablage: kein Strich.
	f.jetzt_s = T_I + 1800
	assert_bool(_hat_strich(p, 5)).is_false()
	f.jetzt_s = T_I + 3000
	assert_bool(_hat_strich(p, 5)).is_false()
	# Messpunkt 1 h liegt in der Ablage: -3 (`sp`).
	assert_bool(p.ablage().messpunkt_anfuegen(5, _delta(-3), ERL, -3, -1)).is_true()
	assert_int(_strich_stufe(p, 5)).is_equal(-3)
	assert_int(a.erreicht()).is_equal(0)


func test_stufe_null_meldet_keinen_strich() -> void:
	var f: StrichFensterDouble = StrichFensterDouble.new()
	f.setzen(5, T_I)
	var p: Prognose = _prognose(f)
	var null_stufen: Array[int] = [0, 0, 0, 0, 0]
	_laufend(p, 5, 5, null_stufen)
	f.jetzt_s = T_I + 172800
	assert_bool(_hat_strich(p, 5)).is_false()


func test_strich_laeuft_schon_waehrend_der_abschluss_rechnet() -> void:
	var f: StrichFensterDouble = StrichFensterDouble.new()
	f.setzen(5, T_I)
	var p: Prognose = _prognose(f)
	var a: PrognoseAbschluss = _laufend(p, 5, 2)
	assert_str(String(a.zustand())).is_equal(String(PrognoseAbschluss.LAEUFT))
	f.jetzt_s = T_I + 172800
	# Spielzeit weit voraus, aber nur zwei Messpunkte erreicht: der zweite.
	assert_int(_strich_stufe(p, 5)).is_equal(-2)


func test_mehrere_striche_aufsteigend_nach_eingriffs_id() -> void:
	var f: StrichFensterDouble = StrichFensterDouble.new()
	var p: Prognose = _prognose(f)
	for id: int in [9, 5, 7]:
		f.setzen(id, T_I)
		_vollstaendig(p, id)
	f.jetzt_s = T_I + 3600
	var ids: Array[int] = []
	for s: PrognoseLesesicht.Strich in (p.lesesicht() as PrognoseLesesicht).striche:
		ids.append(s.eingriffs_id)
	assert_array(ids).contains_exactly([5, 7, 9])


# --- AC-2 (GDD AC-48) ------------------------------------------------------------------------------------------------

func test_ac2_pausiert_beendet_unvollstaendig_und_die_strichelung_entfaellt_auch_nach_dem_laden() -> void:
	var f: StrichFensterDouble = StrichFensterDouble.new()
	f.setzen(5, T_I)
	var p: Prognose = _prognose(f)
	var a: PrognoseAbschluss = _laufend(p, 5, 1)
	var karte: RefCounted = KARTE.new()
	f.jetzt_s = T_I + 3600
	karte.lesen(p.lesesicht() as PrognoseLesesicht)
	assert_int(karte.stufe(5)).is_equal(-3)
	p.pausiert()
	assert_str(String(a.zustand())).is_equal(String(PrognoseAbschluss.ABGELEGT_UNVOLLSTAENDIG))
	assert_int(p.ablage().eintrag(5).erreicht).is_equal(1)
	assert_bool(p.ablage().eintrag(5).vollstaendig).is_false()
	# `_enden` meldet den Abschluss ab: Er steht nicht mehr in der Prognose.
	assert_object(p.abschluss(5)).is_null()
	karte.lesen(p.lesesicht() as PrognoseLesesicht)
	assert_array(karte.entfallen).contains_exactly([5])
	assert_int(karte.stufe(5)).is_equal(0)
	# Sichern und Laden über die Quelle des Spielstands (JSON-Rundlauf im Speicher).
	var quelle: PrognoseAblageQuelle = PrognoseAblageQuelle.new(P0.ABLAGE_MAX, p.ablage_ersetzen, p.ablage)
	var gesichert: String = JSON.stringify(quelle.wert_lesen())
	var neu: Prognose = _prognose(f)
	var lader: PrognoseAblageQuelle = PrognoseAblageQuelle.new(P0.ABLAGE_MAX, neu.ablage_ersetzen, neu.ablage)
	lader.laden(JSON.parse_string(gesichert))
	assert_int(neu.ablage().eintrag(5).erreicht).is_equal(1)
	assert_bool(_hat_strich(neu, 5)).is_false()


func test_geladener_vollstaendiger_eintrag_meldet_den_strich() -> void:
	var f: StrichFensterDouble = StrichFensterDouble.new()
	f.setzen(5, T_I)
	var p: Prognose = _prognose(f)
	_vollstaendig(p, 5)
	var quelle: PrognoseAblageQuelle = PrognoseAblageQuelle.new(P0.ABLAGE_MAX, p.ablage_ersetzen, p.ablage)
	var gesichert: String = JSON.stringify(quelle.wert_lesen())
	var neu: Prognose = _prognose(f)
	PrognoseAblageQuelle.new(P0.ABLAGE_MAX, neu.ablage_ersetzen, neu.ablage).laden(JSON.parse_string(gesichert))
	f.jetzt_s = T_I + 36000
	assert_int(_strich_stufe(neu, 5)).is_equal(-2)


func test_rueckfall_beendet_unvollstaendig_ohne_strich() -> void:
	var f: StrichFensterDouble = StrichFensterDouble.new()
	f.setzen(5, T_I)
	var p: Prognose = _prognose(f)
	_laufend(p, 5, 2)
	f.jetzt_s = T_I + 36000
	assert_bool(_hat_strich(p, 5)).is_true()
	p.rueckfall()
	assert_bool(_hat_strich(p, 5)).is_false()


# --- AC-3 (GDD AC-33, AC-34, AC-50, Strichteile) ---------------------------------------------------------------------

func test_ac3_eintrag_ohne_eigenen_nachweis_meldet_keinen_strich() -> void:
	var f: StrichFensterDouble = StrichFensterDouble.new()
	f.setzen(5, T_I)
	var p: Prognose = _prognose(f)
	assert_bool(PrognoseAbschluss.eintrag_aus_lauf(p.ablage(), _lauf(2), 0, 5, 0, false)).is_true()
	f.jetzt_s = T_I + 172800
	assert_bool(_hat_strich(p, 5)).is_false()
	assert_int(p.ablage().eintrag(5).erreicht).is_equal(2)
	assert_bool(p.ablage().eintrag(5).vollstaendig).is_false()


func test_ac3_bei_r_null_bestaetigt_kommt_der_strich_erst_mit_messpunkt_1h() -> void:
	var f: StrichFensterDouble = StrichFensterDouble.new()
	f.setzen(5, T_I)
	var p: Prognose = _prognose(f)
	_laufend(p, 5, 0)
	f.jetzt_s = T_I + 3600
	# Spielzeit seit der Annahme 1 h, aber Messpunkt 1 h noch nicht erreicht.
	assert_bool(_hat_strich(p, 5)).is_false()
	assert_bool(p.ablage().messpunkt_anfuegen(5, _delta(-3), ERL, -3, -1)).is_true()
	assert_int(_strich_stufe(p, 5)).is_equal(-3)


func test_ac3_ueberlauf_von_abschluesse_max_beendet_ohne_strich() -> void:
	var f: StrichFensterDouble = StrichFensterDouble.new()
	var p: Prognose = _prognose(f)
	assert_int(P0.ABSCHLUESSE_MAX).is_equal(3)
	for id: int in [5, 7, 9, 11]:
		f.setzen(id, T_I)
		_laufend(p, id, 1)
	assert_array(p.abschluss_ids()).contains_exactly([7, 9, 11])
	f.jetzt_s = T_I + 3600
	assert_bool(_hat_strich(p, 5)).is_false()
	for id: int in [7, 9, 11]:
		assert_int(_strich_stufe(p, id)).is_equal(-3)


# --- AC-4 (GDD AC-45, Audio-Teil) ------------------------------------------------------------------------------------

func test_ac4_ohne_ton_in_lauf_nachreifen_und_bestaetigen() -> void:
	var audio: RefCounted = AUDIO.new()
	var f: StrichFensterDouble = StrichFensterDouble.new()
	f.setzen(5, T_I)
	var p: Prognose = _prognose(f)
	var karte: RefCounted = KARTE.new()
	# Lauf, Nachreifen (Lesesicht ohne und mit Messpunkten), Bestätigen (Abschluss, Pausiert).
	karte.lesen(p.lesesicht() as PrognoseLesesicht)
	_laufend(p, 5, 1)
	for t: int in [0, 3600, 36000, 172800]:
		f.jetzt_s = T_I + t
		karte.lesen(p.lesesicht() as PrognoseLesesicht)
	p.pausiert()
	karte.lesen(p.lesesicht() as PrognoseLesesicht)
	assert_array(audio.toene).is_empty()
	# Das Modul hat keinen Weg zu einem Ton: weder Eigenschaft noch Methode zu Audio, Bus oder Ton.
	var namen: Array[String] = []
	for d: Dictionary in (Prognose as GDScript).get_script_property_list():
		namen.append(String(d["name"]).to_lower())
	for d: Dictionary in (Prognose as GDScript).get_script_method_list():
		namen.append(String(d["name"]).to_lower())
	for n: String in namen:
		assert_bool(n.contains("audio") or n.contains("ton_") or n.contains("sound") or n.contains("bus")).is_false()


# --- Reine Funktion --------------------------------------------------------------------------------------------------

func test_lesen_aendert_weder_ablage_noch_abschluss() -> void:
	var f: StrichFensterDouble = StrichFensterDouble.new()
	f.setzen(5, T_I)
	var p: Prognose = _prognose(f)
	var a: PrognoseAbschluss = _laufend(p, 5, 3)
	f.jetzt_s = T_I + 172800
	var vorher: PackedByteArray = p.ablage().zu_bytes()
	var erreicht: int = a.erreicht()
	var s1: PrognoseLesesicht = p.lesesicht() as PrognoseLesesicht
	var s2: PrognoseLesesicht = p.lesesicht() as PrognoseLesesicht
	assert_int(s1.striche.size()).is_equal(1)
	assert_int(s2.strich(5).stufe_idx).is_equal(s1.strich(5).stufe_idx)
	assert_array(p.ablage().zu_bytes()).is_equal(vorher)
	assert_int(a.erreicht()).is_equal(erreicht)
	assert_str(String(a.zustand())).is_equal(String(PrognoseAbschluss.LAEUFT))


func test_ohne_verdrahtete_quelle_steht_nie_ein_strich() -> void:
	var p: Prognose = Prognose.new()
	EINSTELLUNGEN.verdrahten(p, MESSPUNKTE_S.duplicate())
	_laufend(p, 5, 3)
	assert_int((p.lesesicht() as PrognoseLesesicht).striche.size()).is_equal(0)


func test_strich_am_spaetesten_messpunkt_ist_die_gespeicherte_stufe_auch_wenn_bk_min_wechselt() -> void:
	var f: StrichFensterDouble = StrichFensterDouble.new()
	f.setzen(5, T_I)
	var p: Prognose = _prognose(f)
	_laufend(p, 5, 3)
	f.jetzt_s = T_I + 43200
	var vorher: int = _strich_stufe(p, 5)
	assert_int(vorher).is_equal(p.ablage().eintrag(5).stufe_idx)
	p.bk_min_setzen(P0.BK_MIN * 50)
	assert_int(_strich_stufe(p, 5)).is_equal(vorher)


func test_strich_klasse_traegt_nur_eingriffs_id_stufe_und_messpunkt() -> void:
	var erlaubt: Array[String] = ["eingriffs_id", "stufe_idx", "messpunkt_idx"]
	var s: PrognoseLesesicht.Strich = PrognoseLesesicht.Strich.neu(5, -3, 0)
	for d: Dictionary in s.get_property_list():
		if (int(d["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE) != 0 and not String(d["name"]).begins_with("_"):
			assert_bool(erlaubt.has(String(d["name"]))).is_true()


func test_lesen_warnt_nicht_und_setzt_kein_bk_min_flag() -> void:
	var f: StrichFensterDouble = StrichFensterDouble.new()
	f.setzen(5, T_I)
	var p: Prognose = Prognose.new()
	p.einstellungen_setzen(EINSTELLUNGEN.einstellungen(MESSPUNKTE_S.duplicate()))
	p.strich_quelle_verdrahten(f)
	_laufend(p, 5, 1)
	f.jetzt_s = T_I + 3600
	assert_bool(_hat_strich(p, 5)).is_true()
	assert_bool(p._bk_min_gewarnt).is_false()


func test_neugerechnete_stufe_jedes_messpunkts_gleicht_der_stufe_des_laufs() -> void:
	var f: StrichFensterDouble = StrichFensterDouble.new()
	f.setzen(5, T_I)
	var p: Prognose = _prognose(f)
	_vollstaendig(p, 5)
	for j: int in 5:
		f.jetzt_s = T_I + MESSPUNKTE_S[j]
		assert_int(_strich_stufe(p, 5)).is_equal(STUFEN[j])


func test_ohne_bk_min_entfaellt_der_strich_fuer_fruehere_messpunkte_ohne_rueckfall() -> void:
	var f: StrichFensterDouble = StrichFensterDouble.new()
	f.setzen(5, T_I)
	var p: Prognose = Prognose.new()
	p.einstellungen_setzen(EINSTELLUNGEN.einstellungen(MESSPUNKTE_S.duplicate()))
	p.strich_quelle_verdrahten(f)
	_laufend(p, 5, 3)
	f.jetzt_s = T_I + 3600
	assert_bool(_hat_strich(p, 5)).is_false()
	f.jetzt_s = T_I + 43200
	assert_int(_strich_stufe(p, 5)).is_equal(2)
	p.bk_min_setzen(P0.BK_MIN)
	f.jetzt_s = T_I + 3600
	assert_int(_strich_stufe(p, 5)).is_equal(-3)
