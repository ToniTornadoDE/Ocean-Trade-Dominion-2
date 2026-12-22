## Nachholen auf langsamen Geräten im echten Host (GDD Simulationskern `scheiben_budget`, AC-85; ADR-0003 §4, Nachtrag
## 2026-12-22). Alle Uhren sind eine Zähluhr: Jedes Lesen der Scheibenzeit kostet [constant LESEN_US], also rund ein
## Ereignis, und jedes Bild dazu [constant UEBRIG_US] für Zeichnen und Browser. „Ohne“ heißt `nachhol_bild_max_us` = 0.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const UHR_START_S: int = 1_699_941_000
const ABWESEND_S: int = 48 * 3600
const VERZUG_MS: int = 10
const MAX_SCHRITTE: int = 3000
const VIEWPORT: Vector2i = Vector2i(390, 844)
const LESEN_US: int = 20_000
const UEBRIG_US: int = 300_000
## Ein teures Ereignis: der KI-Zug (62 ms) bei 4-fach gebremster CPU.
const TEUER_US: int = 250_000
## Ab so viel Rechenzeit in einem Bild kommt das teure Ereignis: kurz vor dem Ende eines Budgets von 150 ms.
const TEUER_AB_US: int = 100_000
## Schaltet den 30-Hz-Deckel und den Durchsatz-Proxy der Drosselung ab.
const NIE_GEDROSSELT: int = 1_000_000_000
const LUECKE_US: int = 1_000_000
const _Z := ZeitrafferZustand.Zustand


## Was eine Rückkehr nach 48 Stunden ergab.
class Ergebnis:
	extends RefCounted
	var bilder: int = 0
	var laengstes_bild_us: int = 0
	var pausen: int = 0
	var gesperrt: bool = false
	var getippt: bool = false
	var summe: String = ""
	var logbuch: Array = []
	var streifen: Array = []
	var vergleich: Array = []


var _adapter: FakeAdapter = null
var _uhr_s: int = UHR_START_S
var _uhr_us: int = 0
var _uebrig_us: int = 0
var _lesen_us: int = 1000
var _bild_beginn_us: int = 0
var _teuer_im_bild: bool = false
var _teuer: bool = false
var _bild_max_us: int = -1
var _max_fps_vorher: int = 0
var _groesse_vorher: Vector2i = Vector2i.ZERO


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_groesse_vorher = get_tree().root.size
	get_tree().root.size = VIEWPORT


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher
	get_tree().root.size = _groesse_vorher


func _scheibe_us() -> int:
	_uhr_us += _lesen_us
	if _teuer and not _teuer_im_bild and _uhr_us - _bild_beginn_us >= TEUER_AB_US:
		_teuer_im_bild = true
		_uhr_us += TEUER_US
	return _uhr_us


func _werte() -> HostScheiben.Werte:
	var w: HostScheiben.Werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
	if _bild_max_us >= 0:
		w.nachhol_bild_max_us = _bild_max_us
	return w


func _hauptszene() -> Host:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return _uhr_s
		e.scheiben_zeit = _scheibe_us
		e.scheibe_uhr = func() -> int: return _uhr_us
		e.sichtbar_uhr_ms = func() -> int: return _uhr_us / 1000
		e.zufall_quelle = func() -> PackedByteArray: return PackedByteArray([1, 2, 3, 4])
		e.tag_quelle = func(name: StringName) -> bool: return name == Host.TAG_WEB
		e.scheiben_werte = _werte()
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
		e.adapter_fabrik = func() -> SpeicherAdapter: return _adapter
		(e.einstieg_quelle as EinstiegFortschritt).teil1_setzen(true)
	add_child(host)
	host.start_ergebnis().zeitraffer_anschluss._lauf_uhr._uhr = func() -> int: return _uhr_us / 1000
	return auto_free(host)


func _bild() -> void:
	_adapter.vorruecken(VERZUG_MS)
	_uhr_us += _uebrig_us
	_bild_beginn_us = _uhr_us
	_teuer_im_bild = false
	await get_tree().process_frame


