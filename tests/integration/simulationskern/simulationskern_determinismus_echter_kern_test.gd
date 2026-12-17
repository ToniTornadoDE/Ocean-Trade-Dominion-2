## Determinismus durch den echten Kern (Story simulationskern/066, Befund B6). Der Kern entsteht wie im Spielstart
## ([EchterKernAufbau]: [HostSysteme], [HostStart], Regeldaten aus `assets/data/`) mit Liniennetz, Schiffe, Engpass,
## Fracht und Wirtschaft; es gibt keinen Testläufer ([SrLauf]) und keine Setzaufrufe des Hosts. Die Welt ist
## gegründet, eine Linie mit einem Schiff fährt, Fracht entsteht, wird geladen und abgeliefert, die Wirtschaft
## rechnet Stichtage. Geprüft wird die Gleichheit der Prüfsumme aller Abschnitte ([method EchterKernAufbau.summe]).
extends GdUnitTestSuite

const TAG_S: int = 86400
const STUNDE_S: int = 3600
## Spieltage der Läufe. Zwei Stichtage und mindestens eine Ablieferung liegen darin (AC-1, AC-3).
const N_TAGE: int = 3
## Sicherungspunkt für Sichern/Laden und Fork: mitten im Tag, das Schiff ist unterwegs.
const PUNKT_S: int = TAG_S + 5 * STUNDE_S
## Betrag des Kommandos `kredit_aufnehmen` in den Tests (Wirtschaft-Einheiten).
const KREDIT_BETRAG: int = 1000


## Beobachtung eines Laufs: was der Test je Stunde am echten Kern sah.
class Beobachtung extends RefCounted:
	var ankunft: bool = false
	var geladen_teu: int = 0
	var abgeliefert_teu: int = 0
	var erloese: int = 0


# Gründet die Welt und bestückt sie; der Aufbau steht danach auf Spielzeit 0 der Uhr-Basis.
func _start() -> EchterKernAufbau:
	var a: EchterKernAufbau = EchterKernAufbau.bauen()
	assert_array(a.startfehler).is_empty()
	assert_bool(a.gruenden()).is_true()
	a.abarbeiten()
	a.bestuecken()
	return a


# Live-Lauf in Stundenschritten; [param beobachtung] sammelt, wenn gesetzt.
func _live(a: EchterKernAufbau, sekunden: int, beobachtung: Beobachtung = null) -> void:
	var rest: int = sekunden
	while rest > 0:
		var s: int = mini(STUNDE_S, rest)
		a.live(s, s)
		rest -= s
		if beobachtung != null:
			_beobachten(a, beobachtung)


func _beobachten(a: EchterKernAufbau, b: Beobachtung) -> void:
	var schiff: Schiff = (a.system(&"schiffe") as SchiffeSystem).zustand().schiff(EchterKernAufbau.schiff_quelle())
	if schiff.hafen != EchterKernAufbau.HEIMATHAFEN:
		b.ankunft = true
	b.geladen_teu = maxi(b.geladen_teu, schiff.ladung_teu())
	var periode: Periode = _konto(a).periode
	b.abgeliefert_teu = maxi(b.abgeliefert_teu, periode.teu)
	b.erloese = maxi(b.erloese, periode.erloese)


# Prüfsumme, die bildbar sein muss (sonst käme ein Vergleich zweier Fehlschläge zustande).
func _summe(a: EchterKernAufbau) -> String:
	var t: String = a.summe()
	assert_str(t).is_not_empty()
	assert_bool(t.begins_with(EchterKernAufbau.SUMME_UNGUELTIG)).is_false()
	return t


func _konto(a: EchterKernAufbau) -> Konto:
	return (a.system(&"wirtschaft") as Wirtschaft).konto(EchterKernAufbau.BESITZER)


# Summe der gebuchten Kredite des Spielers (laufende Periode, Hauptbuch, Summe seit Beginn).
func _kredit_gebucht(a: EchterKernAufbau) -> int:
	var k: Konto = _konto(a)
	var gesamt: int = k.periode.kredite + k.summe.betraege[HauptbuchZeile.Art.KREDIT]
	for z: HauptbuchZeile in k.hauptbuch:
		if z.art == HauptbuchZeile.Art.KREDIT:
			gesamt += z.betrag
	return gesamt


