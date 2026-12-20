## Determinismus der KI-Reederei im echten Kern (KI Story ki/014, GDD Regel 9, AC-30, AC-31; TR-ki-005, TR-ki-003):
## `KI-Lauf` (8 Tage, 192 Züge) zweimal gleich, live gleich Nachholen in Zeitscheiben, auch mit Tab-Schließen bei +100 000
## und +400 000 (Speichern, neuer Kern, Laden, Nachholen). Integrationstest: Regeldaten-Dateien, echter Kern, Fake-Uhr und
## Fake-Speicher. Jeder Vergleich "gleich" hat einen Gegenlauf, der zeigt, dass eine echte Abweichung erkannt wird.
##
## Das Zufallsprotokoll ist der [ZufallZustand] des Kerns (letzter Index je Quelle und Ereignisart): Die KI besitzt keine
## Zufallsquelle; zöge sie, stünde ein Eintrag mit der Kontoquelle ihres Besitzers im Zustand.
extends GdUnitTestSuite

const Szenarien := preload("res://tests/fixtures/ki-reederei/ki_szenarien.gd")

const KI: int = 2
const DAUER_S: int = 8 * 86_400
const TAKT_S: int = 3600
## Züge von +3600 bis einschließlich +691 200.
const ZUEGE: int = 192
## Größter Schritt der Uhr in Live (`live_rueckstand_max_s` der Klasse-B-Fixture ist 5 s; größere Schritte führen in Nachholen).
const LIVE_SCHRITT_S: int = 5
const TAB_1_S: int = 100_000
const TAB_2_S: int = 400_000
## Ereignisart-ID von `ki_zug` (Regeldaten, GDD Regel 3).
const ART_ID_KI_ZUG: int = 30


## Zählt die Züge der KI eines Laufs (über mehrere Kerne hinweg, ein Zähler je Lauf).
class Zuege:
	extends RefCounted
	var anzahl: int = 0
	var besitzer: Array[int] = []

	func melden(b: int, _lage: KiLage) -> void:
		anzahl += 1
		besitzer.append(b)


## Ein Lauf mit seinem Zugzähler und den Kommandos von Besitzer 2 aus Kernen, die er schon verlassen hat (Tab geschlossen).
class Lauf:
	extends RefCounted
	var l: Szenarien.Lauf = null
	var zuege: Zuege = Zuege.new()
	## KI-Kommandos aus früheren Kernen des Laufs (Text je Eintrag, Log-Index im Gesamtlog).
	var frueher: Array[String] = []
	## Zahl der Log-Einträge, die frühere Kerne schon hielten (Verschiebung der Indizes des geladenen Kerns).
	var log_vorn: int = 0


## Beobachtung am Ende eines Laufs.
class Befund:
	extends RefCounted
	var summe: String = ""
	var ki_log: Array[String] = []
	var zuege: int = -1
	var fehler: int = -1
	var spielzeit_s: int = -1
	var zufall_ki_frei: bool = false
	var zufall_eintraege: int = -1


# --- Aufbau und Läufe ---

func _neu(s: Szenarien.Szenario) -> Lauf:
	var lauf: Lauf = Lauf.new()
	lauf.l = Szenarien.aufbauen(s)
	assert_array(lauf.l.a.startfehler).is_empty()
	_beobachten(lauf)
	return lauf


## Hängt den Zugzähler an die KI des aktuellen Kerns.
func _beobachten(lauf: Lauf) -> void:
	var ki: KiReederei = lauf.l.a.system(&"ki") as KiReederei
	assert_object(ki).is_not_null()
	ki.lage_beobachter = lauf.zuege.melden


## Rechnet bis Offset [param bis_s] in Schritten von höchstens [param schritt_s] (5 s: Live, mehr: Nachholen in Scheiben).
func _fahren(lauf: Lauf, bis_s: int, schritt_s: int) -> void:
	var a: EchterKernAufbau = lauf.l.a
	while a.kern.spielzeit_s() - lauf.l.s0 < bis_s:
		var rest: int = bis_s - (a.kern.spielzeit_s() - lauf.l.s0)
		a.uhr.vorwaerts(mini(schritt_s, rest))
		a.kern.zeit_pruefen()
		a.abarbeiten()
	assert_int(a.kern.spielzeit_s() - lauf.l.s0).is_equal(bis_s)
	assert_str(String(a.kern.zustand())).is_equal(String(KernZustand.LIVE))


