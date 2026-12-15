## Prüft, dass neue Regeldaten erst ab der nächsten Reise oder Liegezeit wirken (Schiffe Story 029, GDD AC-40,
## TR-schiffe-011; ADR-0002 §9 Schritt 7, ADR-0004 §9). Der Abschnitt `schiffe` wird mit den Regeldaten `S1`
## geschrieben und in ein System mit anderen Regeldaten (`zeit_faktor_pm` 250, `grund_s` 600) gelesen.
## Linie L hat die Häfen [1, 2, 3]. S1 fährt von Hafen 2 zu Hafen 3 (Ankunft X), S2 liegt am Kai von Hafen 2
## (Liegezeitende Y) und fährt danach 200 sm nach Hafen 3. Die Ereignisse laufen über `ereignis_behandeln`,
## genau so, wie die Warteschlange sie aus `geplante_ereignisse` zustellt.
extends GdUnitTestSuite

const SPIELER: int = 1
const L: int = 100
const T: int = 1794400000
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const KLASSE_K: StringName = &"1"
const SCHIFF_FAHRT: int = (SPIELER << 23) + 1
const SCHIFF_KAI: int = (SPIELER << 23) + 2
const X: int = T + 1000
const Y: int = T + 500
const NEU_ZEIT_FAKTOR: int = 250
const NEU_GRUND_S: int = 600
const NEU_REISE_200_SM_S: int = 15000
const ALT_REISE_200_SM_S: int = 30000
const NetzDouble: GDScript = preload("res://tests/support/fakes/liniennetz_double.gd")


class KeineQuelle extends UmlaufQuelle:
	func umlauf_s(_haefen: Array[int], _bezugsklasse: int) -> int:
		return UmlaufQuelle.KEINE


class Register extends LesesichtRegister:
	var liniennetz: LiniennetzLesesicht = null

	func sicht(schluessel: StringName) -> Lesesicht:
		return liniennetz if schluessel == &"liniennetz" else null

	func laufzeit_s() -> int:
		return T


class Aufbau extends RefCounted:
	var haus: SchiffeSystem
	var e: Fehlerzaehler = Fehlerzaehler.new()


## Baut ein System mit den Regeldaten (zeit_faktor_pm, grund_s) und sonst den Werten von `S1`.
func _bauen(zeit_faktor: int, grund: int) -> Aufbau:
	var a: Aufbau = Aufbau.new()
	var pr: SchiffeRegeldaten.Pruefung = SchiffeRegeldaten.pruefen(zeit_faktor, grund, SchiffeFixture.S1[2],
			SchiffeFixture.S1[3], SchiffeFixture.S1[4], SchiffeFixture.S1[5])
	assert_bool(pr.ok()).is_true()
	a.haus = SchiffeSystem.new(KernEinstellungen.new(), pr.regeldaten, SchiffeFixture.welt_leser())
	a.haus.fehler_port_setzen(FehlerPort.new(a.e))
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	assert_bool(ln.ok()).is_true()
	var netz: Liniennetz = Liniennetz.new(KernEinstellungen.new(), ln.regeldaten,
			WeltLeser.aus_abschnitt(WeltMini.daten()))
	var haefen: Array[int] = [1, 2, 3]
	netz.zustand().setzen(Linie.new(L, SPIELER, haefen, 1))
	var register: Register = Register.new()
	register.liniennetz = LiniennetzLesesicht.aufbauen(netz.zustand(), ln.regeldaten,
			KeineQuelle.new(), {} as Dictionary[int, int], T)
	var engpass: EngpassDouble = EngpassDouble.new()
	var angebot: Dictionary = {
		ApiRegister.angebot_schluessel(&"liniennetz", &"LiniennetzApi"): NetzDouble.new(),
		ApiRegister.angebot_schluessel(&"fracht", &"FrachtApi"): FrachtDouble.new(),
		ApiRegister.angebot_schluessel(&"engpass", &"EngpassApi"): engpass,
	}
	a.haus.apis_verdrahten(ApiRegister.new(&"schiffe", angebot))
	a.haus.nach_laden_ableiten(register)
	engpass.schiffe_setzen(a.haus.api())
	engpass.kai_anfragen(SCHIFF_KAI, 2)
	return a


## Stand zum Speichern: S1 in Fahrt von Hafen 2 nach 3, S2 Am Kai in Hafen 2 mit Liegezeitende Y.
func _stand_anlegen(a: Aufbau) -> void:
	var fahrt: Schiff = Schiff.new(SCHIFF_FAHRT, SPIELER, KLASSE_K, 2, Linie.Richtung.HIN)
	fahrt.linie = L
	fahrt.abschnitt = 1
	fahrt.zustand = SchiffZustand.Wert.FAEHRT
	fahrt.t_start = X - 20000
	fahrt.t_ankunft = X
	fahrt.planungsnummer = 3
	fahrt.posten = [] as Array[Posten]
	fahrt.reise_vergeben()
	a.haus.zustand().schiff_setzen(fahrt)
	var kai: Schiff = Schiff.new(SCHIFF_KAI, SPIELER, KLASSE_K, 2, Linie.Richtung.HIN)
	kai.linie = L
	kai.abschnitt = 1
	kai.zustand = SchiffZustand.Wert.AM_KAI
	kai.t_abfahrt = Y
	kai.planungsnummer = 4
	kai.posten = [] as Array[Posten]
	a.haus.zustand().schiff_setzen(kai)


