## Integration Brennpunkte Story 017: Stabilität, Schwellenwechsel, aufgelöste Linie (GDD Regel 8; Edge Cases
## „Bezugsklasse wechselt“ und „Linie aufgelöst“; AC-14, AC-28, AC-29; TR-brennpunkte-003, TR-brennpunkte-008).
## Echter Kern mit echtem Liniennetz, Schiffe, Fracht und Engpass; die Lesung läuft über den echten
## [BrennpunkteQuellenRegister] auf dem Register des Kerns. Kontostand aus dem [BmWaDouble]. Das Netz hat die
## Linien A (Häfen 1, 2) und B (Häfen 2, 3) wie BM-1; Klasse K trägt 120 TEU (Schwelle 180), Klasse H 300 (450).
## Fracht entsteht hier nicht von selbst: Die Ladung legt der Test an, damit der Frachtberg 30 Tage liegen bleibt.
extends GdUnitTestSuite

const SPIELER: int = KommandoDienst.BESITZER_SPIELER
const A: int = (1 << 23) + 1
const B: int = (1 << 23) + 2
const KLASSE_K: StringName = &"1"
const KLASSE_H: StringName = &"2"
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const STAU_DAUER_S: int = 14400
const KONTO_START: int = 5000
const TAG_S: int = 86400
const TAGE: int = 30
const SCHWELLE_K: int = 180
const SCHWELLE_H: int = 450


## Ein Aufbau mit dem echten Kern und den vier echten Fachsystemen.
class Aufbau extends RefCounted:
	var sz: SzFabrik.SzAufbau
	var kern: Kern
	var netz: Liniennetz
	var schiffe: SchiffeSystem
	var fracht: Fracht
	var engpass: Engpass
	var wa: BmWaDouble = BmWaDouble.new()
	var quellen: BrennpunkteQuellenRegister
	var regeln: BrennpunkteRegeln = BrennpunkteRegeln.new(3, 3, 1500, 250, 2)
	var lese_fehler: Fehlerzaehler = Fehlerzaehler.new()
	var lesungen: int = 0


func _bauen() -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.sz = SzFabrik.sz_bauen()
	a.kern = Kern.new(a.sz.uhr, a.sz.scheibe, a.sz.speicher, a.sz.regeln, null, KernEinstellungen.new())
	var block: Dictionary = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)
	a.kern.rueckstand_max_setzen(block[&"live_rueckstand_max_s"] as int)
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	a.netz = Liniennetz.new(KernEinstellungen.new(), ln.regeldaten, SchiffeFixture.welt_leser())
	a.schiffe = SchiffeSystem.new(KernEinstellungen.new(), SchiffeFixture.regeldaten(), SchiffeFixture.welt_leser())
	a.fracht = Fracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
	a.fracht.welt_setzen(SchiffeFixture.welt_leser())
	var ep: EngpassRegeldaten.Pruefung = EngpassRegeldaten.pruefen(STAU_DAUER_S, 600, 60, 1200, 6, 300, 120)
	assert_bool(ep.ok()).is_true()
	a.engpass = Engpass.new(KernEinstellungen.new(), ep.regeldaten, SchiffeFixture.welt_leser())
	a.kern.api_anmelden(&"liniennetz", &"LiniennetzApi", a.netz.api())
	a.kern.api_anmelden(&"schiffe", &"SchiffeApi", a.schiffe.api())
	a.kern.api_anmelden(&"schiffe", &"UmlaufQuelle", a.schiffe.umlauf_quelle())
	a.kern.api_anmelden(&"fracht", &"FrachtApi", a.fracht.api())
	a.kern.api_anmelden(&"engpass", &"EngpassApi", a.engpass.api())
	a.kern.api_anmelden(&"wirtschaft", &"WirtschaftApi", WaDouble.new())
	var vorgaben: Dictionary = {&"liniennetz": a.netz, &"schiffe": a.schiffe, &"fracht": a.fracht,
			&"engpass": a.engpass}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		a.kern.modul_registrieren(system)
	assert_bool(a.kern.starten()).override_failure_message("Startfehler: " + a.kern.startfehler()).is_true()
	a.kern._nach_laden_ableiten(false)
	a.kern.stand_uebernehmen(a.sz.uhr.jetzt_s())
	a.kern.zeit_pruefen()
	assert_str(String(a.kern.zustand())).is_equal("live")
	a.fracht.lesesichten_setzen(a.kern._lesesichten)
	a.netz.zustand().setzen(Linie.new(A, SPIELER, [1, 2] as Array[int], 1))
	a.netz.zustand().setzen(Linie.new(B, SPIELER, [2, 3] as Array[int], 1))
	for linie: int in [A, B]:
		a.fracht.api().linie_angelegt(linie)
		a.fracht.api().linie_bedient(linie, true)
	# Drei Schiffe je Linie, alle Klasse K: Bezugsklasse K für A und B.
	for i: int in 3:
		_schiff(a, 1001 + i, A, KLASSE_K)
		_schiff(a, 2001 + i, B, KLASSE_K)
	a.quellen = BrennpunkteQuellenRegister.new(a.kern._lesesichten, SchiffeFixture.welt_leser())
	a.wa.kontostand_setzen(SPIELER, KONTO_START)
	return a


