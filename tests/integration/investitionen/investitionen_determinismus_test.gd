## Determinismus von Szenario `IN` durch den echten Kern und Stilmaß ohne Wirkung (Investitionen Story 017; GDD Regeln 17
## und 18, AC-24, AC-34; TR-investitionen-009, -011, -012; ADR-0008 §4). Der Kern entsteht wie im Spielstart
## ([HostSysteme], [HostStart], Regeldaten aus `assets/data/`, Fake-Uhr und Fake-Speicher). Die Startwerte `IN0` sind die
## Werte der Produktions-Regeldaten (die Fixture `regeldaten_in0.json` trägt dieselben `investitionen`-Werte).
##
## Abweichungen vom Wortlaut des GDD, die der Bericht der Story nennt:
## - Das `KI-Double` plant ein Ereignis `ki_double_zug`, für das die Produktions-Regeldaten keine Phase tragen; der Test
##   sendet das Kommando der KI an Tag 3 deshalb nach dem Abarbeiten der Sekunde über den [KommandoDienst] des Kerns
##   (Besitzer 2, Eingriffs-ID 0), in allen Läufen zur selben Sekunde.
## - Kommandos des Spielers wirken nur in Live (Kern-Regel 11). "In einem Stück nachgeholt" heißt hier: zwischen zwei
##   Kommandos springt die Uhr in einem Schritt (ein Nachholen je Lücke, danach Live); der Live-Lauf geht in Stundenschritten.
extends GdUnitTestSuite

const SPIELER: int = 1
const KI: int = 2
const KLASSE_K: int = 1
const TAG_S: int = 86_400
## Dauer des Szenarios: 7 Tage.
const DAUER_S: int = 7 * TAG_S
const STUNDE_S: int = 3600
## Schritt des echten Live-Laufs: höchstens `live_rueckstand_max_s` der Klasse-B-Fixture (5 s); größere Schritte führen in Nachholen.
const LIVE_SCHRITT_S: int = 5
## Sicherungspunkt der Läufe mit Laden: Beginn von Tag 4.
const LADEPUNKT_S: int = 3 * TAG_S
## Kasse des Spielers zum Start (Seam des Testbaus, in allen Läufen gleich). Die Startkasse von 10 000 000 deckt nicht alle
## Käufe des Szenarios (Region, Linie, zwei Kais, Schiff K: rund 19 000 000 und mehr); 60 000 000 hält jeden Kauf gedeckt, ohne
## dass eine Ablehnung wegen der Kasse einen Lauf vom anderen unterscheidet.
const KASSE_START: int = 60_000_000
## Abschnitt des Systems.
const ABSCHNITT: StringName = &"investitionen"
## Zweite Regeldaten-Variante von AC-24.
const VARIANTE: Dictionary = {
	"stil_min_linien": 1,
	"stil_min_haefen": 2,
	"stil_direkt_max_pm": 0,
	"stil_hub_min_pm": 1,
}
## Lesungen des Stilmaßes in AC-24.
const LESUNGEN: int = 1000
## Quelltext-Muster, die im Pfad des Systems nichts zu suchen haben (Zufall, Fließkomma, Uhr, Knoten).
const VERBOTEN: Array[String] = ["zufall", "randi", "randf", "randomize", "RandomNumberGenerator", "float", "Float",
		"PackedFloat", "Time.", "OS.", "Engine.", "Node"]


## Ein Lauf des Szenarios: der Aufbau, die Sekunde des Beginns und der Stand der Kommandoliste.
class Lauf:
	extends RefCounted
	var a: EchterKernAufbau = null
	## Spielzeit, auf der das Szenario beginnt (Offset 0).
	var s0: int = 0
	## Index des nächsten noch nicht gesendeten Kommandos der Liste.
	var naechstes: int = 0
	## Log-Index des Sicherungspunkts, ab dem das Log des geladenen Kerns gilt.
	var log_ab: int = 0
	## Ergebnisse der gesendeten Kommandos in Reihenfolge.
	var ergebnisse: Array[PruefErgebnis] = []
	## Zahl der Sprünge, nach denen der Kern im Zustand Nachholen stand (vor dem Abarbeiten).
	var nachhol_spruenge: int = 0


