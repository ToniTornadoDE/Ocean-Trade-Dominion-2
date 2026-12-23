## Startzustand nach Regel 15 (Investitionen Story 006, AC-22, AC-23): Heimatregion, Startlinie, Startschiff, Zuteilung.
## Integrationstest: liest die Regeldaten-Bündel aus Dateien und baut die Hülle mit den Weltdaten. Reihenfolge und `quelle`
## prüft das Aufrufprotokoll der Doubles; die echten Systeme zeigt `test_echte_systeme_...`.
extends GdUnitTestSuite

const Szenario := preload("res://tests/support/investitionen/in_szenario.gd")
const IdentitaetSpion := preload("res://tests/support/investitionen/in_identitaet_spion.gd")

const LINIE_1: int = 12_582_912
const SCHIFF_1: int = 12_582_913
## Solo-Fall: das Startschiff bekommt die erste `quelle` des Bereichs, weil keine Linie davor entsteht.
const ERSTE_QUELLE: int = 12_582_912
## Heimathafen der echten Gründung im Nachtrag-Test (ADR-0005 §8, 2026-12-20); liegt nicht in Region 1.
const HEIMATHAFEN_NICHT_1: int = 3


class Aufbau:
	extends RefCounted
	var huelle: Investitionen
	var geruest: Szenario.Geruest
	var gruendung: Gruendung
	var fehler: FehlerPort
	var zaehler: Fehlerzaehler
	var register: LesesichtRegister
	var besitz: Besitz
	var regeldaten: InvestitionenRegeldaten


func _befund(pfad: String) -> LadeBefund:
	var befund: LadeBefund = RegeldatenLader.new().laden(Szenario.buendel_text(pfad), "", "", "")
	assert_bool(befund.ist_gueltig()).is_true()
	return befund


## Baut die Hülle über [HostSysteme] (wie der Host), mit der Tabelle [param heimathaefen] statt der des Hosts.
func _aufbau(pfad: String, heimathaefen: Dictionary = {2: 5}, identitaet_hafen: int = 1,
		mit_identitaet: bool = true) -> Aufbau:
	var befund: LadeBefund = _befund(pfad)
	var a: Aufbau = Aufbau.new()
	a.huelle = Investitionen.new([1, 2] as Array[int], befund.investitionen_regeldaten, befund.regeln.welt, heimathaefen)
	a.geruest = Szenario.geruest_bauen()
	a.geruest.verdrahten(a.huelle)
	a.zaehler = Fehlerzaehler.new()
	a.fehler = FehlerPort.new(a.zaehler)
	a.huelle.fehler_port_setzen(a.fehler)
	var besitz: Besitz = Besitz.new()
	a.besitz = besitz
	a.regeldaten = befund.investitionen_regeldaten
	a.gruendung = Gruendung.new()
	a.gruendung.binden(besitz, a.fehler)
	var systeme: Array[Fachsystem] = [a.huelle]
	if mit_identitaet:
		systeme.append(IdentitaetSpion.new(identitaet_hafen))
	a.register = LesesichtRegister.new(null, systeme)
	return a


func _linie_aufrufe(a: Aufbau) -> Array:
	return a.geruest.protokoll.aufrufe.filter(func(x: Variant) -> bool: return x.name == &"linie_anlegen")


