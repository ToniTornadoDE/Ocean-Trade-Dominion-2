## Prognose Story 013: Abschluss beim Bestätigen mit echtem Kern (GDD AC-31 bis AC-34, Regel 12; ADR-0006 §2).
## Kern und Fachsysteme sind echt ([EchterKernAufbau]); Uhr, Scheibe und Speicher sind Fakes. Das Flag „eigener Nachweis“
## liefert der Test über [method Prognose.nachweis_verdrahten] (Platz des `BM-Double`, bis das Nachweis-Epic es liefert).
## Die Eingriffs-ID vergibt der Kern; der Test liest sie aus der Antwort (GDD AC-31 nennt 9 als Beispiel).
extends GdUnitTestSuite

const EINSTELLUNGEN: GDScript = preload("res://tests/fixtures/prognose/prognose_einstellungen_fixture.gd")
const SPIELER: int = 1
const STUFEN: Array[int] = [0, 2, 3]
const MESSPUNKTE_S: Array[int] = [60, 120, 180, 240, 300]

var _a: EchterKernAufbau
var _uhr_us: int = 0
var _eigener_nachweis: bool = true


func before_test() -> void:
	_a = EchterKernAufbau.bauen()
	assert_array(_a.startfehler).is_empty()
	assert_bool(_a.gruenden()).is_true()
	_a.bestuecken()
	_uhr_us = 0
	_eigener_nachweis = true
	EINSTELLUNGEN.verdrahten(_p(), MESSPUNKTE_S.duplicate(), Callable(), _messen_us)
	_p().nachweis_verdrahten(func(_k: Kommando) -> bool: return _eigener_nachweis)


func after_test() -> void:
	_a = null


# Zählende Uhr der Prognose: Jeder Aufruf kostet 3 000 µs, sodass ein Bild nur wenige Schritte rechnet.
func _messen_us() -> int:
	_uhr_us += 3000
	return _uhr_us


func _p() -> Prognose:
	return _a.kern.prognose as Prognose


func _kandidaten(anzahl: int = 3) -> Array[Kommando]:
	var k: Array[Kommando] = []
	for i: int in anzahl:
		var kommando: Kommando = Kommando.new()
		kommando.art = Liniennetz.ART_TAKT_SETZEN
		kommando.besitzer = SPIELER
		kommando.nutzdaten[Liniennetz.NUTZ_LINIE] = EchterKernAufbau.LINIE
		kommando.nutzdaten[Liniennetz.NUTZ_STUFE] = STUFEN[i]
		k.append(kommando)
	return k


# Lauf mit 3 Kandidaten, im ersten Bild angelegt (noch kein Messpunkt).
func _lauf_starten() -> Prognose.Lauf:
	_p().lauf_anfordern(&"brennpunkt", _kandidaten(), &"oeffnen")
	_a.kern.bild()
	return _p().juengster_lauf()


# Bilder, bis der jüngste Lauf mindestens [param r] Messpunkte erreicht hat.
func _bis_erreicht(r: int) -> Prognose.Lauf:
	if _p().juengster_lauf() == null:
		_p().lauf_anfordern(&"brennpunkt", _kandidaten(), &"oeffnen")
	var lauf: Prognose.Lauf = _p().juengster_lauf()
	var n: int = 0
	while (lauf == null or lauf.erreicht < r) and n < 5000:
		_a.kern.bild()
		lauf = _p().juengster_lauf()
		n += 1
	# Kein `assert_object(lauf)`: Die Prüfung hielte den Lauf und mit ihm alle Forks, und der `WeakRef`-Nachweis der Freigabe
	# (AC-1) täuschte ein Leck vor.
	assert_bool(lauf != null).is_true()
	return lauf


# Bestätigt Kandidat [param index] als Spielereingriff über die Kommando-Schnittstelle des Kerns.
func _bestaetigen(index: int) -> PruefErgebnis:
	var befehl: Kommando = _kandidaten()[index]
	befehl.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	return _a.kern.zwischenstand_ablauf().senden(befehl, _a.kern.spielzeit_s())