## Beobachtung eines Laufs am Ende: Prüfsumme, Log, Abschnitte, Hauptbuch, Etikett, E.
class Befund:
	extends RefCounted
	var summe: String = ""
	var log: Array[String] = []
	var log_laenge: int = -1
	var log_index: Array[int] = []
	## Dieselben Einträge ohne Log-Index (der Index im Speicher hängt vom Platzhalter-Vorspann ab, siehe [method _log_schwanz_gleich]).
	var log_inhalt: Array[String] = []
	var abschnitte: Dictionary = {}
	var hauptbuch: Array[String] = []
	var etikett: String = ""
	var hub_pm: int = -1
	var fehler: int = -1
	var spielzeit_s: int = -1


# --- Aufbau ---

## Regeldaten-Text der Produktion; [param variante] überschreibt Felder von `investitionen` (Abdruck wird neu gerechnet).
func _regeldaten_text(variante: Dictionary) -> String:
	var text: String = FileAccess.get_file_as_string(EchterKernAufbau.DATEN + "regeldaten/regeldaten.json")
	if variante.is_empty():
		return text
	var baum: Dictionary = JSON.parse_string(text) as Dictionary
	var abschnitt: Dictionary = baum["investitionen"] as Dictionary
	for feld: String in variante:
		abschnitt[feld] = str(variante[feld])
	abschnitt.erase("abdruck")
	abschnitt["abdruck"] = Abdruck.rechnen(abschnitt)
	return JSON.stringify(baum)


## Wie [method EchterKernAufbau.bauen], aber mit eigenem Regeldaten-Text.
func _bauen(variante: Dictionary, uhr_start_s: int = EchterKernAufbau.UHR_START_S) -> EchterKernAufbau:
	var a: EchterKernAufbau = EchterKernAufbau.new()
	var d: String = EchterKernAufbau.DATEN
	a.befund = RegeldatenLader.new().laden(_regeldaten_text(variante),
			FileAccess.get_file_as_string(d + "stellschrauben/vorgaben.json"),
			FileAccess.get_file_as_string(d + "stellschrauben/stellschrauben.json"),
			FileAccess.get_file_as_string(d + "darstellung/weltkarte.json"))
	assert_bool(a.befund.ist_gueltig()).is_true()
	var einstellungen: KernEinstellungen = KernEinstellungen.new()
	einstellungen.einfrieren()
	a.uhr = FakeUhr.new(uhr_start_s)
	a.speicher = FakeSpeicher.new()
	a.kern = Kern.new(a.uhr, FakeScheibe.new(), a.speicher, a.befund.regeln, null, einstellungen)
	a.kern.ereignisse_je_sekunde_setzen(EchterKernAufbau.EREIGNISSE_JE_SEKUNDE)
	assert_bool(a.kern.klasse_b_uebernehmen(Fracht30Lauf.klasse_b_lesen())).is_true()
	var e: Host.Ergebnis = Host.Ergebnis.new()
	e.kern = a.kern
	e.befund = a.befund
	a.ergebnis = e
	var senke: Callable = func(art: StringName) -> void: a.startfehler.append(art)
	HostStart.starten(e, HostSysteme.bauen(a.befund, einstellungen, UnicodeFixture.tabellen()), a.befund.regeln.welt, senke)
	assert_array(a.startfehler).is_empty()
	return a


## Gegründete Welt, Kasse gesetzt, Szenario auf Offset 0.
func _start(variante: Dictionary = {}) -> Lauf:
	var l: Lauf = Lauf.new()
	l.a = _bauen(variante)
	assert_bool(l.a.gruenden()).is_true()
	l.a.abarbeiten()
	var wirtschaft: Wirtschaft = l.a.system(&"wirtschaft") as Wirtschaft
	assert_bool(WirtschaftSeams.new(true).kasse_setzen(wirtschaft.konto(SPIELER), KASSE_START)).is_true()
	l.s0 = l.a.kern.spielzeit_s()
	return l


