## Fracht Story 026 AC-B4 (simulationskern/055 AC-B1, Entscheidung TD 2026-12-14): Nach dem Laden stellt
## [method Fracht.nach_laden] `_entsteht_s` aus den eingereihten `fracht_entsteht` der Lesesicht am
## [Ladekontext] wieder her. Die Warteschlange stammt aus einem Lauf mit `FN-Welt12`, `R0` und `ZW-Stub`;
## der Abschnitt `fracht` geht durch Schreiben und Lesen in eine frische Instanz. AC-45 und AC-48 sind
## hier noch nicht belegt (sie hängen an der Kernanbindung, fracht/026 AC-B2).
extends GdUnitTestSuite

const T0: int = 1794096000 - (1794096000 % 86400)
const T_SPEICHERN: int = T0 + 43200
const LINIE_START: int = 8388608
const PHASE_WANDEL: int = 5
const PHASE_ENTSTEHT: int = 10
const T_ENDE_45: int = T0 + 216000
const T_ENDE_48: int = T_SPEICHERN + 86400
const HAMBURG: int = 1


class Register extends LesesichtRegister:
	var zeit: int = 0

	func laufzeit_s() -> int:
		return zeit


class Verlauf extends RefCounted:
	var fracht: Fracht
	var schlange: EreignisWarteschlange = EreignisWarteschlange.new()
	var lauf: EreignisLauf
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var stub: ZwStub = ZwStub.new()
	var geplant: Dictionary = {}

	func einreihen() -> void:
		for e: Ereignis in fracht.geplante_ereignisse():
			var schluessel: String = "%s/%d/%d" % [e.art, e.quelle, e.zeit]
			if geplant.has(schluessel):
				continue
			geplant[schluessel] = true
			var phase: int = PHASE_WANDEL if e.art == Fracht.EREIGNIS_NACHFRAGE_WANDEL else PHASE_ENTSTEHT
			lauf.ereignis_planen(e, phase)


func _fracht_bauen(stub: ZwStub) -> Fracht:
	var fracht: Fracht = Fracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
	fracht.zufall_setzen(stub.zufall_wert)
	fracht.zufall_rein_setzen(stub.zufall_wert)
	var regionen: Dictionary[int, int] = {}
	for h: int in FnWelt12.haefen():
		regionen[h] = FnWelt12.region(h)
	fracht.regionen_setzen(regionen)
	return fracht


# Lauf ohne Speichern bis T_SPEICHERN, Sekunde für Sekunde; die Schlange bleibt in der Hand des Tests.
func _verlauf() -> Verlauf:
	var v: Verlauf = Verlauf.new()
	v.fracht = _fracht_bauen(v.stub)
	var reg: Register = Register.new()
	reg.zeit = T0
	v.fracht.startzustand_anlegen(Gruendung.new(), reg)
	v.fracht.api().linie_angelegt(LINIE_START)
	v.fracht.api().linie_bedient(LINIE_START, true)
	assert_bool(v.fracht.api().nachfrage_faktor(HAMBURG, 1500, 172800)).is_true()
	v.lauf = EreignisLauf.new(v.schlange, Spielzeit.new(T0), v.fehler, [v.fracht], 7000)
	v.einreihen()
	for t: int in range(T0 + 1, T_SPEICHERN + 1):
		if v.lauf.bis(t) > 0:
			v.einreihen()
	return v


# Gespeichert und in eine frische Instanz geladen: Abschnitt, Ableiten, dann der Hook mit [param schlange].
func _geladen(v: Verlauf, schlange: EreignisWarteschlange, port: FehlerPort) -> Fracht:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	s.schluessel = v.fracht.schluessel()
	s.version = v.fracht.version()
	v.fracht.abschnitt_schreiben(s)
	var geladen: Fracht = _fracht_bauen(v.stub)
	geladen.fehler_port_setzen(port)
	assert_bool(geladen.abschnitt_lesen(AbschnittLeser.new(s.werte()), s.version)).is_true()
	var reg: Register = Register.new()
	reg.zeit = T_SPEICHERN
	geladen.nach_laden_ableiten(reg)
	var kontext: Ladekontext = Ladekontext.new()
	kontext.lesesichten = reg
	kontext.schlange = schlange
	geladen.nach_laden(kontext)
	return geladen