## Schließt den Tab bei Offset [param offset_s]: sichert, baut einen neuen Kern, lädt, und holt [param luecke_s] Sekunden
## Abwesenheit in Zeitscheiben nach (der Kern steht danach wieder in Live).
func _tab_schliessen(lauf: Lauf, s: Szenarien.Szenario, luecke_s: int) -> void:
	var alt: EchterKernAufbau = lauf.l.a
	var stand: LadeStand = alt.stand_sichern()
	var summe_alt: String = alt.summe()
	var spielzeit_alt: int = alt.kern.spielzeit_s()
	lauf.frueher.append_array(_ki_eintraege(alt.kern, 0))
	lauf.log_vorn = alt.kern.log_laenge()
	var neu: Szenarien.Lauf = Szenarien.aus_stand_laden(s, stand, alt.uhr.jetzt_s(), lauf.l.s0)
	assert_array(neu.a.startfehler).is_empty()
	neu.a.abarbeiten()
	assert_str(String(neu.a.kern.lade_grund())).is_empty()
	assert_int(neu.a.kern.spielzeit_s()).is_equal(spielzeit_alt)
	assert_str(neu.a.summe()).is_equal(summe_alt)
	lauf.l = neu
	_beobachten(lauf)
	neu.a.uhr.vorwaerts(luecke_s)
	neu.a.kern.zeit_pruefen()
	assert_str(String(neu.a.kern.zustand())).is_equal(String(KernZustand.NACHHOLEN))
	neu.a.abarbeiten()
	assert_str(String(neu.a.kern.zustand())).is_equal(String(KernZustand.LIVE))
	assert_int(neu.a.kern.spielzeit_s()).is_equal(spielzeit_alt + luecke_s)


# --- Beobachtung ---

## Log-Einträge von Besitzer 2 des Kerns als Text (Index, Zeit, Art, Eingriffs-ID, Betrag, Nutzdaten); [param verschiebung]
## kommt auf den Log-Index (der geladene Kern zählt ab 0, ADR-0002 §6).
func _ki_eintraege(kern: Kern, verschiebung: int) -> Array[String]:
	var liste: Array[String] = []
	var ab: int = 0
	while true:
		var seite: Array[LogEintrag] = kern.lesesicht_port().log_lesen(ab, 500)
		if seite.is_empty():
			break
		for e: LogEintrag in seite:
			if e.besitzer == KI:
				liste.append("%d|%d|%s|%d|%d|%s" % [e.log_index + verschiebung, e.zeit, e.art, e.eingriff_id, e.betrag, str(e.nutzdaten)])
		ab += seite.size()
	return liste


func _befund(lauf: Lauf) -> Befund:
	var b: Befund = Befund.new()
	var a: EchterKernAufbau = lauf.l.a
	b.summe = a.summe()
	assert_bool(b.summe.begins_with(EchterKernAufbau.SUMME_UNGUELTIG)).is_false()
	b.ki_log = lauf.frueher.duplicate()
	b.ki_log.append_array(_ki_eintraege(a.kern, lauf.log_vorn))
	b.zuege = lauf.zuege.anzahl
	b.fehler = a.kern.fehler_wert()
	b.spielzeit_s = a.kern.spielzeit_s()
	var liste: Array = a.kern.zufall_zustand().als_liste()
	b.zufall_eintraege = liste.size() / 3
	b.zufall_ki_frei = _zufall_ki_frei(a.kern)
	return b


## Ob der Zufallszustand des Kerns keinen Eintrag mit der Kontoquelle von Besitzer 2 trägt und `ki_zug` bei -1 steht.
func _zufall_ki_frei(kern: Kern) -> bool:
	var q: int = Kennungen.konto_quelle(KI)
	var liste: Array = kern.zufall_zustand().als_liste()
	for i: int in range(0, liste.size(), 3):
		if liste[i] == q:
			return false
	return kern.zufall_zustand().letzter_index(q, ART_ID_KI_ZUG) == -1


## Beide Befunde gleich: P, Spielzeit, KI-Kommandos (mit Log-Index), E.
func _gleich(a: Befund, b: Befund) -> void:
	assert_str(a.summe).is_equal(b.summe)
	assert_int(a.spielzeit_s).is_equal(b.spielzeit_s)
	assert_array(a.ki_log).is_equal(b.ki_log)
	assert_int(a.fehler).is_equal(b.fehler)


## Der Vergleich erkennt eine Abweichung: [param a] und [param b] unterscheiden sich in P oder in der KI-Kommandofolge.
func _unterscheidet_sich(a: Befund, b: Befund) -> bool:
	return a.summe != b.summe or a.ki_log != b.ki_log


