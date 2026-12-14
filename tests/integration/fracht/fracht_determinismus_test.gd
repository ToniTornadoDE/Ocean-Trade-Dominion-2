## Bitgleiches Rechnen von Fracht und Nachfrage (Fracht Story 025, AC-42, TR-fracht-002, TR-fracht-003):
## Zwei getrennte Instanzen mit demselben Verlauf liefern gleiche Ladungslisten und Prüfsumme P.
## `FN-Welt12`, `R0`, `ZW-Stub` nur mit Rückfallwerten, Startlinie Hamburg (1) - Rotterdam (2) von
## Besitzer 1. Der Lauf ersetzt den Host: Er reiht `geplante_ereignisse()` nach jedem Ereignis ein.
## Die Anbindung an `Kern.welt_gruenden` ist offen (fracht/026 AC-B2) und hier nicht belegt.
extends GdUnitTestSuite

const T0: int = 1794096000 - (1794096000 % 86400)
const TAGE: int = 7
const HAFEN_HAMBURG: int = 1
const HAFEN_ROTTERDAM: int = 2
const LINIE_START: int = 8388608
const PHASE_WANDEL: int = 5
const PHASE_ENTSTEHT: int = 10


class Register extends LesesichtRegister:
	var zeit: int = 0

	func laufzeit_s() -> int:
		return zeit


## Ein vollständiger Verlauf: Fracht, Lauf und der Host-Ersatz, der Ereignisse einreiht.
class Verlauf extends RefCounted:
	var fracht: Fracht
	var lauf: EreignisLauf
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var stub: ZwStub = ZwStub.new()
	var geplant: Dictionary = {}
	var einreihen_ok: bool = true

	func einreihen() -> void:
		for e: Ereignis in fracht.geplante_ereignisse():
			var schluessel: String = "%s/%d/%d" % [e.art, e.quelle, e.zeit]
			if geplant.has(schluessel):
				continue
			geplant[schluessel] = true
			var phase: int = PHASE_WANDEL if e.art == Fracht.EREIGNIS_NACHFRAGE_WANDEL else PHASE_ENTSTEHT
			einreihen_ok = lauf.ereignis_planen(e, phase) and einreihen_ok


func _regionen() -> Dictionary[int, int]:
	var r: Dictionary[int, int] = {}
	for h: int in FnWelt12.haefen():
		r[h] = FnWelt12.region(h)
	return r


func _verlauf_bauen() -> Verlauf:
	var v: Verlauf = Verlauf.new()
	v.fracht = Fracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
	v.fracht.zufall_setzen(v.stub.zufall_wert)
	v.fracht.zufall_rein_setzen(v.stub.zufall_wert)
	v.fracht.regionen_setzen(_regionen())
	var reg: Register = Register.new()
	reg.zeit = T0
	v.fracht.startzustand_anlegen(Gruendung.new(), reg)
	# Startlinie Hamburg-Rotterdam, Besitzer 1: Fracht erfährt sie nur über ihre Schnittstelle.
	v.fracht.api().linie_angelegt(LINIE_START)
	v.fracht.api().linie_bedient(LINIE_START, true)
	v.lauf = EreignisLauf.new(EreignisWarteschlange.new(), Spielzeit.new(T0), v.fehler, [v.fracht], 7000)
	v.einreihen()
	return v


func _tage_rechnen(v: Verlauf, tage: int) -> void:
	for tag: int in tage:
		var ende: int = T0 + (tag + 1) * 86400 - 1
		v.einreihen()
		while v.lauf.schritt(ende) != EreignisLauf.SCHRITT_NICHTS:
			v.einreihen()
		v.lauf.bis(ende)


# Erstes abweichendes Feld der Ladungslisten als Text; leer, wenn beide gleich sind.
func _erste_abweichung(a: Array[Ladung], b: Array[Ladung]) -> String:
	if a.size() != b.size():
		return "anzahl %d != %d" % [a.size(), b.size()]
	for i: int in a.size():
		var x: Array[int] = _felder(a[i])
		var y: Array[int] = _felder(b[i])
		for k: int in x.size():
			if x[k] != y[k]:
				return "ladung %d feld %s: %d != %d" % [i, FELDER[k], x[k], y[k]]
	return ""


const FELDER: Array[String] = ["kennung_quelle", "kennung_zaehler", "herkunft", "ziel", "menge",
		"besitzer", "hafen", "warten_seit"]


func _felder(l: Ladung) -> Array[int]:
	var r: Array[int] = [l.kennung_quelle, l.kennung_zaehler, l.herkunft, l.ziel, l.menge, l.besitzer,
			l.hafen, l.warten_seit]
	return r


func _summe(v: Verlauf) -> String:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	s.schluessel = v.fracht.schluessel()
	s.version = v.fracht.version()
	v.fracht.abschnitt_schreiben(s)
	var e: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte([s] as Array[AbschnittSchreiber])
	assert_bool(e.ok).is_true()
	return e.als_text()


# AC-42: zwei getrennte Instanzen, 7 Spieltage, gleiche Ladungslisten und gleiche P.
func test_ac42_zwei_instanzen_rechnen_sieben_tage_bitgleich() -> void:
	var a: Verlauf = _verlauf_bauen()
	var b: Verlauf = _verlauf_bauen()
	assert_object(a.fracht).is_not_same(b.fracht)
	_tage_rechnen(a, TAGE)
	_tage_rechnen(b, TAGE)
	assert_bool(a.einreihen_ok and b.einreihen_ok).is_true()
	assert_int(a.fehler.wert).is_equal(0)
	assert_int(b.fehler.wert).is_equal(0)
	# Der Vergleich ist nicht leer: Es entstanden Ladungen, an mehr als einem Hafen.
	assert_int(a.fracht.zustand().ladungen_anzahl()).is_greater(0)
	var haefen: Dictionary = {}
	for l: Ladung in a.fracht.zustand().ladungen():
		haefen[l.herkunft] = true
	assert_int(haefen.size()).is_greater(1)
	assert_str(_erste_abweichung(a.fracht.zustand().ladungen(), b.fracht.zustand().ladungen())).is_empty()
	assert_str(_summe(a)).is_equal(_summe(b))
	# Der Stub hängt nicht von der Aufrufreihenfolge ab, aber beide Läufe fragten gleich.
	assert_array(a.stub.protokoll).is_equal(b.stub.protokoll)


# AC-42, Gegenprobe: Der Vergleich erkennt einen Unterschied und nennt das erste abweichende Feld.
func test_ac42_abweichung_wird_mit_erstem_feld_gemeldet() -> void:
	var a: Verlauf = _verlauf_bauen()
	var b: Verlauf = _verlauf_bauen()
	_tage_rechnen(a, 2)
	_tage_rechnen(b, 2)
	var ladung: Ladung = b.fracht.zustand().ladung_an(0)
	ladung.menge += 1
	assert_str(_erste_abweichung(a.fracht.zustand().ladungen(), b.fracht.zustand().ladungen())) \
			.starts_with("ladung 0 feld menge:")
	assert_str(_summe(a)).is_not_equal(_summe(b))