func _bis_live(host: Host) -> void:
	for _i: int in MAX_SCHRITTE:
		await _bild()
		if host.start_ergebnis().kern.zustand() == KernZustand.LIVE:
			break
	assert_str(String(host.start_ergebnis().kern.zustand())).is_equal("live")


func _kai_kaufen(host: Host) -> void:
	var o: Oberflaeche = host.start_ergebnis().oberflaeche.oberflaeche
	o._kontor_oeffnen()
	o._kontor_eintrag(Kontor.EINTRAG_INVESTIEREN)
	var k: EoInvestierenBlattKnoten = o.inhalt_knoten() as EoInvestierenBlattKnoten
	k.knopf(EoInvestierenBlattKnoten.T_KAI_KAUFEN).pressed.emit()
	var hafen: int = (o.investieren_blatt().eintraege()["waehlbar"] as PackedInt64Array)[0]
	o._auf_treffer(Karte.TREFFER_HAFEN, PackedInt64Array([hafen]), Vector2.ZERO)
	k.knopf(EoInvestierenBlattKnoten.T_WEITER).pressed.emit()
	k.knopf(EoInvestierenBlattKnoten.T_KAUFEN).pressed.emit()
	for _i: int in 60:
		await _bild()


# Gründet auf einem schnellen Gerät (mit [param kai]: kauft einen Kai, damit ein Vergleich fällig wird) und schließt.
func _gruenden_und_schliessen(kai: bool) -> void:
	_adapter = FakeAdapter.new()
	_adapter.ist_app = true
	_uhr_s = UHR_START_S
	_uhr_us = 0
	_uebrig_us = 0
	_lesen_us = 1000
	_teuer = false
	var host: Host = _hauptszene()
	host.start_ergebnis().einstieg.gruendung_blatt_abgeglitten()
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZUG_MS)
	assert_bool(host.gruendung_bestaetigen("Nordsee Linie", &"blau", 3)).is_true()
	await _bis_live(host)
	if kai:
		await _kai_kaufen(host)
	_uhr_s += 1
	await _bild()
	host.start_ergebnis().kern.sichtbarkeit_setzen(false)
	for _i: int in 60:
		await _bild()
	remove_child(host)
	host.free()
	await get_tree().process_frame


# Rückkehr nach 48 Stunden auf einem langsamen Gerät. [param tipp_nach]: Tipp auf den Streifen nach so vielen Bildern im
# Lauf, -1 ohne Tipp.
func _rueckkehr(bild_max_us: int, teuer: bool = false, kai: bool = false, tipp_nach: int = -1) -> Ergebnis:
	_bild_max_us = -1
	await _gruenden_und_schliessen(kai)
	_uhr_s += ABWESEND_S
	_bild_max_us = bild_max_us
	_uebrig_us = UEBRIG_US
	_lesen_us = LESEN_US
	_teuer = teuer
	var aus: Ergebnis = Ergebnis.new()
	var host: Host = _hauptszene()
	var kern: Kern = host.start_ergebnis().kern
	var a: HostZeitraffer = host.start_ergebnis().zeitraffer_anschluss
	if kai:
		# Auf langsamen Geräten ruht der Vorlauf nach dem ersten Fenster der Drosselung; hier soll er rechnen.
		var d: Drosselung.Werte = host.start_ergebnis().drosselung._werte
		d.deckel_us = NIE_GEDROSSELT
		d.faktor_pm = Drosselung.MAX_FAKTOR_PM
	var im_lauf: int = 0
	var vorher_us: int = -1
	for _i: int in MAX_SCHRITTE:
		await _bild()
		if vorher_us >= 0:
			aus.laengstes_bild_us = maxi(aus.laengstes_bild_us, _uhr_us - vorher_us)
		vorher_us = _uhr_us
		if kern.zustand() == KernZustand.NACHHOLEN:
			aus.bilder += 1
		elif kern.zustand() == KernZustand.PAUSIERT:
			aus.pausen += 1
		if a.zustand().zustand() == _Z.LAUF:
			im_lauf += 1
			if im_lauf == tipp_nach:
				aus.getippt = a.zustand().tipp()
		if a.zustand().zustand() == _Z.RUECKKEHR and kern.zustand() == KernZustand.LIVE:
			break
	assert_int(a.zustand().zustand()).is_equal(_Z.RUECKKEHR)
	var nachweis: Nachweis = kern.get(&"_nachweis") as Nachweis
	if kai:
		var t_z: int = nachweis.fenster_beginne()[0]
		for _i: int in MAX_SCHRITTE:
			if nachweis.fenster_freigegeben(t_z):
				break
			await _bild()
		assert_bool(nachweis.fenster_freigegeben(t_z)).is_true()
		var e: NachweisEintrag = nachweis.eintraege()[0]
		aus.vergleich = [e.fertig, e.grund, e.ergebnis, e.basis, e.se]
	aus.gesperrt = kern.zustand() != KernZustand.LIVE
	var p: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(kern.abschnitte_schreiben())
	assert_bool(p.ok).is_true()
	aus.summe = p.als_text()
	for z: LogbuchQuelle.Zeile in a._quelle.zeilen():
		aus.logbuch.append([z.zeit, z.art, z.a, z.b])
	var z_streifen: LogstreifenZeichen = a.streifen._zeichen
	aus.streifen = [z_streifen.ankuenfte, z_streifen.stichtage, z_streifen.klammer_beginne, z_streifen.klammer_enden]
	remove_child(host)
	host.free()
	await get_tree().process_frame
	return aus


