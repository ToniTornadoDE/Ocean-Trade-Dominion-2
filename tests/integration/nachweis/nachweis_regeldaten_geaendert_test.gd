## Nachweis Story 028: Änderung der Klasse-A-Regeldaten zwischen Zwischenstand und Rechnung (GDD nachweis.md AC-59 erster Satz,
## Regel 12; TR-nachweis-009). Kern und Fachsysteme sind echt ([EchterKernAufbau]); Uhr, Scheibe und Speicher sind Fakes. Der echte
## [Nachweis] hängt wie beim Host am Kern. Den Wechsel der Regeldaten stellt ein Stand mit anderer `regeldaten_version` her, den der
## Kern über `laden_starten` einliest (ADR-0006 §3, Simulationskern Story 041).
extends GdUnitTestSuite

const SPIELER: int = 1
const FENSTER_S: int = 28_800
const VORLAUF_S: int = 86_400
const SCHRITT_S: int = 3_600
const GRUND: StringName = &"regeldaten_geaendert"

var _a: EchterKernAufbau
var _nachweis: Nachweis
var _eingaben: NachweisFertigstellen.FertigEingaben


func before_test() -> void:
	_eingaben = NachweisFertigstellen.FertigEingaben.new()
	_a = EchterKernAufbau.bauen()
	assert_array(_a.startfehler).is_empty()
	var kb: Dictionary = Fracht30Lauf.klasse_b_lesen()
	kb["fenster_max_s"] = str(FENSTER_S)
	assert_bool(_a.kern.klasse_b_uebernehmen(kb)).is_true()
	_nachweis = Nachweis.new()
	_a.kern.nachweis_anmelden(_nachweis)
	_nachweis.planer_quelle_setzen(_a.kern.kontroll_planer)
	_nachweis.stellschrauben_setzen(_a.befund.nachweis_stellschrauben)
	var p: PrognoseEinstellungen = _a.befund.prognose_einstellungen
	var pm: Array[int] = [p.stufe_klein_pm, p.stufe_mittel_pm, p.stufe_gross_pm]
	_nachweis.fenster_max_quelle_setzen(func() -> int: return FENSTER_S)
	_nachweis.schwellen_quelle_setzen(func() -> Array[int]: return pm)
	_eingaben.messpunkte_s = p.messpunkte_s
	_eingaben.bk_min = 1
	_eingaben.erloes_grund = 1
	_eingaben.n_je_klasse = [1]
	_eingaben.kosten_tag_je_klasse = [1]
	_nachweis.fertig_quelle_setzen(func() -> NachweisFertigstellen.FertigEingaben: return _eingaben)
	assert_bool(_a.gruenden()).is_true()
	_a.bestuecken()
	_a.abarbeiten()
	_a.live(VORLAUF_S, SCHRITT_S)


## Ein Eingriff E (Takt der Linie auf `stufe`) zur aktuellen Spielzeit; er eröffnet ein Fenster.
func _eingriff(stufe: int) -> PruefErgebnis:
	var k: Kommando = Kommando.new()
	k.art = Liniennetz.ART_TAKT_SETZEN
	k.besitzer = SPIELER
	k.nutzdaten = {Liniennetz.NUTZ_LINIE: EchterKernAufbau.LINIE, Liniennetz.NUTZ_STUFE: stufe, KommandoDienst.NUTZ_EINGRIFF: true}
	return _a.kern.zwischenstand_ablauf().senden(k, _a.kern.spielzeit_s())


## Rechnet bis zur Fenstergrenze + 1 Sekunde: der Kern schließt das Fenster, der Nachweis gibt es frei.
func _fenster_schliessen() -> void:
	_a.uhr.vorwaerts(FENSTER_S + 1)
	_a.kern.zeit_pruefen()
	_a.kern.auf_zielzeit_vorruecken()
	_a.abarbeiten()