func _kredit(zeitstempel_s: int = 0) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = Wirtschaft.KOMMANDO_KREDIT_AUFNEHMEN
	k.besitzer = EchterKernAufbau.BESITZER
	k.zeitstempel = zeitstempel_s
	k.nutzdaten = {Wirtschaft.NUTZ_BETRAG: KREDIT_BETRAG}
	return k


# Nachholen: Die Uhr springt um [param sekunden]; der Kern rechnet in Zeitscheiben bis Live.
func _nachholen(a: EchterKernAufbau, sekunden: int) -> void:
	a.uhr.vorwaerts(sekunden)
	a.kern.zeit_pruefen()
	a.abarbeiten()


# Neuer Kern aus [param stand]: Die Uhr steht auf der Spielzeit des Standes, geladen wird wie im Spielstart.
func _laden(stand: LadeStand, uhr_s: int) -> EchterKernAufbau:
	var b: EchterKernAufbau = EchterKernAufbau.bauen(uhr_s)
	assert_array(b.startfehler).is_empty()
	# Der Speicher hält einen Platz, damit der Ladeablauf bis zur Übernahme kommt (Inhalt liest der Test über den Stand).
	Laden.new(b.speicher).platz_sichern({"x": [1]}, PlatzKopf.new(), 0)
	assert_bool(b.kern.laden_starten(func() -> LadeStand: return stand)).is_true()
	b.abarbeiten()
	assert_str(String(b.kern.lade_grund())).is_empty()
	return b


func _schlange_zeiten(a: EchterKernAufbau) -> Array[String]:
	var liste: Array[String] = []
	for e: Ereignis in a.kern.warteschlange().eintraege_kopieren():
		liste.append("%d:%s:%d" % [e.zeit, e.art, e.quelle])
	return liste


# Lücke (bewusst): Sichern und Laden laufen hier über den [LadeStand] im Speicher (`stand_sichern`), nicht über einen
# Roundtrip Platz schreiben, Platz lesen: Der Platz-Pfad (Kodierung, Prüfsummen des Spielstands) gehört dem Epic
# Spielstand und hat dort eigene Tests; der Kern übernimmt in beiden Fällen denselben LadeStand (Schritte 7 bis 11).
# AC-1: Live über N Tage, Nachholen über dieselbe Zeit sowie Sichern, Laden und Weiterlaufen: dieselbe Prüfsumme.
func test_ac1_live_nachholen_und_laden_ergeben_dieselbe_pruefsumme() -> void:
	var live: EchterKernAufbau = _start()
	var start_s: int = live.uhr.jetzt_s()
	var periode_start: int = _konto(live).periode.nummer
	_live(live, N_TAGE * TAG_S)
	var summe_live: String = _summe(live)
	assert_str(summe_live).is_not_empty()
	assert_int(live.kern.fehler_wert()).is_equal(0)
	assert_int(live.uhr.jetzt_s()).is_equal(start_s + N_TAGE * TAG_S)
	# Mindestens zwei Stichtage liefen.
	assert_int(_konto(live).periode.nummer - periode_start).is_greater_equal(2)

	var nachholen: EchterKernAufbau = _start()
	nachholen.uhr.vorwaerts(N_TAGE * TAG_S)
	nachholen.kern.zeit_pruefen()
	assert_str(String(nachholen.kern.zustand())).is_equal(String(KernZustand.NACHHOLEN))
	nachholen.abarbeiten()
	assert_str(String(nachholen.kern.zustand())).is_equal(String(KernZustand.LIVE))
	assert_int(nachholen.kern.fehler_wert()).is_equal(0)
	assert_int(nachholen.kern.spielzeit_s()).is_equal(live.kern.spielzeit_s())
	assert_str(_summe(nachholen)).is_equal(summe_live)

	var vorn: EchterKernAufbau = _start()
	_live(vorn, PUNKT_S)
	var stand: LadeStand = vorn.stand_sichern()
	var geladen: EchterKernAufbau = _laden(stand, vorn.uhr.jetzt_s())
	assert_int(geladen.kern.spielzeit_s()).is_equal(vorn.kern.spielzeit_s())
	assert_str(_summe(geladen)).is_equal(_summe(vorn))
	_live(geladen, N_TAGE * TAG_S - PUNKT_S)
	assert_int(geladen.kern.fehler_wert()).is_equal(0)
	assert_str(_summe(geladen)).is_equal(summe_live)