func _anzahl_je_hafen(schlange: EreignisWarteschlange) -> Dictionary:
	var anzahl: Dictionary = {}
	for e: Ereignis in schlange.eintraege_kopieren():
		if e.art == Fracht.EREIGNIS_FRACHT_ENTSTEHT:
			anzahl[e.quelle] = int(anzahl.get(e.quelle, 0)) + 1
	return anzahl


# AC-B4: naechstes_entsteht_s je Hafen gleich dem Lauf ohne Speichern; je Hafen genau ein Ereignis.
func test_b4_geladen_stellt_entsteht_je_hafen_wieder_her() -> void:
	var v: Verlauf = _verlauf()
	assert_int(v.fehler.wert).is_equal(0)
	assert_int(v.fracht.zustand().ladungen_anzahl()).is_greater(0)
	var anzahl: Dictionary = _anzahl_je_hafen(v.schlange)
	assert_int(anzahl.size()).is_greater(0)
	for h: int in anzahl:
		assert_int(anzahl[h] as int).is_equal(1)
	var port: FehlerPort = FehlerPort.new()
	var geladen: Fracht = _geladen(v, v.schlange, port)
	for h: int in FnWelt12.haefen():
		assert_int(geladen.naechstes_entsteht_s(h)).is_equal(v.fracht.naechstes_entsteht_s(h))
		assert_int(anzahl.get(h, 0) as int).is_equal(1 if v.fracht.naechstes_entsteht_s(h) > 0 else 0)
	assert_int(port.wert()).is_equal(0)
	assert_int(_anzahl_je_hafen(v.schlange).size()).is_equal(anzahl.size())


# AC-B4: Die geladene Fracht plant dieselben Ereignisse wie der Lauf ohne Speichern.
func test_b4_geplante_ereignisse_gleich_lauf_ohne_speichern() -> void:
	var v: Verlauf = _verlauf()
	var geladen: Fracht = _geladen(v, v.schlange, FehlerPort.new())
	var erwartet: Array[Ereignis] = v.fracht.geplante_ereignisse()
	var ist: Array[Ereignis] = geladen.geplante_ereignisse()
	var e_entsteht: Array = []
	var i_entsteht: Array = []
	for e: Ereignis in erwartet:
		if e.art == Fracht.EREIGNIS_FRACHT_ENTSTEHT:
			e_entsteht.append([e.quelle, e.zeit])
	for e: Ereignis in ist:
		if e.art == Fracht.EREIGNIS_FRACHT_ENTSTEHT:
			i_entsteht.append([e.quelle, e.zeit])
	assert_array(e_entsteht).is_not_empty()
	assert_array(i_entsteht).is_equal(e_entsteht)


# AC-B4: Stale Werte einer schon benutzten Instanz verschwinden; ohne Schlange bleibt nichts geplant.
func test_b4_alte_werte_werden_ersetzt() -> void:
	var v: Verlauf = _verlauf()
	var geladen: Fracht = _geladen(v, v.schlange, FehlerPort.new())
	geladen.entsteht_planen(99, 12345)
	var kontext: Ladekontext = Ladekontext.new()
	kontext.schlange = v.schlange
	geladen.nach_laden(kontext)
	assert_int(geladen.naechstes_entsteht_s(99)).is_equal(0)
	kontext.schlange = null
	geladen.nach_laden(kontext)
	for h: int in FnWelt12.haefen():
		assert_int(geladen.naechstes_entsteht_s(h)).is_equal(0)


# AC-B4: Zwei Ereignisse an einem Hafen im Stand werden gemeldet; das frühere gilt.
func test_b4_verletzte_invariante_wird_gemeldet() -> void:
	var v: Verlauf = _verlauf()
	var zweite: EreignisWarteschlange = v.schlange.duplizieren()
	var vorlage: Ereignis = null
	for e: Ereignis in zweite.eintraege_kopieren():
		if e.art == Fracht.EREIGNIS_FRACHT_ENTSTEHT:
			vorlage = e
			break
	assert_object(vorlage).is_not_null()
	var doppelt: Ereignis = Ereignis.new()
	doppelt.art = Fracht.EREIGNIS_FRACHT_ENTSTEHT
	doppelt.quelle = vorlage.quelle
	doppelt.zeit = vorlage.zeit + 500
	assert_bool(zweite.planen(doppelt, PHASE_ENTSTEHT, Fehlerzaehler.new())).is_true()
	var port: FehlerPort = FehlerPort.new()
	var geladen: Fracht = _geladen(v, zweite, port)
	assert_int(port.wert()).is_equal(1)
	assert_str(String(port.erste_art())).is_equal(String(Fracht.FEHLER_ENTSTEHT_DOPPELT))
	assert_int(port.erster_schluessel()).is_equal(vorlage.quelle)
	assert_int(geladen.naechstes_entsteht_s(vorlage.quelle)).is_equal(vorlage.zeit)