func _schiff(a: Aufbau, kennung: int, linie: int, klasse: StringName) -> void:
	var s: Schiff = Schiff.new(kennung, SPIELER, klasse, 1)
	s.linie = linie
	a.schiffe.zustand().schiff_setzen(s)


# Alle Schiffe der Linie wechseln die Klasse.
func _klasse_wechseln(a: Aufbau, linie: int, klasse: StringName) -> void:
	for s: Schiff in a.schiffe.zustand().schiffe():
		if s.linie == linie:
			s.klasse = klasse


# Legt wartende Ladung der Welt an [param hafen] mit [param ziel] an.
func _ladung(a: Aufbau, hafen: int, ziel: int, teu: int) -> void:
	a.fracht.zustand().ladung_anlegen(hafen, ziel, teu, 0, hafen, a.sz.uhr.jetzt_s())


# Die gemeldete Liste, gelesen über die Quellen des Kerns; zählt die Lesung.
func _lesen(a: Aufbau) -> BrennpunktListe:
	a.lesungen += 1
	return BrennpunkteLesesicht.liste_lesen(SPIELER, a.quellen, a.regeln, a.lese_fehler)


func _frachtberg(liste: BrennpunktListe, hafen: int, linie: int) -> Brennpunkt:
	for b: Brennpunkt in liste.eintraege:
		if b.art == Brennpunkt.Art.FRACHTBERG and b.hafen == hafen and b.linie == linie:
			return b
	return null


# Rechnet eine Stunde Spielzeit, bis die Arbeit der Sekunde erledigt ist.
func _stunde(a: Aufbau) -> void:
	a.sz.uhr.vorwaerts(3600)
	a.kern.zeit_pruefen()
	var n: int = 0
	while a.kern.arbeit_offen() and n < 10000:
		a.kern.bild()
		n += 1


# Prüfsumme über die Abschnitte der vier echten Fachsysteme.
func _pruefsumme(a: Aufbau) -> String:
	var abschnitte: Array[AbschnittSchreiber] = []
	for system: Fachsystem in [a.netz, a.schiffe, a.fracht, a.engpass]:
		var s: AbschnittSchreiber = AbschnittSchreiber.new()
		s.schluessel = system.schluessel()
		s.version = system.version()
		system.abschnitt_schreiben(s)
		abschnitte.append(s)
	var e: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(abschnitte)
	assert_bool(e.ok).is_true()
	return e.als_text()


# Log des Kerns als Text je Eintrag, für den Vergleich zweier Läufe.
func _log_text(a: Aufbau) -> Array[String]:
	var texte: Array[String] = []
	for e: LogEintrag in a.kern.lesesicht_port().log_lesen(0, 1000):
		texte.append("%s|%d|%d" % [e.art, e.besitzer, e.eingriff_id])
	return texte


# Ein Lauf über 30 Spieltage mit FB(1, A) (300 TEU von Hafen 1 nach 2, Bezugsklasse K). Mit [param lesen]
# wird die Liste täglich gelesen und jedes Mal der Frachtberg erwartet.
func _lauf(lesen: bool) -> Dictionary:
	var a: Aufbau = _bauen()
	_ladung(a, 1, 2, 300)
	var p_verlauf: Array[String] = [_pruefsumme(a)]
	for tag: int in TAGE:
		for h: int in 24:
			_stunde(a)
		if lesen:
			var fb: Brennpunkt = _frachtberg(_lesen(a), 1, A)
			assert_object(fb).is_not_null()
		p_verlauf.append(_pruefsumme(a))
	return {&"aufbau": a, &"p": p_verlauf, &"log": _log_text(a), &"konto": a.wa.kontostand(SPIELER),
			&"fehler": a.kern.fehler_wert()}


