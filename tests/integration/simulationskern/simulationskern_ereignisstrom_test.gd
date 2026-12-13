## Ereignisstrom, Puffer und Überspringen (Story 024): AC-31 (Teil Strom, Prüfsumme, Rechen-Ende) und AC-32.
## Die Logbuch-Zusammenfassungen gibt es im Kern noch nicht; ihr Vergleich in AC-31 bleibt offen.
extends GdUnitTestSuite

const JE_EREIGNIS_US: int = 100
const ART_ZUG: StringName = &"test_zug"
const ID_ZUG: int = 7
const ZEITRAFFER_US: int = 2000000


## Testsystem mit den drei Kommandoarten, die der Strom unterscheiden muss.
class KiKommandoSystem extends TestSystemBasis:
	func kommandoarten() -> Array[StringName]:
		return [&"linie_kaufen", &"region_erschliessen", &"kredit_aufnehmen"]

	func kommando_anwenden(_kommando: Kommando) -> Wirkung:
		return Wirkung.new()


var _sz: SzFabrik.SzAufbau
var _schlange: EreignisWarteschlange
var _spielzeit: Spielzeit
var _fehler: Fehlerzaehler
var _lauf: EreignisLauf
var _systeme: Array[Fachsystem]


func before_test() -> void:
	_sz = SzFabrik.sz_bauen()
	assert_bool(_sz.kern.starten()).is_true()
	_systeme = _sz.kern.module_in_ordnung()
	_schlange = EreignisWarteschlange.new()
	_spielzeit = Spielzeit.new(_sz.uhr.jetzt_s())
	_fehler = Fehlerzaehler.new()
	_lauf = EreignisLauf.new(_schlange, _spielzeit, _fehler, _systeme, 7000)
	for ereignis: Ereignis in _sz.termine.geplante_ereignisse():
		assert_bool(_lauf.ereignis_planen(ereignis, _sz.phasen[ART_ZUG] as int)).is_true()


func _strom(puffer_max: int = 65536) -> Ereignisstrom:
	return Ereignisstrom.new({ART_ZUG: ID_ZUG}, {}, puffer_max)


func _summe() -> int:
	var schreiber: Array[AbschnittSchreiber] = []
	for system: Fachsystem in _systeme:
		var s: AbschnittSchreiber = AbschnittSchreiber.new()
		s.schluessel = system.schluessel()
		s.version = system.version()
		system.abschnitt_schreiben(s)
		schreiber.append(s)
	var ergebnis: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(schreiber)
	assert_bool(ergebnis.ok).is_true()
	return ergebnis.wert


func _ziel_s() -> int:
	var summe: int = _sz.uhr.jetzt_s()
	for schritt: int in _sz.uhr_schritte_s:
		summe += schritt
	return summe


func _nachholen(strom: Ereignisstrom, je_scheibe: int) -> Nachholen:
	_sz.scheibe.zuwachs_setzen(0, JE_EREIGNIS_US)
	_sz.scheibe.budget_setzen(je_scheibe * JE_EREIGNIS_US)
	var zustand: KernZustand = KernZustand.new(KernStatus.new())
	zustand.geladen()
	var melden: Callable = func(_zeit_s: int) -> void: _sz.scheibe.ereignis_melden(1)
	_lauf.strom_setzen(strom)
	var nachholen: Nachholen = Nachholen.new(_lauf, _spielzeit, _sz.scheibe, zustand, KernEinstellungen.new(),
			[], null, melden)
	nachholen.strom_setzen(strom)
	return nachholen


# Läuft mit Abnehmer, der nach jeder Scheibe alles entnimmt; gibt die Einträge und die Prüfsumme zurück.
func _lauf_mit_abnehmer() -> Array:
	var strom: Ereignisstrom = _strom()
	strom.abonnieren(ZEITRAFFER_US)
	var nachholen: Nachholen = _nachholen(strom, 1)
	nachholen.starten(_ziel_s())
	var alle: PackedInt64Array = PackedInt64Array()
	nachholen.scheibe_rechnen()
	# Nach der ersten Scheibe liegt genau ein Eintrag im Puffer.
	assert_int(strom.eintraege()).is_equal(1)
	alle.append_array(strom.entnehmen(100))
	while nachholen.laeuft():
		nachholen.scheibe_rechnen()
		alle.append_array(strom.entnehmen(100))
	return [alle, _summe()]