## Neuer Kern aus [param stand] (wie `simulationskern_determinismus_echter_kern_test`).
func _geladen(stand: LadeStand, uhr_s: int, s0: int, naechstes: int, variante: Dictionary = {}) -> Lauf:
	var l: Lauf = Lauf.new()
	l.a = _bauen(variante, uhr_s)
	l.s0 = s0
	l.naechstes = naechstes
	Laden.new(l.a.speicher).platz_sichern({"x": [1]}, PlatzKopf.new(), 0)
	assert_bool(l.a.kern.laden_starten(func() -> LadeStand: return stand)).is_true()
	l.a.abarbeiten()
	assert_str(String(l.a.kern.lade_grund())).is_empty()
	return l


# --- Szenario `IN` ---

## Kaufkommandos des Szenarios `IN` als (Offset, Kommando): Spieler +3600 Region 2, +7200 Linie [1, 3], +10 800 zwei Kais
## an Hafen 3, Tag 2 ein Schiff K; KI an Tag 3 Region 1 (Hafen 5 des KI-Heimathafens liegt in Region 2).
func _plan(l: Lauf) -> Array:
	var r: InvestitionenRegeldaten = (l.a.system(&"investitionen") as Investitionen).regeldaten()
	return [
		[3600, SPIELER, &"region_erschliessen", {Investitionen.NUTZ_REGION: 2}],
		[7200, SPIELER, &"linie_kaufen", Investitionen.linie_nutzdaten([1, 3], 0, r.linie_preis())],
		[10_800, SPIELER, &"kai_kaufen", Investitionen.kai_nutzdaten(3, 2, r.kai_preis())],
		[TAG_S, SPIELER, &"schiff_kaufen", InvestitionenKauf.schiff_nutzdaten(1, KLASSE_K)],
		[2 * TAG_S, KI, &"region_erschliessen", {Investitionen.NUTZ_REGION: 1}],
	]


## Fährt [param l] bis Offset [param bis_s] in Schritten von höchstens [param schritt_s]; jedes Kommando des Plans wird
## zu seiner Sekunde (Offset) in Live gesendet.
func _fahren(l: Lauf, bis_s: int, schritt_s: int) -> void:
	var plan: Array = _plan(l)
	while true:
		var jetzt: int = l.a.kern.spielzeit_s() - l.s0
		if jetzt >= bis_s:
			break
		var ziel: int = mini(jetzt + schritt_s, bis_s)
		if l.naechstes < plan.size():
			var f: int = (plan[l.naechstes] as Array)[0]
			if f <= ziel:
				ziel = f
		l.a.uhr.vorwaerts(ziel - jetzt)
		l.a.kern.zeit_pruefen()
		if String(l.a.kern.zustand()) == String(KernZustand.NACHHOLEN):
			l.nachhol_spruenge += 1
		l.a.abarbeiten()
		assert_str(String(l.a.kern.zustand())).is_equal(String(KernZustand.LIVE))
		assert_int(l.a.kern.spielzeit_s() - l.s0).is_equal(ziel)
		while l.naechstes < plan.size() and (plan[l.naechstes] as Array)[0] == ziel:
			_senden(l, plan[l.naechstes] as Array)
			l.naechstes += 1


func _senden(l: Lauf, eintrag: Array) -> void:
	var k: Kommando = Kommando.new()
	k.besitzer = eintrag[1]
	k.art = eintrag[2]
	k.nutzdaten = (eintrag[3] as Dictionary).duplicate()
	k.zeitstempel = l.a.kern.spielzeit_s()
	var e: PruefErgebnis
	if k.besitzer == SPIELER:
		e = l.a.kern.zwischenstand_ablauf().senden(k, l.a.kern.spielzeit_s())
	else:
		e = l.a.kern.kommando_dienst().kommando_senden(k)
	l.ergebnisse.append(e)
	l.a.abarbeiten()


## Alle Kommandos der Liste bis [param bis_s] wurden angenommen (sonst wären die Vergleiche leer).
func _alle_angenommen(l: Lauf, anzahl: int) -> void:
	assert_int(l.ergebnisse.size()).is_equal(anzahl)
	for e: PruefErgebnis in l.ergebnisse:
		assert_str(String(e.grund)).is_equal("")
		assert_bool(e.angenommen).is_true()


# --- Beobachtung ---

