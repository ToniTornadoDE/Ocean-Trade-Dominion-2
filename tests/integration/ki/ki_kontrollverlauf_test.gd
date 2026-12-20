## KI im Kontrollverlauf (KI Story ki/015, GDD Regel 3, Regel 9, Edge Case "Kontrollverlauf oder Fork", AC-35, AC-36; TR-ki-003,
## TR-ki-005): Im Kontrollverlauf kommen nur Spielerkommandos aus dem Log, KI-Kommandos rechnet die KI im Fork neu. Fehlt ein
## Eingriff des Spielers, kann die KI anders handeln; das gehört zum Ergebnis. Integrationstest: Regeldaten-Dateien, echter
## Kern, Fake-Uhr und Fake-Speicher, echter [Kontrollverlauf] und echter [Nachweis]. Jeder Vergleich "gleich" oder "kein" hat
## einen Gegenlauf.
extends GdUnitTestSuite

const Szenarien := preload("res://tests/fixtures/ki-reederei/ki_szenarien.gd")

const KI: int = 2
const SPIELER: int = 1
const T_Z: int = 4000
const ZUG_S: int = 7200
const HALT_S: int = 7300
## Ende des Nachweis-Fensters (T_Z + FENSTER_S) und eine Sekunde danach für das Schließen.
const SCHLIESSEN_S: int = 7700
const KETTE_SCHIFF_S: int = 3000
const KETTE_BIS_S: int = 18_000
const FENSTER_S: int = 3600
const ART_KONTROLLE: StringName = &"kontrolle"
const TEXTE: String = "res://assets/data/darstellung/nachweis_texte.json"
## Phase 255 (Spielerkommandos) kommt nach Phase 60 (`ki_zug`).
const LINIE_SPIELER: int = Szenarien.LINIE_SPIELER


## Zugbild der KI: Offset des Zugs und die offene Welt-Ladung an Hafen 7 ([KiLage.welt_ladung]).
class Zuege:
	extends RefCounted
	var offset: Array[int] = []
	var offen_7: Array[int] = []
	var s0: int = 0

	func melden(b: int, lage: KiLage) -> void:
		if b != 2:
			return
		var n: int = 0
		for menge: Variant in (lage.welt_ladung.get(7, {}) as Dictionary).values():
			n += menge as int
		offset.append(lage.zeit_s - s0)
		offen_7.append(n)

	func offen_bei(zug_offset: int) -> int:
		var i: int = offset.find(zug_offset)
		return offen_7[i] if i >= 0 else -1


# `KV-1` als Szenario. [param mit_x] false ist der Referenzlauf, in dem X nie geschah: ohne X und ohne dessen Wirkung (den Seam
# bei +5000, siehe [method Szenarien.kv_1]). In beiden Läufen schickt Besitzer 1 bei +7200 `region_erschliessen(2)` (ID 0): ein
# übernommenes Spielerkommando in der Sekunde des KI-Zugs, für die Reihenfolge je Sekunde.
func _szenario(mit_x: bool) -> Szenarien.Szenario:
	var s: Szenarien.Szenario = Szenarien.kv_1()
	if not mit_x:
		s.spieler_kommandos = []
		var seams: Array[Dictionary] = []
		for seam: Dictionary in s.seams:
			if (seam["offset"] as int) != 5000:
				seams.append(seam)
		s.seams = seams
	s.spieler_kommandos.append({"offset": ZUG_S, "art": &"region_erschliessen", "nutzdaten": {Investitionen.NUTZ_REGION: 2}})
	return s


