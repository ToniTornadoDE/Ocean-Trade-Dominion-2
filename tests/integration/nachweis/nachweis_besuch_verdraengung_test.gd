## Nachweis Story 026: Neuer Besuch während „Wird gerechnet“ und Verdrängung (GDD nachweis.md AC-54, AC-76; TR-nachweis-007,
## TR-nachweis-016; ADR-0006 §3). Kern und Fachsysteme sind echt ([EchterKernAufbau]); Uhr, Scheibe und Speicher sind Fakes.
## Der echte [Nachweis] hängt wie beim Host am Kern. `nachweis_vorlauf_us` ist 1 µs: Nach neun Tagen Abwesenheit rechnet nur der
## erste Kontrollverlauf im Vorlauf, der Rest bleibt offen („Wird gerechnet“), bis die Bilder weiterlaufen. Neue Eingriffe
## entstehen ohne Bild dazwischen, damit der Kontrollrechner nicht heimlich weiterrechnet.
extends GdUnitTestSuite

const SPIELER: int = 1
const VORLAUF_S: int = 86_400
const SCHRITT_S: int = 3_600
const NEUN_TAGE_S: int = 9 * 86_400
## Abwesenheit über `fenster_min_s` (21 600) und unter `fenster_max_s`: Die bestätigte Zielzeit begrenzt das Fenster.
const KURZ_S: int = 30_000
const FENSTER_MAX_S: int = 172_800
const KONTINGENT_KLEIN_US: int = 1
const BILD_GRENZE: int = 200_000
## Dauer der Pause zwischen zwei Besuchen (mehr als `besuch_pause_s`); jeder Besuch öffnet mit seinem Eingriff ein eigenes Fenster.
const ABSTAND_S: int = 600

var _eingaben: NachweisFertigstellen.FertigEingaben


## Nachweis, der die Reihenfolge der Kontrollverläufe mitschreibt: je Start und je Halt das Fenster (`t_z`).
class Spur extends Nachweis:
	var gestartet_folge: Array[int] = []
	var halt_folge: Array[int] = []

	func kontrolle_gestartet(t_z: int, ohne_eingriff: int, versuch: int) -> void:
		gestartet_folge.append(t_z)
		super.kontrolle_gestartet(t_z, ohne_eingriff, versuch)

	func kontrolle_am_halt(t_z: int, ohne_eingriff: int, t_ende: int, sichten: LesesichtRegister) -> void:
		halt_folge.append(t_z)
		super.kontrolle_am_halt(t_z, ohne_eingriff, t_ende, sichten)


## Ein Lauf: Kern, Nachweis und die Eingriffe je Fenster.
class Lauf extends RefCounted:
	var a: EchterKernAufbau
	var nachweis: Spur
	var f1: int = -1
	var e1: PruefErgebnis = null
	var e2: PruefErgebnis = null


func before_test() -> void:
	_eingaben = NachweisFertigstellen.FertigEingaben.new()


## Klasse-A-Grenzen des Kerns aus der Fixture (der Host ruft `kontroll_grenzen_setzen` im Produktivstart noch nicht, siehe Story).
func _klasse_a() -> Dictionary:
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary
	return daten["klasse_a"] as Dictionary