# AC-14: 30 Tage liegen, täglich gelesen; Kontostand, P-Verlauf und Log gleich wie ohne Lesungen.
func test_ac14_frachtberg_bleibt_30_tage_und_lesungen_aendern_nichts() -> void:
	var mit: Dictionary = _lauf(true)
	var ohne: Dictionary = _lauf(false)
	var a: Aufbau = mit[&"aufbau"]
	assert_int(a.lesungen).is_equal(TAGE)
	assert_int((ohne[&"aufbau"] as Aufbau).lesungen).is_equal(0)
	assert_array(mit[&"p"]).has_size(TAGE + 1)
	assert_array(mit[&"p"]).is_equal(ohne[&"p"])
	assert_array(mit[&"log"]).is_equal(ohne[&"log"])
	assert_int(mit[&"konto"]).is_equal(ohne[&"konto"])
	assert_int(mit[&"konto"]).is_equal(KONTO_START)
	assert_int(mit[&"fehler"]).is_equal(0)
	assert_int(ohne[&"fehler"]).is_equal(0)
	assert_int(a.lese_fehler.wert).is_equal(0)
	# Das Vorrücken ändert den Zustand nicht: der Verlauf ist ab Tag 0 konstant, der Vergleich nicht leer.
	assert_str((mit[&"p"] as Array)[0]).is_equal((mit[&"p"] as Array)[TAGE])
	# Der Brennpunkt ist nach 30 Tagen noch da, mit der Schwere der Formel (300 gegen 180).
	var fb: Brennpunkt = _frachtberg(_lesen(a), 1, A)
	assert_object(fb).is_not_null()
	assert_int(fb.schwere).is_equal(BrennpunkteFormeln.schwere_frachtberg(300, SCHWELLE_K, Fehlerzaehler.new()))
	# Er läuft nie ab und kostet nichts: kein Logeintrag, Kontostand unverändert.
	assert_array(mit[&"log"]).is_empty()


# AC-14, zweiter Teil: Fällt die Ladung ohne Maßnahme unter 180 TEU, ist er bei der nächsten Lesung weg.
func test_ac14_faellt_ladung_unter_schwelle_ist_er_bei_naechster_lesung_weg() -> void:
	var a: Aufbau = _bauen()
	_ladung(a, 1, 2, 300)
	assert_object(_frachtberg(_lesen(a), 1, A)).is_not_null()
	# Die Ladung wird abgeholt (ohne Maßnahme des Spielers): 150 TEU bleiben liegen.
	var ladung: Ladung = a.fracht.zustand().wartende()[0]
	assert_bool(a.fracht.zustand().ladung_entfernen(ladung.kennung_quelle, ladung.kennung_zaehler)).is_true()
	_ladung(a, 1, 2, 150)
	var liste: BrennpunktListe = _lesen(a)
	assert_object(_frachtberg(liste, 1, A)).is_null()
	assert_int(liste.gesamt).is_equal(0)
	# Genau die Schwelle gilt noch (>=): 180 TEU melden wieder.
	_ladung(a, 1, 2, 30)
	assert_object(_frachtberg(_lesen(a), 1, A)).is_not_null()
	assert_int(a.lese_fehler.wert).is_equal(0)