# AC-1 (Zwei Wege zugleich): Laden und danach Nachholen über den Rest ergibt ebenfalls dieselbe Prüfsumme.
func test_ac1_laden_dann_nachholen_ergibt_dieselbe_pruefsumme() -> void:
	var live: EchterKernAufbau = _start()
	_live(live, N_TAGE * TAG_S)
	var vorn: EchterKernAufbau = _start()
	_live(vorn, PUNKT_S)
	var geladen: EchterKernAufbau = _laden(vorn.stand_sichern(), vorn.uhr.jetzt_s())
	_nachholen(geladen, N_TAGE * TAG_S - PUNKT_S)
	assert_int(geladen.kern.fehler_wert()).is_equal(0)
	assert_str(_summe(geladen)).is_equal(_summe(live))


# AC-2: Ein Fork mit eigenem Kommando ändert Prüfsumme, Log und Schlange des Hauptverlaufs nicht.
func test_ac2_fork_mit_eigenem_kommando_aendert_den_hauptverlauf_nicht() -> void:
	var referenz: EchterKernAufbau = _start()
	_live(referenz, N_TAGE * TAG_S)

	var a: EchterKernAufbau = _start()
	_live(a, PUNKT_S)
	var summe_vorher: String = _summe(a)
	var schlange_vorher: Array[String] = _schlange_zeiten(a)
	var log_vorher: Array = a.kern.abschnitte_schreiben(true).filter(
			func(s: AbschnittSchreiber) -> bool: return s.schluessel == KernAbschnitt.SCHLUESSEL)
	assert_int(log_vorher.size()).is_equal(1)
	var kasse_vorher: int = _konto(a).kasse
	var fork: KernFork = a.kern.fork(&"prognose", 0)
	assert_object(fork).is_not_null()
	assert_bool(fork.kommandos.kommando_senden(_kredit()).angenommen).is_true()
	assert_int(fork.log_groesse()).is_equal(1)
	var fork_konto: Konto = null
	var fork_wirtschaft: Wirtschaft = null
	for s: Fachsystem in fork.systeme():
		if s.schluessel() == &"wirtschaft":
			fork_wirtschaft = s as Wirtschaft
			fork_konto = fork_wirtschaft.konto(EchterKernAufbau.BESITZER)
	assert_object(fork_konto).is_not_null()
	# Isolation: Wirtschaft und Konto im Fork sind eigene Instanzen, nicht die des Hauptverlaufs.
	assert_bool(fork_wirtschaft != a.system(&"wirtschaft")).is_true()
	assert_bool(fork_konto != _konto(a)).is_true()
	# Das Kommando wirkt im Fork: Dessen Konto trägt die Schuld (kurz danach, vor einer Tilgung zum Stichtag).
	fork.bis(a.kern.spielzeit_s() + 60)
	assert_int(fork_konto.schuld).is_equal(KREDIT_BETRAG)
	fork.bis(a.kern.spielzeit_s() + TAG_S)
	assert_int(fork.fehler_wert()).is_equal(0)
	assert_int(_konto(a).schuld).is_equal(0)
	assert_int(_konto(a).kasse).is_equal(kasse_vorher)
	assert_str(_summe(a)).is_equal(summe_vorher)
	assert_array(_schlange_zeiten(a)).is_equal(schlange_vorher)
	assert_int(a.kern.warteschlange().eintraege_kopieren().size()).is_equal(schlange_vorher.size())
	var log_nachher: Array = a.kern.abschnitte_schreiben(true).filter(
			func(s: AbschnittSchreiber) -> bool: return s.schluessel == KernAbschnitt.SCHLUESSEL)
	assert_int(log_nachher.size()).is_equal(1)
	assert_array(log_nachher[0].werte()).is_equal(log_vorher[0].werte())
	assert_int(a.kern.fehler_wert()).is_equal(0)
	fork = null
	# Der Hauptverlauf läuft danach wie einer ohne Fork.
	_live(a, N_TAGE * TAG_S - PUNKT_S)
	assert_str(_summe(a)).is_equal(_summe(referenz))