func _befund(l: Lauf) -> Befund:
	var b: Befund = Befund.new()
	b.summe = l.a.summe()
	assert_bool(b.summe.begins_with(EchterKernAufbau.SUMME_UNGUELTIG)).is_false()
	for e: LogEintrag in l.a.kern.lesesicht_port().log_lesen(0, 1000):
		b.log_index.append(e.log_index)
		b.log_inhalt.append("%d|%s|%d|%d|%d|%s" % [e.zeit, e.art, e.besitzer, e.eingriff_id, e.betrag, str(e.nutzdaten)])
		b.log.append("%d|%d|%s|%d|%d|%d|%s" % [e.log_index, e.zeit, e.art, e.besitzer, e.eingriff_id, e.betrag, str(e.nutzdaten)])
	for s: AbschnittSchreiber in l.a.kern.abschnitte_schreiben():
		b.abschnitte[String(s.schluessel)] = [s.version, s.werte().duplicate(true)]
	var wirtschaft: Wirtschaft = l.a.system(&"wirtschaft") as Wirtschaft
	for besitzer: int in [SPIELER, KI]:
		var konto: Konto = wirtschaft.konto(besitzer)
		b.hauptbuch.append("%d|kasse=%d|schuld=%d" % [besitzer, konto.kasse, konto.schuld])
		for z: HauptbuchZeile in konto.hauptbuch:
			b.hauptbuch.append("%d|%d|%d|%d" % [besitzer, z.periodennummer, z.art, z.betrag])
	var sicht: InvestitionenLesesicht = l.a.kern.lesesicht_register().sicht(ABSCHNITT) as InvestitionenLesesicht
	var bs: InvestitionenLesesicht.BesitzerSicht = sicht.besitzer_sicht(SPIELER)
	b.etikett = bs.stil_etikett
	b.hub_pm = bs.hub_pm
	b.log_laenge = l.a.kern.log_laenge()
	b.fehler = l.a.kern.fehler_wert()
	b.spielzeit_s = l.a.kern.spielzeit_s()
	return b


## [param log_voll]: beide Logs liegen vollständig im Speicher. Nach einem Laden hält das Log im Speicher nur die Einträge ab
## dem Sicherungspunkt (ADR-0002 §6, Nachtrag 2026-12-14: der Abschnitt `log` "trägt nur noch die Kommandos von `log_beginn`
## bis `log_ende`"; das Journal des Platzes hält die früheren). Dort prüft [method _log_schwanz_gleich] den Schwanz.
func _gleich(a: Befund, b: Befund, log_voll: bool = true) -> void:
	assert_str(a.summe).is_equal(b.summe)
	if log_voll:
		assert_int(a.log_laenge).is_equal(b.log_laenge)
		assert_array(a.log).is_equal(b.log)
	assert_array(a.hauptbuch).is_equal(b.hauptbuch)
	assert_int(a.spielzeit_s).is_equal(b.spielzeit_s)
	assert_array(a.abschnitte.keys()).is_equal(b.abschnitte.keys())
	for schluessel: String in a.abschnitte:
		assert_array(a.abschnitte[schluessel] as Array).is_equal(b.abschnitte[schluessel] as Array)


## Der [LadeStand] aus [method EchterKernAufbau.stand_sichern] trägt kein `log` und kein `log_beginn`; der geladene Kern hat
## daher keine Platzhalter vor dem Sicherungspunkt, und die Positionen (`log_index` in der Lesesicht) zählen im geladenen
## Kern ab 0 statt ab dem Sicherungspunkt. Verglichen wird deshalb der Inhalt ohne Index (Befund im Bericht der Story).
## Das Log des geladenen Laufs ist der Schwanz des Live-Logs ab Index [param ab]: gleiche Länge, jeder Eintrag in Reihenfolge.
func _log_schwanz_gleich(live: Befund, geladen: Befund, ab: int) -> void:
	var schwanz: Array[String] = []
	for i: int in live.log.size():
		if live.log_index[i] >= ab:
			schwanz.append(live.log_inhalt[i])
	assert_int(geladen.log_laenge).is_equal(schwanz.size())
	assert_array(geladen.log_inhalt).is_equal(schwanz)


func _live_lauf(variante: Dictionary = {}) -> Lauf:
	var l: Lauf = _start(variante)
	_fahren(l, DAUER_S, STUNDE_S)
	return l


# --- AC-34 ---

