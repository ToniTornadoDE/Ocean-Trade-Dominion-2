## Prognose Story 023: Der Host verdrahtet die Prognose mit dem Nachweis (GDD prognose.md Regeln 12 und 13, AC-31, AC-33,
## AC-35; nachweis.md, Edge Case „bestätigt, bevor die Prognose fertig war“). Der Start ist der echte Produktionsstart der
## Hauptszene mit den echten Klasse-B-Werten; nur Uhr, Scheibe und Speicher des Kerns sind Fakes (wie nachweis/030).
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const SPIELER: int = 1
const VORLAUF_S: int = 86_400
const SCHRITT_S: int = 3_600
const BILDER_MAX: int = 200_000
const ABWESEND_S: int = 90_000

var _max_fps_vorher: int = 0
var _uhr_us: int = 0
var _nachweis: Nachweis = null
var _fake_uhr: FakeUhr = null


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_uhr_us = 0
	_nachweis = Nachweis.new()
	_fake_uhr = FakeUhr.new(EchterKernAufbau.UHR_START_S)


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func _start() -> Host:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return EchterKernAufbau.UHR_START_S
		e.scheiben_zeit = func() -> int:
			_uhr_us += 1000
			return _uhr_us
		e.scheibe_uhr = e.scheiben_zeit
		e.tag_quelle = func(_name: StringName) -> bool: return false
		e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
		e.adapter_fabrik = func() -> SpeicherAdapter: return FakeAdapter.ohne_datenbank()
		e.nachweis = _nachweis
		e.kern_fabrik = func(_uhr: UhrPort, _scheiben: ScheibenPort, _speicher: SpeicherPort, regeln: Regeldaten,
				hausfarben: RefCounted, einstellungen: KernEinstellungen) -> Kern:
			var kern: Kern = Kern.new(_fake_uhr, FakeScheibe.new(), FakeSpeicher.new(), regeln, hausfarben, einstellungen)
			kern.ereignisse_je_sekunde_setzen(EchterKernAufbau.EREIGNISSE_JE_SEKUNDE)
			return kern
	add_child(host)
	return auto_free(host)


# Gründet auf dem Kern des Hosts, legt Linie und fünf Schiffe an und lässt einen Tag live laufen.
func _aufbau(e: Host.Ergebnis) -> EchterKernAufbau:
	var a: EchterKernAufbau = EchterKernAufbau.new()
	a.kern = e.kern
	a.uhr = _fake_uhr
	a.befund = e.befund
	a.ergebnis = e
	assert_bool(a.gruenden()).is_true()
	a.bestuecken()
	var schiffe: SchiffeSystem = a.system(&"schiffe") as SchiffeSystem
	for nr: int in range(2, 6):
		schiffe.api().schiff_anlegen(SPIELER * 8388608 + nr, SPIELER, EchterKernAufbau.HEIMATHAFEN, EchterKernAufbau.KLASSE_K)
	schiffe.schiffszahl_teilwirkung(SPIELER, EchterKernAufbau.LINIE, 5)
	a.abarbeiten()
	a.live(VORLAUF_S, SCHRITT_S)
	return a


func _schiffszahl(soll: int) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = SchiffeSystem.ART_SCHIFFSZAHL_SETZEN
	k.besitzer = SPIELER
	k.nutzdaten = {SchiffeSystem.NUTZ_LINIE: EchterKernAufbau.LINIE, SchiffeSystem.NUTZ_SOLL: soll}
	return k


# Fordert den Lauf wie das Linien-Panel an (ein Kandidat) und rechnet Bilder bis zu [param r] Messpunkten.
func _lauf_bis(a: EchterKernAufbau, k: Kommando, r: int) -> int:
	var p: Prognose = a.kern.prognose as Prognose
	var kandidaten: Array[Kommando] = [k]
	var nummer: int = p.lauf_anfordern(&"linie", kandidaten, &"oeffnen")
	for i: int in BILDER_MAX:
		a.kern.bild()
		var lauf: Prognose.Lauf = p.juengster_lauf()
		if lauf != null and lauf.nummer == nummer and lauf.erreicht >= r:
			return lauf.erreicht
	return -1