func _schreiben(a: Aufbau) -> Array:
	var w: AbschnittSchreiber = AbschnittSchreiber.new()
	a.haus.abschnitt_schreiben(w)
	return w.werte()


func _ereignis(a: Aufbau, quelle: int) -> Ereignis:
	for e: Ereignis in a.haus.geplante_ereignisse():
		if e.quelle == quelle:
			return e
	return null


func _zeiten(a: Aufbau) -> Array[Array]:
	var liste: Array[Array] = []
	for e: Ereignis in a.haus.geplante_ereignisse():
		liste.append([e.quelle, e.art, e.zeit, e.nummer])
	return liste


## Lässt beide Schiffe ihr nächstes Ereignis erleben und liefert [t_ankunft von S2, Liegezeitende von S1].
func _naechste_zeiten(a: Aufbau) -> Array[int]:
	a.haus.ereignis_behandeln(_ereignis(a, SCHIFF_FAHRT))
	a.haus.ereignis_behandeln(_ereignis(a, SCHIFF_KAI))
	var abfahrt: Ereignis = _ereignis(a, SCHIFF_KAI)
	assert_str(String(abfahrt.art)).is_equal(String(SchiffeSystem.EREIGNIS_ABFAHRT))
	a.haus.ereignis_behandeln(abfahrt)
	var ergebnis: Array[int] = [a.haus.zustand().schiff(SCHIFF_KAI).t_ankunft,
			a.haus.zustand().schiff(SCHIFF_FAHRT).t_abfahrt]
	return ergebnis


func _geladen(zeit_faktor: int, grund: int) -> Array:
	var alt: Aufbau = _bauen(SchiffeFixture.S1[0], SchiffeFixture.S1[1])
	_stand_anlegen(alt)
	var neu: Aufbau = _bauen(zeit_faktor, grund)
	var werte: Array = _schreiben(alt)
	assert_bool(neu.haus.abschnitt_lesen(AbschnittLeser.new(werte), alt.haus.version())).is_true()
	return [alt, neu]


# AC-40: X und Y bleiben; die nächste Reise über 200 sm dauert 15000 s, die nächste leere Liegezeit 600 s.
func test_neue_regeldaten_wirken_erst_ab_naechster_reise_und_liegezeit() -> void:
	var paar: Array = _geladen(NEU_ZEIT_FAKTOR, NEU_GRUND_S)
	var alt: Aufbau = paar[0]
	var neu: Aufbau = paar[1]
	assert_int(_ereignis(neu, SCHIFF_FAHRT).zeit).is_equal(X)
	assert_int(_ereignis(neu, SCHIFF_KAI).zeit).is_equal(Y)
	assert_array(_zeiten(neu)).is_equal(_zeiten(alt))
	var zeiten: Array[int] = _naechste_zeiten(neu)
	assert_int(zeiten[0]).is_equal(Y + NEU_REISE_200_SM_S)
	assert_int(zeiten[1]).is_equal(X + NEU_GRUND_S)
	assert_int(neu.e.wert).is_equal(0)


# Gegenprobe: dieselben Ereignisse mit den alten Regeldaten ergeben die alten Zeiten, der Test unterscheidet also.
func test_gegenprobe_alte_regeldaten_geben_alte_zeiten() -> void:
	var paar: Array = _geladen(SchiffeFixture.S1[0], SchiffeFixture.S1[1])
	var zeiten: Array[int] = _naechste_zeiten(paar[1])
	assert_int(zeiten[0]).is_equal(Y + ALT_REISE_200_SM_S)
	assert_int(zeiten[1]).is_equal(X + SchiffeFixture.S1[1])


# Zweites AC: geplante Ereignisse gleichen den gespeicherten Zeiten, und der Abschnitt ist nach dem Laden bitgleich.
func test_laden_mit_anderen_regeldaten_plant_nichts_neu_und_haelt_den_abschnitt() -> void:
	var paar: Array = _geladen(NEU_ZEIT_FAKTOR, NEU_GRUND_S)
	var alt: Aufbau = paar[0]
	var neu: Aufbau = paar[1]
	assert_array(_schreiben(neu)).is_equal(_schreiben(alt))
	assert_array(_zeiten(neu)).is_equal(_zeiten(alt))
	assert_int(_zeiten(neu).size()).is_equal(2)


# Die Prüfsumme des Kerns über den Abschnitt `schiffe` ist nach dem Laden mit anderen Regeldaten unverändert.
func test_pruefsumme_nach_laden_gleicht_der_vor_dem_speichern() -> void:
	var paar: Array = _geladen(NEU_ZEIT_FAKTOR, NEU_GRUND_S)
	var vorher: Pruefsumme.Ergebnis = _pruefsumme(paar[0])
	var nachher: Pruefsumme.Ergebnis = _pruefsumme(paar[1])
	assert_bool(vorher.ok and nachher.ok).is_true()
	assert_int(nachher.wert).is_equal(vorher.wert)


func _pruefsumme(a: Aufbau) -> Pruefsumme.Ergebnis:
	var w: AbschnittSchreiber = AbschnittSchreiber.new()
	w.schluessel = a.haus.schluessel()
	w.version = a.haus.version()
	a.haus.abschnitt_schreiben(w)
	var liste: Array[AbschnittSchreiber] = [w]
	return Pruefsumme.ueber_abschnitte(liste)