## Der Abschnitt `fenster`, den der Kern beim Verstecken des Tabs in den Platz schreibt, durch den Wertbaum-Kodierer gelesen.
func _fenster_aus_platz() -> Dictionary:
	_a.kern.sichtbarkeit_setzen(false)
	var name: StringName = &"A" if _a.speicher.platz_nummer(&"A") >= _a.speicher.platz_nummer(&"B") else &"B"
	var roh: Array = bytes_to_var(_a.speicher.platz_bytes(name)) as Array
	_a.kern.sichtbarkeit_setzen(true)
	var abschnitt: Dictionary = (roh[0] as Dictionary)[String(Kern.FENSTER_SCHLUESSEL)] as Dictionary
	var kodiert: WertbaumKodierer.Ergebnis = WertbaumKodierer.kodieren(abschnitt)
	assert_bool(kodiert.ok).override_failure_message(kodiert.fehler_text).is_true()
	var gelesen: WertbaumDekodierer.Ergebnis = WertbaumDekodierer.dekodieren(kodiert.bytes)
	assert_bool(gelesen.ok).is_true()
	return gelesen.wert as Dictionary


## Lädt den eigenen Stand des Kerns mit der Regeldaten-Version `version` (dem Build entspricht `befund.regeln.version()`).
func _laden_mit_version(version: int, journal: Array[Kommando] = []) -> void:
	var eintraege: Array[JournalWiedergabe.Eintrag] = []
	var stand: LadeStand = _a.stand_sichern()
	for k: Kommando in journal:
		eintraege.append(JournalWiedergabe.Eintrag.aus_kommando(stand.log_ende + eintraege.size(), stand.kopf.journal_basis, k))
	stand.eintraege = eintraege
	stand.kopf.regeldaten_version = version
	# Der Platz trägt die Fenster (Abschnitt `fenster`: Kern, Nachweis, Kontrolle); `stand_sichern` füllt sie nicht.
	var fenster: Dictionary = _fenster_aus_platz()
	stand.fenster_kern = (fenster["kern"] as Array).duplicate(true)
	stand.fensterdaten = (fenster["nachweis"] as Dictionary).duplicate(true)
	stand.fenster_kontrolle = (fenster["kontrolle"] as Dictionary).duplicate(true)
	assert_bool(_a.kern.laden_starten(func() -> LadeStand: return stand)).is_true()
	_a.speicher.ausliefern()
	_a.abarbeiten()
	assert_str(String(_a.kern.lade_grund())).is_equal("")


## AC-1, Kernseite: Nach dem Laden mit anderen Regeldaten bleibt E1 im Nachweis, und der Kern hat den Verwurf am richtigen
## Fenster mit Grund "Regeln geändert" gemeldet. Der Auftrag gilt in den geladenen Fensterdaten als erledigt.
func test_ac1_kern_meldet_regeldaten_geaendert_am_fenster_von_e1() -> void:
	var e1: PruefErgebnis = _eingriff(2)
	assert_bool(e1.angenommen).is_true()
	var t_z: int = _a.kern.spielzeit_s()
	_a.live(1_000, 100)
	_laden_mit_version(_a.befund.regeln.version() + 1)
	assert_object(_nachweis.eintrag_finden(e1.eingriff_id)).is_not_null()
	var fenster: NachweisFenster = _nachweis.fenster_zu(t_z)
	assert_object(fenster).is_not_null()
	if fenster == null:
		return
	assert_str(String(fenster.kontrollgruende.get(e1.eingriff_id, &""))).is_equal(String(GRUND))
	assert_bool(fenster.auftrag_offen(e1.eingriff_id)).is_false()
	assert_bool(fenster.alle_auftraege_erledigt()).is_true()


## AC-1: E1 lautet "nicht ermittelt (Regeln geändert)" ohne Stufe und Betrag, und das Fenster wird freigegeben. Die Zeit läuft
## dazu über das Fensterende hinaus.
func test_ac1_regeldaten_geaendert_vor_der_rechnung_ergibt_regeln_geaendert() -> void:
	var e1: PruefErgebnis = _eingriff(2)
	assert_bool(e1.angenommen).is_true()
	var t_z: int = _a.kern.spielzeit_s()
	_a.live(1_000, 100)
	assert_bool(_nachweis.fenster_freigegeben(t_z)).is_false()
	_laden_mit_version(_a.befund.regeln.version() + 1)
	_fenster_schliessen()
	assert_bool(_nachweis.fenster_freigegeben(t_z)).is_true()
	var eintrag: NachweisEintrag = _nachweis.eintrag_finden(e1.eingriff_id)
	assert_object(eintrag).is_not_null()
	if eintrag == null:
		return
	assert_str(String(eintrag.grund)).is_equal(String(GRUND))
	assert_int(eintrag.ergebnis).is_equal(0)
	assert_int(eintrag.sp).is_equal(0)
	assert_int(eintrag.se).is_equal(0)
	assert_int(eintrag.abstand).is_equal(0)
	assert_int(eintrag.vergleich).is_equal(9)
	assert_bool(eintrag.fuer_trefferquote).is_false()
	assert_bool(eintrag.hat_prognose).is_false()