func _lauf() -> Lauf:
	var l: Lauf = Lauf.new()
	l.a = EchterKernAufbau.bauen()
	assert_array(l.a.startfehler).is_empty()
	var klasse_a: Dictionary = _klasse_a()
	l.a.kern.kontroll_grenzen_setzen(Ganzzahl.lesen(klasse_a["zwischenstand_max"]).wert,
			Ganzzahl.lesen(klasse_a["kontroll_versuche_max"]).wert)
	var kb: Dictionary = Fracht30Lauf.klasse_b_lesen()
	kb["nachweis_vorlauf_us"] = str(KONTINGENT_KLEIN_US)
	assert_bool(l.a.kern.klasse_b_uebernehmen(kb)).is_true()
	l.nachweis = Spur.new()
	l.a.kern.nachweis_anmelden(l.nachweis)
	l.nachweis.planer_quelle_setzen(l.a.kern.kontroll_planer)
	l.nachweis.stellschrauben_setzen(l.a.befund.nachweis_stellschrauben)
	var p: PrognoseEinstellungen = l.a.befund.prognose_einstellungen
	var pm: Array[int] = [p.stufe_klein_pm, p.stufe_mittel_pm, p.stufe_gross_pm]
	l.nachweis.fenster_max_quelle_setzen(func() -> int: return FENSTER_MAX_S)
	l.nachweis.schwellen_quelle_setzen(func() -> Array[int]: return pm)
	_eingaben.messpunkte_s = p.messpunkte_s
	_eingaben.bk_min = 1
	_eingaben.erloes_grund = 1
	_eingaben.n_je_klasse = [1]
	_eingaben.kosten_tag_je_klasse = [1]
	l.nachweis.fertig_quelle_setzen(func() -> NachweisFertigstellen.FertigEingaben: return _eingaben)
	assert_bool(l.a.gruenden()).is_true()
	l.a.bestuecken()
	# Fünf Schiffe auf der Linie, damit `schiffszahl_setzen` auf 3 mindert (der Aufbau legt nur eines an).
	var schiffe: SchiffeSystem = l.a.system(&"schiffe") as SchiffeSystem
	for nr: int in range(2, 6):
		schiffe.api().schiff_anlegen(SPIELER * 8388608 + nr, SPIELER, EchterKernAufbau.HEIMATHAFEN, EchterKernAufbau.KLASSE_K)
	schiffe.schiffszahl_teilwirkung(SPIELER, EchterKernAufbau.LINIE, 5)
	l.a.abarbeiten()
	l.a.live(VORLAUF_S, SCHRITT_S)
	return l


func _takt(l: Lauf, stufe: int) -> PruefErgebnis:
	var k: Kommando = Kommando.new()
	k.art = Liniennetz.ART_TAKT_SETZEN
	k.besitzer = SPIELER
	k.nutzdaten = {Liniennetz.NUTZ_LINIE: EchterKernAufbau.LINIE, Liniennetz.NUTZ_STUFE: stufe, KommandoDienst.NUTZ_EINGRIFF: true}
	return l.a.kern.zwischenstand_ablauf().senden(k, l.a.kern.spielzeit_s())


func _schiffszahl(l: Lauf) -> PruefErgebnis:
	var k: Kommando = Kommando.new()
	k.art = SchiffeSystem.ART_SCHIFFSZAHL_SETZEN
	k.besitzer = SPIELER
	k.nutzdaten = {SchiffeSystem.NUTZ_LINIE: EchterKernAufbau.LINIE, SchiffeSystem.NUTZ_SOLL: 3, KommandoDienst.NUTZ_EINGRIFF: true}
	return l.a.kern.zwischenstand_ablauf().senden(k, l.a.kern.spielzeit_s())


## F1 mit E1 und E2 (eine Minute später), dann neun Tage Abwesenheit; die Bilder laufen bis zum ersten in Live. Danach steht F1 mit
## fertigem Verlauf von E1 auf „Wird gerechnet“, die Verläufe von E2 und ohne alle sind offen.
func _f1_wird_gerechnet() -> Lauf:
	var l: Lauf = _lauf()
	l.f1 = l.a.kern.spielzeit_s()
	l.e1 = _takt(l, 2)
	assert_bool(l.e1.angenommen).is_true()
	l.a.live(60, 60)
	l.e2 = _schiffszahl(l)
	assert_bool(l.e2.angenommen).is_true()
	l.a.kern.sichtbarkeit_setzen(false)
	l.a.uhr.vorwaerts(NEUN_TAGE_S)
	l.a.kern.sichtbarkeit_setzen(true)
	var n: int = 0
	while l.a.kern.arbeit_offen() and l.a.kern.zustand() != &"live" and n < BILD_GRENZE:
		l.a.kern.bild()
		n += 1
	assert_int(n).is_less(BILD_GRENZE)
	return l


## Neuer Besuch: Tab verstecken, [constant ABSTAND_S] vergehen, Tab zeigen und die Spielzeit vorrücken, ohne ein Bild zu
## rechnen: Der Kontrollrechner bleibt stehen. Ein Besuch trägt höchstens einen Zwischenstand.
func _neuer_besuch(l: Lauf) -> void:
	l.a.kern.sichtbarkeit_setzen(false)
	l.a.uhr.vorwaerts(ABSTAND_S)
	l.a.kern.sichtbarkeit_setzen(true)
	l.a.kern.zeit_pruefen()
	l.a.kern.auf_zielzeit_vorruecken()


func _sicht(l: Lauf) -> NachweisLesesicht:
	var port: LesesichtPort = l.a.kern.lesesicht_port()
	return port.nachweis_lesen(port.snapshot()) as NachweisLesesicht