# Baut das Szenario [param s] (mit Nachweis und Fenster FENSTER_S) und rechnet den Hauptverlauf bis [param bis_s].
func _lauf(s: Szenarien.Szenario, bis_s: int) -> Array:
	var nachweis: Nachweis = Nachweis.new()
	s.vor_gruendung = func(a: EchterKernAufbau) -> void:
		var kb: Dictionary = Fracht30Lauf.klasse_b_lesen()
		kb["fenster_max_s"] = str(FENSTER_S)
		assert_bool(a.kern.klasse_b_uebernehmen(kb)).is_true()
		a.kern.nachweis_anmelden(nachweis)
		nachweis.planer_quelle_setzen(a.kern.kontroll_planer)
		nachweis.stellschrauben_setzen(a.befund.nachweis_stellschrauben)
		var pe: PrognoseEinstellungen = a.befund.prognose_einstellungen
		var pm: Array[int] = [pe.stufe_klein_pm, pe.stufe_mittel_pm, pe.stufe_gross_pm]
		nachweis.schwellen_quelle_setzen(func() -> Array[int]: return pm)
		nachweis.fenster_max_quelle_setzen(func() -> int: return FENSTER_S)
		var eingaben: NachweisFertigstellen.FertigEingaben = NachweisFertigstellen.FertigEingaben.new()
		eingaben.messpunkte_s = pe.messpunkte_s
		eingaben.bk_min = 1
		eingaben.erloes_grund = 1
		eingaben.n_je_klasse = [1]
		eingaben.kosten_tag_je_klasse = [1]
		nachweis.fertig_quelle_setzen(func() -> NachweisFertigstellen.FertigEingaben: return eingaben)
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	assert_array(l.a.startfehler).is_empty()
	var zuege: Zuege = Zuege.new()
	zuege.s0 = l.s0
	(l.a.system(&"ki") as KiReederei).lage_beobachter = zuege.melden
	Szenarien.laufen(l, s, bis_s)
	return [l, nachweis, zuege]


# Textform der Kommandos eines Besitzers im Log ab [param ab]: Offset, Art, Eingriffs-ID, Nutzdaten (mit `quelle`).
func _kommandos(log: KommandoLog, ab: int, besitzer: int, s0: int) -> Array[String]:
	var liste: Array[String] = []
	for i: int in range(ab, log.groesse()):
		var k: Kommando = log.eintrag(i)
		if k.besitzer == besitzer:
			liste.append("%d|%s|%d|%s" % [k.zeitstempel - s0, k.art, k.eingriff_id, str(k.nutzdaten)])
	return liste


func _haupt_log(l: Szenarien.Lauf) -> KommandoLog:
	return l.a.kern.get(&"_log") as KommandoLog


## Ein Kontrollverlauf mit seinem Fork, der KI-Kopie des Forks und deren Zugbild.
class Kontrolle:
	extends RefCounted
	var lauf: Kontrollverlauf = null
	var ki: KiReederei = null
	var zuege: Zuege = Zuege.new()
	var log: KommandoLog = null


# Der Kontrollverlauf ohne den Eingriff [param ohne] aus dem Zwischenstand bei +4000 (so baut ihn der Planer), gerechnet bis
# [param halt_s] (Offset). Er wird mit dem Log des Hauptverlaufs gespeist.
func _kontrolle(l: Szenarien.Lauf, ohne: int, halt_s: int, zwischenstand: int = 0) -> Kontrolle:
	var k: Kontrolle = Kontrolle.new()
	var z: KontrollVerwaltung.Zwischenstand = l.a.kern.kontroll_verwaltung().get(&"_zwischenstaende")[zwischenstand]
	var fork: KernFork = KernFork.erzeugen(ART_KONTROLLE, KernFork.KEIN_ERSATZ, z.fork.als_verlauf())
	for sys: Fachsystem in fork.systeme():
		if sys is KiReederei:
			k.ki = sys as KiReederei
	assert_object(k.ki).is_not_null()
	assert_bool(k.ki == l.a.system(&"ki")).is_false()
	k.zuege.s0 = l.s0
	k.ki.lage_beobachter = k.zuege.melden
	k.lauf = Kontrollverlauf.new(fork, _haupt_log(l), ohne, null)
	var halt: HaltMarke = HaltMarke.new()
	halt.t_s = l.s0 + halt_s
	assert_bool(k.lauf.rechnen(halt)).is_true()
	k.log = fork.get(&"_log") as KommandoLog
	return k


