## Test-Messung Story 009: keine Rückwirkung (TR-messung-001; GDD `test-messung.md` Regel 1, AC-1; ADR-0008 §4, ADR-0005 §7).
## Echter Kern mit den produktiven Fachsystemen und dem echten Nachweis ([EchterKernAufbau]); Uhr, Scheibe und Speicher
## sind Fakes. Zwei Läufe desselben Szenarios: 3 Besuche mit je 2 Eingriffen (`kai_kaufen`, `takt_setzen`), danach je
## Besuch bis zum Fensterende und eine Sekunde darüber (Fertigstellen wie in `nachweis_messung_echt_test`). Die Messung ist in beiden Läufen gebaut und liest bei jedem Schritt Kern-Status,
## Nachweis-Lesesicht und Log; nur `messung_aktiv` unterscheidet sich. Prüfsumme an jedem Fensterende, Log und Journal sind gleich.
extends GdUnitTestSuite

const SPIELER: int = 1
const KASSE: int = 60_000_000
## Pause vor jedem Besuch: über `besuch_pause_s` (300 in den Kern-Regeln des Aufbaus).
const PAUSE_S: int = 3_600
## `fenster_max_s` wie in `nachweis_messung_echt_test`: das Fenster endet nach acht Stunden.
const FENSTER_S: int = 28_800
const BILDER: int = 50
const LOG_MAX: int = 100_000


## Ergebnis eines Laufs.
class Lauf:
	extends RefCounted
	var summen: Array[String] = []
	var log: Array = []
	var journal: Array = []
	var besuche: int = 0
	var eingriffe: int = 0


func _lauf(aktiv: bool) -> Lauf:
	# Arrange: Kern, Nachweis, Welt, Linie und Schiff wie im Spielstart
	var a: EchterKernAufbau = EchterKernAufbau.bauen()
	assert_array(a.startfehler).is_empty()
	var kb: Dictionary = Fracht30Lauf.klasse_b_lesen()
	kb["fenster_max_s"] = str(FENSTER_S)
	assert_bool(a.kern.klasse_b_uebernehmen(kb)).is_true()
	var nachweis: Nachweis = Nachweis.new()
	a.kern.nachweis_anmelden(nachweis)
	nachweis.planer_quelle_setzen(a.kern.kontroll_planer)
	nachweis.stellschrauben_setzen(a.befund.nachweis_stellschrauben)
	var p: PrognoseEinstellungen = a.befund.prognose_einstellungen
	var pm: Array[int] = [p.stufe_klein_pm, p.stufe_mittel_pm, p.stufe_gross_pm]
	nachweis.fenster_max_quelle_setzen(func() -> int: return FENSTER_S)
	nachweis.schwellen_quelle_setzen(func() -> Array[int]: return pm)
	var fertig: NachweisFertigstellen.FertigEingaben = NachweisFertigstellen.FertigEingaben.new()
	fertig.messpunkte_s = p.messpunkte_s
	fertig.bk_min = 1
	fertig.erloes_grund = 1
	fertig.n_je_klasse = [1]
	fertig.kosten_tag_je_klasse = [1]
	nachweis.fertig_quelle_setzen(func() -> NachweisFertigstellen.FertigEingaben: return fertig)
	assert_bool(a.gruenden()).is_true()
	assert_bool(WirtschaftSeams.new(true).kasse_setzen((a.system(&"wirtschaft") as Wirtschaft).konto(SPIELER), KASSE)) \
			.is_true()
	a.bestuecken()
	a.abarbeiten()
	var quelle: MessungQuelle = MessungQuelle.new(MessungFixture.grenzen_start(), aktiv)
	var eingaben: Callable = func() -> MessungBesuche.Eingaben:
		var e: MessungBesuche.Eingaben = MessungBesuche.Eingaben.new()
		e.wand_utc_s = a.uhr.jetzt_s()
		e.offset_min = 60
		e.build_kennung = "test"
		e.hub_pm = 500
		e.regionen = 1
		return e
	var besuche: MessungBesuche = MessungBesuche.new(quelle, eingaben, func() -> int: return 0xA1B2C3D4)
	var port: LesesichtPort = a.kern.lesesicht_port()
	var eingriffe: MessungEingriffe = MessungEingriffe.new(quelle, func() -> String: return "test",
			func(_id: int) -> int: return 1, port.log_lesen)
	var lauf: Lauf = Lauf.new()
	var messen: Callable = func() -> void:
		besuche.status_pruefen(a.kern.kern_status())
		eingriffe.lesesicht_pruefen(nachweis.lesesicht() as NachweisLesesicht)

	# Act: 3 Besuche mit je 2 Eingriffen, danach Spielzeit mit Messpunkten
	for v: int in 3:
		for i: int in BILDER:
			a.kern.bild()
		a.kern.sichtbarkeit_setzen(false)
		messen.call()
		a.uhr.vorwaerts(PAUSE_S)
		a.kern.sichtbarkeit_setzen(true)
		a.abarbeiten()
		messen.call()
		_angenommen(_senden(a, &"kai_kaufen", _kai_nutzdaten(a)))
		_angenommen(_senden(a, Liniennetz.ART_TAKT_SETZEN,
				{Liniennetz.NUTZ_LINIE: EchterKernAufbau.LINIE, Liniennetz.NUTZ_STUFE: 2 - v % 2}))
		a.abarbeiten()
		for sprung: int in [FENSTER_S, 1]:
			a.uhr.vorwaerts(sprung)
			a.kern.zeit_pruefen()
			a.kern.auf_zielzeit_vorruecken()
			a.abarbeiten()
		messen.call()
		lauf.summen.append(a.summe())

	for e: LogEintrag in port.log_lesen(0, LOG_MAX):
		lauf.log.append([e.zeit, String(e.art), e.besitzer, e.eingriff_id, e.nutzdaten])
	for pos: int in a.speicher.journal_anzahl():
		var k: Kommando = a.speicher.journal_kommando(pos)
		lauf.journal.append([String(k.art), k.besitzer, k.nutzdaten])
	lauf.besuche = quelle.stand().besuche_anzahl()
	lauf.eingriffe = quelle.stand().eingriffe_anzahl()
	return lauf