# AC-31
func test_ac31_abnehmer_und_ueberspringen_geben_gleiche_pruefsumme() -> void:
	var mit: Array = _lauf_mit_abnehmer()
	var eintraege: PackedInt64Array = mit[0]
	assert_int(eintraege.size()).is_equal(5 * Ereignisstrom.WERTE_JE_EINTRAG)
	var zeiten: Array[int] = []
	for i: int in 5:
		assert_int(eintraege[i * 6 + 1]).is_equal(ID_ZUG)
		zeiten.append(eintraege[i * 6])
	assert_array(zeiten).is_equal([10, 20, 30, 3700, 86500])
	before_test()
	var strom: Ereignisstrom = _strom()
	strom.abonnieren(0)
	var nachholen: Nachholen = _nachholen(strom, 1)
	nachholen.starten(_ziel_s())
	var rechnet_noch: Array[bool] = []
	while nachholen.laeuft():
		nachholen.scheibe_rechnen()
		assert_int(strom.eintraege()).is_equal(0)
		rechnet_noch.append(nachholen.laeuft())
	# Fertig meldet erst die letzte Scheibe, vorher laeuft() immer.
	assert_bool(rechnet_noch.slice(0, rechnet_noch.size() - 1).has(false)).is_false()
	assert_bool(rechnet_noch.back() as bool).is_false()
	assert_int(_summe()).is_equal(mit[1] as int)
	assert_int(_fehler.wert).is_equal(0)


# AC-32
func test_ac32_voller_puffer_haelt_das_rechnen_an_bis_zum_ueberspringen() -> void:
	var strom: Ereignisstrom = _strom(2)
	strom.abonnieren(ZEITRAFFER_US)
	var nachholen: Nachholen = _nachholen(strom, 1000)
	nachholen.starten(_ziel_s())
	assert_int(nachholen.scheibe_rechnen()).is_equal(2)
	assert_bool(strom.gegendruck()).is_true()
	var stand: int = _spielzeit.sekunden()
	var scheiben: int = nachholen.scheiben()
	assert_int(nachholen.scheibe_rechnen()).is_equal(0)
	assert_int(_spielzeit.sekunden()).is_equal(stand)
	assert_int(nachholen.scheiben()).is_equal(scheiben)
	assert_bool(nachholen.laeuft()).is_true()
	# Überspringen: abmelden leert den Puffer und hebt den Gegendruck auf.
	strom.abmelden()
	assert_int(strom.eintraege()).is_equal(0)
	assert_int(strom.entnehmen(10).size()).is_equal(0)
	assert_bool(strom.gegendruck()).is_false()
	while nachholen.laeuft():
		nachholen.scheibe_rechnen()
	assert_int(_spielzeit.sekunden()).is_equal(_ziel_s())
	assert_object(_schlange.vorschau()).is_null()
	assert_int(_fehler.wert).is_equal(0)


func test_entnehmen_gibt_gegendruck_frei_und_rechnen_geht_weiter() -> void:
	var strom: Ereignisstrom = _strom(2)
	strom.abonnieren(ZEITRAFFER_US)
	var nachholen: Nachholen = _nachholen(strom, 1000)
	nachholen.starten(_ziel_s())
	nachholen.scheibe_rechnen()
	assert_int(strom.entnehmen(1).size()).is_equal(6)
	assert_bool(strom.gegendruck()).is_false()
	assert_int(nachholen.scheibe_rechnen()).is_equal(1)


