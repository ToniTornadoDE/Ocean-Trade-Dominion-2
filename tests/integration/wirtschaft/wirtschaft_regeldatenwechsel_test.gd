## Prüft den Spielstand von Regeldaten-Version 1, geladen mit Version 2 am echten Kern (Wirtschaft
## Story 023, GDD AC-33 und Edge Case "neue Regeldaten-Version", ADR-0002 §8, ADR-0004 §9). Der Stand
## stammt aus `W1`/`WA0` (K: `kaufpreis` 7 200 000, 800 000 je Tag), der Kern lädt mit `W2` (K:
## 6 000 000 und 864 000) und Regeldaten der Version 2. Wirtschaft liest die Werte beim Stichtag frisch.
extends GdUnitTestSuite

const WeltdatenW2: GDScript = preload("res://tests/fixtures/wirtschaft/weltdaten_w2.gd")
const SPIELER: int = KommandoDienst.BESITZER_SPIELER
const T_STAND: int = 10_800
const T_STICHTAG: int = 21_600
const SCHULD: int = 3_600_000
const KAUF_K: int = 7_200_000
## Phase von `stichtag`: ADR-0005 §5 und die ausgelieferten Regeldaten sagen 50. `regeldaten_r2.json` trägt
## sie nicht; der Test setzt sie selbst in die Regeldaten der Version 2 (siehe `_laden`).
const PHASE_STICHTAG: int = 50
const ART_KAUF: int = 1

var _sz: SzFabrik.SzAufbau
var _kern: Kern
var _alt: Wirtschaft
var _neu: Wirtschaft


func _flotte() -> SrLesesichtDouble:
	var flotte: SrLesesichtDouble = SrLesesichtDouble.new()
	flotte.flotte_setzen(SPIELER, 1, 1)
	return flotte


func _wirtschaft(welt: RefCounted) -> Wirtschaft:
	var besitzer: Array[int] = [SPIELER]
	var w: Wirtschaft = Wirtschaft.new(KernEinstellungen.new(), RegeldatenWa0.regeldaten(), welt,
			_flotte(), besitzer)
	w.fehler_port_setzen(FehlerPort.new())
	return w


# Der Stand bei +10 800: 1 K, `schuld` 3 600 000 und eine gebuchte `kauf`-Zeile über 7 200 000.
# [param kauf_art] `ART_KAUF` bucht ohne Kaufmarke; `Wirtschaft.KAUF_ART_SCHIFF` legt eine Marke bei +0 an,
# der Periodenbeginn, sodass K weiter volle 21 600 Schiffssekunden zählt. [param menge] TEU gehen als
# Erlöse der Periode 1 -> 2 (7 000 je TEU) in den Stand.
func _alten_stand_bauen(kauf_art: int, menge: int) -> void:
	_alt = _wirtschaft(WeltdatenW1.new())
	var zeit: WirtschaftSzenario.ZeitRegister = WirtschaftSzenario.ZeitRegister.new()
	zeit.sekunde = 0
	_alt.startzustand_anlegen(Gruendung.new(), zeit)
	var k: Konto = _alt.konto(SPIELER)
	assert_bool(WirtschaftSeams.new(true).schuld_setzen(k, SCHULD)).is_true()
	assert_bool(_alt.kauf_buchen(SPIELER, KAUF_K, kauf_art, 1)).is_true()
	if menge > 0:
		assert_int(_alt.fracht_abgeliefert(SPIELER, 1, 2, menge)).is_equal(menge * 7_000)
	assert_int(k.stichtag_s).is_equal(T_STICHTAG)


func _schreiber(w: Wirtschaft) -> AbschnittSchreiber:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	s.schluessel = Wirtschaft.SCHLUESSEL
	s.version = w.version()
	w.abschnitt_schreiben(s)
	return s


func _ereignis(art: StringName, zeit_s: int, quelle: int) -> Ereignis:
	var e: Ereignis = Ereignis.new()
	e.art = art
	e.zeit = zeit_s
	e.quelle = quelle
	return e