func _senden(a: EchterKernAufbau, art: StringName, nutzdaten: Dictionary) -> PruefErgebnis:
	var k: Kommando = Kommando.new()
	k.art = art
	k.besitzer = SPIELER
	k.nutzdaten = nutzdaten.duplicate()
	k.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	return a.kern.zwischenstand_ablauf().senden(k, a.kern.spielzeit_s())


func _angenommen(e: PruefErgebnis) -> void:
	assert_str(String(e.grund)).is_equal("")
	assert_bool(e.angenommen).is_true()


func _kai_nutzdaten(a: EchterKernAufbau) -> Dictionary:
	var inv: Investitionen = a.system(&"investitionen") as Investitionen
	var hafen: int = EchterKernAufbau.HEIMATHAFEN
	var zahl: int = (a.system(&"engpass") as Engpass).kais_von(SPIELER, hafen) + 1
	return Investitionen.kai_nutzdaten(hafen, zahl, inv.regeldaten().kai_preis())


# --- AC-1 --------------------------------------------------------------------------------------------------------

func test_ac1_messung_an_und_aus_ergeben_gleiche_pruefsummen_log_und_journal() -> void:
	var an: Lauf = _lauf(true)
	var aus: Lauf = _lauf(false)

	# Die Messung lief wirklich: ein Besuchssatz je Öffnen im Lauf „an“, nichts im Lauf „aus“. Je Durchgang öffnen das Zeigen
	# nach der Pause und der Uhrsprung um FENSTER_S in Live (Kern Regel 17, Übergang Live → Nachholen).
	assert_int(an.besuche).is_equal(6)
	assert_int(aus.besuche).is_equal(0)
	assert_int(an.eingriffe).is_equal(6)
	assert_int(aus.eingriffe).is_equal(0)
	assert_int(an.summen.size()).is_equal(3)
	assert_bool(an.summen[0].begins_with(EchterKernAufbau.SUMME_UNGUELTIG)).is_false()
	assert_array(an.summen).is_equal(aus.summen)
	assert_int(an.log.size()).is_greater_equal(6)
	assert_array(an.log).is_equal(aus.log)
	assert_array(an.journal).is_equal(aus.journal)
