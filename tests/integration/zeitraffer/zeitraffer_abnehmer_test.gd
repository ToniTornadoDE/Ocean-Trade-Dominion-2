## Zeitraffer Story 005: Abnehmer am echten Ereignisstrom des Kerns (SZ, Fake-Uhr, Fake-Scheibe, Fake-Wanduhr),
## Rechengrenze und Prüfsumme (AC-6), Tipp vor und bei Live (AC-12). GDD `zeitraffer-rueckkehr-logbuch.md`,
## Regeln 3, 4 und 7; TR-zeitraffer-002, TR-zeitraffer-006.
##
## Reihenfolge je Bild wie im Host, um ein Bild versetzt: Snapshot lesen, Abnehmer (Zustand, Lauf-Uhr, Grenze,
## Entnahme), dann [method Kern.bild]. Je Scheibe läuft höchstens ein Ereignis (Budget = JE_AUFRUF_US).
extends GdUnitTestSuite

const PFAD_REGELN: String = "res://assets/data/darstellung/zeitraffer_regeln.json"
## `besuch_pause_s` aus `tests/fixtures/simulationskern/kern_regeln.json`.
const BESUCH_PAUSE_S: int = 300
## Fake-Scheibe: jede Zeitmessung rückt 100 µs vor; mit gleichem Budget endet jede Scheibe nach einem Schritt.
const JE_AUFRUF_US: int = 100
const ART_ZUG: StringName = &"test_zug"
const ID_ZUG: int = 7
## Abwesenheit hinter dem letzten SZ-Termin (86 500 s); F1 gibt `lauf_ms` = 5 000.
const ABWESENHEIT_S: int = 90000
## Wanduhrzeit je Bild in ms (60 fps).
const BILD_MS: int = 16
## Obergrenze der Bilder je Lauf; ein Hängen (Warten für immer) bricht hier ab.
const BILDER_MAX: int = 3000


## Strom-Double für den Rest-Puffer: liefert eine feste Folge und zählt die Aufrufe.
class FesterStrom extends EreignisstromPort:
	var vorrat: PackedInt64Array = PackedInt64Array()
	var gemeldet: Array[int] = []
	var angemeldet_mit: Array[int] = []
	var abmeldungen: int = 0
	var max_n_gesehen: Array[int] = []

	func abonnieren(zeitraffer_us: int) -> bool:
		angemeldet_mit.append(zeitraffer_us)
		return true

	func t_lauf_melden(t_lauf: int) -> void:
		gemeldet.append(t_lauf)

	func entnehmen(max_n: int) -> PackedInt64Array:
		max_n_gesehen.append(max_n)
		var n: int = mini(max_n * 6, vorrat.size())
		var teil: PackedInt64Array = vorrat.slice(0, n)
		vorrat = vorrat.slice(n)
		return teil

	func abmelden() -> void:
		abmeldungen += 1
		vorrat.clear()


var _sz: SzFabrik.SzAufbau
var _kern: Kern
var _lesesicht: LesesichtPort
var _regeln: ZeitrafferRegeln
var _zustand: ZeitrafferZustand
var _lauf_uhr: LaufUhr
var _abnehmer: ZeitrafferAbnehmer
# Fake-Wanduhr in ms und Spielzeit des letzten Snapshots (Quelle `t_fertig` der Lauf-Uhr).
var _ms: Array[int] = [0]
var _letzt_s: Array[int] = [0]


func before_test() -> void:
	_ms = [0]
	_letzt_s = [0]
	_regeln = ZeitrafferRegeln.aus_text(FileAccess.get_file_as_string(PFAD_REGELN), BESUCH_PAUSE_S)
	assert_object(_regeln).is_not_null()


