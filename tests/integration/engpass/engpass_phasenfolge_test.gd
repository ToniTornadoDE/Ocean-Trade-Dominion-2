## Prüft Phase 20 vor Phase 40 mit echtem [Engpass], [Fracht] und [SchiffeSystem] (Engpass Story 026; GDD Regel 4
## Schlusssatz, Edge Case „leere Warteschlange und Ankunft in derselben Sekunde“, AC-12; TR-engpass-002; ADR-0005 §5, §8).
## Hafen 2 mit einem Kai. A liegt am Kai, sein `liegezeit_ende` fällt auf die Sekunde t; die wartenden W1 (und W2)
## stehen seit t − 100 (t − 50); C hat `ankunft` in t. Die Ereignisse laufen durch die echte [EreignisWarteschlange]
## mit den Phasen aus den ausgelieferten Regeldaten; die Einfügefolge wechselt.
extends GdUnitTestSuite

const T: int = EngpassSchiffeAufbau.T + 40000
const HAFEN: int = EngpassSchiffeAufbau.HAFEN
const BESITZER: int = EngpassSchiffeAufbau.BESITZER
const KLASSE_K: StringName = &"1"
const A: int = 1 * 8388608 + 1
const W1: int = 1 * 8388608 + 2
const W2: int = 1 * 8388608 + 3
const C: int = 1 * 8388608 + 4


## Register, das die Anfragen von Engpass für sich aufzeichnet und an das Register des Aufbaus weiterreicht.
class SichtSpion extends LesesichtRegister:
	var innen: LesesichtRegister
	var angefragt: Array[StringName] = []

	func sicht(schluessel: StringName) -> Lesesicht:
		angefragt.append(schluessel)
		return innen.sicht(schluessel)

	func laufzeit_s() -> int:
		return innen.laufzeit_s()


class Lauf extends RefCounted:
	var a: EngpassSchiffeAufbau
	var spion: SichtSpion
	var schlange: EreignisWarteschlange = EreignisWarteschlange.new()
	var phasen: Dictionary
	var gelaufen: Array[Ereignis] = []


func _fahrend(a: EngpassSchiffeAufbau, quelle: int, ankunft: int) -> Schiff:
	var s: Schiff = Schiff.new(quelle, BESITZER, KLASSE_K, 1)
	s.linie = EngpassSchiffeAufbau.L
	s.richtung = Linie.Richtung.HIN
	s.abschnitt = 0
	s.zustand = SchiffZustand.Wert.FAEHRT
	s.t_start = ankunft - 22500
	s.t_ankunft = ankunft
	s.posten = [] as Array[Posten]
	s.reise_vergeben()
	a.schiffe.zustand().schiff_setzen(s)
	return s


func _ankunft(a: EngpassSchiffeAufbau, s: Schiff) -> void:
	a.register.zeit = s.t_ankunft
	var e: Ereignis = Ereignis.new()
	e.zeit = s.t_ankunft
	e.art = SchiffeSystem.EREIGNIS_ANKUNFT
	e.quelle = s.quelle
	e.nummer = s.reisezaehler - 1
	a.schiffe.ereignis_behandeln(e)


func _geplant(a: EngpassSchiffeAufbau, quelle: int) -> Ereignis:
	for e: Ereignis in a.schiffe.geplante_ereignisse():
		if e.quelle == quelle:
			return e
	return null