func _bestaetigen(a: EchterKernAufbau, k: Kommando) -> int:
	var befehl: Kommando = KommandoLog.kopiere_kommando(k)
	befehl.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	var ergebnis: PruefErgebnis = a.kern.zwischenstand_ablauf().senden(befehl, a.kern.spielzeit_s())
	assert_bool(ergebnis.angenommen).is_true()
	return ergebnis.eingriff_id


# Bestätigt bei [param r] Messpunkten, lässt den Kern live fertig rechnen und das Fenster am Ende freigeben.
func _eingriff_bis_ergebnis(r: int) -> NachweisEintrag:
	var e: Host.Ergebnis = _start().start_ergebnis()
	assert_str(String(e.fehler)).is_empty()
	var a: EchterKernAufbau = _aufbau(e)
	var k: Kommando = _schiffszahl(3)
	assert_int(_lauf_bis(a, k, r)).is_equal(r)
	var id: int = _bestaetigen(a, k)
	a.abarbeiten()
	var eintrag: PrognoseAblage.Eintrag = (a.kern.prognose as Prognose).ablage().eintrag(id)
	assert_object(eintrag).is_not_null()
	print("BELEG r=%d erreicht=%d art=%d eigen=%s vollstaendig=%s" % [r, eintrag.erreicht, eintrag.art,
			eintrag.eigener_nachweis, eintrag.vollstaendig])
	a.live(e.fenster_max_s + 1, SCHRITT_S)
	var n: NachweisEintrag = _nachweis.eintrag_finden(id)
	assert_object(n).is_not_null()
	assert_bool(n.fertig).is_true()
	print("BELEG r=%d vergleich=%d sp=%d se=%d hat_prognose=%s" % [r, n.vergleich, n.sp, n.se, n.hat_prognose])
	return n


# AC-1: früh bestätigt (1 von 5 Messpunkten): Der Abschluss füllt die Ablage, der Nachweis vergleicht.
func test_frueh_bestaetigte_massnahme_hat_im_nachweis_eine_prognose() -> void:
	var n: NachweisEintrag = _eingriff_bis_ergebnis(1)

	assert_bool(n.hat_prognose).is_true()
	assert_int(n.vergleich).is_not_equal(NachweisVergleich.OHNE_PROGNOSE)


# Gegenprobe: erst nach allen Messpunkten bestätigt.
func test_spaet_bestaetigte_massnahme_hat_im_nachweis_eine_prognose() -> void:
	var n: NachweisEintrag = _eingriff_bis_ergebnis(5)

	assert_bool(n.hat_prognose).is_true()


# AC-2: Eintrag der Ablage nach dem Bestätigen (GDD AC-31, AC-35): eigener Nachweis, Art der Regeldaten, alle Messpunkte.
func test_abschluss_fuellt_die_ablage_bis_zum_horizont() -> void:
	var e: Host.Ergebnis = _start().start_ergebnis()
	var a: EchterKernAufbau = _aufbau(e)
	var k: Kommando = _schiffszahl(3)
	assert_int(_lauf_bis(a, k, 1)).is_equal(1)
	var p: Prognose = a.kern.prognose as Prognose

	var id: int = _bestaetigen(a, k)

	assert_array(p.abschluss_ids()).contains_exactly([id])
	a.abarbeiten()
	var eintrag: PrognoseAblage.Eintrag = p.ablage().eintrag(id)
	assert_int(eintrag.art).is_equal(int(e.befund.regeln.kommandoart_nummern()[k.art]))
	assert_int(eintrag.art).is_greater(0)
	assert_bool(eintrag.eigener_nachweis).is_true()
	assert_int(eintrag.erreicht).is_equal(e.befund.prognose_einstellungen.messpunkte_s.size())
	assert_bool(eintrag.vollstaendig).is_true()


# AC-3 (GDD AC-33): Nur so viele Maßnahmen, wie das Fenster Plätze hat, bekommen einen Abschluss; die Prognose und der
# Eintrag des Nachweises sagen je Maßnahme dasselbe.
func test_ohne_platz_im_fenster_gibt_es_keinen_abschluss() -> void:
	var e: Host.Ergebnis = _start().start_ergebnis()
	var a: EchterKernAufbau = _aufbau(e)
	var p: Prognose = a.kern.prognose as Prognose
	var plaetze: int = e.kern.kontroll_planer().eingriffe_nachweis_max
	for i: int in plaetze + 1:
		var k: Kommando = _schiffszahl(4 - i)
		assert_int(_lauf_bis(a, k, 1)).is_greater_equal(1)
		var id: int = _bestaetigen(a, k)
		assert_bool(_nachweis.eintrag_finden(id).platz).is_equal(i < plaetze)
		assert_bool(p.ablage().eintrag(id).eigener_nachweis).is_equal(i < plaetze)
		assert_bool(p.abschluss_ids().has(id)).is_equal(i < plaetze)


