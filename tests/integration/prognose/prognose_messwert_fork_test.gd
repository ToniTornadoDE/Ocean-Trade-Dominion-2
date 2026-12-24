## Prognose Story 020: Messwert im echten Fork (GDD prognose.md AC-14, AC-49) und Verdrahtung im Produktionsstart (AC-3
## aus Story 009). Kern, Wirtschaft, Fracht und Schiffe sind echt ([EchterKernAufbau], Fixture `PG-1`: eine Spieler-Linie
## mit einem Küstenfrachter). Das Orakel für die Erlöse ist ein Spion an `fracht_abgeliefert` in einem eigenen Fork, nicht
## die Lesesicht; das Orakel für den Betrieb rechnet `rund_div` je Periode aus den Regeldaten.
extends GdUnitTestSuite

const EINSTELLUNGEN: GDScript = preload("res://tests/fixtures/prognose/prognose_einstellungen_fixture.gd")
const SPIELER: int = 1
const BETRIEB_TAG: int = 800_000
const TAG_S: int = 86_400
## Schiffe im Basis-Fork: das Startschiff der Gründung nach GDD investitionen Regel 15 (Küstenfrachter an Heimathafen, eigene
## Startlinie, Story investitionen/006) und das Schiff von [method EchterKernAufbau.bestuecken]. Beide laufen ab Periodenbeginn.
const BASIS_SCHIFFE: int = 2
const KAUFPREIS: int = 7_200_000
## Messpunkte in Sekunden ab Start (der Stichtag liegt bei +27 990): vor der ersten Ablieferung (+57 530), zwischen den Ablieferungen (+57 530, +69 320) und nach der zweiten. Mit dem Startzustand nach Regel 15 (Startschiff und Startlinie je Besitzer, investitionen/006) liefern die Schiffe anders ab als mit dem Schiff der Fixture allein; die Punkte sind darauf verschoben. Beide Ablieferungen liegen 1200 s (`grund_s`) früher als vor dem 2026-12-22, weil das Startschiff seitdem bei der Gründung sofort ablegt.
const MESSPUNKTE: Array[int] = [3600, 40000, 57500, 57600, 60000, 69300, 69400]

var _a: EchterKernAufbau
var _uhr: int = 0


## Spion an `fracht_abgeliefert`: reicht an die echte Wirtschaft durch und merkt sich Sekunde und Erlös des Spielers; die
## Prognose misst nur ihn, nicht die KI-Reederei.
class Spion extends WirtschaftApi:
	var echt: WirtschaftApi
	var fork: KernFork
	var abgeliefert: Array[Vector2i] = []

	func kauf_pruefen(besitzer: int, betrag: int) -> bool:
		return echt.kauf_pruefen(besitzer, betrag)

	func kauf_buchen(besitzer: int, betrag: int, art: int, klasse: int) -> bool:
		return echt.kauf_buchen(besitzer, betrag, art, klasse)

	func erloes_je_teu(herkunft: int, ziel: int) -> int:
		return echt.erloes_je_teu(herkunft, ziel)

	func fracht_abgeliefert(besitzer: int, herkunft: int, ziel: int, menge: int) -> int:
		var erloes: int = echt.fracht_abgeliefert(besitzer, herkunft, ziel, menge)
		if besitzer == SPIELER:
			abgeliefert.append(Vector2i(fork.spielzeit_s(), erloes))
		return erloes


func before_test() -> void:
	# Ohne Startladung: Sie käme bei +9750 an und läge vor den Messpunkten zur Zeit ohne Erlös.
	_a = EchterKernAufbau.bauen(EchterKernAufbau.UHR_START_S, 0)
	assert_array(_a.startfehler).is_empty()
	assert_bool(_a.gruenden()).is_true()
	_a.bestuecken()
	_a.live(10, 1)
	_uhr = 0


func _messen_us() -> int:
	_uhr += 1000
	return _uhr


func _fabrik(fork: KernFork) -> PrognoseWertQuelle:
	return PrognoseWirtschaftQuelle.new(fork)


func _wirtschaft(fork: KernFork) -> Wirtschaft:
	for s: Fachsystem in fork.systeme():
		if s is Wirtschaft:
			return s as Wirtschaft
	return null


