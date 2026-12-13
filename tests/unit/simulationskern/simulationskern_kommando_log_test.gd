## Prüft Kommando-Log, wirkungsfreie Prüfung und Annahme (Story 018, GDD Regeln 11 bis 14).
## AC-21, AC-57 und AC-79. Der Prüfsummenvergleich nach Befund K1 hängt an `testbau`; hier
## vergleicht der Test den Besitz-Abschnitt, die Warteschlange, das Log und E direkt.
extends GdUnitTestSuite

const T: int = 100
const ART_SETZE: StringName = &"t_setze"
const ART_LIES: StringName = &"t_lies"
const ART_ANLEGEN: StringName = &"t_anlegen"
const ART_KASSE: StringName = &"t_kasse"
const ART_FOLGE: StringName = &"t_folge"
const GRUND_KASSE: StringName = &"kasse_reicht_nicht"
const QUELLE_BEREICH1_LETZTE: int = 25165822

var _schlange: EreignisWarteschlange
var _zeit: Spielzeit
var _fehler: Fehlerzaehler
var _besitz: Besitz
var _log: KommandoLog
var _lauf: EreignisLauf
var _dienst: KommandoDienst
var _probe: Probe
var _ki: KiStub


## Leitet an den Dienst weiter; löst den Kreis KiStub, Dienst, Systeme auf.
class Weiche extends KommandoPort:
	var ziel: KommandoPort

	func kommando_pruefen(kommando: Kommando) -> PruefErgebnis:
		return ziel.kommando_pruefen(kommando)

	func kommando_senden(kommando: Kommando) -> PruefErgebnis:
		return ziel.kommando_senden(kommando)


## Testsystem mit Zustand: setze schreibt, lies liest und plant ein Folgeereignis.
class Probe extends TestSystemBasis:
	var lauf: EreignisLauf
	var gesehen: Array[int] = []
	var folge_zeiten: Array[int] = []
	var folge_bei_t_geplant: bool = true

	func kommandoarten() -> Array[StringName]:
		return [ART_SETZE, ART_LIES, ART_ANLEGEN, ART_KASSE]

	func ereignisarten() -> Array[StringName]:
		return [ART_FOLGE]

	func kommando_pruefen(kommando: Kommando) -> PruefErgebnis:
		var ergebnis: PruefErgebnis = PruefErgebnis.new()
		if kommando.art == ART_KASSE:
			ergebnis.grund = GRUND_KASSE
		else:
			ergebnis.angenommen = true
		return ergebnis

	func kommando_anwenden(kommando: Kommando) -> Wirkung:
		if kommando.art == ART_SETZE:
			zustandswert = int(kommando.nutzdaten.get("wert", 0))
		elif kommando.art == ART_LIES:
			gesehen.append(zustandswert)
			var gleich: Ereignis = Ereignis.new()
			gleich.zeit = kommando.zeitstempel
			gleich.art = ART_FOLGE
			folge_bei_t_geplant = lauf.ereignis_planen(gleich, 40)
			var spaeter: Ereignis = Ereignis.new()
			spaeter.zeit = kommando.zeitstempel + 1
			spaeter.art = ART_FOLGE
			lauf.ereignis_planen(spaeter, 40)
		return Wirkung.new()

	func ereignis_behandeln(ereignis: Ereignis) -> void:
		folge_zeiten.append(ereignis.zeit)


func before_test() -> void:
	_schlange = EreignisWarteschlange.new()
	_zeit = Spielzeit.new(T - 1)
	_fehler = Fehlerzaehler.new()
	_besitz = Besitz.new()
	_log = KommandoLog.new()
	var weiche: Weiche = Weiche.new()
	_probe = Probe.new(&"wirtschaft")
	_ki = KiStub.new(weiche)
	var systeme: Array[Fachsystem] = [_probe, _ki]
	_lauf = EreignisLauf.new(_schlange, _zeit, _fehler, systeme, 10)
	_probe.lauf = _lauf
	_dienst = KommandoDienst.new(systeme, _lauf, _zeit, _besitz, _log, _fehler)
	weiche.ziel = _dienst


func _kommando(art: StringName, besitzer: int = 1, nutzdaten: Dictionary = {}) -> Kommando:
	var kommando: Kommando = Kommando.new()
	kommando.art = art
	kommando.besitzer = besitzer
	kommando.nutzdaten = nutzdaten
	return kommando


func _zustand() -> Array:
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	_besitz.abschnitt_schreiben(schreiber)
	return [schreiber.werte().duplicate(true), _schlange.groesse(), _log.groesse(), _fehler.wert,
			_log.naechster_index()]


# --- AC-21 ---