func test_ohne_abnehmer_nie_gegendruck_und_kein_puffer() -> void:
	var strom: Ereignisstrom = _strom(1)
	var nachholen: Nachholen = _nachholen(strom, 1000)
	nachholen.starten(_ziel_s())
	while nachholen.laeuft():
		nachholen.scheibe_rechnen()
	assert_int(strom.eintraege()).is_equal(0)
	assert_bool(strom.gegendruck()).is_false()
	assert_int(_spielzeit.sekunden()).is_equal(_ziel_s())


func test_pufferbemessung_nach_formel_und_mindestens_ein_platz() -> void:
	var strom: Ereignisstrom = _strom(100)
	strom.abonnieren(ZEITRAFFER_US)
	strom.bemessen(ZEITRAFFER_US, 86400, 40)
	assert_int(strom.kapazitaet()).is_equal(40)
	strom.bemessen(ZEITRAFFER_US, 86400, 4000)
	assert_int(strom.kapazitaet()).is_equal(100)
	strom.bemessen(ZEITRAFFER_US, 10, 40)
	assert_int(strom.kapazitaet()).is_equal(1)
	strom.abonnieren(0)
	strom.bemessen(0, 86400, 40)
	assert_int(strom.kapazitaet()).is_equal(0)
	assert_bool(strom.gegendruck()).is_false()


func test_t_lauf_wird_nur_gespeichert() -> void:
	var strom: Ereignisstrom = _strom()
	strom.t_lauf_melden(1234)
	assert_int(strom.t_lauf()).is_equal(1234)


func _kommando(art: StringName, besitzer: int, zeit_s: int, nutzdaten: Dictionary = {}) -> Kommando:
	var kommando: Kommando = Kommando.new()
	kommando.art = art
	kommando.besitzer = besitzer
	kommando.zeitstempel = zeit_s
	kommando.nutzdaten = nutzdaten
	return kommando


# K1: Strom trägt die Nummer, Kommando und Log den Namen.
func test_ki_kommandos_im_strom_andere_nicht_und_namen_bleiben_namen() -> void:
	var system: KiKommandoSystem = KiKommandoSystem.new(&"ki_test")
	var systeme: Array[Fachsystem] = [system]
	var lauf: EreignisLauf = EreignisLauf.new(EreignisWarteschlange.new(), Spielzeit.new(0), Fehlerzaehler.new(),
			systeme, 7000)
	var strom: Ereignisstrom = Ereignisstrom.new({}, {&"linie_kaufen": 40, &"region_erschliessen": 43,
			&"kredit_aufnehmen": 30}, 100)
	strom.abonnieren(ZEITRAFFER_US)
	lauf.strom_setzen(strom)
	var linie: Kommando = _kommando(&"linie_kaufen", 2, 5, {&"haefen": [5, 8], &"quelle": 20971522})
	var region: Kommando = _kommando(&"region_erschliessen", 3, 6, {&"region": 4})
	var kredit: Kommando = _kommando(&"kredit_aufnehmen", 2, 7)
	var spieler: Kommando = _kommando(&"linie_kaufen", 1, 8, {&"haefen": [1, 2]})
	var kommandos: Array[Kommando] = [linie, region, kredit, spieler]
	for i: int in kommandos.size():
		assert_bool(lauf.kommando_einreihen(kommandos[i], i)).is_true()
	assert_int(lauf.bis(100)).is_equal(4)
	var eintraege: PackedInt64Array = strom.entnehmen(10)
	assert_array(eintraege).is_equal(PackedInt64Array([
			5, 65576, 20971522, 2, 5, 8,
			6, 65579, 0, 3, 4, 0]))
	assert_str(String(linie.art)).is_equal("linie_kaufen")
	assert_str(String(region.art)).is_equal("region_erschliessen")


# Ein Lauf ohne Strom (Fork) schreibt nie in den Strom.
func test_lauf_ohne_strom_schreibt_nicht_in_den_strom() -> void:
	var strom: Ereignisstrom = _strom()
	strom.abonnieren(ZEITRAFFER_US)
	_lauf.bis(_ziel_s())
	assert_int(strom.eintraege()).is_equal(0)