# Kern mit Regeldaten der Version 2, Wirtschaft mit `W2` und der Stand aus Version 1, geladen bei +10 800.
# Der Stand kommt als [LadeStand] aus dem Test. Das Lesen und Dekodieren des Platzes aus dem Fake-Speicher
# läuft hier nicht (der Platz ist nur ein Platzhalter); den Abschnitt-Rundlauf deckt der Abschnitt-Test
# zu Story 019 ab.
func _laden(kauf_art: int = ART_KAUF, menge: int = 0) -> void:
	_alten_stand_bauen(kauf_art, menge)
	_sz = SzFabrik.sz_bauen(SzFabrik.REGELDATEN_R2)
	var phasen: Dictionary = _sz.regeln.ereignisphasen().duplicate()
	phasen[Wirtschaft.EREIGNIS_STICHTAG] = PHASE_STICHTAG
	# Nötig, nicht doppelt: die Datei R2 kennt `stichtag` nicht, der Kern braucht die Phase beim Laden.
	_sz.regeln = Regeldaten.new(_sz.regeln.version(), _sz.regeln.welt, phasen)
	_sz.uhr.setzen(T_STAND)
	_kern = Kern.new(_sz.uhr, _sz.scheibe, _sz.speicher, _sz.regeln, null, KernEinstellungen.new())
	var klasse_b: Dictionary = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)
	_kern.rueckstand_max_setzen(klasse_b[&"live_rueckstand_max_s"] as int)
	_kern.nachhol_sicherung_setzen(klasse_b[&"nachhol_sicherung_s"] as int)
	_kern.ereignisse_je_sekunde_setzen(7000)
	var roh: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary
	assert_bool(_kern.klasse_b_uebernehmen(roh["klasse_b"] as Dictionary)).is_true()
	_neu = _wirtschaft(WeltdatenW2.new())
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle({&"wirtschaft": _neu}):
		_kern.modul_registrieren(system)
	assert_str(_kern.startfehler()).is_empty()
	assert_bool(_kern.starten()).is_true()
	var stand: LadeStand = LadeStand.new()
	for modul: Fachsystem in _kern.module_in_ordnung():
		var s: AbschnittSchreiber = _schreiber(_alt) if modul == _neu else AbschnittSchreiber.new()
		if modul != _neu:
			s.schluessel = modul.schluessel()
			s.version = modul.version()
			modul.abschnitt_schreiben(s)
		stand.abschnitte[String(modul.schluessel())] = LadeStand.Abschnitt.new(s.version, s.werte())
	stand.kopf.spielzeit_s = T_STAND
	stand.kopf.regeldaten_version = 1
	stand.kopf.journal_basis = 1
	var schlange: EreignisWarteschlange = EreignisWarteschlange.new()
	for e: Ereignis in _alt.geplante_ereignisse():
		assert_bool(schlange.planen(e, PHASE_STICHTAG, Fehlerzaehler.new())).is_true()
	stand.schlange = schlange
	# Ohne gespeicherten Platz meldet der Fake-Speicher beim Laden L2; der Inhalt des Platzes zählt nicht,
	# den Stand liefert der Rückruf unten.
	_sz.speicher.platz_schreiben({"x": [1]}, PlatzKopf.new())
	assert_bool(_kern.laden_starten(func() -> LadeStand: return stand)).is_true()
	assert_str(String(_kern.lade_grund())).is_empty()
	_kern.zeit_pruefen()
	assert_str(String(_kern.zustand())).is_equal("live")


func _zeile(k: Konto, art: int) -> HauptbuchZeile:
	var gefunden: HauptbuchZeile = null
	for z: HauptbuchZeile in k.hauptbuch:
		if z.art == art:
			assert_object(gefunden).override_failure_message("Art %d doppelt" % art).is_null()
			gefunden = z
	return gefunden


func _kredit(betrag: int) -> Kommando:
	var kommando: Kommando = Kommando.new()
	kommando.art = Wirtschaft.KOMMANDO_KREDIT_AUFNEHMEN
	kommando.besitzer = SPIELER
	kommando.nutzdaten = {Wirtschaft.NUTZ_BETRAG: betrag}
	return kommando


