## Prognose Story 014, ohne Kern: `abschluesse_max` begrenzt die laufenden Abschlüsse, Pausiert und Rückfall verwerfen alle
## (GDD Regel 10 und 12, AC-50 Laufzeitteil, AC-28 Teil Abschlüsse; ADR-0006 §2 „Verwerfen“). Lauf und Abschlüsse sind von
## Hand gebaut: Die Forks sind leere [KernFork]-Hüllen, es wird nichts gerechnet.
extends GdUnitTestSuite

const EINSTELLUNGEN: GDScript = preload("res://tests/fixtures/prognose/prognose_einstellungen_fixture.gd")
const P0: GDScript = preload("res://tests/fixtures/prognose/prognose_p0.gd")
const MESSPUNKTE_S: Array[int] = [3600, 14400, 43200, 86400, 172800]


func _prognose() -> Prognose:
	var p: Prognose = Prognose.new()
	EINSTELLUNGEN.verdrahten(p, MESSPUNKTE_S.duplicate())
	return p


# Ein Lauf mit einem Kandidaten und [param erreicht] Messpunkten (je Messpunkt delta 100 und erl_basis 1000).
func _lauf(erreicht: int) -> Prognose.Lauf:
	var lauf: Prognose.Lauf = Prognose.Lauf.new()
	lauf.fork = KernFork.new()
	lauf.kandidaten_forks.append(KernFork.new())
	lauf.messpunkte_s = MESSPUNKTE_S.duplicate()
	lauf.erreicht = erreicht
	var stufen: Array = []
	var deltas: Array = []
	for i: int in erreicht:
		stufen.append(1)
		deltas.append(100)
		lauf.erl_basis.append(1000)
	lauf.stufen.append(stufen)
	lauf.deltas.append(deltas)
	return lauf


# Legt Eintrag und laufenden Abschluss zur Eingriffs-ID an und nimmt ihn in die Prognose auf.
func _annehmen(p: Prognose, eingriffs_id: int, erreicht: int = 1) -> PrognoseAbschluss:
	var lauf: Prognose.Lauf = _lauf(erreicht)
	assert_bool(PrognoseAbschluss.eintrag_aus_lauf(p.ablage(), lauf, 0, eingriffs_id, 0, true)).is_true()
	var a: PrognoseAbschluss = PrognoseAbschluss.aus_lauf(p, lauf, 0, eingriffs_id)
	p.abschluss_aufnehmen(a)
	return a


# Der Abschluss ist als „Abgelegt unvollständig“ beendet: Zustand, kein Platz mehr in der Prognose, Eintrag nicht vollständig.
func _ist_unvollstaendig_beendet(p: Prognose, a: PrognoseAbschluss) -> bool:
	var e: PrognoseAblage.Eintrag = p.ablage().eintrag(a.eingriffs_id)
	return a.zustand() == PrognoseAbschluss.ABGELEGT_UNVOLLSTAENDIG and p.abschluss(a.eingriffs_id) == null \
			and e != null and not e.vollstaendig


# Der Abschluss läuft: Zustand „Läuft“, in der Prognose geführt, Forks lebendig.
func _laeuft(p: Prognose, a: PrognoseAbschluss) -> bool:
	return a.zustand() == PrognoseAbschluss.LAEUFT and p.abschluss(a.eingriffs_id) == a and a.forks() == 2


# AC-1 (GDD AC-50): abschluesse_max 3, laufend 5, 7, 9; Annahme von 11 beendet 5, es laufen 7, 9, 11.
func test_ac1_ueberlauf_beendet_den_aeltesten_abschluss() -> void:
	var p: Prognose = _prognose()
	assert_int(P0.ABSCHLUESSE_MAX).is_equal(3)
	var a5: PrognoseAbschluss = _annehmen(p, 5)
	var a7: PrognoseAbschluss = _annehmen(p, 7)
	var a9: PrognoseAbschluss = _annehmen(p, 9)
	assert_array(p.abschluss_ids()).contains_exactly([5, 7, 9])
	assert_bool(_laeuft(p, a5)).is_true()
	var a11: PrognoseAbschluss = _annehmen(p, 11, 2)
	assert_array(p.abschluss_ids()).contains_exactly([7, 9, 11])
	assert_str(String(a5.zustand())).is_equal(String(PrognoseAbschluss.ABGELEGT_UNVOLLSTAENDIG))
	assert_int(a5.forks()).is_equal(0)
	assert_str(String(a11.zustand())).is_equal(String(PrognoseAbschluss.LAEUFT))
	assert_int(p.abschluss_forks()).is_equal(6)
	# Der Eintrag des Verdrängten bleibt mit seinen Messpunkten, unvollständig.
	assert_bool(_ist_unvollstaendig_beendet(p, a5)).is_true()
	assert_int(p.ablage().eintrag(5).erreicht).is_equal(1)
	assert_bool(_laeuft(p, a11)).is_true()
	assert_bool(_laeuft(p, a7)).is_true()
	assert_bool(_laeuft(p, a9)).is_true()