func test_ac34_live_nachholen_und_laden_ergeben_bitgleiche_pruefsumme_log_und_abschnitt() -> void:
	var live: Lauf = _start()
	_fahren(live, DAUER_S, LIVE_SCHRITT_S)
	_alle_angenommen(live, 5)
	var b_live: Befund = _befund(live)
	assert_int(b_live.fehler).is_equal(0)
	assert_int(b_live.spielzeit_s - live.s0).is_equal(DAUER_S)
	assert_int(b_live.log.size()).is_equal(5)

	assert_int(live.nachhol_spruenge).is_equal(0)

	# Nachholen: zwischen den Kommandos je ein Sprung der Uhr; der Kern steht danach im Zustand Nachholen.
	var nachholen: Lauf = _start()
	_fahren(nachholen, DAUER_S, DAUER_S)
	_alle_angenommen(nachholen, 5)
	assert_int(nachholen.nachhol_spruenge).is_greater_equal(5)
	var b_nach: Befund = _befund(nachholen)
	assert_int(b_nach.fehler).is_equal(0)
	_gleich(b_live, b_nach)

	# Speichern und Laden an Tag 4 (alle fünf Kommandos liegen vor dem Sicherungspunkt) und mitten im Szenario nach dem
	# dritten Kommando (zwei Kommandos folgen nach dem Laden).
	for punkt_s: int in [LADEPUNKT_S, 12 * STUNDE_S]:
		var geladen: Lauf = _laden_lauf(punkt_s)
		var b_geladen: Befund = _befund(geladen)
		assert_int(b_geladen.fehler).is_equal(0)
		_gleich(b_live, b_geladen, false)
		_log_schwanz_gleich(b_live, b_geladen, geladen.log_ab)
		assert_int(geladen.log_ab).is_equal(5 if punkt_s == LADEPUNKT_S else 3)


## Läuft bis [param punkt_s], sichert, lädt in einen neuen Kern und läuft bis zum Ende des Szenarios.
func _laden_lauf(punkt_s: int) -> Lauf:
	var vorn: Lauf = _start()
	_fahren(vorn, punkt_s, STUNDE_S)
	var vor_summe: String = vorn.a.summe()
	var geladen: Lauf = _geladen(vorn.a.stand_sichern(), vorn.a.uhr.jetzt_s(), vorn.s0, vorn.naechstes)
	geladen.log_ab = vorn.a.kern.log_laenge()
	assert_int(geladen.a.kern.spielzeit_s()).is_equal(vorn.a.kern.spielzeit_s())
	assert_str(geladen.a.summe()).is_equal(vor_summe)
	_fahren(geladen, DAUER_S, STUNDE_S)
	return geladen


func test_ac34_das_system_zieht_keinen_zufall_und_plant_keine_ereignisse() -> void:
	var l: Lauf = _start()
	var huelle: Investitionen = l.a.system(&"investitionen") as Investitionen
	assert_object(huelle).is_not_null()
	assert_array(huelle.ereignisarten()).is_empty()
	assert_bool(huelle.has_method(&"geplante_ereignisse")).is_false()
	assert_bool(huelle.has_method(&"zufall_rein_setzen")).is_false()
	assert_array(_quelltext_treffer()).is_empty()
	# Ein Lauf mit allen Käufen endet mit E gleich 0.
	_fahren(l, 2 * TAG_S, STUNDE_S)
	_alle_angenommen(l, 5)
	assert_int(l.a.kern.fehler_wert()).is_equal(0)