# AC-B2 (Klarstellung): `nach_laden` reiht nichts ein; die Schlange bleibt unverändert.
func test_b4_nach_laden_reiht_nichts_ein() -> void:
	var v: Verlauf = _verlauf()
	var vorher: int = v.schlange.groesse()
	var geladen: Fracht = _geladen(v, v.schlange, FehlerPort.new())
	assert_int(v.schlange.groesse()).is_equal(vorher)
	assert_object(geladen).is_not_null()


# Setzt einen Lauf auf [param fracht] mit einer Kopie von [param schlange] bei [param von] auf; schon
# eingereihte Ereignisse gelten als geplant.
func _fortsetzen(fracht: Fracht, schlange: EreignisWarteschlange, von: int) -> Verlauf:
	var w: Verlauf = Verlauf.new()
	w.fracht = fracht
	w.lauf = EreignisLauf.new(schlange.duplizieren(), Spielzeit.new(von), w.fehler, [fracht], 7000)
	for e: Ereignis in fracht.geplante_ereignisse():
		w.geplant["%s/%d/%d" % [e.art, e.quelle, e.zeit]] = true
	return w


func _weiter(w: Verlauf, bis_s: int, ab_s: int) -> void:
	for t: int in range(ab_s + 1, bis_s + 1):
		if w.lauf.bis(t) > 0:
			w.einreihen()


func _abschnitt(fracht: Fracht) -> Array:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	s.schluessel = fracht.schluessel()
	s.version = fracht.version()
	fracht.abschnitt_schreiben(s)
	return s.werte()


# AC-45: gespeichert, frisch geladen und bis T + 216 000 weitergerechnet gleich dem Lauf ohne Speichern.
func test_ac45_geladen_weitergerechnet_gleicht_lauf_ohne_speichern() -> void:
	var v: Verlauf = _verlauf()
	assert_int(v.fracht.zustand().ladungen_anzahl()).is_greater(0)
	assert_int(v.fracht.zustand().faktor_pm(HAMBURG)).is_equal(1500)
	var geladen: Fracht = _geladen(v, v.schlange, FehlerPort.new())
	var b: Verlauf = _fortsetzen(geladen, v.schlange, T_SPEICHERN)
	_weiter(b, T_ENDE_45, T_SPEICHERN)
	_weiter(v, T_ENDE_45, T_SPEICHERN)
	assert_int(b.fehler.wert).is_equal(0)
	assert_int(v.fehler.wert).is_equal(0)
	assert_array(_abschnitt(b.fracht)).is_equal(_abschnitt(v.fracht))
	for h: int in FnWelt12.haefen():
		assert_int(b.fracht.naechstes_entsteht_s(h)).is_equal(v.fracht.naechstes_entsteht_s(h))


# AC-48: Ein Fork rechnet 24 Stunden vor; der Hauptverlauf bleibt unberührt, der Fork gleicht dem
# Hauptverlauf 24 Stunden später (ohne Kommandos).
func test_ac48_fork_laesst_hauptverlauf_und_gleicht_ihm_spaeter() -> void:
	var v: Verlauf = _verlauf()
	var vorher: Array = _abschnitt(v.fracht)
	var kopie: Fracht = v.fracht.kopieren() as Fracht
	var fork: Verlauf = _fortsetzen(kopie, v.schlange, T_SPEICHERN)
	_weiter(fork, T_ENDE_48, T_SPEICHERN)
	assert_array(_abschnitt(v.fracht)).is_equal(vorher)
	assert_int(v.fracht.zustand().faktor_pm(HAMBURG)).is_equal(1500)
	var haupt: Verlauf = _fortsetzen(v.fracht, v.schlange, T_SPEICHERN)
	_weiter(haupt, T_ENDE_48, T_SPEICHERN)
	assert_array(_abschnitt(kopie)).is_not_equal(vorher)
	assert_array(_abschnitt(kopie)).is_equal(_abschnitt(v.fracht))
