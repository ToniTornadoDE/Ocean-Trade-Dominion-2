## Prüft die Prüfkette von `schiffszahl_setzen` (Schiffe Story 011, GDD AC-9 bis AC-11,
## TR-schiffe-004). Die Prüfung ist wirkungsfrei: Abschnitt und Fehlerzähler bleiben gleich.
extends GdUnitTestSuite

const SPIELER: int = 1
const KI: int = 2
const L: int = 100
const M: int = 101
const N: int = 102
const AUFGELOEST_EIGEN: int = 103
const AUFGELOEST_FREMD: int = 104
const UNBEKANNT: int = 777
const T_JETZT: int = 1794200000
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const HAFEN: int = 4


## Register, das die Lesesicht des Liniennetzes liefert.
class Register extends LesesichtRegister:
	var liniennetz: LiniennetzLesesicht = null

	func sicht(schluessel: StringName) -> Lesesicht:
		return liniennetz if schluessel == &"liniennetz" else null


## Umlaufquelle ohne Wert: die Prüfung braucht keinen Bedarf.
class KeineQuelle extends UmlaufQuelle:
	func umlauf_s(_haefen: Array[int], _bezugsklasse: int) -> int:
		return UmlaufQuelle.KEINE


class Aufbau extends RefCounted:
	var haus: SchiffeSystem
	var register: Register = Register.new()
	var naechste_quelle: int = 1000


func _bauen(flotte_max: int = 150) -> Aufbau:
	var a: Aufbau = Aufbau.new()
	var p: SchiffeRegeldaten.Pruefung = SchiffeRegeldaten.pruefen(500, 1200, 6, 500, flotte_max, 700)
	assert_bool(p.ok()).is_true()
	a.haus = SchiffeSystem.new(KernEinstellungen.new(), p.regeldaten, SchiffeFixture.welt_leser())
	a.haus.fehler_port_setzen(FehlerPort.new())
	# Liniennetz: L und M und N (N gehört der KI), zwei aufgelöste Linien.
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	assert_bool(ln.ok()).is_true()
	var netz: Liniennetz = Liniennetz.new(KernEinstellungen.new(), ln.regeldaten,
			WeltLeser.aus_abschnitt(WeltMini.daten()))
	var haefen: Array[int] = [1, 2]
	netz.zustand().setzen(Linie.new(L, SPIELER, haefen, 1))
	netz.zustand().setzen(Linie.new(M, SPIELER, haefen, 1))
	netz.zustand().setzen(Linie.new(N, KI, haefen, 1))
	var eigen: Linie = Linie.new(AUFGELOEST_EIGEN, SPIELER, haefen, 1)
	eigen.status = Linie.Status.AUFGELOEST
	netz.zustand().setzen(eigen)
	var fremd: Linie = Linie.new(AUFGELOEST_FREMD, KI, haefen, 1)
	fremd.status = Linie.Status.AUFGELOEST
	netz.zustand().setzen(fremd)
	a.register.liniennetz = LiniennetzLesesicht.aufbauen(netz.zustand(), ln.regeldaten,
			KeineQuelle.new(), {} as Dictionary[int, int], T_JETZT)
	a.haus.nach_laden_ableiten(a.register)
	return a


# Legt [param anzahl] Schiffe an: Linie 0 heißt unzugeteilt.
func _schiffe(a: Aufbau, besitzer: int, linie: int, anzahl: int, ausscheidend: bool = false) -> void:
	for i: int in anzahl:
		var s: Schiff = Schiff.new(a.naechste_quelle, besitzer, &"1", HAFEN)
		a.naechste_quelle += 1
		s.linie = linie
		s.ausscheidend = ausscheidend
		if linie != 0:
			s.zustand = SchiffZustand.Wert.FAEHRT
		a.haus.zustand().schiff_setzen(s)


# L mit [param zugeteilt] zugeteilten und [param frei] unzugeteilten Schiffen des Spielers.
func _lage_l(a: Aufbau, zugeteilt: int, frei: int) -> void:
	_schiffe(a, SPIELER, L, zugeteilt)
	_schiffe(a, SPIELER, 0, frei)


func _kommando(besitzer: int, linie: int, soll: int) -> Kommando:
	var k: Kommando = Kommando.new()
	k.besitzer = besitzer
	k.art = SchiffeSystem.ART_SCHIFFSZAHL_SETZEN
	k.nutzdaten = {"linie": linie, "soll": soll}
	return k


func _bytes(a: Aufbau) -> PackedByteArray:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	s.schluessel = a.haus.schluessel()
	s.version = a.haus.version()
	a.haus.abschnitt_schreiben(s)
	var e: WertbaumKodierer.Ergebnis = s.kodieren()
	assert_bool(e.ok).is_true()
	return e.bytes


# Prüft und stellt Wirkungsfreiheit fest; liefert den Grund (leer bei Annahme).
func _grund(a: Aufbau, besitzer: int, linie: int, soll: int) -> StringName:
	var vorher: PackedByteArray = _bytes(a)
	var fehler: int = a.haus.fehlerzaehler()
	var ergebnis: PruefErgebnis = a.haus.kommando_pruefen(_kommando(besitzer, linie, soll))
	assert_bool(_bytes(a) == vorher).is_true()
	assert_int(a.haus.fehlerzaehler()).is_equal(fehler)
	assert_bool(ergebnis.angenommen).is_equal(ergebnis.grund == &"")
	return ergebnis.grund


