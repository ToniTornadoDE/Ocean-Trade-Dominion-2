## Prüft das Feld „Bestätigen gesperrt“ der Lesesicht (Brennpunkte Story 014; GDD Regel 14, AC-26;
## TR-brennpunkte-006). Der Kern ist ein Double; der echte Kern lehnt in Story 019 ab.
extends GdUnitTestSuite


func _kommando() -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = &"takt_setzen"
	k.besitzer = 1
	return k


func _liste_lesbar() -> void:
	var q: BmQuellenDouble = BmQuellenDouble.new()
	q.lt.feld_setzen(BmNetz.LINIE_B, &"lage", &"hinkt")
	var liste: BrennpunktListe = BrennpunkteLesesicht.lesen(1, q,
			BrennpunkteRegeln.new(3, 3, 1500, 250, 2), Fehlerzaehler.new())
	assert_int(liste.eintraege.size()).is_equal(1)


func test_ac26_gesperrt_ausserhalb_live_mit_grund_netz_holt_auf() -> void:
	for zustand: StringName in [&"laden", &"nachholen", &"pausiert"]:
		var kern: BmKernDouble = BmKernDouble.new()
		kern.zustand_setzen(zustand)
		assert_str(BrennpunkteLesesicht.bestaetigen_sperre(kern.lesesicht)).is_equal("bm_nicht_live")
		_liste_lesbar()


func test_ac26_zeitraffer_ist_nachholen_und_gesperrt() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	kern.zustand_setzen(&"nachholen", &"netz_holt_auf")
	assert_str(BrennpunkteLesesicht.bestaetigen_sperre(kern.lesesicht)).is_equal("bm_nicht_live")


func test_ac26_live_ohne_sperre() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	assert_str(BrennpunkteLesesicht.bestaetigen_sperre(kern.lesesicht)).is_equal("")


func test_sperre_liest_nur_kern_status_und_sendet_nie() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	kern.zustand_setzen(&"nachholen")
	BrennpunkteLesesicht.bestaetigen_sperre(kern.lesesicht)
	assert_int(kern.lesesicht_aufrufe(&"kern_status")).is_equal(1)
	assert_int(kern.lesesicht_aufrufe(&"snapshot")).is_equal(0)
	assert_int(kern.sende_protokoll.size()).is_equal(0)
	assert_int(kern.pruef_protokoll.size()).is_equal(0)


func test_ac26_kern_lehnt_nicht_live_ab_brennpunkte_sendet_nie() -> void:
	var kern: BmKernDouble = BmKernDouble.new()
	kern.zustand_setzen(&"nachholen")
	kern.pruefung_setzen(false, KernZustand.GRUND_NICHT_LIVE)
	var ergebnis: PruefErgebnis = kern.kommandos.kommando_pruefen(_kommando())
	assert_bool(ergebnis.angenommen).is_false()
	assert_str(ergebnis.grund).is_equal("nicht_live")
	assert_int(kern.sende_protokoll.size()).is_equal(0)