# Baut SZ mit echtem Kern, Strom-Tabelle und den fünf Terminen; versteckt den Tab und öffnet nach ABWESENHEIT_S.
func _kern_oeffnen() -> void:
	_sz = SzFabrik.sz_bauen()
	_kern = Kern.new(_sz.uhr, _sz.scheibe, _sz.speicher, _sz.regeln, null, KernEinstellungen.new())
	_kern.nachweis_anmelden(TestNachweis.new())
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary
	var b: Dictionary = (daten["klasse_b"] as Dictionary).duplicate()
	b["puffer_max"] = "65536"
	b["ereignisse_pro_tag"] = "86400"
	assert_bool(_kern.klasse_b_uebernehmen(b)).is_true()
	_kern.ereignis_tabellen_setzen({ART_ZUG: ID_ZUG}, {})
	var a: Dictionary = daten["klasse_a"] as Dictionary
	_kern.kontroll_grenzen_setzen(Ganzzahl.lesen(a["zwischenstand_max"]).wert,
			Ganzzahl.lesen(a["kontroll_versuche_max"]).wert)
	var vorgaben: Dictionary = {_sz.termine.schluessel(): _sz.termine}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		_kern.modul_registrieren(system)
	assert_bool(_kern.starten()).is_true()
	_kern.stand_uebernehmen(_sz.uhr.jetzt_s())
	_kern.zeit_pruefen()
	var phase: int = _sz.phasen[ART_ZUG] as int
	for ereignis: Ereignis in _sz.termine.geplante_ereignisse():
		assert_bool(_kern.warteschlange().planen(ereignis, phase, Fehlerzaehler.new())).is_true()
	_sz.scheibe.zuwachs_setzen(JE_AUFRUF_US, 0)
	_sz.scheibe.budget_setzen(JE_AUFRUF_US)
	_kern.sichtbarkeit_setzen(false)
	_sz.uhr.vorwaerts(ABWESENHEIT_S)
	_kern.sichtbarkeit_setzen(true)
	assert_int(_kern.kern_status().oeffnen_seit).is_equal(_sz.uhr.jetzt_s())
	_lesesicht = _kern.lesesicht_port()


func _abnehmer_bauen() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	_zustand = ZeitrafferZustand.new(_lesesicht, _sz.uhr, _regeln)
	_lauf_uhr = LaufUhr.new(_regeln, fehler, func() -> int: return _ms[0], func() -> int: return _letzt_s[0])
	_abnehmer = ZeitrafferAbnehmer.new(_kern.ereignisstrom(), _zustand, _lauf_uhr, _regeln, fehler)


func _strom() -> Ereignisstrom:
	return _kern.ereignisstrom() as Ereignisstrom


# Ein Bild: Snapshot, Abnehmer, Kern. Gibt die an den Streifen gegebenen Einträge zurück.
func _bild() -> PackedInt64Array:
	var snapshot: Snapshot = _lesesicht.snapshot()
	_letzt_s[0] = snapshot.spielzeit_s
	_ms[0] += BILD_MS
	var neu: PackedInt64Array = _abnehmer.bild(snapshot)
	_kern.bild()
	return neu


func _pruefsumme() -> String:
	return Pruefsumme.ueber_abschnitte(_kern.abschnitte_schreiben()).als_text()


# Lauf ohne Abnehmer: Spielzeit nach jedem Kern-Bild (Scheibenenden) und Prüfsumme am Ende.
func _referenz() -> Dictionary:
	_kern_oeffnen()
	var enden: Array[int] = []
	var bilder: int = 0
	while String(_kern.zustand()) != String(KernZustand.LIVE) and bilder < BILDER_MAX:
		_kern.bild()
		enden.append(_kern.spielzeit_s())
		bilder += 1
	assert_str(String(_kern.zustand())).is_equal(String(KernZustand.LIVE))
	return {&"enden": enden, &"summe": _pruefsumme(), &"ziel": _kern.spielzeit_s()}


func _zeiten(eintraege: PackedInt64Array) -> Array[int]:
	var zeiten: Array[int] = []
	for i: int in range(0, eintraege.size(), 6):
		zeiten.append(eintraege[i])
	return zeiten