# AC-1 (GDD AC-31): Kandidat 2 mit eigenem Nachweis; sein Kandidaten-Fork und der Basis-Fork rechnen als Abschluss weiter,
# die übrigen Forks sind frei, der Abschluss endet vollständig mit allen 5 Messpunkten.
func test_ac1_angenommener_kandidat_rechnet_als_abschluss_bis_zum_horizont() -> void:
	var lauf: Prognose.Lauf = _bis_erreicht(1)
	var bis_dahin: int = lauf.erreicht
	var delta_vorher: Array = lauf.deltas[1].duplicate()
	# Freigabe (Story 022): Der Lauf hielt alle 4 Forks (Basis und 3 Kandidaten). Nach der Annahme hält nur der Abschluss noch
	# 2 Forks (Basis und Kandidat 2); die Forks der Kandidaten 1 und 3 sind frei, belegt per `WeakRef`. Der Test hält keinen
	# Fork selbst (kein `assert_object(fork)` vor dem Check).
	assert_int(lauf.aktive_forks().size()).is_equal(4)
	var frei: Array[WeakRef] = [weakref(lauf.kandidaten_forks[0]), weakref(lauf.kandidaten_forks[2])]
	var behalten: Array[WeakRef] = [weakref(lauf.fork), weakref(lauf.kandidaten_forks[1])]
	for r: WeakRef in frei + behalten:
		assert_bool(r.get_ref() != null).is_true()
	lauf = null
	var ergebnis: PruefErgebnis = _bestaetigen(1)
	assert_bool(ergebnis.angenommen).is_true()
	var id: int = ergebnis.eingriff_id
	assert_int(id).is_greater(0)
	var p: Prognose = _p()
	assert_array(p.abschluss_ids()).contains_exactly([id])
	assert_int(p.abschluss_forks()).is_equal(2)
	assert_array(p.laeufe()).is_empty()
	for r: WeakRef in frei:
		assert_bool(r.get_ref() == null).is_true()
	for r: WeakRef in behalten:
		assert_bool(r.get_ref() != null).is_true()
	assert_str(String(p.abschluss(id).zustand())).is_equal(String(PrognoseAbschluss.LAEUFT))
	var eintrag: PrognoseAblage.Eintrag = p.ablage().eintrag(id)
	assert_object(eintrag).is_not_null()
	assert_bool(eintrag.eigener_nachweis).is_true()
	assert_bool(eintrag.vollstaendig).is_false()
	assert_int(eintrag.erreicht).is_equal(bis_dahin)
	assert_array(eintrag.delta).is_equal(delta_vorher.slice(0, bis_dahin))
	# Der neue Lauf mit den 2 offenen Kandidaten startet im nächsten Bild; die Abschluss-Forks bleiben getrennt davon.
	_a.kern.bild()
	assert_int(p.laeufe().size()).is_equal(1)
	assert_int(p.laeufe()[0].kandidaten.size()).is_equal(2)
	assert_int(p.abschluss_forks()).is_equal(2)
	# Abschluss rechnet vor dem sichtbaren Lauf bis zum Horizont.
	var n: int = 0
	while p.abschluss(id) != null and n < 1000:
		p.rechner().rechnen(1_000_000_000)
		n += 1
	assert_object(p.abschluss(id)).is_null()
	assert_array(p.abschluss_ids()).is_empty()
	assert_int(p.abschluss_forks()).is_equal(0)
	for r: WeakRef in behalten:
		assert_bool(r.get_ref() == null).is_true()
	eintrag = p.ablage().eintrag(id)
	assert_int(eintrag.erreicht).is_equal(5)
	assert_bool(eintrag.vollstaendig).is_true()
	assert_bool(eintrag.eigener_nachweis).is_true()
	assert_int(eintrag.art).is_equal(0)
	assert_int(p.ablage().groesse()).is_equal(1)


# AC-2 (GDD AC-32): Lehnt der Kern die Bestätigung ab, gibt es keinen Abschluss und keinen Ablage-Eintrag.
func test_ac2_abgelehnte_bestaetigung_ergibt_keinen_abschluss() -> void:
	_bis_erreicht(1)
	var befehl: Kommando = _kandidaten()[0]
	befehl.nutzdaten[Liniennetz.NUTZ_LINIE] = 999
	befehl.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	var ergebnis: PruefErgebnis = _a.kern.zwischenstand_ablauf().senden(befehl, _a.kern.spielzeit_s())
	assert_bool(ergebnis.angenommen).is_false()
	assert_array(_p().abschluss_ids()).is_empty()
	assert_int(_p().ablage().groesse()).is_equal(0)
	assert_int(_p().laeufe().size()).is_equal(1)