func _rund_div(a: int, b: int) -> int:
	return Festkomma.rund_div(a, b, Fehlerzaehler.new())


# Betrieb über die Periode: Sekunden aller Schiffe mal Kosten je Tag, einmal gerundet (Formel `betrieb_periode`).
func _betrieb(schiffs_sekunden: int) -> int:
	return _rund_div(schiffs_sekunden * BETRIEB_TAG, TAG_S)


# Kumulierter Betrieb zur Sekunde t: erste Periode ab p0 bis zum Stichtag s1, danach die zweite ab s1. `extra_s` ist die
# Kaufsekunde eines zweiten Schiffs (0: keins).
func _betrieb_bis(t: int, p0: int, s1: int, extra_s: int) -> int:
	var n: int = BASIS_SCHIFFE + (1 if extra_s > 0 else 0)
	var erste: int = mini(t, s1)
	var summe: int = _betrieb(n * (erste - p0) - ((extra_s - p0) if extra_s > 0 else 0))
	if t > s1:
		summe += _betrieb(n * (t - s1))
	return summe


# AC-2 (GDD AC-49): erl ist die Summe der Erlöse aller `fracht_abgeliefert` in (start_s, start_s + m], be zieht den
# anteiligen Betrieb nach `betrieb_periode` ab; zwischen zwei Ablieferungen bleibt erl gleich.
func test_basis_fork_misst_erloese_und_betrieb_wie_das_orakel() -> void:
	var p: Prognose = _a.kern.prognose as Prognose
	EINSTELLUNGEN.verdrahten(p, MESSPUNKTE.duplicate(), _fabrik, _messen_us)
	var takt: Kommando = Kommando.new()
	takt.art = Liniennetz.ART_TAKT_SETZEN
	takt.besitzer = SPIELER
	takt.nutzdaten[Liniennetz.NUTZ_LINIE] = EchterKernAufbau.LINIE
	takt.nutzdaten[Liniennetz.NUTZ_STUFE] = 2
	p.lauf_anfordern(&"linie", [takt] as Array[Kommando], &"oeffnen")
	p.anforderungen_verarbeiten(_a.kern)
	var lauf: Prognose.Lauf = p.laeufe()[0]
	var start_s: int = lauf.start_s
	# Orakel: ein zweiter Basis-Fork mit Spion, in einem Zug bis zum letzten Messpunkt.
	var orakel: KernFork = _a.kern.fork(&"prognose", lauf.seed)
	var spion: Spion = Spion.new()
	spion.fork = orakel
	for s: Fachsystem in orakel.systeme():
		if s is Fracht:
			spion.echt = _wirtschaft(orakel).api()
			(s as Fracht).wirtschaft_setzen(spion)
	var start_sicht: WirtschaftLesesicht = LesesichtRegisterLesend.new(orakel.register).sicht(&"wirtschaft") as WirtschaftLesesicht
	var p0: int = start_sicht.periode_beginn_s
	var s1: int = start_sicht.naechster_stichtag_s
	orakel.bis(start_s + MESSPUNKTE[MESSPUNKTE.size() - 1])
	assert_bool(spion.abgeliefert.is_empty()).is_false()
	# Rechnen des Laufs.
	var rechner: RechenPlaner.PrognoseRechner = p.rechner()
	var runden: int = 0
	while rechner.hat_arbeit() and runden < 100000:
		rechner.rechnen(1_000_000)
		runden += 1
	assert_bool(lauf.fehlerhaft).is_false()
	assert_int(lauf.erreicht).is_equal(MESSPUNKTE.size())
	# Dieselben Messpunkte mit einer Quelle an einem dritten Basis-Fork: be = erl - Betrieb nach `betrieb_periode`.
	var messfork: KernFork = _a.kern.fork(&"prognose", lauf.seed)
	var quelle: PrognoseWirtschaftQuelle = PrognoseWirtschaftQuelle.new(messfork)
	for i: int in MESSPUNKTE.size():
		var m: int = MESSPUNKTE[i]
		var erwartet_erl: int = 0
		for a: Vector2i in spion.abgeliefert:
			if a.x > start_s and a.x <= start_s + m:
				erwartet_erl += a.y
		assert_int(lauf.erl_basis[i]).is_equal(erwartet_erl)
		messfork.bis(start_s + m)
		var betrieb: int = _betrieb_bis(start_s + m, p0, s1, 0) - _betrieb_bis(start_s, p0, s1, 0)
		assert_int(PrognoseMessung.erl(quelle, start_s, m)).is_equal(erwartet_erl)
		assert_int(PrognoseMessung.be(quelle, start_s, m)).is_equal(erwartet_erl - betrieb)
		assert_bool(quelle.wert_gueltig(PrognoseWertQuelle.ART_BETRIEBSERGEBNIS, start_s + m)).is_true()
	# Eine Sekunde, die weder Start noch Stand des Forks ist, liest die Quelle nicht.
	assert_bool(quelle.wert_gueltig(PrognoseWertQuelle.ART_ERLOES, start_s + 5)).is_false()
	# Zwischen zwei Ablieferungen bleibt erl gleich; vor der ersten ist es 0.
	assert_int(lauf.erl_basis[0]).is_equal(0)
	assert_int(lauf.erl_basis[1]).is_equal(0)
	assert_int(lauf.erl_basis[2]).is_equal(0)
	assert_int(lauf.erl_basis[3]).is_greater(0)
	assert_int(lauf.erl_basis[4]).is_equal(lauf.erl_basis[3])
	assert_int(lauf.erl_basis[5]).is_equal(lauf.erl_basis[3])
	assert_int(lauf.erl_basis[6]).is_greater(lauf.erl_basis[5])


