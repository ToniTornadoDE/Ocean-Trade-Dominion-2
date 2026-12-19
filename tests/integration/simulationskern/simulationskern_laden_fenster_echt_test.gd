## Story simulationskern/067, Review B5: Der Journal-Weg (Marke hinter `log_ende`) mit den echten Fachsystemen. Der Fork
## des Zwischenstands kopiert nur echte Fachsysteme (Doubles würden geteilt); darum baut dieser Test über
## [EchterKernAufbau] und prüft, dass Laden samt Wiedergabe denselben Zustand ergibt wie der Live-Eingriff.
extends GdUnitTestSuite

const PUNKT_S: int = 3600
const BETRAG: int = 1000


func _start() -> EchterKernAufbau:
	var a: EchterKernAufbau = EchterKernAufbau.bauen()
	assert_array(a.startfehler).is_empty()
	assert_bool(a.gruenden()).is_true()
	a.abarbeiten()
	a.bestuecken()
	a.live(PUNKT_S, PUNKT_S)
	return a


func _eingriff(zeit_s: int) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = Wirtschaft.KOMMANDO_KREDIT_AUFNEHMEN
	k.besitzer = EchterKernAufbau.BESITZER
	k.zeitstempel = zeit_s
	k.eingriff_id = 1
	k.nutzdaten = {Wirtschaft.NUTZ_BETRAG: BETRAG, KommandoDienst.NUTZ_EINGRIFF: true}
	return k


func _laden(stand: LadeStand, uhr_s: int) -> EchterKernAufbau:
	var b: EchterKernAufbau = EchterKernAufbau.bauen(uhr_s)
	assert_array(b.startfehler).is_empty()
	Laden.new(b.speicher).platz_sichern({"x": [1]}, PlatzKopf.new(), 0)
	assert_bool(b.kern.laden_starten(func() -> LadeStand: return stand)).is_true()
	b.abarbeiten()
	assert_str(String(b.kern.lade_grund())).is_empty()
	return b


func test_journal_marke_legt_zwischenstand_mit_echten_systemen_an_und_ergibt_dieselbe_pruefsumme_wie_live() -> void:
	# Arrange: Stand vor dem Eingriff, dann der Eingriff live (mit Marke im Log) und als Journal-Eintrag.
	var live: EchterKernAufbau = _start()
	var vorher: LadeStand = live.stand_sichern()
	var t: int = live.kern.spielzeit_s()
	var summe_vorher: String = live.summe()
	assert_bool(live.kern.zwischenstand_ablauf().senden(_eingriff(t), live.uhr.jetzt_s()).angenommen).is_true()
	live.abarbeiten()
	# Der Journal-Eintrag trägt dieselbe Marke wie der Live-Eingriff (der Kern schreibt `fenster_max_s` hinein).
	var marke: Kommando = _eingriff(t)
	marke.nutzdaten[ZwischenstandAblauf.NUTZ_MARKE] = live.kern.fenster().max_s()
	assert_bool(live.kern.fenster().ist_offen()).is_true()
	assert_int(live.kern.kontroll_verwaltung().zwischenstand_anzahl()).is_equal(1)

	# Act
	vorher.eintraege = [JournalWiedergabe.Eintrag.aus_kommando(0, 1, marke)] as Array[JournalWiedergabe.Eintrag]
	var geladen: EchterKernAufbau = _laden(vorher, live.uhr.jetzt_s())

	# Assert: Zwischenstand und Fenster wie live, mit dem Wert der Marke; Zustand gleich dem Live-Zustand.
	assert_bool(geladen.kern.fenster().ist_offen()).is_true()
	assert_int(geladen.kern.fenster().t_z()).is_equal(t)
	assert_int(geladen.kern.fenster().max_s()).is_equal(live.kern.fenster().max_s())
	assert_array(geladen.kern.kontroll_verwaltung().zwischenstand_zeiten()).is_equal([t])
	# Beide rechnen weiter; das Journal-Kommando wirkt an seinem Zeitstempel.
	live.live(PUNKT_S, PUNKT_S)
	geladen.live(PUNKT_S, PUNKT_S)
	assert_int(geladen.kern.fehler_wert()).is_equal(0)
	assert_str(geladen.summe()).is_equal(live.summe())
	assert_str(geladen.summe()).is_not_equal(summe_vorher)
