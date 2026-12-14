## Prüft MengeRechnung (Fracht Story 007, GDD Regeln 4 und 5, AC-4, AC-6; TR-fracht-004).
## Welt `FN-Welt12`, Regeldaten `R0`, alle Wellen bei 0.
extends GdUnitTestSuite

const HAMBURG: int = 1
const ROTTERDAM: int = 2
const NEW_YORK: int = 3
const ZWEI_HOCH_32_MINUS_1: int = 4294967295


func _anz_eff() -> Dictionary[int, int]:
	var d: Dictionary[int, int] = {}
	for h: int in FnWelt12.haefen():
		d[h] = FnWelt12.basis(h)
	return d


func _regionen() -> Dictionary[int, int]:
	var d: Dictionary[int, int] = {}
	for h: int in FnWelt12.haefen():
		d[h] = FnWelt12.region(h)
	return d


func _wahl(w0: int, wartend: Dictionary[int, int], fehler: Fehlerzaehler) -> ZielWahl.Ergebnis:
	return ZielWahl.waehlen(HAMBURG, w0, _anz_eff(), _regionen(), wartend, 4, 600, fehler)


# AC-4: Tabelle mit R0 (6 Stufen).
func test_ac4_tabelle() -> void:
	var r: FrachtRegeln = RegeldatenR0.regeldaten()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(MengeRechnung.stufen(r, fehler)).is_equal(6)
	var zeilen: Array = [
		[1234567890, 0, 20],
		[0, 0, 10],
		[ZWEI_HOCH_32_MINUS_1, 0, 60],
		[1234567890, 590, 10],
		[ZWEI_HOCH_32_MINUS_1, 599, 1],
	]
	for z: Array in zeilen:
		assert_int(MengeRechnung.menge(z[0], z[1], r, fehler)).is_equal(z[2])
	assert_int(fehler.wert).is_equal(0)


# AC-7 (Teil, deckel_teu 120): Zeile 1 bei wartend_ij 110 ergibt 10.
func test_deckel_120_zeile_1() -> void:
	var skalare: Dictionary[StringName, int] = RegeldatenR0.skalare()
	skalare[&"deckel_teu"] = 120
	var p: FrachtRegeln.Pruefung = FrachtRegeln.pruefen(skalare, RegeldatenR0.paare(),
			RegeldatenR0.startwerte(), FnWelt12.haefen())
	assert_bool(p.ok()).is_true()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(MengeRechnung.menge(1234567890, 110, p.regeldaten, fehler)).is_equal(10)
	assert_int(fehler.wert).is_equal(0)


# Stufenzahl folgt den Regeldaten, nicht einer Konstante: Spanne 60 bei Schritt 30 ergibt 3.
func test_stufen_aus_regeldaten() -> void:
	var skalare: Dictionary[StringName, int] = RegeldatenR0.skalare()
	skalare[&"menge_max"] = 70
	skalare[&"schritt"] = 30
	var p: FrachtRegeln.Pruefung = FrachtRegeln.pruefen(skalare, RegeldatenR0.paare(),
			RegeldatenR0.startwerte(), FnWelt12.haefen())
	assert_bool(p.ok()).is_true()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(MengeRechnung.stufen(p.regeldaten, fehler)).is_equal(3)
	assert_int(fehler.wert).is_equal(0)


# Überzogener Deckel liefert nie eine negative Menge.
func test_menge_nie_negativ() -> void:
	var r: FrachtRegeln = RegeldatenR0.regeldaten()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(MengeRechnung.menge(0, 630, r, fehler)).is_equal(0)
	assert_int(fehler.wert).is_equal(0)


# Die Rechnung ändert den Zustand nicht.
func test_wirkungsfrei() -> void:
	var r: FrachtRegeln = RegeldatenR0.regeldaten()
	var z: FrachtZustand = FrachtZustand.new()
	z.ladung_anlegen(HAMBURG, ROTTERDAM, 590, 0, HAMBURG, 0)
	var vorher: int = z.ladungen_anzahl()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	MengeRechnung.menge(1234567890, 590, r, fehler)
	assert_int(z.ladungen_anzahl()).is_equal(vorher)
	assert_int(MengeRechnung.wartend_je_ziel(z, HAMBURG)[ROTTERDAM]).is_equal(590)


# wartend_je_ziel zählt alle Besitzer, nur wartende Ladung und nur den gefragten Hafen.
func test_wartend_je_ziel_zaehlt_richtig() -> void:
	var z: FrachtZustand = FrachtZustand.new()
	z.ladung_anlegen(HAMBURG, ROTTERDAM, 100, 0, HAMBURG, 0)
	z.ladung_anlegen(HAMBURG, ROTTERDAM, 50, 2, HAMBURG, 0)
	z.ladung_anlegen(HAMBURG, ROTTERDAM, 70, 1, 0, 0)
	z.ladung_anlegen(HAMBURG, NEW_YORK, 30, 0, HAMBURG, 0)
	z.ladung_anlegen(ROTTERDAM, NEW_YORK, 99, 0, ROTTERDAM, 0)
	var w: Dictionary[int, int] = MengeRechnung.wartend_je_ziel(z, HAMBURG)
	assert_int(w.size()).is_equal(2)
	assert_int(w[ROTTERDAM]).is_equal(150)
	assert_int(w[NEW_YORK]).is_equal(30)


# AC-6: Umgeladene Ladung zählt zum Deckel und wird nie abgewiesen. `ladung_abgeben` selbst baut
# Story 020; der Posten wird hier über `ladung_anlegen` am Hafen Hamburg abgelegt. Die Ereignis-
# Prüfung der 20 `fracht_entsteht` ergänzt Story 012; bis dahin gilt die Zielmenge K_i direkt.
func test_ac6_annahme_am_deckel() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var z: FrachtZustand = FrachtZustand.new()
	z.ladung_anlegen(HAMBURG, ROTTERDAM, 590, 0, HAMBURG, 0)
	var umgeladen: Ladung = z.ladung_anlegen(NEW_YORK, ROTTERDAM, 40, 1, HAMBURG, 100)
	assert_object(umgeladen).is_not_null()
	var wartend: Dictionary[int, int] = MengeRechnung.wartend_je_ziel(z, HAMBURG)
	assert_int(wartend[ROTTERDAM]).is_equal(630)
	for i: int in 20:
		var e: ZielWahl.Ergebnis = _wahl(ZwStub.rueckfall(HAMBURG, 1, i), wartend, fehler)
		assert_bool(e.hat_ziel()).is_true()
		assert_int(e.ziel).is_not_equal(ROTTERDAM)
	# 40 TEU werden geladen: 590 übrig, Rotterdam ist wieder Ziel (w0 = 0 ergibt Rotterdam).
	z.ladung_entfernen(umgeladen.kennung_quelle, umgeladen.kennung_zaehler)
	wartend = MengeRechnung.wartend_je_ziel(z, HAMBURG)
	assert_int(wartend[ROTTERDAM]).is_equal(590)
	assert_int(_wahl(0, wartend, fehler).ziel).is_equal(ROTTERDAM)
	assert_int(fehler.wert).is_equal(0)
