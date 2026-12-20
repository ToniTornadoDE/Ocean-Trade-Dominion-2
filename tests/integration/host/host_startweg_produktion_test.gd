## Prüft den Produktionsstart am echten Kern (simulationskern/066, Befunde B1 und B2): Der Aufbau folgt dem
## Spielstart ([HostSysteme], [HostStart]); es gibt keinen Testläufer. B1: Ohne `wirtschaft` in
## [constant Startweg.PLAN_SCHLUESSEL] läuft nie ein `stichtag` (ADR-0005 §1, Folgeplan). B2: Fracht rechnet den
## Wegplan nur, wenn der Startweg ihr die Weltdaten gibt (`welt_setzen`). Hinweis: Im ausgelieferten Spiel wirkt der
## Startweg erst, wenn `Host.Eingaben.systeme_starten` gesetzt ist (einstieg/001); der Test ruft ihn wie der Host.
extends GdUnitTestSuite


# B1: Nach der Gründung steht je Konto ein `stichtag` in der Warteschlange.
func test_b1_stichtag_ist_nach_dem_produktionsstart_geplant() -> void:
	var a: EchterKernAufbau = EchterKernAufbau.bauen()
	assert_array(a.startfehler).is_empty()
	assert_bool(a.gruenden()).is_true()
	var wirtschaft: Wirtschaft = a.system(&"wirtschaft") as Wirtschaft
	assert_int(wirtschaft.naechster_stichtag_s()).is_greater(0)
	var gefunden: int = 0
	for e: Ereignis in a.kern.warteschlange().eintraege_kopieren():
		if e.art == Wirtschaft.EREIGNIS_STICHTAG:
			gefunden += 1
	assert_int(gefunden).is_greater(0)


# B1: Nach Ablauf eines Stichtags ist der nächste Stichtag verschoben und die Kasse um Erlöse minus Betriebskosten der
# Periode verändert. Das Schiff ist ohne Kaufmarke angelegt und zahlt die volle Periode (`betrieb_periode`). Zuerst
# prüft der Test, dass die Flotte der Wirtschaft nicht leer ist, sonst wäre "Kasse sinkt" leer erfüllt.
func test_b1_nach_einem_stichtag_sind_kasse_und_naechster_stichtag_verschoben() -> void:
	var a: EchterKernAufbau = EchterKernAufbau.bauen()
	assert_bool(a.gruenden()).is_true()
	a.abarbeiten()
	a.bestuecken()
	var wirtschaft: Wirtschaft = a.system(&"wirtschaft") as Wirtschaft
	var konto: Konto = wirtschaft.konto(EchterKernAufbau.BESITZER)
	var erster: int = wirtschaft.naechster_stichtag_s()
	# Eine Sekunde vor dem Stichtag: Flotte, Kasse, Erlöse und Periodenbeginn festhalten.
	a.live(erster - a.uhr.jetzt_s() - 1, 60)
	assert_int(a.uhr.jetzt_s()).is_equal(erster - 1)
	assert_int(wirtschaft.naechster_stichtag_s()).is_equal(erster)
	# Zwei K: das von `bestuecken` und das Startschiff von Besitzer 1 (Investitionen Regel 15, Story investitionen/006).
	var flotte: Dictionary[StringName, int] = {
		Wirtschaft.klassen_schluessel(EchterKernAufbau.KLASSE_K): 2}
	assert_int(wirtschaft.lesesicht_aufbauen(EchterKernAufbau.BESITZER).betrieb_aufgelaufen).is_greater(0)
	var kasse_vorher: int = konto.kasse
	var erloese: int = konto.periode.erloese
	var betrieb: int = WirtschaftFormeln.betrieb_periode(flotte, konto.kaufmarken, konto.periode.beginn_s, erster,
			wirtschaft._betriebskosten_tabelle(), FehlerPort.new())
	assert_int(betrieb).is_greater(0)
	assert_int(konto.schuld).is_equal(0)
	a.live(2, 1)
	assert_int(a.kern.fehler_wert()).is_equal(0)
	assert_int(wirtschaft.naechster_stichtag_s()).is_greater(erster)
	assert_int(konto.kasse).is_less(kasse_vorher + erloese)
	assert_int(konto.kasse).is_equal(kasse_vorher + erloese - betrieb)


# B2: Nach dem Bestücken kennt Fracht die Weltdaten, und der Wegplan der Linie 1-2-3 hat einen Weg.
func test_b2_wegplan_hat_nach_dem_bestuecken_einen_weg() -> void:
	var a: EchterKernAufbau = EchterKernAufbau.bauen()
	assert_bool(a.gruenden()).is_true()
	a.abarbeiten()
	a.bestuecken()
	var fracht: Fracht = a.system(&"fracht") as Fracht
	assert_int(fracht.wegplan_lesen(EchterKernAufbau.BESITZER).anzahl()).is_greater(0)
	assert_object(fracht.wegplan_lesen(EchterKernAufbau.BESITZER).erste_linie(1, 3)).is_not_null()