func _fenster_sicht(sicht: NachweisLesesicht, t_z: int) -> NachweisLesesicht.FensterSicht:
	for f: NachweisLesesicht.FensterSicht in sicht.fenster:
		if f.beginn_s == t_z:
			return f
	return null


func _offen(l: Lauf, t_z: int) -> Array[int]:
	var ids: Array[int] = []
	for a: KontrollAuftrag in l.a.kern.kontroll_verwaltung().offene_in_reihenfolge():
		if a.t_z == t_z:
			ids.append(a.eingriff_id)
	return ids


## AC-1 (GDD AC-54): F1 steht auf „Wird gerechnet“, ein neuer Eingriff E4 wird angenommen und öffnet F2; die Lesesicht führt F1
## (ohne Ergebnisse) vor F2, und F1 rechnet zuerst weiter.
func test_ac1_neuer_eingriff_waehrend_wird_gerechnet_oeffnet_f2_und_f1_rechnet_zuerst() -> void:
	var l: Lauf = _f1_wird_gerechnet()
	var f1: NachweisFenster = l.nachweis.fenster_zu(l.f1)
	assert_int(f1.zustand).is_equal(NachweisZustand.Wert.WIRD_GERECHNET)
	assert_int(l.nachweis.fenster_anzahl()).is_equal(1)
	var e4: PruefErgebnis = _takt(l, 3)
	assert_str(String(e4.grund)).is_equal("")
	assert_bool(e4.angenommen).is_true()
	var f2_t: int = l.a.kern.spielzeit_s()
	assert_int(l.nachweis.fenster_anzahl()).is_equal(2)
	assert_object(l.nachweis.fenster_zu(f2_t)).is_not_null()
	assert_int(l.nachweis.fenster_zu(l.f1).zustand).is_equal(NachweisZustand.Wert.WIRD_GERECHNET)
	var sicht: NachweisLesesicht = _sicht(l)
	assert_int(sicht.fenster.size()).is_equal(2)
	assert_int(sicht.fenster[0].beginn_s).is_equal(l.f1)
	assert_int(sicht.fenster[1].beginn_s).is_equal(f2_t)
	assert_int(sicht.fenster[0].zustand).is_equal(NachweisZustand.Wert.WIRD_GERECHNET)
	assert_bool(sicht.fenster[0].ergebnisse_da).is_false()
	# F1 rechnet zuerst: Solange ein Verlauf von F1 offen ist, ist keiner von F2 gestartet oder fertig.
	var reihenfolge: Array[int] = []
	for a: KontrollAuftrag in l.a.kern.kontroll_verwaltung().offene_in_reihenfolge():
		reihenfolge.append(a.t_z)
	assert_array(reihenfolge).is_equal([l.f1, l.f1, f2_t])
	var n: int = 0
	while l.a.kern.arbeit_offen() and not l.nachweis.fenster_freigegeben(l.f1) and n < BILD_GRENZE:
		l.a.kern.bild()
		n += 1
		# Solange F1 rechnet, hat F2 weder Wert noch Grund: Sein Verlauf läuft bis zum Fensterende und kommt nach F1.
		if not l.nachweis.fenster_freigegeben(l.f1):
			assert_array(_offen(l, f2_t)).is_equal([e4.eingriff_id])
	assert_int(n).is_less(BILD_GRENZE)
	assert_bool(l.nachweis.fenster_freigegeben(l.f1)).is_true()
	assert_bool(l.nachweis.fenster_freigegeben(f2_t)).is_false()
	# Tatsächliche Laufreihenfolge: Die Halte von F1 (E2, ohne alle) kommen, kein Start oder Halt von F2 davor.
	var halte_f1: int = 0
	for t_z: int in l.nachweis.halt_folge:
		assert_int(t_z).is_equal(l.f1)
		halte_f1 += 1
	assert_int(halte_f1).is_greater(0)
	var starts_ab: int = l.nachweis.gestartet_folge.rfind(l.f1)
	assert_int(starts_ab).is_greater_equal(0)
	assert_bool(l.nachweis.gestartet_folge.slice(0, starts_ab + 1).has(f2_t)).is_false()
	var fertig: NachweisLesesicht = _sicht(l)
	assert_bool(fertig.fenster[0].ergebnisse_da).is_true()
	assert_bool(fertig.fenster[1].ergebnisse_da).is_false()