# Lage: A am Kai mit Liegezeitende t, W1 seit t − 100 (und W2 seit t − 50) wartend, C fährt mit Ankunft t.
# Die Ereignisse von A und C werden in der Folge [param c_zuerst] geplant.
func _lage(mit_w2: bool, c_zuerst: bool) -> Lauf:
	var l: Lauf = Lauf.new()
	l.a = EngpassSchiffeAufbau.bauen("kurz_laden", true, true)
	var a: EngpassSchiffeAufbau = l.a
	l.spion = SichtSpion.new()
	l.spion.innen = a.register
	a.engpass.lesesichten_setzen(l.spion)
	# Diese Lage hat kein Fracht-System im Register; die leere Quelle hält `wartend_b` bei 0 ohne Fehler (Story 036).
	a.engpass.sicht_quelle_setzen(EngpassPaarSicht.Quelle.new())
	var schiff_a: Schiff = _fahrend(a, A, T - 5000)
	_ankunft(a, schiff_a)
	assert_int(schiff_a.zustand).is_equal(SchiffZustand.Wert.AM_KAI)
	schiff_a.t_abfahrt = T
	var w1: Schiff = _fahrend(a, W1, T - 100)
	_ankunft(a, w1)
	assert_int(w1.zustand).is_equal(SchiffZustand.Wert.WARTET_AUF_KAI)
	if mit_w2:
		var w2: Schiff = _fahrend(a, W2, T - 50)
		_ankunft(a, w2)
		assert_int(w2.zustand).is_equal(SchiffZustand.Wert.WARTET_AUF_KAI)
	_fahrend(a, C, T)
	a.register.zeit = T
	var befund: LadeBefund = EreignisseAufbau.regeln_befund()
	assert_bool(befund.ist_gueltig()).is_true()
	l.phasen = befund.regeln.ereignisphasen()
	assert_int(l.phasen[SchiffeSystem.EREIGNIS_LIEGEZEIT_ENDE] as int).is_equal(20)
	assert_int(l.phasen[SchiffeSystem.EREIGNIS_ANKUNFT] as int).is_equal(40)
	var ea: Ereignis = _geplant(a, A)
	var ec: Ereignis = _geplant(a, C)
	assert_int(ea.zeit).is_equal(T)
	assert_int(ec.zeit).is_equal(T)
	var folge: Array[Ereignis] = []
	folge.append(ec if c_zuerst else ea)
	folge.append(ea if c_zuerst else ec)
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	for e: Ereignis in folge:
		assert_bool(l.schlange.planen(e, l.phasen[e.art] as int, fehler)).is_true()
	assert_int(fehler.wert).is_equal(0)
	return l


# Lässt das nächste Ereignis der Schlange laufen.
func _schritt(l: Lauf) -> Ereignis:
	var e: Ereignis = l.schlange.entnehmen()
	l.a.register.zeit = e.zeit
	l.a.schiffe.ereignis_behandeln(e)
	l.schlange.laufendes_beenden()
	l.gelaufen.append(e)
	return e


func _alle(l: Lauf) -> void:
	while not l.schlange.ist_leer():
		_schritt(l)


func _index(l: Lauf, methode: StringName, schiff: int) -> int:
	for i: int in l.a.aufrufe.size():
		var r: Dictionary = l.a.aufrufe[i]
		if r["methode"] == methode and r["schiff"] == schiff:
			return i
	return -1


func _schwere(l: Lauf) -> int:
	for e: EngpassBesitzerSicht.Eintrag in l.a.engpass.besitzer_sicht(BESITZER).engpaesse:
		if e.hafen == HAFEN:
			return e.schwere_pm
	return 0


func _schiff(l: Lauf, quelle: int) -> Schiff:
	return l.a.schiffe.zustand().schiff(quelle)


func _fehlerfrei(l: Lauf) -> void:
	assert_int(l.a.fehler_e.wert).is_equal(0)
	assert_int(l.a.fehler_s.wert).is_equal(0)


func _ac12_erster_teil(c_zuerst: bool) -> void:
	var l: Lauf = _lage(false, c_zuerst)
	assert_str(String(l.schlange.vorschau().art)).is_equal("liegezeit_ende")
	_alle(l)
	assert_int(l.gelaufen.size()).is_equal(2)
	assert_str(String(l.gelaufen[0].art)).is_equal("liegezeit_ende")
	assert_str(String(l.gelaufen[1].art)).is_equal("ankunft")
	var frei: int = _index(l, &"kai_freigeben", A)
	var anfrage: int = _index(l, &"kai_anfragen", C)
	assert_int(frei).is_greater_equal(0)
	assert_int(anfrage).is_greater(frei)
	assert_int(_schiff(l, W1).zustand).is_equal(SchiffZustand.Wert.AM_KAI)
	assert_int(_schiff(l, C).zustand).is_equal(SchiffZustand.Wert.WARTET_AUF_KAI)
	var paar: EngpassPaarSicht = l.a.engpass.paar_sicht(BESITZER, HAFEN)
	assert_int(paar.stau_seit).is_equal(T)
	assert_array(paar.warteschlange).is_equal([C])
	assert_int(_schwere(l)).is_equal(0)
	_fehlerfrei(l)


func _ac12_zweiter_teil(c_zuerst: bool) -> void:
	var l: Lauf = _lage(true, c_zuerst)
	_alle(l)
	assert_int(_index(l, &"kai_anfragen", C)).is_greater(_index(l, &"kai_freigeben", A))
	assert_int(_schiff(l, W1).zustand).is_equal(SchiffZustand.Wert.AM_KAI)
	assert_int(_schiff(l, W2).zustand).is_equal(SchiffZustand.Wert.WARTET_AUF_KAI)
	assert_int(_schiff(l, C).zustand).is_equal(SchiffZustand.Wert.WARTET_AUF_KAI)
	var paar: EngpassPaarSicht = l.a.engpass.paar_sicht(BESITZER, HAFEN)
	assert_array(paar.warteschlange).is_equal([W2, C])
	assert_int(paar.stau_seit).is_equal(T - 100)
	_fehlerfrei(l)