## Treffer verbotener Muster im Quelltext des Systems (Fließkomma-Scan ohne Ausnahme, kein Zufall, keine Uhr, kein Knoten).
## Kommentarzeilen zählen nicht; Dezimalliterale erkennt ein regulärer Ausdruck außerhalb von Kommentaren.
func _quelltext_treffer() -> Array[String]:
	var treffer: Array[String] = []
	var ordner: String = "res://src/systeme/investitionen/"
	var dateien: PackedStringArray = DirAccess.get_files_at(ordner)
	assert_bool(dateien.is_empty()).is_false()
	var dezimal: RegEx = RegEx.create_from_string("(?<![\\w.])\\d+\\.\\d+|(?<![\\w.])\\.\\d+")
	for datei: String in dateien:
		if not datei.ends_with(".gd"):
			continue
		var gelesen: int = 0
		for zeile: String in FileAccess.get_file_as_string(ordner + datei).split("\n"):
			var code: String = zeile.strip_edges()
			if code.begins_with("#") or code.begins_with("##"):
				continue
			var hash_stelle: int = code.find(" #")
			if hash_stelle >= 0 and not code.contains("\""):
				code = code.substr(0, hash_stelle)
			gelesen += 1
			for muster: String in VERBOTEN:
				if code.to_lower().contains(muster.to_lower()) if muster == "zufall" else code.contains(muster):
					treffer.append("%s: %s in '%s'" % [datei, muster, zeile])
			if dezimal.search(code) != null and not code.contains("\""):
				treffer.append("%s: Dezimalliteral in '%s'" % [datei, zeile])
		assert_int(gelesen).is_greater(0)
	return treffer


# --- AC-24 ---

func test_ac24_stilmass_aendert_nur_das_etikett_und_keinen_abschnitt() -> void:
	var in0: Lauf = _live_lauf()
	var variante: Lauf = _live_lauf(VARIANTE)
	_alle_angenommen(in0, 5)
	_alle_angenommen(variante, 5)
	var b0: Befund = _befund(in0)
	var b1: Befund = _befund(variante)
	assert_int(b0.fehler).is_equal(0)
	assert_int(b1.fehler).is_equal(0)

	# Die Variante lädt über den echten Lader mit den Werten der Story.
	var r: InvestitionenRegeldaten = (variante.a.system(&"investitionen") as Investitionen).regeldaten()
	assert_int(r.stil_min_linien()).is_equal(VARIANTE["stil_min_linien"])
	assert_int(r.stil_min_haefen()).is_equal(VARIANTE["stil_min_haefen"])
	assert_int(r.stil_direkt_max_pm()).is_equal(VARIANTE["stil_direkt_max_pm"])
	assert_int(r.stil_hub_min_pm()).is_equal(VARIANTE["stil_hub_min_pm"])

	# P, Log, Hauptbuch und alle Abschnitte bitgleich; nur das gelesene Etikett unterscheidet sich.
	_gleich(b0, b1)
	assert_str(b0.etikett).is_not_equal(b1.etikett)
	# Der Abschnitt `investitionen` trägt nur Besitzer und Regionen, kein Stilmaß.
	var werte: Array = (b1.abschnitte[String(ABSCHNITT)] as Array)[1] as Array
	assert_array(werte).is_equal((b0.abschnitte[String(ABSCHNITT)] as Array)[1] as Array)
	# Feldliste (Format v1): Besitzerzahl, dann je Besitzer Nummer, Regionenzahl und die Regionen; sonst nichts.
	var huelle: Investitionen = variante.a.system(&"investitionen") as Investitionen
	var erwartet: int = 1
	for besitzer: int in huelle.besitzer():
		erwartet += 2 + huelle.regionen(besitzer).size()
	assert_int(werte.size()).is_equal(erwartet)
	assert_int(werte[0]).is_equal(huelle.besitzer().size())
	for wert: Variant in werte:
		assert_bool(wert is int).is_true()
		assert_bool(wert != b1.hub_pm or wert in [1, 2]).is_true()


func test_ac24_tausend_lesungen_des_stilmasses_aendern_pruefsumme_und_e_nicht() -> void:
	var l: Lauf = _start(VARIANTE)
	_fahren(l, 2 * TAG_S, STUNDE_S)
	var vorher: String = l.a.summe()
	var fehler_vorher: int = l.a.kern.fehler_wert()
	var sicht: InvestitionenLesesicht = l.a.kern.lesesicht_register().sicht(ABSCHNITT) as InvestitionenLesesicht
	var etiketten: Dictionary = {}
	for i: int in LESUNGEN:
		var bs: InvestitionenLesesicht.BesitzerSicht = sicht.besitzer_sicht(SPIELER)
		etiketten[bs.stil_etikett] = bs.hub_pm
	assert_int(etiketten.size()).is_equal(1)
	assert_str(l.a.summe()).is_equal(vorher)
	assert_int(l.a.kern.fehler_wert()).is_equal(fehler_vorher)
	assert_int(fehler_vorher).is_equal(0)