func _striche(p: Prognose) -> Array[PrognoseLesesicht.Strich]:
	return (p.lesesicht() as PrognoseLesesicht).striche


# Story 024 (GDD Regel 14, `strich_m`): Nach dem Bestätigen steht erst nach 1 h Spielzeit ein Strich, er trägt die Stufe des
# erreichten Messpunkts, und er weicht dem Nachweis, sobald dessen Ergebnis bereit ist.
func test_bestaetigte_massnahme_hat_eine_stehende_strichelung_bis_zum_nachweis() -> void:
	# Arrange
	var e: Host.Ergebnis = _start().start_ergebnis()
	var a: EchterKernAufbau = _aufbau(e)
	var p: Prognose = a.kern.prognose as Prognose
	# Alle Schiffe weg: eine Wirkung mit Stufe ungleich 0, sonst steht zu Recht kein Strich.
	var k: Kommando = _schiffszahl(0)
	assert_int(_lauf_bis(a, k, 5)).is_equal(5)
	var id: int = _bestaetigen(a, k)
	a.abarbeiten()
	assert_bool(p.ablage().eintrag(id).vollstaendig).is_true()
	var messpunkte: Array[int] = e.befund.prognose_einstellungen.messpunkte_s

	# Act / Assert: vor dem ersten Messpunkt
	assert_array(_striche(p)).is_empty()

	# Rückkehr nach 25 h: Bild für Bild, bis das Ergebnis bereit ist. Danach steht der Strich am Messpunkt 24 h.
	var gesehen: Array[int] = []
	var t_i: int = _nachweis.eintrag_finden(id).t_i
	_fake_uhr.vorwaerts(ABWESEND_S)
	a.kern.zeit_pruefen()
	for i: int in BILDER_MAX:
		if _nachweis.eintrag_zustand(id) >= NachweisZustand.Wert.BEREIT or not a.kern.arbeit_offen():
			break
		for s: PrognoseLesesicht.Strich in _striche(p):
			assert_int(s.eingriffs_id).is_equal(id)
			assert_int(messpunkte[s.messpunkt_idx]).is_less_equal(a.kern.spielzeit_s() - t_i)
			assert_int(s.stufe_idx).is_less(0)
			if not gesehen.has(s.messpunkt_idx):
				gesehen.append(s.messpunkt_idx)
		a.kern.bild()
	assert_array(gesehen).is_not_empty()
	assert_int(messpunkte[gesehen[-1]]).is_equal(86_400)

	# Nach dem Ergebnis zeichnet der Nachweis
	assert_int(_nachweis.eintrag_zustand(id)).is_greater_equal(NachweisZustand.Wert.BEREIT)
	assert_array(_striche(p)).is_empty()


# Story 024: Die Prognose hält ihre Quelle stark; die Quelle hält Kern und Nachweis deshalb nur schwach (kein Zyklus).
func test_strichquelle_haelt_kern_und_nachweis_nicht_am_leben() -> void:
	var sz: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	var nachweis: Nachweis = Nachweis.new()
	var kern: Kern = Kern.new(FakeUhr.new(EchterKernAufbau.UHR_START_S), FakeScheibe.new(), FakeSpeicher.new(), sz.regeln,
			null, KernEinstellungen.new())
	var kern_ref: WeakRef = weakref(kern)
	var nachweis_ref: WeakRef = weakref(nachweis)
	var quelle: HostStrichQuelle = HostStrichQuelle.new(kern, nachweis)

	kern = null
	nachweis = null

	assert_object(kern_ref.get_ref()).is_null()
	assert_object(nachweis_ref.get_ref()).is_null()
	assert_array(quelle.eingriffs_ids()).is_empty()
	assert_int(quelle.spielzeit_s()).is_equal(0)
	assert_int(quelle.fensterende_s(1)).is_equal(PrognoseStrichM.FENSTER_OFFEN)