func _zugeteilt(a: Aufbau, linie: int) -> int:
	var n: int = 0
	for s: Schiff in a.haus.zustand().schiffe():
		if s.linie == linie and not s.ausscheidend:
			n += 1
	return n


# AC-9
func test_ac9_linie_unbekannt() -> void:
	var a: Aufbau = _bauen()
	assert_str(_grund(a, SPIELER, UNBEKANNT, 1)).is_equal("linie_unbekannt")


func test_ac9_ohne_lesesicht_gilt_linie_unbekannt() -> void:
	var a: Aufbau = _bauen()
	a.register.liniennetz = null
	assert_str(_grund(a, SPIELER, L, 1)).is_equal("linie_unbekannt")


func test_ac9_nicht_besitzer() -> void:
	var a: Aufbau = _bauen()
	assert_str(_grund(a, SPIELER, N, 1)).is_equal("nicht_besitzer")


func test_ac9_linie_aufgeloest() -> void:
	var a: Aufbau = _bauen()
	assert_str(_grund(a, SPIELER, AUFGELOEST_EIGEN, 1)).is_equal("linie_aufgeloest")


func test_ac9_soll_ungueltig_unter_0_und_ueber_flotte_max() -> void:
	var a: Aufbau = _bauen()
	_lage_l(a, 2, 1)
	assert_str(_grund(a, SPIELER, L, -1)).is_equal("soll_ungueltig")
	assert_str(_grund(a, SPIELER, L, 151)).is_equal("soll_ungueltig")


func test_ac9_soll_unveraendert() -> void:
	var a: Aufbau = _bauen()
	_lage_l(a, 2, 1)
	assert_str(_grund(a, SPIELER, L, 2)).is_equal("soll_unveraendert")


func test_ac9_zu_wenig_schiffe_ohne_teilzuteilung() -> void:
	var a: Aufbau = _bauen()
	_lage_l(a, 2, 1)
	assert_str(_grund(a, SPIELER, L, 4)).is_equal("zu_wenig_schiffe")
	assert_int(_zugeteilt(a, L)).is_equal(2)


func test_ac9_angenommen_3_und_0() -> void:
	var a: Aufbau = _bauen()
	_lage_l(a, 2, 1)
	assert_str(_grund(a, SPIELER, L, 3)).is_equal("")
	assert_str(_grund(a, SPIELER, L, 0)).is_equal("")


func test_ac9_angenommen_bis_flotte_max() -> void:
	var a: Aufbau = _bauen()
	_lage_l(a, 2, 148)
	assert_str(_grund(a, SPIELER, L, 150)).is_equal("")


func test_ac9_soll_0_bei_0_zugeteilten_ist_unveraendert() -> void:
	var a: Aufbau = _bauen()
	assert_str(_grund(a, SPIELER, L, 0)).is_equal("soll_unveraendert")


# AC-10
func test_ac10_unbekannte_linie_vor_soll_ungueltig() -> void:
	var a: Aufbau = _bauen()
	assert_str(_grund(a, SPIELER, UNBEKANNT, -1)).is_equal("linie_unbekannt")


func test_ac10_fremde_aufgeloeste_linie_ist_nicht_besitzer() -> void:
	var a: Aufbau = _bauen()
	assert_str(_grund(a, SPIELER, AUFGELOEST_FREMD, -1)).is_equal("nicht_besitzer")


func test_ac10_eigene_aufgeloeste_linie_vor_soll_ungueltig() -> void:
	var a: Aufbau = _bauen()
	assert_str(_grund(a, SPIELER, AUFGELOEST_EIGEN, -1)).is_equal("linie_aufgeloest")


func test_ac10_soll_ungueltig_vor_soll_unveraendert() -> void:
	var a: Aufbau = _bauen(1)
	_schiffe(a, SPIELER, L, 2)
	assert_str(_grund(a, SPIELER, L, 2)).is_equal("soll_ungueltig")


func test_ac10_soll_ungueltig_vor_zu_wenig_schiffe() -> void:
	var a: Aufbau = _bauen()
	_schiffe(a, SPIELER, 0, 1)
	assert_str(_grund(a, SPIELER, L, 151)).is_equal("soll_ungueltig")


# AC-11
func test_ac11_zaehlt_freie_und_ausscheidende_der_eigenen_linie() -> void:
	var a: Aufbau = _bauen()
	_schiffe(a, SPIELER, L, 1)
	_schiffe(a, SPIELER, 0, 1)
	_schiffe(a, SPIELER, L, 1, true)
	_schiffe(a, SPIELER, M, 1, true)
	_schiffe(a, SPIELER, M, 1)
	_schiffe(a, KI, 0, 1)
	assert_str(_grund(a, SPIELER, L, 3)).is_equal("")
	assert_str(_grund(a, SPIELER, L, 4)).is_equal("zu_wenig_schiffe")


# Fehlende oder falsch typisierte Nutzdaten
func test_nutzdaten_ohne_soll_ist_soll_ungueltig() -> void:
	var a: Aufbau = _bauen()
	var k: Kommando = _kommando(SPIELER, L, 1)
	k.nutzdaten = {"linie": L}
	assert_str(a.haus.kommando_pruefen(k).grund).is_equal("soll_ungueltig")