# Ausgangslage: die neue Version ist geladen, der Abschnitt kam unverändert an, der Kern hat die Phasen
# der neuen Version angewendet.
func test_laden_uebernimmt_den_abschnitt_unveraendert_und_rechnet_nichts_neu() -> void:
	_laden()
	assert_int(_kern.spielzeit_s()).is_equal(T_STAND)
	assert_array(_schreiber(_neu).werte()).is_equal(_schreiber(_alt).werte())
	var k: Konto = _neu.konto(SPIELER)
	assert_int(k.schuld).is_equal(SCHULD)
	assert_int(k.kasse).is_equal(10_000_000 - KAUF_K)
	assert_int(k.hauptbuch.size()).is_equal(1)
	assert_int(_zeile(k, HauptbuchZeile.Art.KAUF).betrag).is_equal(KAUF_K)
	assert_int(k.stichtag_s).is_equal(T_STICHTAG)
	assert_int(_kern.fehler_wert()).is_equal(0)
	assert_int(_neu.fehlerzaehler()).is_equal(0)
	assert_array(Array(_kern.warteschlange().phasen())).is_equal([PHASE_STICHTAG])


# AC-33: der Rahmen folgt sofort dem neuen `kaufpreis`: rund_div(6 000 000 · 500, 1000) = 3 000 000,
# nicht 3 600 000 wie vor dem Wechsel.
func test_ac33_rahmen_folgt_sofort_dem_neuen_kaufpreis() -> void:
	_laden()
	assert_int(_alt.lesesicht_aufbauen(SPIELER).rahmen).is_equal(3_600_000)
	assert_int(_neu.lesesicht_aufbauen(SPIELER).rahmen).is_equal(3_000_000)


# AC-33: `kredit_aufnehmen(1)` über den Kern wird abgelehnt, ohne Zwangstilgung und ohne Änderung des Standes.
func test_ac33_kredit_aufnehmen_1_lautet_rahmen_ueberschritten_ohne_zwangstilgung() -> void:
	_laden()
	var p_vorher: Array = _schreiber(_neu).werte().duplicate(true)
	var ergebnis: PruefErgebnis = _kern.kommando_dienst().kommando_senden(_kredit(1))
	assert_bool(ergebnis.angenommen).is_false()
	assert_str(String(ergebnis.grund)).is_equal("rahmen_ueberschritten")
	assert_array(_schreiber(_neu).werte()).is_equal(p_vorher)
	assert_int(_neu.konto(SPIELER).schuld).is_equal(SCHULD)
	# Der neue Rahmen liegt unter der Schuld: die Ablehnung kommt vom Rahmen, nicht von einem anderen Grund.
	assert_int(_neu.lesesicht_aufbauen(SPIELER).rahmen).is_less(_neu.konto(SPIELER).schuld)


# AC-33: der Stichtag +21 600 rechnet die ganze Periode mit den neuen Betriebskosten; die `kauf`-Zeile
# bleibt; Zinsen und Tilgung entfallen ohne Erlöse; `schuld` bleibt.
func test_ac33_stichtag_rechnet_betrieb_mit_neuen_werten_und_laesst_kauf_und_schuld_stehen() -> void:
	_laden()
	assert_bool(_kern.kommando_dienst().kommando_senden(_kredit(1)).angenommen).is_false()
	_sz.uhr.setzen(T_STICHTAG)
	_kern.zeit_pruefen()
	assert_bool(_kern.auf_zielzeit_vorruecken()).is_true()
	assert_int(_kern.spielzeit_s()).is_equal(T_STICHTAG)
	var k: Konto = _neu.konto(SPIELER)
	# rund_div(21 600 · 864 000, 86 400) = 216 000; mit den alten Werten wären es 200 000.
	var betrieb: HauptbuchZeile = _zeile(k, HauptbuchZeile.Art.BETRIEB)
	assert_object(betrieb).is_not_null()
	assert_int(betrieb.betrag).is_equal(216_000)
	assert_int(_zeile(k, HauptbuchZeile.Art.KAUF).betrag).is_equal(KAUF_K)
	assert_object(_zeile(k, HauptbuchZeile.Art.ZINS)).is_null()
	assert_object(_zeile(k, HauptbuchZeile.Art.TILGUNG)).is_null()
	assert_int(k.schuld).is_equal(SCHULD)
	assert_int(k.kasse).is_equal(10_000_000 - KAUF_K - 216_000)
	assert_int(k.periode.beginn_s).is_equal(T_STICHTAG)
	assert_int(k.stichtag_s).is_equal(T_STICHTAG + 43_200)
	assert_int(_kern.fehler_wert()).is_equal(0)
	assert_int(_neu.fehlerzaehler()).is_equal(0)
	# Der Rahmen liegt weiter unter der Schuld, der Kredit bleibt abgelehnt.
	var wieder: PruefErgebnis = _kern.kommando_dienst().kommando_senden(_kredit(1))
	assert_bool(wieder.angenommen).is_false()
	assert_str(String(wieder.grund)).is_equal("rahmen_ueberschritten")