# AC-6: In jedem Bild liegt die Spielzeit höchstens eine Scheibe über dem gemeldeten t_lauf; Prüfsumme wie ohne Abnehmer.
func test_ac6_lauf_mit_abnehmer_haelt_die_grenze_und_gleicht_die_pruefsumme() -> void:
	# Arrange
	var referenz: Dictionary = _referenz()
	var enden: Array[int] = referenz[&"enden"]
	var ziel: int = referenz[&"ziel"]
	_kern_oeffnen()
	_abnehmer_bauen()
	# Act
	var gezeigt: PackedInt64Array = PackedInt64Array()
	var gemeldete_bilder: int = 0
	var warten_gesehen: bool = false
	var geblockt: int = 0
	var bilder: int = 0
	while (String(_kern.zustand()) != String(KernZustand.LIVE) or _lauf_uhr.t_lauf() < ziel) and bilder < BILDER_MAX:
		var vor: int = _kern.spielzeit_s()
		var neu: PackedInt64Array = _bild()
		bilder += 1
		for t: int in _zeiten(neu):
			assert_int(t).is_less_equal(_lauf_uhr.t_lauf())
		gezeigt.append_array(neu)
		warten_gesehen = warten_gesehen or _lauf_uhr.wartet()
		if not _abnehmer.angemeldet():
			continue
		gemeldete_bilder += 1
		var t_gemeldet: int = _strom().t_lauf()
		assert_int(t_gemeldet).is_equal(_lauf_uhr.t_ungekappt())
		# höchstens eine Scheibe über t_lauf: nächstes Scheibenende der Referenz ab t_lauf
		var obergrenze: int = ziel
		for ende: int in enden:
			if ende >= t_gemeldet:
				obergrenze = ende
				break
		assert_int(_kern.spielzeit_s()).is_less_equal(maxi(obergrenze, vor))
		if _kern.spielzeit_s() == vor and vor >= t_gemeldet and String(_kern.zustand()) != String(KernZustand.LIVE):
			geblockt += 1
	# Assert
	assert_int(bilder).is_less(BILDER_MAX)
	assert_int(gemeldete_bilder).is_greater(0)
	assert_bool(warten_gesehen).is_true()
	# Die Grenze hat das Rechnen tatsächlich angehalten (ohne Abnehmer liefe je Bild eine Scheibe).
	assert_int(geblockt).is_greater(0)
	assert_int(_zustand.zustand()).is_equal(ZeitrafferZustand.Zustand.LAUF)
	assert_int(_strom().zeitraffer_us()).is_equal(_regeln.zeitraffer_us(ABWESENHEIT_S, false, Fehlerzaehler.new()))
	assert_array(_zeiten(gezeigt)).is_equal([10, 20, 30, 3700, 86500])
	assert_int(_kern.spielzeit_s()).is_equal(ziel)
	assert_str(_pruefsumme()).is_equal(referenz[&"summe"] as String)


# AC-12, Teil 1: Tipp vor Live meldet ab, leert beide Puffer und führt nach Aufholen mit beiden Weltzeiten.
func test_ac12_tipp_vor_live_meldet_ab_leert_den_puffer_und_holt_auf() -> void:
	# Arrange: Lauf, bis ein Eintrag im Puffer des Kerns oder im Rest-Puffer liegt.
	_kern_oeffnen()
	_abnehmer_bauen()
	var bilder: int = 0
	while bilder < BILDER_MAX:
		_bild()
		bilder += 1
		if _abnehmer.angemeldet() and (_strom().eintraege() > 0 or _abnehmer.rest_eintraege() > 0):
			break
	assert_int(_zustand.zustand()).is_not_equal(ZeitrafferZustand.Zustand.RUHE)
	assert_bool(_strom().eintraege() > 0 or _abnehmer.rest_eintraege() > 0).is_true()
	assert_str(String(_kern.zustand())).is_not_equal(String(KernZustand.LIVE))
	# Act
	assert_bool(_abnehmer.tipp()).is_true()
	# Assert
	assert_bool(_abnehmer.angemeldet()).is_false()
	assert_bool(_strom().abonniert()).is_false()
	assert_int(_strom().eintraege()).is_equal(0)
	assert_int(_abnehmer.rest_eintraege()).is_equal(0)
	assert_int(_zustand.zustand()).is_equal(ZeitrafferZustand.Zustand.AUFHOLEN)
	assert_int(_abnehmer.pille_gerechnet_s()).is_equal(_letzt_s[0])
	assert_int(_abnehmer.pille_zielzeit_s()).is_equal(_sz.uhr.jetzt_s())
	assert_int(_abnehmer.pille_zielzeit_s()).is_equal(_kern.zielzeit_s())
	assert_int(_abnehmer.pille_gerechnet_s()).is_less(_abnehmer.pille_zielzeit_s())


# AC-12, Teil 1 (Fortsetzung): Ohne Grenze rechnet der Kern bis Live; dann folgt Einsetzen.
func test_ac12_nach_dem_tipp_folgt_bei_live_einsetzen() -> void:
	# Arrange
	_kern_oeffnen()
	_abnehmer_bauen()
	_bild()
	_bild()
	assert_bool(_abnehmer.tipp()).is_true()
	assert_int(_zustand.zustand()).is_equal(ZeitrafferZustand.Zustand.AUFHOLEN)
	# Act
	var bilder: int = 0
	var gerechnet: Array[int] = []
	while _zustand.zustand() == ZeitrafferZustand.Zustand.AUFHOLEN and bilder < BILDER_MAX:
		assert_int(_bild().size()).is_equal(0)
		gerechnet.append(_abnehmer.pille_gerechnet_s())
		bilder += 1
	# Assert
	assert_int(_zustand.zustand()).is_equal(ZeitrafferZustand.Zustand.EINSETZEN)
	assert_str(String(_kern.zustand())).is_equal(String(KernZustand.LIVE))
	assert_bool(_strom().abonniert()).is_false()
	# Die gerechnete Zeit der Pille wächst bis zur Zielzeit.
	assert_int(gerechnet.back() as int).is_equal(_abnehmer.pille_zielzeit_s())
	for i: int in range(1, gerechnet.size()):
		assert_int(gerechnet[i]).is_greater_equal(gerechnet[i - 1])


