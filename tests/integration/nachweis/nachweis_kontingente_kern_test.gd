## Nachweis Story 006: Der Nachweis zählt die Kontingentplätze mit demselben Planer wie der Kern. Echter Kern-Ablauf
## ([ZwischenstandAblauf], [KontrollVerwaltung], [KommandoDienst]); verglichen werden die Plätze im Eintrag des Nachweises
## mit den Aufträgen, die der Kern tatsächlich ablegt (nicht zirkulär: Der Kern filtert mit seinem eigenen Planer).
extends GdUnitTestSuite

const FensterAufbau = preload("res://tests/support/fenster_aufbau.gd")

var _aufbau: FensterAufbau
var _verwaltung: KontrollVerwaltung
var _ablauf: ZwischenstandAblauf
var _nachweis: Nachweis
var _kern_planer: KontrollPlaner


## Nimmt Kommandos der Eingriffsarten an, ohne Wirkung.
class Eingriffe extends TestSystemBasis:
	func _init() -> void:
		super._init(&"wirtschaft")

	func kommandoarten() -> Array[StringName]:
		return [&"takt_setzen", &"kai_kaufen", &"linie_kaufen"]

	func kommando_pruefen(_kommando: Kommando) -> PruefErgebnis:
		var e: PruefErgebnis = PruefErgebnis.new()
		e.angenommen = true
		return e

	func kopieren() -> Fachsystem:
		return Eingriffe.new()


func _bauen(massnahmen: int, investitionen: int) -> void:
	var v: KernFork.Verlauf = KernFork.Verlauf.new()
	v.systeme = [Eingriffe.new()]
	v.schlange = EreignisWarteschlange.new()
	v.spielzeit = Spielzeit.new(100)
	v.fehler = Fehlerzaehler.new()
	v.besitz = Besitz.new()
	v.log = KommandoLog.new()
	v.zufall = ZufallZustand.new()
	v.welt_seed = FensterAufbau.SEED
	v.lauf = EreignisLauf.new(v.schlange, v.spielzeit, v.fehler, v.systeme, 100)
	var d: KommandoDienst = KommandoDienst.new(v.systeme, v.lauf, v.spielzeit, v.besitz, v.log, v.fehler)
	_aufbau = FensterAufbau.bauen_auf(v, d)
	_kern_planer = KontrollPlaner.aus_klasse_b({
		KontrollPlaner.NAME_EINGRIFFE: str(massnahmen), KontrollPlaner.NAME_INVESTITIONEN: str(investitionen)})
	_nachweis = Nachweis.new()
	_nachweis.planer_quelle_setzen(func() -> KontrollPlaner: return _kern_planer)
	_verwaltung = KontrollVerwaltung.new(2, 3, _nachweis)
	_ablauf = ZwischenstandAblauf.new(v, d, _verwaltung, _nachweis, LesesichtRegister.new(),
			_aufbau.besuch, _aufbau.fenster, _aufbau.b[&"fenster_max_s"])
	_ablauf.planer_anbinden(_kern_planer)


func _senden(art: StringName) -> int:
	var k: Kommando = Kommando.new()
	k.art = art
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	var ergebnis: PruefErgebnis = _ablauf.senden(k, 1)
	assert_bool(ergebnis.angenommen).is_true()
	return ergebnis.eingriff_id


# Die Plätze im Eintrag stimmen mit den Aufträgen überein, die der Kern abgelegt hat.
func _pruefen(ids: Array[int], erwartet_platz: Array[bool]) -> void:
	for n: int in ids.size():
		var eintrag: NachweisEintrag = _nachweis.eintrag_finden(ids[n])
		assert_object(eintrag).is_not_null()
		assert_bool(eintrag.platz).is_equal(erwartet_platz[n])
		var abgelegt: bool = false
		for auftrag: KontrollAuftrag in _verwaltung.offene_in_reihenfolge():
			if auftrag.eingriff_id == ids[n]:
				abgelegt = true
		assert_bool(abgelegt).is_equal(eintrag.platz)


func test_kern_grenzen_zwei_und_eins_weichen_von_den_vorgaben_ab() -> void:
	_bauen(2, 1)
	var ids: Array[int] = []
	for art: StringName in [&"takt_setzen", &"kai_kaufen", &"takt_setzen", &"takt_setzen", &"linie_kaufen"]:
		ids.append(_senden(art))
	# Maßnahmen: 1 und 3 haben Platz, 4 nicht; Investitionen: 2 hat Platz, 5 nicht (Grenzen 2 und 1, nicht 3 und 2).
	_pruefen(ids, [true, true, true, false, false])


func test_ohne_alle_auftrag_liegt_im_kern_genau_einmal() -> void:
	_bauen(2, 1)
	for art: StringName in [&"takt_setzen", &"takt_setzen", &"takt_setzen"]:
		_senden(art)
	var ohne_alle: int = 0
	for auftrag: KontrollAuftrag in _verwaltung.offene_in_reihenfolge():
		if auftrag.eingriff_id == Kennungen.KEIN_EINGRIFF:
			ohne_alle += 1
	assert_int(ohne_alle).is_equal(1)