# Zinsen und automatische Tilgung laufen mit dem Rahmen unter der Schuld normal weiter (Story-Notiz,
# GDD Edge Case): 152 TEU Erlös (1 064 000) in der Periode. Betrieb 216 000, Saldo 848 000, Zinsen
# min(1 % von 3 600 000 = 36 000, Deckel 15 % von 1 064 000 = 159 600) = 36 000, Tilgung 30 % von
# 848 000 = 254 400, `schuld` 3 345 600, `kasse` 2 800 000 + 848 000 - 36 000 - 254 400 = 3 357 600.
func test_zinsen_und_tilgung_laufen_mit_dem_rahmen_unter_der_schuld_normal_weiter() -> void:
	_laden(ART_KAUF, 152)
	assert_int(_neu.lesesicht_aufbauen(SPIELER).rahmen).is_less(SCHULD)
	assert_int(_neu.konto(SPIELER).periode.erloese).is_equal(1_064_000)
	_sz.uhr.setzen(T_STICHTAG)
	_kern.zeit_pruefen()
	assert_bool(_kern.auf_zielzeit_vorruecken()).is_true()
	var k: Konto = _neu.konto(SPIELER)
	assert_int(_zeile(k, HauptbuchZeile.Art.ERLOES).betrag).is_equal(1_064_000)
	assert_int(_zeile(k, HauptbuchZeile.Art.BETRIEB).betrag).is_equal(216_000)
	assert_int(_zeile(k, HauptbuchZeile.Art.ZINS).betrag).is_equal(36_000)
	assert_int(_zeile(k, HauptbuchZeile.Art.TILGUNG).betrag).is_equal(254_400)
	assert_int(_zeile(k, HauptbuchZeile.Art.KAUF).betrag).is_equal(KAUF_K)
	assert_int(k.schuld).is_equal(3_345_600)
	assert_int(k.kasse).is_equal(3_357_600)
	assert_int(_kern.fehler_wert()).is_equal(0)


# Die Kaufzeile als echter Schiffskauf: die Kaufmarke bleibt beim Laden stehen, die Invariante
# "Kaufmarken gegen Flotte" meldet nichts, und der Betrieb ist derselbe (die Marke liegt auf `t_s`).
func test_schiffskauf_mit_kaufmarke_bleibt_beim_laden_stehen_und_ohne_verstoss() -> void:
	_laden(Wirtschaft.KAUF_ART_SCHIFF)
	var k: Konto = _neu.konto(SPIELER)
	assert_int(k.kaufmarken.size()).is_equal(1)
	assert_str(String(k.kaufmarken[0].klasse)).is_equal("1")
	assert_int(k.kaufmarken[0].kaufsekunde).is_equal(0)
	var zeit: WirtschaftSzenario.ZeitRegister = WirtschaftSzenario.ZeitRegister.new()
	zeit.sekunde = T_STAND
	assert_array(_neu.kaufmarken_verstoesse(zeit)).is_empty()
	assert_array(_schreiber(_neu).werte()).is_equal(_schreiber(_alt).werte())
	_sz.uhr.setzen(T_STICHTAG)
	_kern.zeit_pruefen()
	assert_bool(_kern.auf_zielzeit_vorruecken()).is_true()
	assert_int(_zeile(k, HauptbuchZeile.Art.BETRIEB).betrag).is_equal(216_000)
	assert_int(_zeile(k, HauptbuchZeile.Art.KAUF).betrag).is_equal(KAUF_K)
	assert_int(k.kaufmarken.size()).is_equal(0)
	assert_int(k.schuld).is_equal(SCHULD)