func test_ac22_startzustand_beider_besitzer_nach_regel_15() -> void:
	var a: Aufbau = _aufbau(Szenario.PFAD_IN_WELT)
	a.huelle.startzustand_anlegen(a.gruendung, a.register)
	assert_array(a.huelle.regionen(1)).is_equal([1])
	assert_array(a.huelle.regionen(2)).is_equal([3])
	var p: Szenario.AufrufprotokollKlasse = a.geruest.protokoll
	assert_array(p.argumente_von(&"linie_anlegen", 0)).is_equal([LINIE_1, 1, [1, 2], 0, 0])
	assert_array(p.argumente_von(&"schiff_anlegen", 0)).is_equal([SCHIFF_1, 1, 1, Szenario.KLASSE_K])
	assert_array(p.argumente_von(&"startzuteilung_setzen", 0)).is_equal([1, LINIE_1, 1])
	# Besitzer 2: Linie [5, 6], K an Hafen 5, in Bereich 1 des Besitzers 2.
	var linie_2: Array = p.argumente_von(&"linie_anlegen", 1)
	assert_array(linie_2.slice(1, 4)).is_equal([2, [5, 6], 0])
	assert_array(p.argumente_von(&"schiff_anlegen", 1).slice(1, 4)).is_equal([2, 5, Szenario.KLASSE_K])
	assert_int(a.zaehler.wert).is_equal(0)
	# Ohne Kosten und ohne Eingriff: keine Kaufzeile, keine Buchung, keine Eingriffs-ID, Stilmaß 0 ("zu klein").
	assert_int(p.anzahl(&"kauf_buchen")).is_equal(0)
	assert_int(p.anzahl(&"kauf_pruefen")).is_equal(0)
	assert_int(a.besitz.naechster_eingriff()).is_equal(Besitz.new().naechster_eingriff())
	var folgen: Array[PackedInt32Array] = [PackedInt32Array([1, 2])]
	var hub: int = InvestitionenFormeln.hub_pm(a.regeldaten, folgen)
	assert_int(hub).is_equal(0)
	assert_str(InvestitionenFormeln.stil_etikett(a.regeldaten, hub)).is_equal(InvestitionenFormeln.ETIKETT_ZU_KLEIN)
	# Reihenfolge: Linie, Schiff, Zuteilung je Besitzer; nie ein Kauf, nie eine Eingriffs-ID.
	assert_array(p.namen()).is_equal([&"linie_anlegen", &"schiff_anlegen", &"startzuteilung_setzen",
			&"linie_anlegen", &"schiff_anlegen", &"startzuteilung_setzen"])


func test_ac22_heimathafen_von_besitzer_1_folgt_der_identitaet() -> void:
	var a: Aufbau = _aufbau(Szenario.PFAD_IN_WELT, {2: 5}, 3)
	a.huelle.startzustand_anlegen(a.gruendung, a.register)
	assert_array(a.huelle.regionen(1)).is_equal([2])
	assert_array(a.geruest.protokoll.argumente_von(&"linie_anlegen", 0).slice(1, 4)).is_equal([1, [3, 4], 0])
	assert_array(a.geruest.protokoll.argumente_von(&"schiff_anlegen", 0).slice(1, 3)).is_equal([1, 3])


func test_ac22_ohne_heimathafen_der_identitaet_gilt_hafen_1() -> void:
	var a: Aufbau = _aufbau(Szenario.PFAD_IN_WELT, {2: 5}, 0, false)
	a.huelle.startzustand_anlegen(a.gruendung, a.register)
	assert_array(a.huelle.regionen(1)).is_equal([1])
	assert_array(a.geruest.protokoll.argumente_von(&"schiff_anlegen", 0).slice(1, 3)).is_equal([1, 1])


func test_ac23_gleichstand_waehlt_die_kleinere_kennung() -> void:
	var a: Aufbau = _aufbau(Szenario.PFAD_IN_GLEICH)
	a.huelle.startzustand_anlegen(a.gruendung, a.register)
	assert_array(a.geruest.protokoll.argumente_von(&"linie_anlegen", 0).slice(1, 4)).is_equal([1, [1, 2], 0])


func test_ac23_gleichstand_bei_90_waehlt_hafen_3() -> void:
	var a: Aufbau = _aufbau(Szenario.PFAD_IN_GLEICH_90)
	a.huelle.startzustand_anlegen(a.gruendung, a.register)
	assert_array(a.geruest.protokoll.argumente_von(&"linie_anlegen", 0).slice(1, 4)).is_equal([1, [1, 3], 0])