# AC-2: Ein Journal-Kommando nach dem Laden ergibt dieselbe Prüfsumme wie live.
func test_ac2_journal_kommando_nach_dem_laden_ergibt_dieselbe_pruefsumme_wie_live() -> void:
	var live: EchterKernAufbau = _start()
	_live(live, PUNKT_S)
	var vorher: LadeStand = live.stand_sichern()
	var zeit_s: int = live.kern.spielzeit_s()
	var ergebnis: PruefErgebnis = live.kern.kommando_dienst().kommando_senden(_kredit())
	assert_bool(ergebnis.angenommen).is_true()
	live.abarbeiten()
	_live(live, N_TAGE * TAG_S - PUNKT_S)
	assert_int(live.kern.fehler_wert()).is_equal(0)
	assert_int(_kredit_gebucht(live)).is_greater(0)

	var eintrag: JournalWiedergabe.Eintrag = JournalWiedergabe.Eintrag.aus_kommando(0, 1, _kredit(zeit_s))
	var stand: LadeStand = vorher
	stand.eintraege = [eintrag] as Array[JournalWiedergabe.Eintrag]
	var geladen: EchterKernAufbau = _laden(stand, live.uhr.jetzt_s() - (N_TAGE * TAG_S - PUNKT_S))
	_live(geladen, N_TAGE * TAG_S - PUNKT_S)
	assert_int(geladen.kern.fehler_wert()).is_equal(0)
	assert_int(_kredit_gebucht(geladen)).is_equal(_kredit_gebucht(live))
	assert_str(_summe(geladen)).is_equal(_summe(live))


# AC-3: Ankunft, Laden, Abliefern und Erlös laufen durch den echten Kern; der Erlös ist größer als 0.
func test_ac3_kette_ankunft_laden_abliefern_erloes() -> void:
	var a: EchterKernAufbau = _start()
	var b: Beobachtung = Beobachtung.new()
	_live(a, N_TAGE * TAG_S, b)
	assert_int(a.kern.fehler_wert()).is_equal(0)
	assert_bool(b.ankunft).is_true()
	assert_int(b.geladen_teu).is_greater(0)
	assert_int(b.abgeliefert_teu).is_greater(0)
	assert_int(b.erloese).is_greater(0)
	# Der Erlös steht im Hauptbuch des Spielers.
	var erloes_zeilen: int = 0
	for z: HauptbuchZeile in _konto(a).hauptbuch:
		if z.art == HauptbuchZeile.Art.ERLOES and z.betrag > 0:
			erloes_zeilen += 1
	assert_int(erloes_zeilen + _konto(a).periode.erloese).is_greater(0)


# AC-4: Ohne Testläufer und ohne Setzaufrufe des Hosts holt Engpass die WirtschaftApi über das Register.
# Der Test belegt die Wirkung der Verdrahtung über das Register (Anmeldung der API in `host_start.gd`, Abruf in
# `Engpass.apis_verdrahten`); Engpass hat keinen Getter, daher der Umweg über `wert_ersatz`.
func test_ac4_engpass_holt_die_wirtschaftapi_ueber_das_register() -> void:
	var a: EchterKernAufbau = _start()
	assert_array(a.startfehler).is_empty()
	var engpass: Engpass = a.system(&"engpass") as Engpass
	var wirtschaft: Wirtschaft = a.system(&"wirtschaft") as Wirtschaft
	assert_object(engpass).is_not_null()
	assert_object(wirtschaft).is_not_null()
	# Beobachtbar ist die Verdrahtung über `wert_ersatz`: ohne WirtschaftApi wäre der Wert 0.
	var erwartet: int = wirtschaft.api().erloes_je_teu(1, 3)
	assert_int(erwartet).is_greater(0)
	assert_int(engpass.wert_ersatz(1, 3)).is_equal(erwartet)