# AC-35: Hauptverlauf offen(7) 100 und region_erschliessen(5); Kontrollverlauf ohne X offen(7) 140 und linie_kaufen([5, 7], 0),
# abweichend vom Log; E und Log des Hauptverlaufs bleiben unverändert.
func test_ac35_kontrollverlauf_ohne_x_gibt_anderes_ki_kommando_als_das_log() -> void:
	var g: Array = _lauf(_szenario(true), HALT_S)
	var l: Szenarien.Lauf = g[0]
	assert_int(l.spieler_ergebnisse.size()).is_equal(2)
	for e: PruefErgebnis in l.spieler_ergebnisse:
		assert_str(String(e.grund)).is_equal("")
	assert_int(l.spieler_ergebnisse[0].eingriff_id).is_equal(1)
	assert_int(l.spieler_ergebnisse[1].eingriff_id).is_equal(0)
	assert_int(l.a.kern.kontroll_verwaltung().zwischenstand_anzahl()).is_equal(1)
	var haupt: Zuege = g[2]
	assert_int(haupt.offen_bei(ZUG_S)).is_equal(100)
	var haupt_ki: Array[String] = _kommandos(_haupt_log(l), 0, KI, l.s0)
	assert_str(haupt_ki[haupt_ki.size() - 1]).starts_with("7200|region_erschliessen|0|")
	assert_str(haupt_ki[haupt_ki.size() - 1]).contains("5")
	var log_laenge: int = l.a.kern.log_laenge()
	var fehler: int = l.a.kern.fehler_wert()
	var summe: String = l.a.summe()

	var k: Kontrolle = _kontrolle(l, 1, HALT_S)
	assert_int(k.zuege.offen_bei(ZUG_S)).is_equal(140)
	var fork_ki: Array[String] = _kommandos(k.log, 0, KI, l.s0)
	assert_str(fork_ki[fork_ki.size() - 1]).starts_with("7200|linie_kaufen|0|")
	assert_str(fork_ki[fork_ki.size() - 1]).contains("\"haefen\": [5, 7]")
	assert_str(fork_ki[fork_ki.size() - 1]).contains("\"stufe\": 0")
	# Abweichend vom Log, im selben Zug +7200; der Zug +3600 davor ist gleich.
	assert_str(fork_ki[fork_ki.size() - 1]).is_not_equal(haupt_ki[haupt_ki.size() - 1])
	assert_str(fork_ki[0]).is_equal(haupt_ki[0])
	assert_int(k.lauf.fork().fehler_wert()).is_equal(0)
	# Der Hauptverlauf bleibt unverändert: Log, E und P.
	assert_int(l.a.kern.log_laenge()).is_equal(log_laenge)
	assert_int(l.a.kern.fehler_wert()).is_equal(fehler)
	assert_str(l.a.summe()).is_equal(summe)
	# Gegenlauf Wirkung: Die Kontrolle hat die 140 TEU, der Hauptverlauf die 100 (der Vergleich unterscheidet).
	assert_int(haupt.offen_bei(ZUG_S)).is_not_equal(k.zuege.offen_bei(ZUG_S))


# AC-35: Das Kontrollergebnis gleicht dem Lauf, in dem X nie geschah (Referenzlauf), und nur der Referenzlauf mit X (Hauptverlauf)
# unterscheidet sich: dieselben KI-Kommandos mit denselben `quelle` wie im Referenzlauf.
func test_ac35_ki_kommandos_der_kontrolle_gleichen_dem_referenzlauf_ohne_x() -> void:
	var haupt: Array = _lauf(_szenario(true), HALT_S)
	var referenz: Array = _lauf(_szenario(false), HALT_S)
	var lh: Szenarien.Lauf = haupt[0]
	var lr: Szenarien.Lauf = referenz[0]
	var k: Kontrolle = _kontrolle(lh, 1, HALT_S)
	var ref_ki: Array[String] = _kommandos(_haupt_log(lr), 0, KI, lr.s0)
	assert_array(_kommandos(k.log, 0, KI, lh.s0)).is_equal(ref_ki)
	assert_int((referenz[2] as Zuege).offen_bei(ZUG_S)).is_equal(140)
	# Gegenlauf: Der Hauptverlauf mit X hat andere KI-Kommandos als der Referenzlauf.
	assert_array(_kommandos(_haupt_log(lh), 0, KI, lh.s0)).is_not_equal(ref_ki)