func test_ac23_solo_region_hat_keine_linie_und_das_schiff_bleibt_unzugeteilt() -> void:
	var a: Aufbau = _aufbau(Szenario.PFAD_IN_SOLO)
	a.huelle.startzustand_anlegen(a.gruendung, a.register)
	var p: Szenario.AufrufprotokollKlasse = a.geruest.protokoll
	var von_1: Array = _linie_aufrufe(a).filter(func(x: Variant) -> bool: return x.argumente[1] == 1)
	assert_int(von_1.size()).is_equal(0)
	assert_int(p.aufrufe.filter(func(x: Variant) -> bool:
			return x.name == &"startzuteilung_setzen" and x.argumente[0] == 1).size()).is_equal(0)
	assert_array(p.argumente_von(&"schiff_anlegen", 0)).is_equal([ERSTE_QUELLE, 1, 1, Szenario.KLASSE_K])
	assert_int(a.zaehler.wert).is_equal(0)


func test_startzustand_verwerfen_leert_alle_regionen() -> void:
	var a: Aufbau = _aufbau(Szenario.PFAD_IN_WELT)
	a.huelle.startzustand_anlegen(a.gruendung, a.register)
	a.huelle.startzustand_verwerfen()
	assert_array(a.huelle.besitzer()).is_empty()
	assert_array(a.huelle.regionen(1)).is_empty()


func test_ohne_heimathafen_der_ki_bleibt_die_regionsliste_leer() -> void:
	var a: Aufbau = _aufbau(Szenario.PFAD_IN_WELT, {})
	a.huelle.startzustand_anlegen(a.gruendung, a.register)
	assert_array(a.huelle.regionen(2)).is_empty()
	assert_int(a.geruest.protokoll.anzahl(&"schiff_anlegen")).is_equal(1)
	assert_int(a.zaehler.wert).is_equal(0)


func test_startzustand_ausserhalb_der_gruendung_vergibt_keine_quelle_und_meldet_e() -> void:
	var a: Aufbau = _aufbau(Szenario.PFAD_IN_WELT)
	a.gruendung.loesen()
	a.huelle.startzustand_anlegen(a.gruendung, a.register)
	assert_int(a.geruest.protokoll.anzahl(&"schiff_anlegen")).is_equal(0)
	assert_int(a.zaehler.wert).is_greater(0)


func test_gescheiterte_gruendung_verwirft_schiffe_liniennetz_und_engpass_wieder() -> void:
	var befund: LadeBefund = _befund(Szenario.PFAD_IN_WELT)
	var einstellungen: KernEinstellungen = KernEinstellungen.new()
	var systeme: Array[Fachsystem] = HostSysteme.bauen(befund, einstellungen)
	var liniennetz: Liniennetz = null
	var schiffe: SchiffeSystem = null
	var engpass: Engpass = null
	for sys: Fachsystem in systeme:
		if sys is Liniennetz:
			liniennetz = sys as Liniennetz
		elif sys is SchiffeSystem:
			schiffe = sys as SchiffeSystem
		elif sys is Engpass:
			engpass = sys as Engpass
	var leer_linien: int = liniennetz.zustand().linien().size()
	var leer_schiffe: int = schiffe.zustand().schiffe().size()
	liniennetz.zustand().setzen(Linie.new(LINIE_1, 1, [1, 2] as Array[int], 0))
	schiffe.zustand().schiff_setzen(Schiff.new(SCHIFF_1, 1, &"1", 1))
	engpass.zustand().grundsaetze_setzen(1, EngpassZustand.EngpassGrundsaetze.new())
	assert_array(engpass.zustand().grundsatz_besitzer()).is_equal([1])
	assert_int(liniennetz.zustand().linien().size()).is_equal(leer_linien + 1)
	for sys: Fachsystem in systeme:
		sys.startzustand_verwerfen()
	assert_int(liniennetz.zustand().linien().size()).is_equal(leer_linien)
	assert_int(schiffe.zustand().schiffe().size()).is_equal(leer_schiffe)
	assert_array(engpass.zustand().grundsatz_besitzer()).is_empty()


## Reederei-Identität für den Aufbau: meldet einen festen Heimathafen über `identitaet_lesen()` (ADR-0005 §8,
## Nachtrag 2026-12-20).
class IdentitaetFest:
	extends IdentitaetApi
	var hafen: int = 0
	var aufrufe: int = 0

	func _init(hafen_: int) -> void:
		hafen = hafen_

	func identitaet_lesen() -> IdentitaetLesesicht:
		aufrufe += 1
		var sicht: IdentitaetLesesicht = IdentitaetLesesicht.new()
		sicht.heimathafen = hafen
		return sicht