func test_nachholen_auf_langsamem_geraet_braucht_deutlich_weniger_bilder_bei_gleichem_ergebnis() -> void:
	# Act
	var ohne: Ergebnis = await _rueckkehr(0)
	var mit: Ergebnis = await _rueckkehr(-1)
	# Assert
	assert_int(mit.bilder * 3).is_less(ohne.bilder)
	assert_str(mit.summe).is_equal(ohne.summe)
	assert_array(mit.logbuch).is_not_empty()
	assert_array(mit.logbuch).is_equal(ohne.logbuch)
	assert_int((mit.streifen[0] as PackedInt64Array).size() + (mit.streifen[1] as PackedInt64Array).size()).is_greater(0)
	assert_array(mit.streifen).is_equal(ohne.streifen)


func test_teures_ereignis_obendrauf_gilt_nicht_als_luecke() -> void:
	# Act
	var mit: Ergebnis = await _rueckkehr(-1, true)
	# Assert: kein Bild über `sichtbar_luecke_ms`, also kein Verstecken und kein neues Öffnen.
	assert_int(mit.laengstes_bild_us).is_greater(UEBRIG_US + TEUER_US)
	assert_int(mit.laengstes_bild_us).is_less(LUECKE_US)
	assert_int(mit.pausen).is_equal(0)
	assert_bool(mit.gesperrt).is_false()


func test_tipp_im_lauf_fuehrt_zum_selben_ergebnis() -> void:
	# Act
	var ohne_tipp: Ergebnis = await _rueckkehr(-1)
	var mit_tipp: Ergebnis = await _rueckkehr(-1, false, false, 3)
	# Assert
	assert_bool(mit_tipp.getippt).is_true()
	assert_str(mit_tipp.summe).is_equal(ohne_tipp.summe)
	assert_array(mit_tipp.logbuch).is_equal(ohne_tipp.logbuch)


func test_faelliger_vergleich_im_vorlauf_liefert_dasselbe() -> void:
	# Act
	var ohne: Ergebnis = await _rueckkehr(0, false, true)
	var mit: Ergebnis = await _rueckkehr(-1, false, true)
	# Assert
	assert_int(mit.bilder).is_less(ohne.bilder)
	assert_bool(mit.vergleich[0]).is_true()
	assert_array(mit.vergleich).is_equal(ohne.vergleich)
	assert_str(mit.summe).is_equal(ohne.summe)