# AC-2 (GDD AC-32): Ein Ziel, das der Kern schon hält (`takt_unveraendert`), wird nicht angenommen: kein Abschluss, kein Eintrag.
func test_ac2_unveraenderte_bestaetigung_ergibt_keinen_abschluss() -> void:
	_bis_erreicht(1)
	# Takt ohne Eingriffs-Flag setzen: wirkt, vergibt aber keine Eingriffs-ID und ergibt keinen Eintrag.
	var erst: Kommando = _kandidaten()[0]
	assert_bool(_a.kern.zwischenstand_ablauf().senden(erst, _a.kern.spielzeit_s()).angenommen).is_true()
	assert_int(_p().ablage().groesse()).is_equal(0)
	assert_array(_p().abschluss_ids()).is_empty()
	var nochmal: Kommando = _kandidaten()[0]
	nochmal.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	var ergebnis: PruefErgebnis = _a.kern.zwischenstand_ablauf().senden(nochmal, _a.kern.spielzeit_s())
	assert_bool(ergebnis.angenommen).is_false()
	assert_array(_p().abschluss_ids()).is_empty()
	assert_int(_p().ablage().groesse()).is_equal(0)


# AC-2 (GDD AC-32): Scheitert das Journal-Schreiben, lehnt der Kern mit `nicht_gesichert` ab: kein Abschluss, kein Eintrag.
func test_ac2_nicht_gesicherte_bestaetigung_ergibt_keinen_abschluss() -> void:
	_bis_erreicht(1)
	_a.speicher.modus_setzen(FakeSpeicher.Aufruf.JOURNAL, FakeSpeicher.Modus.SCHEITERN)
	var ergebnis: PruefErgebnis = _bestaetigen(0)
	assert_bool(ergebnis.angenommen).is_false()
	assert_str(String(ergebnis.grund)).is_equal("nicht_gesichert")
	assert_array(_p().abschluss_ids()).is_empty()
	assert_int(_p().ablage().groesse()).is_equal(0)


# AC-3 (GDD AC-33): Ohne eigenen Nachweis bei r = 2: kein Abschluss; der Eintrag hat 2 Messpunkte und ist „ohne eigenen
# Nachweis“ und „unvollständig“.
func test_ac3_ohne_eigenen_nachweis_endet_der_eintrag_beim_bestaetigen() -> void:
	_eigener_nachweis = false
	var lauf: Prognose.Lauf = _bis_erreicht(2)
	assert_int(lauf.erreicht).is_equal(2)
	var ergebnis: PruefErgebnis = _bestaetigen(2)
	assert_bool(ergebnis.angenommen).is_true()
	var p: Prognose = _p()
	assert_array(p.abschluss_ids()).is_empty()
	assert_int(p.abschluss_forks()).is_equal(0)
	var eintrag: PrognoseAblage.Eintrag = p.ablage().eintrag(ergebnis.eingriff_id)
	assert_object(eintrag).is_not_null()
	assert_int(eintrag.erreicht).is_equal(2)
	assert_bool(eintrag.eigener_nachweis).is_false()
	assert_bool(eintrag.vollstaendig).is_false()
	# Der Eintrag wächst nie: Rechnen ändert ihn nicht.
	p.rechner().rechnen(1_000_000_000)
	assert_int(p.ablage().eintrag(ergebnis.eingriff_id).erreicht).is_equal(2)


# AC-4 (GDD AC-34): Früh bestätigt (r = 0): Der Abschluss startet sofort; vor Messpunkt 1 h liegt kein Messpunkt in der Ablage.
func test_ac4_frueh_bestaetigt_startet_der_abschluss_sofort_ohne_messpunkt() -> void:
	_p().scheibe_s = 20
	var lauf: Prognose.Lauf = _lauf_starten()
	assert_int(lauf.erreicht).is_equal(0)
	var ergebnis: PruefErgebnis = _bestaetigen(0)
	var id: int = ergebnis.eingriff_id
	var p: Prognose = _p()
	assert_bool(p.abschluss(id).hat_arbeit()).is_true()
	assert_int(p.ablage().eintrag(id).erreicht).is_equal(0)
	# Ein Schritt (20 s) liegt vor dem ersten Messpunkt: noch kein Messpunkt in der Ablage.
	p.rechner().rechnen(1)
	assert_int(p.abschluss(id).erreicht()).is_equal(0)
	assert_int(p.ablage().eintrag(id).erreicht).is_equal(0)
	assert_bool(p.abschluss(id).hat_arbeit()).is_true()
	var n: int = 0
	while p.abschluss(id) != null and n < 1000:
		p.rechner().rechnen(1_000_000_000)
		n += 1
	assert_int(p.ablage().eintrag(id).erreicht).is_equal(5)