# Aufbau ohne Lesesicht `identitaet`; der Heimathafen kommt nur über die IdentitaetApi im ApiRegister.
func _aufbau_mit_api(identitaet: IdentitaetApi) -> Aufbau:
	var a: Aufbau = _aufbau(Szenario.PFAD_IN_WELT, {2: 5}, 0, false)
	var angebot: Dictionary = a.geruest.angebot()
	angebot[ApiRegister.angebot_schluessel(&"identitaet", &"IdentitaetApi")] = identitaet
	var register: ApiRegister = ApiRegister.new(&"investitionen", angebot)
	a.huelle.apis_verdrahten(register)
	assert_str(register.fehler()).is_empty()
	return a


func test_nachtrag_heimathafen_kommt_ueber_identitaet_lesen() -> void:
	var identitaet: IdentitaetFest = IdentitaetFest.new(3)
	var a: Aufbau = _aufbau_mit_api(identitaet)
	a.huelle.startzustand_anlegen(a.gruendung, a.register)
	# Heimatregion 2 erschlossen, Startlinie [3, 4], Startschiff an Hafen 3; die Prüfung sieht Region 2 als erschlossen.
	assert_array(a.huelle.regionen(1)).is_equal([2])
	assert_array(a.geruest.protokoll.argumente_von(&"linie_anlegen", 0).slice(1, 4)).is_equal([1, [3, 4], 0])
	assert_array(a.geruest.protokoll.argumente_von(&"schiff_anlegen", 0).slice(1, 3)).is_equal([1, 3])
	assert_bool(a.huelle.erschlossen(1, 3)).is_true()
	assert_bool(a.huelle.erschlossen(1, 1)).is_false()
	assert_int(identitaet.aufrufe).is_greater(0)
	assert_int(a.zaehler.wert).is_equal(0)


func test_nachtrag_identitaet_ohne_heimathafen_gilt_hafen_1() -> void:
	var a: Aufbau = _aufbau_mit_api(IdentitaetFest.new(0))
	a.huelle.startzustand_anlegen(a.gruendung, a.register)
	assert_array(a.huelle.regionen(1)).is_equal([1])
	assert_array(a.geruest.protokoll.argumente_von(&"schiff_anlegen", 0).slice(1, 3)).is_equal([1, 1])


func test_nachtrag_host_verdrahtet_identitaet_lesen_im_echten_kern() -> void:
	var e: EchterKernAufbau = EchterKernAufbau.bauen()
	var huelle: Investitionen = e.system(&"investitionen") as Investitionen
	var haus: Identitaet = e.system(&"identitaet") as Identitaet
	assert_object(huelle).is_not_null()
	assert_object(haus).is_not_null()
	assert_object(huelle.get(&"_identitaet")).is_same(haus.api())
	# Regeldaten-Wert `spieler_heimathafen` 3 (nicht 1; Reederei-Identität Regel 6): die Heimatregion liegt dort.
	var regeldaten: IdentitaetRegeldaten = haus.get(&"_regeldaten") as IdentitaetRegeldaten
	regeldaten.set(&"_spieler_heimathafen", HEIMATHAFEN_NICHT_1)
	assert_int(regeldaten.spieler_heimathafen).is_equal(HEIMATHAFEN_NICHT_1)
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee Linie"
	g.hausfarbe = &"blau"
	g.heimathafen = HEIMATHAFEN_NICHT_1
	g.welt_seed = EchterKernAufbau.WELT_SEED
	assert_int(e.kern.welt_gruenden(g)).is_greater_equal(0)
	var sicht: IdentitaetLesesicht = haus.api().identitaet_lesen()
	assert_int(sicht.heimathafen).is_equal(HEIMATHAFEN_NICHT_1)
	assert_int(sicht.heimatregion).is_not_equal(1)
	assert_array(huelle.regionen(1)).is_equal([sicht.heimatregion])
	assert_bool(huelle.erschlossen(1, HEIMATHAFEN_NICHT_1)).is_true()
	assert_bool(huelle.erschlossen(1, 1)).is_false()