## Erwartungen an einen vollständigen Lauf.
func _vollstaendig(b: Befund, lauf: Lauf) -> void:
	assert_int(b.spielzeit_s - lauf.l.s0).is_equal(DAUER_S)
	assert_int(b.zuege).is_equal(ZUEGE)
	assert_int(b.fehler).is_equal(0)
	for z: int in lauf.zuege.besitzer:
		assert_int(z).is_equal(KI)


# --- AC-30 ---

# Zweimal derselbe Lauf: dieselben KI-Kommandos, dasselbe P, 192 Züge, kein Zufall der KI.
func test_ac30_ki_lauf_zweimal_gleich_ohne_zufall_der_ki() -> void:
	var s: Szenarien.Szenario = Szenarien.ki_lauf()
	var eins: Lauf = _neu(s)
	_fahren(eins, DAUER_S, TAKT_S)
	var zwei: Lauf = _neu(Szenarien.ki_lauf())
	_fahren(zwei, DAUER_S, TAKT_S)
	var b1: Befund = _befund(eins)
	var b2: Befund = _befund(zwei)
	_vollstaendig(b1, eins)
	_vollstaendig(b2, zwei)
	_gleich(b1, b2)
	# Der Lauf ist nicht leer: die KI hat Kommandos gegeben, der Zufallszustand führt andere Quellen (Fracht).
	assert_int(b1.ki_log.size()).is_greater(0)
	assert_int(b1.zufall_eintraege).is_greater(0)
	assert_bool(b1.zufall_ki_frei).is_true()
	assert_bool(b2.zufall_ki_frei).is_true()
	assert_bool(_unterscheidet_sich(b1, b2)).is_false()


# Gegenlauf: ein anderer Weltseed ändert P; eine andere Kasse der KI ändert die Kommandofolge. Beides erkennt der Vergleich.
func test_ac30_gegenlauf_abweichung_wird_erkannt() -> void:
	var basis: Lauf = _neu(Szenarien.ki_lauf())
	_fahren(basis, DAUER_S, TAKT_S)
	var b0: Befund = _befund(basis)

	var anderer_seed: Szenarien.Szenario = Szenarien.ki_lauf()
	anderer_seed.welt_seed += 1
	var l1: Lauf = _neu(anderer_seed)
	_fahren(l1, DAUER_S, TAKT_S)
	var b1: Befund = _befund(l1)
	assert_str(b1.summe).is_not_equal(b0.summe)
	assert_bool(_unterscheidet_sich(b0, b1)).is_true()

	var reich: Szenarien.Szenario = Szenarien.ki_lauf()
	reich.seams = [{"offset": TAB_1_S, "art": Szenarien.SEAM_KASSE, "besitzer": KI, "betrag": 500_000_000}]
	var l2: Lauf = _neu(reich)
	Szenarien.laufen(l2.l, reich, DAUER_S)
	var b2: Befund = _befund(l2)
	assert_bool(b2.ki_log != b0.ki_log).is_true()
	assert_str(b2.summe).is_not_equal(b0.summe)


# Gegenlauf Zufall: zöge die KI einen Zufallswert, bliebe `ki_zug` nicht bei -1 und der Zustand trüge die Kontoquelle.
func test_ac30_gegenlauf_zufallsziehung_der_ki_wird_erkannt() -> void:
	var lauf: Lauf = _neu(Szenarien.ki_lauf())
	_fahren(lauf, 2 * TAKT_S, TAKT_S)
	assert_bool(_zufall_ki_frei(lauf.l.a.kern)).is_true()
	lauf.l.a.kern.zufall_ziehen(Kennungen.konto_quelle(KI), ART_ID_KI_ZUG, 0)
	assert_bool(_zufall_ki_frei(lauf.l.a.kern)).is_false()
	assert_int(lauf.l.a.kern.zufall_zustand().letzter_index(Kennungen.konto_quelle(KI), ART_ID_KI_ZUG)).is_equal(0)