# AC-35: In der Sekunde +7200 läuft das neu berechnete KI-Kommando vor dem übernommenen Spielerkommando.
func test_ac35_je_sekunde_ki_kommando_vor_uebernommenem_spielerkommando() -> void:
	var l: Szenarien.Lauf = _lauf(_szenario(true), HALT_S)[0]
	var k: Kontrolle = _kontrolle(l, 1, HALT_S)
	var index_ki: int = -1
	var index_spieler: int = -1
	for i: int in k.log.groesse():
		var kommando: Kommando = k.log.eintrag(i)
		if kommando.zeitstempel - l.s0 != ZUG_S:
			continue
		if kommando.besitzer == KI:
			index_ki = i
		elif kommando.besitzer == SPIELER:
			index_spieler = i
	assert_int(index_ki).is_greater(-1)
	assert_int(index_spieler).is_greater(index_ki)
	assert_str(String(k.log.eintrag(index_ki).art)).is_equal("linie_kaufen")
	assert_str(String(k.log.eintrag(index_spieler).art)).is_equal("region_erschliessen")
	# Das übernommene Spielerkommando ist das aus dem Hauptverlauf (dasselbe Kommando mit ID 0); X fehlt.
	for i: int in k.log.groesse():
		var kommando: Kommando = k.log.eintrag(i)
		if kommando.besitzer == SPIELER:
			assert_bool(kommando.art == &"takt_setzen").is_false()
	# Gegenlauf: Mit dem Eingriff X im Kontrollverlauf (weggelassen wird eine unbekannte ID) steht X im Fork-Log.
	var mit_x: Kontrolle = _kontrolle(l, 99, HALT_S)
	var hat_x: bool = false
	for i: int in mit_x.log.groesse():
		if mit_x.log.eintrag(i).art == &"takt_setzen":
			hat_x = true
	assert_bool(hat_x).is_true()


# AC-35: Der Kontrollverlauf läuft im echten Kern über Planer und Nachweis (ohne Handbau); der Eintrag zu X ist fertig, E bleibt 0.
func test_ac35_nachweis_im_echten_kern_ursache_0_und_satz_nur_was() -> void:
	var g: Array = _lauf(_szenario(true), SCHLIESSEN_S)
	var l: Szenarien.Lauf = g[0]
	var nachweis: Nachweis = g[1]
	var eintrag: NachweisEintrag = nachweis.eintrag_finden(1)
	assert_object(eintrag).is_not_null()
	assert_bool(nachweis.fenster_freigegeben(l.s0 + T_Z)).is_true()
	assert_bool(eintrag.fertig).is_true()
	assert_str(String(eintrag.grund)).is_equal("")
	assert_int(eintrag.ursache).is_equal(0)
	assert_int(l.a.kern.fehler_wert()).is_equal(0)
	assert_str(String(eintrag.kommando_art)).is_equal("takt_setzen")
	# Der Satz nennt nur das Was: das Warum ist leer, der Satz ist der Satz ohne Warum.
	var sprache: NachweisSatz = NachweisSatz.aus_text(FileAccess.get_file_as_string(TEXTE))
	assert_object(sprache).is_not_null()
	var was: String = sprache.was(eintrag, "Startlinie")
	assert_str(was).is_not_empty()
	var warum: String = sprache.warum(eintrag.ursache, eintrag.ergebnis)
	assert_str(warum).is_empty()
	assert_str(sprache.satz(was, warum)).is_equal(sprache.satz(was, ""))
	assert_str(sprache.satz(was, warum)).contains(was)
	# Gegenlauf: Mit einer Ursache (1 teu) bekäme der Satz ein Warum und wäre ein anderer Satz.
	assert_str(sprache.satz(was, sprache.warum(1, 5))).is_not_equal(sprache.satz(was, warum))
	# Der Eintrag gehört X: kein Eintrag für die KI oder für das Spielerkommando mit ID 0.
	assert_int(nachweis.eintraege().size()).is_equal(1)