# AC-12, Teil 2: Tipp bei Kern in Live führt direkt nach Einsetzen.
func test_ac12_tipp_bei_live_fuehrt_direkt_nach_einsetzen() -> void:
	# Arrange: Lauf, bis der Kern Live meldet (die letzte Scheibe reicht bis zur Zielzeit).
	_kern_oeffnen()
	_abnehmer_bauen()
	var bilder: int = 0
	while String(_kern.zustand()) != String(KernZustand.LIVE) and bilder < BILDER_MAX:
		_bild()
		bilder += 1
	assert_str(String(_kern.zustand())).is_equal(String(KernZustand.LIVE))
	assert_bool(_zustand.zustand() == ZeitrafferZustand.Zustand.LAUF
			or _zustand.zustand() == ZeitrafferZustand.Zustand.WARTEN).is_true()
	assert_bool(_abnehmer.angemeldet()).is_true()
	# Act
	assert_bool(_abnehmer.tipp()).is_true()
	# Assert
	assert_int(_zustand.zustand()).is_equal(ZeitrafferZustand.Zustand.EINSETZEN)
	assert_bool(_abnehmer.angemeldet()).is_false()
	assert_bool(_strom().abonniert()).is_false()
	assert_int(_abnehmer.rest_eintraege()).is_equal(0)


# Regel 3 und 6: Anmeldung nach F6, Entnahme mit strom_max_n, Einträge hinter t_lauf warten im Rest-Puffer.
func test_eintraege_hinter_t_lauf_warten_im_rest_puffer() -> void:
	# Arrange: Kern nur für Status und Öffnen; Strom ist ein Double.
	_kern_oeffnen()
	var strom: FesterStrom = FesterStrom.new()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	_zustand = ZeitrafferZustand.new(_lesesicht, _sz.uhr, _regeln)
	_lauf_uhr = LaufUhr.new(_regeln, fehler, func() -> int: return _ms[0], func() -> int: return _letzt_s[0])
	_abnehmer = ZeitrafferAbnehmer.new(strom, _zustand, _lauf_uhr, _regeln, fehler)
	var snapshot: Snapshot = _lesesicht.snapshot()
	_letzt_s[0] = ABWESENHEIT_S
	assert_int(_abnehmer.bild(snapshot).size()).is_equal(0)
	assert_int(_zustand.zustand()).is_equal(ZeitrafferZustand.Zustand.LAUF)
	assert_array(strom.angemeldet_mit).is_equal([_regeln.zeitraffer_us(ABWESENHEIT_S, false, Fehlerzaehler.new())])
	strom.vorrat = PackedInt64Array([100, ID_ZUG, 0, 1, 0, 0, 900000, ID_ZUG, 0, 0, 0, 0])
	# Act: ein Bild von 16 ms zeigt 288 Spielsekunden.
	_ms[0] += BILD_MS
	var neu: PackedInt64Array = _abnehmer.bild(_lesesicht.snapshot())
	# Assert
	assert_array(_zeiten(neu)).is_equal([100])
	assert_int(_abnehmer.rest_eintraege()).is_equal(1)
	assert_int(strom.max_n_gesehen.back() as int).is_equal(_regeln.strom_max_n)
	assert_int(strom.gemeldet.back() as int).is_equal(_lauf_uhr.t_ungekappt())
	# Tipp verwirft den Rest-Puffer und meldet genau einmal ab.
	_abnehmer.tipp()
	assert_int(_abnehmer.rest_eintraege()).is_equal(0)
	assert_int(strom.abmeldungen).is_equal(1)


# Implementation Notes: Nur Einträge mit Wert 3 = 1 werden Zeichen.
func test_nur_zeichen_behaelt_nur_besitzer_eins() -> void:
	# Arrange
	var eintraege: PackedInt64Array = PackedInt64Array([5, 1, 0, 0, 0, 0, 6, 2, 9, 1, 3, 4, 7, 3, 0, 2, 0, 0])
	# Act
	var zeichen: PackedInt64Array = ZeitrafferAbnehmer.nur_zeichen(eintraege)
	# Assert
	assert_array(zeichen).is_equal(PackedInt64Array([6, 2, 9, 1, 3, 4]))
