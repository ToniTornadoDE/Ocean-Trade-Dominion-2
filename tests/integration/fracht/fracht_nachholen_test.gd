## Nachholen gleich Live-Rechnen (Fracht Story 025, AC-43, TR-fracht-004, ADR-0001 Entscheidung 3):
## 48 Stunden in einem Aufruf (in Scheiben über [Nachholen]) gleichen dem Rechnen in Sekundenschritten.
## `FN-Welt12`, `R0`, `ZW-Stub` nur mit Rückfallwerten. Der Lauf ersetzt den Host und reiht
## `geplante_ereignisse()` nach jedem Ereignis ein. Die Anbindung an `Kern.welt_gruenden` ist offen
## (fracht/026 AC-B2) und hier nicht belegt.
extends GdUnitTestSuite

const T0: int = 1794096000 - (1794096000 % 86400)
const DAUER_S: int = 48 * 3600
const LINIE_START: int = 8388608
const PHASE_WANDEL: int = 5
const PHASE_ENTSTEHT: int = 10
const JE_EREIGNIS_US: int = 100


class Register extends LesesichtRegister:
	var zeit: int = 0

	func laufzeit_s() -> int:
		return zeit


## Fracht, die die Zeiten ihrer `nachfrage_wandel` mitschreibt.
class ZaehlFracht extends Fracht:
	var wandel_zeiten: Array[int] = []

	func ereignis_behandeln(ereignis: Ereignis) -> void:
		if ereignis.art == Fracht.EREIGNIS_NACHFRAGE_WANDEL:
			wandel_zeiten.append(ereignis.zeit)
		super.ereignis_behandeln(ereignis)


class Verlauf extends RefCounted:
	var fracht: ZaehlFracht
	var lauf: EreignisLauf
	var spielzeit: Spielzeit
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


func _verlauf_bauen() -> Verlauf:
	var v: Verlauf = Verlauf.new()
	v.fracht = ZaehlFracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
	v.fracht.zufall_setzen(v.stub.zufall_wert)
	v.fracht.zufall_rein_setzen(v.stub.zufall_wert)
	var regionen: Dictionary[int, int] = {}
	for h: int in FnWelt12.haefen():
		regionen[h] = FnWelt12.region(h)
	v.fracht.regionen_setzen(regionen)
	var reg: Register = Register.new()
	reg.zeit = T0
	v.fracht.startzustand_anlegen(Gruendung.new(), reg)
	v.fracht.api().linie_angelegt(LINIE_START)
	v.fracht.api().linie_bedient(LINIE_START, true)
	v.spielzeit = Spielzeit.new(T0)
	v.lauf = EreignisLauf.new(EreignisWarteschlange.new(), v.spielzeit, v.fehler, [v.fracht], 7000)
	v.einreihen()
	return v


# Live: Sekunde für Sekunde bis T0 + 48 h.
func _live() -> Verlauf:
	var v: Verlauf = _verlauf_bauen()
	for t: int in range(T0 + 1, T0 + DAUER_S + 1):
		if v.lauf.bis(t) > 0:
			v.einreihen()
	return v


# Nachholen: ein `starten`, dann Scheiben bis zum Ende. [param je_scheibe] Ereignisse je Scheibe.
func _nachholen(je_scheibe: int) -> Verlauf:
	var v: Verlauf = _verlauf_bauen()
	var sz: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	sz.scheibe.zuwachs_setzen(0, JE_EREIGNIS_US)
	sz.scheibe.budget_setzen(je_scheibe * JE_EREIGNIS_US)
	var kz: KernZustand = KernZustand.new(KernStatus.new())
	kz.geladen()
	var melden: Callable = func(_zeit_s: int) -> void:
		sz.scheibe.ereignis_melden(1)
		v.einreihen()
	var nach: Nachholen = Nachholen.new(v.lauf, v.spielzeit, sz.scheibe, kz, KernEinstellungen.new(),
			[] as Array[Invariante], null, melden)
	assert_bool(nach.starten(T0 + DAUER_S)).is_true()
	var scheiben: int = 0
	while nach.laeuft() and scheiben < 100000:
		nach.scheibe_rechnen()
		scheiben += 1
	assert_bool(nach.laeuft()).is_false()
	assert_int(v.spielzeit.sekunden()).is_equal(T0 + DAUER_S)
	return v