func _kommando(art: StringName, betrag: int) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = art
	k.besitzer = SPIELER
	k.nutzdaten[Wirtschaft.NUTZ_BETRAG] = betrag
	return k


# AC-1 (GDD AC-14): Ein Kandidat mit +1 Schiff, Kauf, Kredit, Zins und Tilgung wirkt auf `be` nur über die Betriebskosten
# des zusätzlichen Schiffs; Kaufpreis, Kredit, Zins und Tilgung gehen nicht ein. Das Schiff entsteht per Direktaufruf im
# Fork (es gibt noch kein Kommando zum Kauf), Kredit und Tilgung gehen als Kommandos an den Fork.
func test_kandidat_wirkt_nur_ueber_den_betrieb_des_zusaetzlichen_schiffs() -> void:
	var basis: KernFork = _a.kern.fork(&"prognose", 7)
	var kandidat: KernFork = _a.kern.fork(&"prognose", 7)
	var start_s: int = basis.spielzeit_s()
	assert_int(kandidat.spielzeit_s()).is_equal(start_s)
	var wirtschaft: Wirtschaft = _wirtschaft(kandidat)
	var schiffe: SchiffeSystem = null
	for s: Fachsystem in kandidat.systeme():
		if s is SchiffeSystem:
			schiffe = s as SchiffeSystem
	schiffe.api().schiff_anlegen(EchterKernAufbau.BESITZER * 8388608 + 2, EchterKernAufbau.BESITZER,
			EchterKernAufbau.HEIMATHAFEN, EchterKernAufbau.KLASSE_K)
	assert_bool(wirtschaft.kauf_buchen(SPIELER, KAUFPREIS, Wirtschaft.KAUF_ART_SCHIFF, EchterKernAufbau.KLASSE_K)).is_true()
	assert_bool(kandidat.kommandos.kommando_senden(_kommando(Wirtschaft.KOMMANDO_KREDIT_AUFNEHMEN, 1_000_000)).angenommen).is_true()
	var q_basis: PrognoseWirtschaftQuelle = PrognoseWirtschaftQuelle.new(basis)
	var q_kandidat: PrognoseWirtschaftQuelle = PrognoseWirtschaftQuelle.new(kandidat)
	var sicht: WirtschaftLesesicht = LesesichtRegisterLesend.new(basis.register).sicht(&"wirtschaft") as WirtschaftLesesicht
	var p0: int = sicht.periode_beginn_s
	var s1: int = sicht.naechster_stichtag_s
	# 3 600 liegt vor, 40 000 nach dem Stichtag (dort läuft Zins auf die Schuld, die Tilgung steht im Hauptbuch).
	for m: int in [3600, 40000]:
		if m > 3600:
			# Der Kredit steht nach dem ersten Lauf in der Schuld; jetzt geht die Tilgung durch.
			assert_bool(kandidat.kommandos.kommando_senden(_kommando(Wirtschaft.KOMMANDO_KREDIT_TILGEN, 400_000)).angenommen).is_true()
		basis.bis(start_s + m)
		kandidat.bis(start_s + m)
		var mehr_betrieb: int = (_betrieb_bis(start_s + m, p0, s1, start_s) - _betrieb_bis(start_s, p0, s1, start_s)) \
				- (_betrieb_bis(start_s + m, p0, s1, 0) - _betrieb_bis(start_s, p0, s1, 0))
		assert_int(mehr_betrieb).is_greater(0)
		assert_int(mehr_betrieb).is_less(KAUFPREIS)
		assert_int(PrognoseMessung.erl(q_kandidat, start_s, m)).is_equal(PrognoseMessung.erl(q_basis, start_s, m))
		assert_int(PrognoseMessung.delta(q_kandidat, q_basis, start_s, m)).is_equal(-mehr_betrieb)
	# Kredit und Tilgung haben gewirkt (Schuld 600 000), und doch steht keine Spur davon in `delta`.
	assert_int(wirtschaft.konto(SPIELER).schuld).is_equal(600_000)