func test_zweites_kommando_sieht_das_erste_und_folgeereignisse_liegen_ab_t_plus_1() -> void:
	# AC-21
	_zeit.uebernehmen(T)
	assert_int(_dienst.kommando_senden(_kommando(ART_SETZE, 1, {"wert": 7})).log_index).is_equal(0)
	assert_int(_dienst.kommando_senden(_kommando(ART_LIES)).log_index).is_equal(1)

	_lauf.bis(T)

	assert_array(_probe.gesehen).is_equal([7])
	assert_bool(_probe.folge_bei_t_geplant).is_false()
	assert_array(_probe.folge_zeiten).is_empty()
	_lauf.bis(T + 1)
	assert_array(_probe.folge_zeiten).is_equal([T + 1])


# --- AC-57 ---

func test_ki_kommando_liegt_vor_dem_spielerkommando_derselben_sekunde() -> void:
	# AC-57
	var zug: Ereignis = Ereignis.new()
	zug.zeit = T
	zug.art = KiStub.ART_ZUG
	assert_bool(_lauf.ereignis_planen(zug, 40)).is_true()

	_lauf.bis(T)
	var spieler: PruefErgebnis = _dienst.kommando_senden(_kommando(ART_SETZE))

	assert_int(spieler.log_index).is_equal(1)
	assert_int(_log.eintrag(0).besitzer).is_equal(KiStub.BESITZER)
	assert_int(_log.eintrag(0).zeitstempel).is_equal(T)
	assert_int(_log.eintrag(1).besitzer).is_equal(1)
	assert_int(_log.eintrag(0).eingriff_id).is_equal(0)


# --- AC-79 ---

func _bereich_1_erschoepfen() -> void:
	assert_bool(_besitz.zaehler_laden(2, Kennungen.BEREICH_ANDERE, Kennungen.LAUFNUMMER_MAX)).is_true()
	assert_int(_besitz.stammobjekt_vormerken(2, Kennungen.BEREICH_ANDERE)).is_equal(Kennungen.KEINE_QUELLE)


func test_ki_anlegen_im_erschoepften_bereich_wird_ohne_spur_abgelehnt() -> void:
	# AC-79
	_bereich_1_erschoepfen()
	var vorher: Array = _zustand()

	var ergebnis: PruefErgebnis = _dienst.kommando_senden(
			_kommando(ART_ANLEGEN, 2, {KommandoDienst.NUTZ_STAMM_NEU: 1}))

	assert_bool(ergebnis.angenommen).is_false()
	assert_str(String(ergebnis.grund)).is_equal("quelle_erschoepft")
	assert_int(ergebnis.log_index).is_equal(-1)
	assert_array(_zustand()).is_equal(vorher)
	assert_int(_fehler.wert).is_equal(0)


func test_grund_des_zielsystems_hat_vorrang_vor_quelle_erschoepft() -> void:
	# AC-79
	_bereich_1_erschoepfen()

	var ergebnis: PruefErgebnis = _dienst.kommando_senden(
			_kommando(ART_KASSE, 2, {KommandoDienst.NUTZ_STAMM_NEU: 1}))

	assert_str(String(ergebnis.grund)).is_equal(String(GRUND_KASSE))
	assert_int(_log.groesse()).is_equal(0)


func test_kommando_ohne_neues_stammobjekt_wird_im_erschoepften_bereich_angenommen() -> void:
	# AC-79
	_bereich_1_erschoepfen()

	var ergebnis: PruefErgebnis = _dienst.kommando_senden(_kommando(ART_SETZE, 2))

	assert_bool(ergebnis.angenommen).is_true()
	assert_int(_log.groesse()).is_equal(1)


func test_spielerkommando_aus_bereich_0_ist_nicht_betroffen_und_traegt_die_id_ein() -> void:
	# AC-79
	_bereich_1_erschoepfen()
	var erwartet: int = Kennungen.quelle_bilden(1, Kennungen.erste_laufnummer(1, Kennungen.BEREICH_SPIELER))
	var kommando: Kommando = _kommando(ART_ANLEGEN, 1, {KommandoDienst.NUTZ_STAMM_NEU: 1})

	var ergebnis: PruefErgebnis = _dienst.kommando_senden(kommando)

	assert_bool(ergebnis.angenommen).is_true()
	assert_array(_log.eintrag(0).nutzdaten[KommandoDienst.NUTZ_NEUE_QUELLEN]).is_equal([erwartet])
	assert_bool(kommando.nutzdaten.has(KommandoDienst.NUTZ_NEUE_QUELLEN)).is_false()
	assert_int(_besitz.naechste_laufnummer(1, Kennungen.BEREICH_SPIELER)).is_equal(1)


# --- Prüfung ohne Wirkung, Annahme, Zähler ---

func test_pruefen_aendert_nichts() -> void:
	var vorher: Array = _zustand()
	var kommando: Kommando = _kommando(ART_ANLEGEN, 1,
			{KommandoDienst.NUTZ_STAMM_NEU: 2, KommandoDienst.NUTZ_EINGRIFF: true})

	var ergebnis: PruefErgebnis = _dienst.kommando_pruefen(kommando)

	assert_bool(ergebnis.angenommen).is_true()
	assert_int(ergebnis.log_index).is_equal(-1)
	assert_int(ergebnis.eingriff_id).is_equal(0)
	assert_array(_zustand()).is_equal(vorher)