const FELDER: Array[String] = ["kennung_quelle", "kennung_zaehler", "herkunft", "ziel", "menge",
		"besitzer", "hafen", "warten_seit"]


func _felder(l: Ladung) -> Array[int]:
	var r: Array[int] = [l.kennung_quelle, l.kennung_zaehler, l.herkunft, l.ziel, l.menge, l.besitzer,
			l.hafen, l.warten_seit]
	return r


# Erstes abweichendes Feld von Ladungen, aufkommen, n und Kennungszähler; leer, wenn alles gleich ist.
func _erste_abweichung(a: Verlauf, b: Verlauf) -> String:
	var za: FrachtZustand = a.fracht.zustand()
	var zb: FrachtZustand = b.fracht.zustand()
	if za.ladungen_anzahl() != zb.ladungen_anzahl():
		return "ladungen anzahl %d != %d" % [za.ladungen_anzahl(), zb.ladungen_anzahl()]
	for i: int in za.ladungen_anzahl():
		var x: Array[int] = _felder(za.ladung_an(i))
		var y: Array[int] = _felder(zb.ladung_an(i))
		for k: int in x.size():
			if x[k] != y[k]:
				return "ladung %d feld %s: %d != %d" % [i, FELDER[k], x[k], y[k]]
	for h: int in FnWelt12.haefen():
		if za.aufkommen(h) != zb.aufkommen(h):
			return "aufkommen hafen %d: %d != %d" % [h, za.aufkommen(h), zb.aufkommen(h)]
		if za.index_n(h) != zb.index_n(h):
			return "n hafen %d: %d != %d" % [h, za.index_n(h), zb.index_n(h)]
		if za.naechster_kennungszaehler(h) != zb.naechster_kennungszaehler(h):
			return "kennungszaehler hafen %d: %d != %d" % [h, za.naechster_kennungszaehler(h),
					zb.naechster_kennungszaehler(h)]
	return ""


func _summe(v: Verlauf) -> String:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	s.schluessel = v.fracht.schluessel()
	s.version = v.fracht.version()
	v.fracht.abschnitt_schreiben(s)
	var e: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte([s] as Array[AbschnittSchreiber])
	assert_bool(e.ok).is_true()
	return e.als_text()


func _wandel_zeiten_erwartet() -> Array[int]:
	var r: Array[int] = [T0 + 86400, T0 + 2 * 86400]
	return r


# AC-43: Nachholen (Scheiben zu 25 Ereignissen) gleich Live; nachfrage_wandel genau zweimal, in Tagesreihenfolge.
func test_ac43_nachholen_48_stunden_gleicht_live() -> void:
	var live: Verlauf = _live()
	var nachgeholt: Verlauf = _nachholen(25)
	assert_bool(live.einreihen_ok and nachgeholt.einreihen_ok).is_true()
	assert_int(live.fehler.wert).is_equal(0)
	assert_int(nachgeholt.fehler.wert).is_equal(0)
	# Nicht leer: Es sind Ladungen entstanden.
	assert_int(live.fracht.zustand().ladungen_anzahl()).is_greater(0)
	assert_str(_erste_abweichung(live, nachgeholt)).is_empty()
	assert_str(_summe(live)).is_equal(_summe(nachgeholt))
	assert_array(live.fracht.wandel_zeiten).is_equal(_wandel_zeiten_erwartet())
	assert_array(nachgeholt.fracht.wandel_zeiten).is_equal(_wandel_zeiten_erwartet())


# AC-43: Die Scheibengröße ändert das Ergebnis nicht (eine Scheibe gegen Scheiben zu einem Ereignis).
func test_ac43_scheibengroesse_aendert_nichts() -> void:
	var gross: Verlauf = _nachholen(1_000_000)
	var klein: Verlauf = _nachholen(1)
	assert_str(_erste_abweichung(gross, klein)).is_empty()
	assert_str(_summe(gross)).is_equal(_summe(klein))
	assert_array(gross.fracht.wandel_zeiten).is_equal(_wandel_zeiten_erwartet())
	assert_array(klein.fracht.wandel_zeiten).is_equal(_wandel_zeiten_erwartet())