# AC-3 (aus Story 009): Der Produktionsstart ruft einstellungen_setzen, bk_min_setzen und messung_verdrahten; danach ist
# die Messung bereit. Der Aufbau startet über [HostStart] mit dem Befund der echten Regeldaten (ohne HostScheiben, also ohne
# Uhr); `bk_min` ist das kleinste `betriebskosten_tag` der Weltdaten, und die Fabrik liefert die Wirtschaft-Quelle.
func test_produktionsstart_verdrahtet_die_messung() -> void:
	var p: Prognose = _a.kern.prognose as Prognose
	assert_bool(p.messung_bereit()).is_true()
	assert_object(p.ablage()).is_not_null()
	var fork: KernFork = _a.kern.fork(&"prognose", 3)
	assert_object(p.quelle_bauen(fork)).is_instanceof(PrognoseWirtschaftQuelle)
	var takt: Kommando = Kommando.new()
	takt.art = Liniennetz.ART_TAKT_SETZEN
	takt.besitzer = SPIELER
	takt.nutzdaten[Liniennetz.NUTZ_LINIE] = EchterKernAufbau.LINIE
	takt.nutzdaten[Liniennetz.NUTZ_STUFE] = 2
	p.lauf_anfordern(&"linie", [takt] as Array[Kommando], &"oeffnen")
	p.anforderungen_verarbeiten(_a.kern)
	assert_int(p.laeufe().size()).is_equal(1)
	# `bk_min` kommt aus den Weltdaten (kleinstes `betriebskosten_tag` aller Klassen), nicht aus dem Rückfall des GDD.
	var welt: WeltLeser = _a.befund.regeln.welt
	var kleinstes: int = 0
	for klasse: int in welt.klassen():
		var kosten: int = welt.betriebskosten_tag(klasse)
		if kleinstes == 0 or kosten < kleinstes:
			kleinstes = kosten
	assert_int(p.laeufe()[0].bk_min).is_equal(kleinstes)


# Produktion: Der Host legt HostScheiben immer an; dann zählt die Uhr der Prognose über `messen_us` der Scheiben.
func test_produktionsstart_mit_scheiben_nimmt_deren_messer_als_uhr() -> void:
	var sz: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	var e: Host.Ergebnis = Host.Ergebnis.new()
	e.befund = _a.befund
	e.kern = Kern.new(sz.uhr, sz.scheibe, sz.speicher, _a.befund.regeln, null, KernEinstellungen.new())
	var zaehler: Array[int] = [0]
	var zeit: Callable = func() -> int:
		zaehler[0] += 7
		return zaehler[0]
	e.scheiben = HostScheiben.new(HostScheiben.Werte.laden(), zeit)
	assert_object(e.scheiben).is_not_null()
	assert_bool(HostStart.starten(e, HostSysteme.bauen(_a.befund, KernEinstellungen.new(), UnicodeFixture.tabellen()),
			_a.befund.regeln.welt, Callable())).is_true()
	var p: Prognose = e.kern.prognose as Prognose
	assert_bool(p.messung_bereit()).is_true()
	assert_int(p.uhr_us()).is_equal(7)
	assert_int(p.uhr_us()).is_equal(14)