func test_ueberlauf_haelt_die_grenze_ueber_viele_annahmen() -> void:
	var p: Prognose = _prognose()
	for id: int in [2, 4, 6, 8, 10, 12]:
		_annehmen(p, id)
		assert_int(p.abschluss_ids().size()).is_less_equal(3)
	assert_array(p.abschluss_ids()).contains_exactly([8, 10, 12])
	assert_int(p.abschluss_forks()).is_equal(6)


# Ein Abschluss, der nicht läuft (alle Messpunkte schon erreicht), verdrängt keinen anderen.
func test_beendeter_abschluss_verdraengt_keinen() -> void:
	var p: Prognose = _prognose()
	_annehmen(p, 1)
	_annehmen(p, 2)
	_annehmen(p, 3)
	var fertig: PrognoseAbschluss = _annehmen(p, 4, MESSPUNKTE_S.size())
	assert_str(String(fertig.zustand())).is_equal(String(PrognoseAbschluss.ABGELEGT_VOLLSTAENDIG))
	assert_array(p.abschluss_ids()).contains_exactly([1, 2, 3])


# AC-2 (GDD AC-28): Pausiert verwirft alle laufenden Abschlüsse; die Messpunkte bis dahin bleiben.
func test_ac2_pausiert_beendet_jeden_abschluss_unvollstaendig() -> void:
	var p: Prognose = _prognose()
	var a: PrognoseAbschluss = _annehmen(p, 5, 2)
	var b: PrognoseAbschluss = _annehmen(p, 7, 1)
	assert_bool(_laeuft(p, a)).is_true()
	assert_bool(_laeuft(p, b)).is_true()
	p.pausiert()
	for x: PrognoseAbschluss in [a, b]:
		assert_str(String(x.zustand())).is_equal(String(PrognoseAbschluss.ABGELEGT_UNVOLLSTAENDIG))
		assert_int(x.forks()).is_equal(0)
	assert_array(p.abschluss_ids()).is_empty()
	assert_int(p.abschluss_forks()).is_equal(0)
	assert_int(p.ablage().eintrag(5).erreicht).is_equal(2)
	assert_int(p.ablage().eintrag(7).erreicht).is_equal(1)
	assert_bool(_ist_unvollstaendig_beendet(p, a)).is_true()
	assert_bool(_ist_unvollstaendig_beendet(p, b)).is_true()
	assert_bool(p.rechner().hat_arbeit()).is_false()


# AC-3 (GDD AC-28): Rückfall von Live nach Nachholen beendet jeden Abschluss; er rechnet nie weiter.
func test_ac3_rueckfall_beendet_jeden_abschluss_und_setzt_nichts_fort() -> void:
	var p: Prognose = _prognose()
	var a: PrognoseAbschluss = _annehmen(p, 5, 3)
	assert_bool(_laeuft(p, a)).is_true()
	p.rueckfall()
	assert_str(String(a.zustand())).is_equal(String(PrognoseAbschluss.ABGELEGT_UNVOLLSTAENDIG))
	assert_array(p.abschluss_ids()).is_empty()
	assert_int(p.ablage().eintrag(5).erreicht).is_equal(3)
	assert_bool(_ist_unvollstaendig_beendet(p, a)).is_true()
	# Auch ein späterer Planer-Aufruf (Wechsel auf Live) rechnet nichts und ändert den Eintrag nicht.
	assert_int(p.rechner().rechnen(1_000_000)).is_equal(0)
	assert_int(p.ablage().eintrag(5).erreicht).is_equal(3)
	assert_bool(a.hat_arbeit()).is_false()
	assert_int(p.abschluss_forks()).is_equal(0)