# AC-12, erster Teil, Einfügefolge C, A.
func test_ac12_wartender_geht_vor_ankommendem_einfuegefolge_c_a() -> void:
	_ac12_erster_teil(true)


# AC-12, erster Teil, umgekehrte Einfügefolge A, C: dasselbe Ergebnis.
func test_ac12_wartender_geht_vor_ankommendem_einfuegefolge_a_c() -> void:
	_ac12_erster_teil(false)


# AC-12 (zusätzlich W2), Einfügefolge C, A.
func test_ac12_mit_zweitem_wartenden_bleibt_stau_seit_einfuegefolge_c_a() -> void:
	_ac12_zweiter_teil(true)


# AC-12 (zusätzlich W2), Einfügefolge A, C.
func test_ac12_mit_zweitem_wartenden_bleibt_stau_seit_einfuegefolge_a_c() -> void:
	_ac12_zweiter_teil(false)


# Edge Case: Nach Phase 20 ist die Warteschlange leer (stau_seit KEINE); die Ankunft derselben Sekunde setzt stau_seit neu.
func test_leere_warteschlange_nach_phase_20_dann_ankunft_setzt_stau_seit_neu() -> void:
	var l: Lauf = _lage(false, true)
	assert_int(l.a.engpass.paar_sicht(BESITZER, HAFEN).stau_seit).is_equal(T - 100)
	var e: Ereignis = _schritt(l)
	assert_str(String(e.art)).is_equal("liegezeit_ende")
	assert_int(l.a.engpass.paar_sicht(BESITZER, HAFEN).stau_seit).is_equal(EngpassZustand.KEINE)
	assert_array(l.a.engpass.paar_sicht(BESITZER, HAFEN).warteschlange).is_empty()
	_schritt(l)
	assert_int(l.a.engpass.paar_sicht(BESITZER, HAFEN).stau_seit).is_equal(T)
	_fehlerfrei(l)


# AC-B1: Aufrufprotokoll (ADR-0005 §8): nur Paare der Matrix.
func test_ac_b1_aufrufprotokoll_zeigt_nur_paare_der_matrix() -> void:
	var l: Lauf = _lage(true, true)
	_alle(l)
	assert_int(l.a.aufrufe.size()).is_greater(0)
	var paare: Dictionary = {}
	for r: Dictionary in l.a.aufrufe:
		var aufrufer: StringName = r["aufrufer"]
		var angerufener: StringName = r["angerufener"]
		assert_bool(ApiRegister.ist_erlaubt(aufrufer, angerufener, r["rolle"])).is_true()
		paare["%s>%s" % [aufrufer, angerufener]] = true
	# Schiffe ruft Engpass, Engpass ruft Schiffe zurück; mehr kommt in diesem Lauf nicht vor.
	for p: String in paare:
		assert_bool(["schiffe>engpass", "fracht>engpass", "engpass>schiffe", "engpass>wirtschaft"].has(p)).is_true()
	assert_bool(paare.has("schiffe>engpass")).is_true()
	assert_bool(paare.has("engpass>schiffe")).is_true()
	# Kein Aufruf von Engpass außer an SchiffeApi und WirtschaftApi.
	for r: Dictionary in l.a.aufrufe:
		if r["aufrufer"] == &"engpass":
			assert_bool(r["angerufener"] == &"schiffe" or r["angerufener"] == &"wirtschaft").is_true()
	# Das Register von Engpass sah keine Anfrage außerhalb der Matrix; Schiffe ebenso.
	assert_str(l.a.register_engpass.fehler()).is_empty()
	assert_str(l.a.register_schiffe.fehler()).is_empty()
	# Liniennetz und Fracht nur über Lesesichten: Engpass fragt nur Sichten an.
	assert_bool(l.spion.angefragt.has(&"schiffe")).is_true()
	for s: StringName in l.spion.angefragt:
		assert_bool([&"schiffe", &"liniennetz", &"fracht"].has(s)).is_true()
	# Ein Paar außerhalb der Matrix lässt das Register scheitern.
	for rolle: Array in [[&"liniennetz", &"LiniennetzApi"], [&"fracht", &"FrachtApi"], [&"identitaet", &"IdentitaetApi"]]:
		var fremd: ApiRegister = ApiRegister.new(&"engpass", {})
		assert_object(fremd.api(rolle[0], rolle[1])).is_null()
		assert_str(fremd.fehler()).contains("außerhalb der Matrix")