func test_abgelehntes_kommando_verbraucht_keinen_log_index() -> void:
	assert_bool(_dienst.kommando_senden(_kommando(ART_KASSE)).angenommen).is_false()
	assert_bool(_dienst.kommando_senden(_kommando(&"unbekannt")).angenommen).is_false()
	assert_bool(_dienst.kommando_senden(_kommando(ART_SETZE, 0)).angenommen).is_false()

	assert_int(_dienst.kommando_senden(_kommando(ART_SETZE)).log_index).is_equal(0)
	assert_int(_log.groesse()).is_equal(1)


func test_eingriffs_id_wird_vom_kern_vergeben_und_ki_bleibt_bei_null() -> void:
	var eins: PruefErgebnis = _dienst.kommando_senden(_kommando(ART_SETZE, 1, {KommandoDienst.NUTZ_EINGRIFF: true}))
	var zwei: PruefErgebnis = _dienst.kommando_senden(_kommando(ART_SETZE, 1, {KommandoDienst.NUTZ_EINGRIFF: true}))
	var ki: PruefErgebnis = _dienst.kommando_senden(_kommando(ART_SETZE, 2, {KommandoDienst.NUTZ_EINGRIFF: true}))
	var ohne: PruefErgebnis = _dienst.kommando_senden(_kommando(ART_SETZE, 1))

	assert_int(eins.eingriff_id).is_equal(1)
	assert_int(zwei.eingriff_id).is_equal(2)
	assert_int(ki.eingriff_id).is_equal(0)
	assert_int(ohne.eingriff_id).is_equal(0)
	assert_int(_log.eintrag(1).eingriff_id).is_equal(2)


func test_log_index_erschoepft_lehnt_ab() -> void:
	assert_bool(_log.zaehler_laden(EreignisSchluessel.NUMMER_MAX + 1)).is_true()

	var ergebnis: PruefErgebnis = _dienst.kommando_senden(_kommando(ART_SETZE))

	assert_str(String(ergebnis.grund)).is_equal("log_erschoepft")
	assert_int(_log.groesse()).is_equal(0)


func test_wiedergabe_setzt_zaehler_auf_maximum_aus_wert_und_id_plus_1() -> void:
	var quelle: int = Kennungen.quelle_bilden(1, 5)
	var kommando: Kommando = _kommando(ART_ANLEGEN, 1, {KommandoDienst.NUTZ_NEUE_QUELLEN: [quelle]})
	kommando.eingriff_id = 7

	assert_bool(_dienst.kommando_wiedergeben(kommando, 0)).is_true()
	assert_int(_besitz.naechster_eingriff()).is_equal(8)
	assert_int(_besitz.naechste_laufnummer(1, Kennungen.BEREICH_SPIELER)).is_equal(6)
	# Ein älterer Eintrag senkt keinen Zähler.
	var alt: Kommando = _kommando(ART_ANLEGEN, 1, {KommandoDienst.NUTZ_NEUE_QUELLEN: [Kennungen.quelle_bilden(1, 2)]})
	alt.eingriff_id = 3
	assert_bool(_dienst.kommando_wiedergeben(alt, 1)).is_true()
	assert_int(_besitz.naechster_eingriff()).is_equal(8)
	assert_int(_besitz.naechste_laufnummer(1, Kennungen.BEREICH_SPIELER)).is_equal(6)
	assert_bool(_dienst.kommando_wiedergeben(alt, 5)).is_false()
	assert_int(_log.groesse()).is_equal(2)


# --- Befund K1 ---

func test_log_serialisiert_die_kommandoart_als_name_und_nie_als_nummer() -> void:
	_dienst.kommando_senden(_kommando(ART_SETZE, 1, {"wert": 3, "ziel": &"hafen"}))

	var baum: Array = _log.als_wertbaum()

	assert_int(baum.size()).is_equal(1)
	var zeile: Dictionary = baum[0]
	assert_int(typeof(zeile["art"])).is_equal(TYPE_STRING)
	assert_str(zeile["art"]).is_equal("t_setze")
	assert_int(typeof(zeile["nutzdaten"]["ziel"])).is_equal(TYPE_STRING)
	var kodiert: WertbaumKodierer.Ergebnis = WertbaumKodierer.kodieren(baum)
	assert_bool(kodiert.ok).is_true()
	var zurueck: WertbaumDekodierer.Ergebnis = WertbaumDekodierer.dekodieren(kodiert.bytes)
	assert_bool(zurueck.ok).is_true()
	assert_str(zurueck.wert[0]["art"]).is_equal("t_setze")


func test_duplizieren_ist_unabhaengig() -> void:
	_dienst.kommando_senden(_kommando(ART_SETZE, 1, {"wert": 3}))
	var kopie: KommandoLog = _log.duplizieren()

	kopie.eintrag(0).nutzdaten["wert"] = 9

	assert_int(int(_log.eintrag(0).nutzdaten["wert"])).is_equal(3)
	assert_int(kopie.naechster_index()).is_equal(1)