# AC-36: `KI-Kette` mit `schiff_kaufen(1, K)` von Besitzer 1 bei +3000 (Eingriff, `quelle` 8 388 608); ein Kontrollverlauf ohne
# dieses Kommando gibt den KI-Objekten dieselbe `quelle`; die KI zieht in beiden keinen Zufall.
# Abweichung vom GDD: Das Kommando trägt die Eingriffs-Anforderung, damit es eine ID hat und weggelassen werden kann (ID 0
# übernimmt der Kontrollverlauf immer); die Kasse von Besitzer 1 trägt den Kauf (7 200 000 von 10 000 000), kein Seam nötig.
func test_ac36_ki_objekte_haben_in_beiden_verlaeufen_dieselbe_quelle_ohne_zufall() -> void:
	var s: Szenarien.Szenario = Szenarien.ki_kette()
	s.spieler_kommandos = [{"offset": KETTE_SCHIFF_S, "art": &"schiff_kaufen",
			"nutzdaten": Szenarien.eingriff_nutzdaten(InvestitionenKauf.schiff_nutzdaten(1, 1))}]
	var l: Szenarien.Lauf = Szenarien.aufbauen(s)
	assert_array(l.a.startfehler).is_empty()
	Szenarien.laufen(l, s, KETTE_BIS_S)
	assert_int(l.spieler_ergebnisse.size()).is_equal(1)
	assert_str(String(l.spieler_ergebnisse[0].grund)).is_equal("")
	var eingriff: int = l.spieler_ergebnisse[0].eingriff_id
	assert_int(eingriff).is_not_equal(0)
	var haupt_log: KommandoLog = _haupt_log(l)
	var spieler_kauf: Kommando = null
	for i: int in haupt_log.groesse():
		if haupt_log.eintrag(i).besitzer == SPIELER and haupt_log.eintrag(i).art == &"schiff_kaufen":
			spieler_kauf = haupt_log.eintrag(i)
	assert_array(spieler_kauf.nutzdaten.get(KommandoDienst.NUTZ_NEUE_QUELLEN, [])).is_equal([8_388_608])
	var k: Kontrolle = _kontrolle(l, eingriff, KETTE_BIS_S)
	var haupt_ki: Array[String] = _kommandos(haupt_log, 0, KI, l.s0)
	var kontroll_ki: Array[String] = _kommandos(k.log, 0, KI, l.s0)
	# Zwei Double-Kommandos (+100, +200) und die fünf Züge.
	assert_int(haupt_ki.size()).is_equal(7)
	assert_array(kontroll_ki).is_equal(haupt_ki)
	for quelle: int in [20_971_522, 20_971_523, 20_971_524]:
		assert_bool(str(haupt_ki).contains(str(quelle))).is_true()
		assert_bool(str(kontroll_ki).contains(str(quelle))).is_true()
	# Gegenlauf: Das Spielerschiff steht im Hauptverlauf, im Kontrollverlauf fehlt es (ohne den Eingriff).
	assert_bool(str(_kommandos(haupt_log, 0, SPIELER, l.s0)).contains("8388608")).is_true()
	assert_array(_kommandos(k.log, 0, SPIELER, l.s0)).is_empty()
	# Kein Zufall der KI: weder Hauptverlauf noch Kontrollverlauf tragen die Kontoquelle der KI im Zufallszustand.
	var quelle_ki: int = Kennungen.konto_quelle(KI)
	assert_int(l.a.kern.zufall_zustand().letzter_index(quelle_ki, 30)).is_equal(-1)
	assert_int(k.lauf.fork().zufall_zustand().letzter_index(quelle_ki, 30)).is_equal(-1)
	# Gegenlauf: Eine Ziehung auf der Kontoquelle der KI wäre sichtbar.
	l.a.kern.zufall_ziehen(quelle_ki, 30, 0)
	assert_int(l.a.kern.zufall_zustand().letzter_index(quelle_ki, 30)).is_equal(0)