# Die KI hat keine Zufallsquelle: kein Einhängepunkt, im Quelltext kein Zufall (Kommentare ausgenommen).
func test_ac30_ki_hat_keine_zufallsquelle() -> void:
	var ki: KiReederei = _neu(Szenarien.ki_lauf()).l.a.system(&"ki") as KiReederei
	assert_bool(ki.has_method(&"zufall_setzen")).is_false()
	assert_bool(ki.has_method(&"zufall_rein_setzen")).is_false()
	var treffer: Array[String] = []
	var ordner: String = "res://src/systeme/ki/"
	var gelesen: int = 0
	for datei: String in DirAccess.get_files_at(ordner):
		if not datei.ends_with(".gd"):
			continue
		gelesen += 1
		for zeile: String in FileAccess.get_file_as_string(ordner + datei).split("\n"):
			var code: String = zeile.strip_edges()
			if code.begins_with("#"):
				continue
			var klein: String = code.to_lower()
			for muster: String in ["zufall", "randi", "randf", "randomize", "randomnumbergenerator"]:
				if klein.contains(muster):
					treffer.append("%s: %s" % [datei, zeile])
	assert_int(gelesen).is_greater(5)
	assert_array(treffer).is_empty()


# --- AC-31 ---

# Live (Schritte von 5 s) gleich Nachholen ab einem Stand bei +0 in Zeitscheiben: 192 Züge, dieselben Kommandos, dasselbe P.
func test_ac31_live_gleich_nachholen_ab_stand_bei_0() -> void:
	var s: Szenarien.Szenario = Szenarien.ki_lauf()
	var live: Lauf = _neu(s)
	var stand0: LadeStand = live.l.a.stand_sichern()
	var uhr0: int = live.l.a.uhr.jetzt_s()
	var s0: int = live.l.s0
	_fahren(live, DAUER_S, LIVE_SCHRITT_S)
	var b_live: Befund = _befund(live)
	_vollstaendig(b_live, live)

	# Neuer Kern aus dem Stand bei +0, danach Nachholen über alle 8 Tage in Zeitscheiben.
	var nach: Lauf = Lauf.new()
	nach.l = Szenarien.aus_stand_laden(Szenarien.ki_lauf(), stand0, uhr0, s0)
	assert_array(nach.l.a.startfehler).is_empty()
	nach.l.a.abarbeiten()
	assert_str(String(nach.l.a.kern.lade_grund())).is_empty()
	assert_int(nach.l.a.kern.spielzeit_s() - s0).is_equal(0)
	_beobachten(nach)
	nach.l.a.uhr.vorwaerts(DAUER_S)
	nach.l.a.kern.zeit_pruefen()
	assert_str(String(nach.l.a.kern.zustand())).is_equal(String(KernZustand.NACHHOLEN))
	nach.l.a.abarbeiten()
	assert_str(String(nach.l.a.kern.zustand())).is_equal(String(KernZustand.LIVE))
	var b_nach: Befund = _befund(nach)
	_vollstaendig(b_nach, nach)
	assert_int(b_live.ki_log.size()).is_greater(0)
	assert_array(b_nach.ki_log).is_equal(b_live.ki_log)
	assert_str(b_nach.summe).is_equal(b_live.summe)
	assert_bool(b_nach.zufall_ki_frei).is_true()
	assert_bool(b_live.zufall_ki_frei).is_true()


# Dritte Variante: Tab-Schließen bei +100 000 und +400 000 (Speichern, neuer Kern, Laden, Nachholen); dieselben Züge.
func test_ac31_tab_schliessen_bei_100000_und_400000_ergibt_dasselbe() -> void:
	var s: Szenarien.Szenario = Szenarien.ki_lauf()
	var live: Lauf = _neu(s)
	_fahren(live, DAUER_S, LIVE_SCHRITT_S)
	var b_live: Befund = _befund(live)
	_vollstaendig(b_live, live)

	var tab: Lauf = _neu(Szenarien.ki_lauf())
	_fahren(tab, TAB_1_S, LIVE_SCHRITT_S)
	var zuege_1: int = tab.zuege.anzahl
	_tab_schliessen(tab, Szenarien.ki_lauf(), 60_000)
	# Die Lücke von 60 000 s liegt zwischen +100 000 und +160 000; in ihr liefen 17 Züge im Nachholen.
	assert_int(tab.zuege.anzahl - zuege_1).is_equal(17)
	_fahren(tab, TAB_2_S, LIVE_SCHRITT_S)
	var zuege_2: int = tab.zuege.anzahl
	_tab_schliessen(tab, Szenarien.ki_lauf(), 150_000)
	assert_int(tab.zuege.anzahl - zuege_2).is_equal(41)
	_fahren(tab, DAUER_S, LIVE_SCHRITT_S)
	var b_tab: Befund = _befund(tab)
	_vollstaendig(b_tab, tab)
	assert_int(b_live.ki_log.size()).is_greater(0)
	_gleich(b_live, b_tab)
	assert_bool(b_tab.zufall_ki_frei).is_true()