# Regression (Review): Bestätigt der Host einen Lauf vor dessen erstem Schritt, stehen die Forks noch in `start_s`; die
# Quellen entstehen beim Anlegen des Laufs, nicht erst am Messpunkt. Die Kandidaten-Kommandos wirken erst im ersten `bis`.
func test_quellen_stehen_beim_anlegen_des_laufs_und_der_abschluss_misst_gegen_das_orakel() -> void:
	var p: Prognose = _a.kern.prognose as Prognose
	EINSTELLUNGEN.verdrahten(p, [3600, 59000] as Array[int], _fabrik, _messen_us)
	var takt: Kommando = Kommando.new()
	takt.art = Liniennetz.ART_TAKT_SETZEN
	takt.besitzer = SPIELER
	takt.nutzdaten[Liniennetz.NUTZ_LINIE] = EchterKernAufbau.LINIE
	takt.nutzdaten[Liniennetz.NUTZ_STUFE] = 3
	p.lauf_anfordern(&"linie", [takt] as Array[Kommando], &"oeffnen")
	p.anforderungen_verarbeiten(_a.kern)
	var lauf: Prognose.Lauf = p.laeufe()[0]
	assert_object(lauf.basis_quelle).is_not_null()
	assert_object(lauf.kandidaten_quellen[0]).is_not_null()
	# Das Kommando des Kandidaten wirkt erst im ersten `bis`: Zum Zeitpunkt der Quelle steht die Startsekunde noch unverändert.
	var netz: Liniennetz = null
	for sys: Fachsystem in lauf.kandidaten_forks[0].systeme():
		if sys is Liniennetz:
			netz = sys as Liniennetz
	var vorher: int = netz.zustand().linie(EchterKernAufbau.LINIE).takt_stufe
	lauf.kandidaten_forks[0].bis(lauf.start_s + 1)
	assert_int(netz.zustand().linie(EchterKernAufbau.LINIE).takt_stufe).is_equal(3)
	assert_int(vorher).is_not_equal(3)
	# Orakel: Basis-Fork mit Spion bis zum letzten Messpunkt.
	var orakel: KernFork = _a.kern.fork(&"prognose", lauf.seed)
	var spion: Spion = Spion.new()
	spion.fork = orakel
	for s: Fachsystem in orakel.systeme():
		if s is Fracht:
			spion.echt = _wirtschaft(orakel).api()
			(s as Fracht).wirtschaft_setzen(spion)
	orakel.bis(lauf.start_s + 59000)
	var erwartet: int = 0
	for a: Vector2i in spion.abgeliefert:
		if a.x > lauf.start_s and a.x <= lauf.start_s + 59000:
			erwartet += a.y
	assert_int(erwartet).is_greater(0)
	# Bestätigen vor dem ersten Schritt des Laufs: Der Abschluss rechnet beide Messpunkte selbst und liest die Startsekunde
	# aus der Quelle, die der Lauf angelegt hat.
	assert_int(lauf.erreicht).is_equal(0)
	assert_bool(PrognoseAbschluss.eintrag_aus_lauf(p.ablage(), lauf, 0, 1, 0, true)).is_true()
	var abschluss: PrognoseAbschluss = PrognoseAbschluss.aus_lauf(p, lauf, 0, 1)
	var runden: int = 0
	while abschluss.hat_arbeit() and runden < 100000:
		abschluss.rechnen(1_000_000)
		runden += 1
	var eintrag: PrognoseAblage.Eintrag = p.ablage().eintrag(1)
	assert_int(eintrag.erl_basis.size()).is_equal(2)
	assert_int(eintrag.erl_basis[1]).is_equal(erwartet)
	assert_bool(eintrag.vollstaendig).is_true()