## AC-1 über den Journal-Weg: Das Kernfenster ist beim Einspielen des Journals unter neuen Regeldaten geschlossen (der Kern baut es
## neu auf und stellt es nicht aus dem Platz her). Ein Journal-Kommando mit Eingriff, das die neuen Regeln ablehnen, meldet der Kern
## deshalb mit dem t_z des Eingriffs. Das Fenster gibt ohne Hauptwert frei, E1 trägt "Regeln geändert".
func test_ac1_verworfenes_journal_kommando_unter_neuen_regeln_gibt_fenster_ohne_hauptwert_frei() -> void:
	var e1: PruefErgebnis = _eingriff(2)
	assert_bool(e1.angenommen).is_true()
	var t_z: int = _a.kern.spielzeit_s()
	_a.live(1_000, 100)
	var verworfen: Kommando = Kommando.new()
	verworfen.art = Liniennetz.ART_TAKT_SETZEN
	verworfen.besitzer = SPIELER
	verworfen.zeitstempel = t_z
	verworfen.eingriff_id = e1.eingriff_id
	verworfen.nutzdaten = {Liniennetz.NUTZ_LINIE: 987_654, Liniennetz.NUTZ_STUFE: 2, KommandoDienst.NUTZ_EINGRIFF: true}
	var journal: Array[Kommando] = [verworfen]
	_laden_mit_version(_a.befund.regeln.version() + 1, journal)
	# Beleg, dass der Journal-Weg lief: Der Stand trägt kein Log, das Kommando steht als einziger Eintrag (verworfen) im Log.
	assert_int(_a.kern.log_laenge()).is_equal(1)
	var fenster: NachweisFenster = _nachweis.fenster_zu(t_z)
	assert_object(fenster).is_not_null()
	if fenster == null:
		return
	assert_bool(fenster.ist_gesichert()).is_false()
	assert_bool(_nachweis.fenster_freigegeben(t_z)).is_true()
	var eintrag: NachweisEintrag = _nachweis.eintrag_finden(e1.eingriff_id)
	assert_object(eintrag).is_not_null()
	if eintrag != null:
		assert_str(String(eintrag.grund)).is_equal(String(GRUND))


## AC-2: Ein vor dem Laden freigegebenes Fenster behält seine Ergebnisse, auch wenn die Regeldaten wechseln.
func test_ac2_freigegebenes_fenster_behaelt_ergebnisse_nach_geaenderten_regeldaten() -> void:
	var e0: PruefErgebnis = _eingriff(2)
	assert_bool(e0.angenommen).is_true()
	var t_alt: int = _a.kern.spielzeit_s()
	_fenster_schliessen()
	assert_bool(_nachweis.fenster_freigegeben(t_alt)).is_true()
	var alt: NachweisEintrag = _nachweis.eintrag_finden(e0.eingriff_id)
	assert_object(alt).is_not_null()
	if alt == null:
		return
	var grund_vorher: String = String(alt.grund)
	var ergebnis_vorher: int = alt.ergebnis
	var fertig_vorher: bool = alt.fertig
	_laden_mit_version(_a.befund.regeln.version() + 1)
	assert_bool(_nachweis.fenster_freigegeben(t_alt)).is_true()
	var danach: NachweisEintrag = _nachweis.eintrag_finden(e0.eingriff_id)
	assert_object(danach).is_not_null()
	if danach == null:
		return
	assert_str(String(danach.grund)).is_equal(grund_vorher)
	assert_int(danach.ergebnis).is_equal(ergebnis_vorher)
	assert_bool(danach.fertig).is_equal(fertig_vorher)
	assert_int(_nachweis.eintraege().size()).is_equal(1)