## AC-2 (GDD AC-76): F1 (E1 fertig, E2 und ohne alle offen) und F2 (E3 offen); ein neuer Eingriff E5 verdrängt F1.
func test_ac2_dritter_zwischenstand_verdraengt_f1_und_gibt_dessen_ergebnisse_frei() -> void:
	var l: Lauf = _f1_wird_gerechnet()
	var e3: PruefErgebnis = _takt(l, 3)
	assert_bool(e3.angenommen).is_true()
	var f2_t: int = l.a.kern.spielzeit_s()
	_neuer_besuch(l)
	var v: KontrollVerwaltung = l.a.kern.kontroll_verwaltung()
	assert_array(_offen(l, l.f1)).is_equal([l.e2.eingriff_id, 0])
	assert_array(_offen(l, f2_t)).is_equal([e3.eingriff_id])
	assert_int(v.zwischenstand_anzahl()).is_equal(2)
	var f1_vorher: NachweisEintrag = l.nachweis.eintrag_finden(l.e1.eingriff_id)
	assert_bool(f1_vorher.fertig).is_false()
	assert_bool(l.nachweis.fenster_freigegeben(l.f1)).is_false()
	var e5: PruefErgebnis = _takt(l, 2)
	assert_str(String(e5.grund)).is_equal("")
	assert_bool(e5.angenommen).is_true()
	var f3_t: int = l.a.kern.spielzeit_s()
	assert_object(l.nachweis.fenster_zu(f3_t)).is_not_null()
	var zeiten: Array[int] = v.zwischenstand_zeiten()
	assert_array(zeiten).is_equal([f2_t, f3_t])
	assert_array(_offen(l, l.f1)).is_empty()
	# F1: E2 und der Verlauf ohne alle lauten „Zwischenstand fehlt“, E1 behält seinen Wert, alles liegt gemeinsam frei.
	assert_bool(l.nachweis.fenster_freigegeben(l.f1)).is_true()
	var grund: StringName = NachweisEintrag.GRUND_ZWISCHENSTAND_FEHLT
	assert_str(String(l.nachweis.kontrollgrund(l.f1, l.e2.eingriff_id))).is_equal(String(grund))
	assert_str(String(l.nachweis.kontrollgrund(l.f1, 0))).is_equal(String(grund))
	assert_object(l.nachweis.kontrollwert(l.f1, l.e1.eingriff_id)).is_not_null()
	assert_object(l.nachweis.kontrollwert(l.f1, l.e2.eingriff_id)).is_null()
	assert_str(String(l.nachweis.eintrag_finden(l.e2.eingriff_id).grund)).is_equal(String(grund))
	var e1: NachweisEintrag = l.nachweis.eintrag_finden(l.e1.eingriff_id)
	assert_str(String(e1.grund)).is_equal("")
	assert_bool(e1.fertig).is_true()
	var sicht: NachweisLesesicht = _sicht(l)
	var f1s: NachweisLesesicht.FensterSicht = _fenster_sicht(sicht, l.f1)
	assert_object(f1s).is_not_null()
	assert_bool(f1s.ergebnisse_da).is_true()
	assert_int(f1s.zeilen.size()).is_greater(0)
	# Die Fenster F2 und F3 stehen noch offen.
	assert_bool(l.nachweis.fenster_freigegeben(f2_t)).is_false()
	assert_array(_offen(l, f2_t)).is_equal([e3.eingriff_id])
	# F2 trägt weder Wert noch Grund: Sein Auftrag ist offen und von der Verdrängung unberührt.
	assert_object(l.nachweis.kontrollwert(f2_t, e3.eingriff_id)).is_null()
	assert_str(String(l.nachweis.kontrollgrund(f2_t, e3.eingriff_id))).is_equal("")
	assert_str(String(l.nachweis.eintrag_finden(e3.eingriff_id).grund)).is_equal("")