# Pausiert: Der Abschluss endet als „Abgelegt unvollständig“; die Messpunkte bis dahin bleiben, die Forks sind frei.
func test_pausiert_beendet_den_abschluss_unvollstaendig() -> void:
	_bis_erreicht(1)
	var ergebnis: PruefErgebnis = _bestaetigen(1)
	var id: int = ergebnis.eingriff_id
	var p: Prognose = _p()
	var erreicht: int = p.ablage().eintrag(id).erreicht
	_a.kern.sichtbarkeit_setzen(false)
	assert_str(String(_a.kern.zustand())).is_equal(String(KernZustand.PAUSIERT))
	assert_array(p.abschluss_ids()).is_empty()
	assert_int(p.abschluss_forks()).is_equal(0)
	assert_bool(p.rechner().hat_arbeit()).is_false()
	var eintrag: PrognoseAblage.Eintrag = p.ablage().eintrag(id)
	assert_int(eintrag.erreicht).is_equal(erreicht)
	assert_bool(eintrag.vollstaendig).is_false()


# Rückfall über den Planer (`verwerfen`): Der Abschluss endet unvollständig, der Eintrag bleibt.
func test_rueckfall_beendet_den_abschluss_unvollstaendig() -> void:
	_bis_erreicht(1)
	var id: int = _bestaetigen(1).eingriff_id
	var p: Prognose = _p()
	p.rechner().verwerfen()
	assert_array(p.abschluss_ids()).is_empty()
	assert_int(p.abschluss_forks()).is_equal(0)
	assert_bool(p.ablage().eintrag(id).vollstaendig).is_false()
	assert_bool(p.rechner().hat_arbeit()).is_false()


# Kein Zyklus nach Pausiert: Der beendete Abschluss und seine Forks sind freigegeben.
func test_pausiert_hinterlaesst_keinen_referenzzyklus() -> void:
	_bis_erreicht(1)
	var id: int = _bestaetigen(1).eingriff_id
	var abschluss: WeakRef = weakref(_p().abschluss(id))
	_a.kern.sichtbarkeit_setzen(false)
	assert_object(abschluss.get_ref()).is_null()


# Kein Zyklus nach dem Ende am Horizont.
func test_abschlussende_hinterlaesst_keinen_referenzzyklus() -> void:
	_bis_erreicht(1)
	var id: int = _bestaetigen(1).eingriff_id
	var abschluss: WeakRef = weakref(_p().abschluss(id))
	var n: int = 0
	while _p().abschluss(id) != null and n < 1000:
		_p().rechner().rechnen(1_000_000_000)
		n += 1
	assert_object(abschluss.get_ref()).is_null()


# Das Schließen der Oberfläche verwirft nur den Lauf; laufende Abschlüsse rechnen weiter.
func test_schliessen_laesst_abschluesse_weiterlaufen() -> void:
	_bis_erreicht(1)
	var id: int = _bestaetigen(1).eingriff_id
	_p().lauf_verwerfen(&"schliessen")
	assert_array(_p().abschluss_ids()).contains_exactly([id])
	assert_bool(_p().rechner().hat_arbeit()).is_true()


# Eine Kommandoart ohne Nummer: Eintrag trotzdem mit Nummer 0; die Tabelle liefert sonst die Nummer.
func test_art_nummer_aus_der_tabelle() -> void:
	_p().nachweis_verdrahten(func(_k: Kommando) -> bool: return false, {Liniennetz.ART_TAKT_SETZEN: 7})
	_bis_erreicht(1)
	var id: int = _bestaetigen(1).eingriff_id
	assert_int(_p().ablage().eintrag(id).art).is_equal(7)


# Ohne Verdrahtung des Nachweises gilt „kein eigener Nachweis“: Eintrag ohne Abschluss, mit Flag falsch.
func test_ohne_nachweis_verdrahtung_entsteht_nur_der_unvollstaendige_eintrag() -> void:
	_p().nachweis_verdrahten(Callable())
	_bis_erreicht(1)
	var ergebnis: PruefErgebnis = _bestaetigen(0)
	assert_array(_p().abschluss_ids()).is_empty()
	var eintrag: PrognoseAblage.Eintrag = _p().ablage().eintrag(ergebnis.eingriff_id)
	assert_object(eintrag).is_not_null()
	assert_bool(eintrag.eigener_nachweis).is_false()
	assert_bool(eintrag.vollstaendig).is_false()