# AC-28: Bezugsklasse K gegen H bei 300 TEU wartend; die Schwelle steigt, der Frachtberg verschwindet.
func test_ac28_bezugsklasse_wechselt_schwelle_steigt_und_frachtberg_verschwindet() -> void:
	var a: Aufbau = _bauen()
	_ladung(a, 1, 2, 300)
	assert_int(a.quellen.bezugskapazitaet(A)).is_equal(120)
	assert_object(_frachtberg(_lesen(a), 1, A)).is_not_null()
	# Die Mehrheit der Schiffe von A wechselt auf H (2 von 3).
	for s: Schiff in a.schiffe.zustand().schiffe():
		if s.linie == A and s.quelle <= 1002:
			s.klasse = KLASSE_H
	assert_int(a.quellen.bezugskapazitaet(A)).is_equal(300)
	assert_int(BrennpunkteFormeln.frachtberg_teu(a.quellen.bezugskapazitaet(A), a.regeln.frachtberg_pm,
			Fehlerzaehler.new())).is_equal(SCHWELLE_H)
	assert_object(_frachtberg(_lesen(a), 1, A)).is_null()
	# Ohne abgebaute Ladung: dieselben 300 TEU warten noch.
	assert_int(a.quellen.wartend(1, 2)).is_equal(300)
	assert_int(a.fracht.zustand().wartende().size()).is_equal(1)
	# Beim Rückwechsel erscheint er wieder.
	_klasse_wechseln(a, A, KLASSE_K)
	assert_int(a.quellen.bezugskapazitaet(A)).is_equal(120)
	assert_object(_frachtberg(_lesen(a), 1, A)).is_not_null()
	# Nur die Schiffe wechselten, kein Fachsystem hat sich um den Wechsel gekümmert.
	assert_int(a.kern.fehler_wert()).is_equal(0)
	assert_int(a.lese_fehler.wert).is_equal(0)


# AC-28, Gleichstand: bei gleicher Schiffszahl gilt die langsamere Klasse (K, Geschwindigkeit 1200).
func test_ac28_gleichstand_der_klassen_waehlt_die_langsamere() -> void:
	var a: Aufbau = _bauen()
	_ladung(a, 1, 2, 300)
	_schiff(a, 1004, A, KLASSE_H)
	# A trägt nun 3 K und 1 H, mit weiterem H: 2 gegen 2.
	for s: Schiff in a.schiffe.zustand().schiffe():
		if s.linie == A and s.quelle == 1003:
			s.klasse = KLASSE_H
	assert_int(a.quellen.bezugskapazitaet(A)).is_equal(120)
	assert_object(_frachtberg(_lesen(a), 1, A)).is_not_null()


# AC-29: FB(2, B); B wird aufgelöst: B trägt keinen Brennpunkt mehr, die Ladung zählt nach dem neuen Wegplan.
func test_ac29_aufgeloeste_linie_traegt_keinen_brennpunkt_und_ladung_hat_keinen_weg() -> void:
	var a: Aufbau = _bauen()
	# 250 TEU von Hafen 2 nach 3: nur B fährt diese Strecke. FB(2, B) liegt über 180.
	_ladung(a, 2, 3, 250)
	assert_int(a.quellen.erste_linie(SPIELER, 2, 3)).is_equal(B)
	assert_object(_frachtberg(_lesen(a), 2, B)).is_not_null()

	var k: Kommando = Kommando.new()
	k.art = &"linie_aufloesen"
	k.besitzer = SPIELER
	k.nutzdaten = {"linie": B}
	k.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	var e: PruefErgebnis = a.kern.kommando_dienst().kommando_senden(k)
	a.sz.speicher.ausliefern()
	assert_bool(e.angenommen).is_true()
	for i: int in 3:
		a.kern.bild()
		a.sz.uhr.vorwaerts(1)
		a.kern.zeit_pruefen()
	a.kern.bild()
	a.fracht.abschluss_nach_aufruf()

	assert_array(a.quellen.linien_von(SPIELER)).is_equal([A])
	var liste: BrennpunktListe = _lesen(a)
	for b: Brennpunkt in liste.eintraege:
		assert_int(b.linie).is_not_equal(B)
	assert_object(_frachtberg(liste, 2, B)).is_null()
	# Neuer Wegplan: Hafen 2 nach 3 hat keinen Weg, die Ladung zählt zu keiner Linie.
	assert_int(a.quellen.erste_linie(SPIELER, 2, 3)).is_equal(0)
	assert_int(a.quellen.wartend(2, 3)).is_equal(250)
	var teu: Array[int] = [a.quellen.wartend(2, 3)]
	var erste: Array[int] = [a.quellen.erste_linie(SPIELER, 2, 3)]
	assert_int(BrennpunkteFormeln.wartend_hl(A, teu, erste)).is_equal(0)
	assert_int(BrennpunkteFormeln.wartend_hl(B, teu, erste)).is_equal(0)
	assert_int(a.lese_fehler.wert).is_equal(0)