## Ergänzung zu AC-2 ohne Abwesenheit: Kein Verlauf von F1 ist fertig, als E5 F1 verdrängt. Der Eingriff E3 des nächsten Besuchs hat den
## Hauptwert von F1 schon gesichert (Form (b)); alle Aufträge von F1 lauten „Zwischenstand fehlt“, F1 gibt gemeinsam frei.
func test_verdraengung_ohne_fertigen_verlauf_gibt_f1_mit_grund_frei() -> void:
	var l: Lauf = _lauf()
	l.f1 = l.a.kern.spielzeit_s()
	l.e1 = _takt(l, 2)
	assert_bool(l.e1.angenommen).is_true()
	l.a.live(60, 60)
	l.e2 = _schiffszahl(l)
	assert_bool(l.e2.angenommen).is_true()
	_neuer_besuch(l)
	var e3: PruefErgebnis = _takt(l, 3)
	assert_bool(e3.angenommen).is_true()
	var f2_t: int = l.a.kern.spielzeit_s()
	_neuer_besuch(l)
	assert_bool(l.nachweis.fenster_zu(l.f1).ist_gesichert()).is_true()
	assert_bool(l.nachweis.fenster_freigegeben(l.f1)).is_false()
	var e5: PruefErgebnis = _takt(l, 2)
	assert_bool(e5.angenommen).is_true()
	assert_array(l.a.kern.kontroll_verwaltung().zwischenstand_zeiten()).is_equal([f2_t, l.a.kern.spielzeit_s()])
	assert_array(_offen(l, l.f1)).is_empty()
	assert_bool(l.nachweis.fenster_freigegeben(l.f1)).is_true()
	var grund: StringName = NachweisEintrag.GRUND_ZWISCHENSTAND_FEHLT
	for id: int in [l.e1.eingriff_id, l.e2.eingriff_id]:
		assert_str(String(l.nachweis.eintrag_finden(id).grund)).is_equal(String(grund))
		assert_str(String(l.nachweis.kontrollgrund(l.f1, id))).is_equal(String(grund))
	assert_str(String(l.nachweis.kontrollgrund(l.f1, 0))).is_equal(String(grund))
	var f1s: NachweisLesesicht.FensterSicht = _fenster_sicht(_sicht(l), l.f1)
	assert_object(f1s).is_not_null()
	if f1s != null:
		assert_bool(f1s.ergebnisse_da).is_true()
	assert_bool(l.nachweis.fenster_freigegeben(f2_t)).is_false()


## Weg mit festem Ende: Eine kurze Abwesenheit (unter `fenster_max_s`) bestätigt die Zielzeit, F1 hat dann ein festes Ende. Der
## nächste Eingriff schließt F1 an diesem Ende (Form (a)); die Verdrängung durch E5 gibt F1 danach gemeinsam frei.
func test_verdraengung_nach_festem_fensterende_gibt_f1_frei() -> void:
	var l: Lauf = _lauf()
	l.f1 = l.a.kern.spielzeit_s()
	l.e1 = _takt(l, 2)
	assert_bool(l.e1.angenommen).is_true()
	l.a.live(60, 60)
	l.e2 = _schiffszahl(l)
	assert_bool(l.e2.angenommen).is_true()
	l.a.kern.sichtbarkeit_setzen(false)
	l.a.uhr.vorwaerts(KURZ_S)
	l.a.kern.sichtbarkeit_setzen(true)
	l.a.kern.zeit_pruefen()
	var n: int = 0
	while l.a.kern.arbeit_offen() and n < BILD_GRENZE:
		l.a.kern.bild()
		n += 1
	assert_int(n).is_less(BILD_GRENZE)
	l.a.speicher.ausliefern()
	l.a.abarbeiten()
	var f1: NachweisFenster = l.nachweis.fenster_zu(l.f1)
	assert_bool(f1.ende_fest()).is_true()
	# Das Nachholen endet genau am festen Ende; geschlossen und gesichert wird erst mit dem nächsten Eingriff.
	var e3: PruefErgebnis = _takt(l, 3)
	assert_bool(e3.angenommen).is_true()
	assert_bool(l.nachweis.fenster_zu(l.f1).ist_gesichert()).is_true()
	var f2_t: int = l.a.kern.spielzeit_s()
	_neuer_besuch(l)
	var e5: PruefErgebnis = _takt(l, 2)
	assert_bool(e5.angenommen).is_true()
	assert_array(l.a.kern.kontroll_verwaltung().zwischenstand_zeiten()).is_equal([f2_t, l.a.kern.spielzeit_s()])
	assert_array(_offen(l, l.f1)).is_empty()
	assert_bool(l.nachweis.fenster_freigegeben(l.f1)).is_true()
	assert_str(String(l.nachweis.kontrollgrund(l.f1, l.e2.eingriff_id))).is_equal(String(NachweisEintrag.GRUND_ZWISCHENSTAND_FEHLT))
	assert_bool(l.nachweis.fenster_freigegeben(f2_t)).is_false()
