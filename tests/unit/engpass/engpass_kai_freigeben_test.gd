## Prüft `kai_freigeben` und die Zuweisung Schiff für Schiff (Engpass Story 009; GDD Regel 4,
## AC-11, AC-20 Schlusssatz; ADR-0005 §8 Wiedereintritt).
extends GdUnitTestSuite

const T: int = 86400
const HAFEN: int = 2


class ZeitRegister extends LesesichtRegister:
	var sekunde: int = 0

	func laufzeit_s() -> int:
		return sekunde


## `SR-Double`, das im Rückruf den Zustand von Engpass beobachtet und optional etwas ruft.
class Beobachter extends EgSrDouble:
	var haus: Engpass = null
	var api: EngpassApi = null
	## Länge der Warteschlange von (Besitzer 1, Hafen 2) beim Rückruf, je Rückruf.
	var warteschlange_beim_rueckruf: Array[int] = []
	## `belegt` von (Besitzer 1, Hafen 2) beim Rückruf, je Rückruf.
	var belegt_beim_rueckruf: Array[int] = []
	## Ruft im Rückruf `kai_anfragen` für dasselbe Paar (Schiff, Hafen), wenn gesetzt.
	var anfrage_im_rueckruf: Array[int] = []
	## Quelle des Schiffs -> [Schiff, Hafen], das im Rückruf freigegeben wird (Kette).
	var freigabe_im_rueckruf: Dictionary[int, Array] = {}

	func kai_zugewiesen(schiff: int) -> void:
		super.kai_zugewiesen(schiff)
		var p: EngpassZustand.EngpassPaar = haus.zustand().paar(1, HAFEN)
		warteschlange_beim_rueckruf.append(0 if p == null else p.warteschlange.size())
		belegt_beim_rueckruf.append(0 if p == null else p.belegt)
		if not anfrage_im_rueckruf.is_empty():
			api.kai_anfragen(anfrage_im_rueckruf[0], anfrage_im_rueckruf[1])
		if freigabe_im_rueckruf.has(schiff):
			var ziel: Array = freigabe_im_rueckruf[schiff]
			api.kai_freigeben(ziel[0] as int, ziel[1] as int)


var _zeit: ZeitRegister
var _double: Beobachter
var _e: Fehlerzaehler


func _quelle(besitzer: int, laufnummer: int) -> int:
	return (besitzer << 23) + laufnummer


# Alle Häfen haben einen Kai (Mini-Welt), Hafen 5 zwei; Schiffe sind über ein Register verdrahtet.
func _haus() -> Engpass:
	var daten: Dictionary = WeltMini.daten()
	var haefen: Array = []
	for id: int in [1, 2, 3, 4, 5]:
		haefen.append({
			"id": str(id), "name_key": "hafen.test_%d" % id, "region_id": "1",
			"start_kais": "2" if id == 5 else "1",
		})
	daten["haefen"] = haefen
	daten["distanzen"] = []
	var haus: Engpass = Engpass.new(KernEinstellungen.new(), null, WeltLeser.aus_abschnitt(daten))
	_zeit = ZeitRegister.new()
	haus.lesesichten_setzen(_zeit)
	_e = Fehlerzaehler.new()
	haus.fehler_port_setzen(FehlerPort.new(_e))
	_double = Beobachter.new()
	_double.haus = haus
	_double.api = haus.api()
	var angebot: Dictionary = {ApiRegister.angebot_schluessel(&"schiffe", &"SchiffeApi"): _double}
	haus.apis_verdrahten(ApiRegister.new(&"engpass", angebot))
	return haus


func _sekunde(sekunde: int) -> void:
	_zeit.sekunde = sekunde
	_double.jetzt_s = sekunde


func _anfragen(haus: Engpass, schiff: int, hafen: int, sekunde: int) -> void:
	_sekunde(sekunde)
	haus.api().kai_anfragen(schiff, hafen)


# AC-11: S1 am Kai, S2 und S3 wartend seit T; Freigabe in T + 100.
func test_ac11_freigeben_weist_ein_schiff_zu() -> void:
	var haus: Engpass = _haus()
	var s1: int = _quelle(1, 1)
	var s2: int = _quelle(1, 2)
	var s3: int = _quelle(1, 3)
	_anfragen(haus, s1, HAFEN, T - 10)
	_anfragen(haus, s2, HAFEN, T)
	_anfragen(haus, s3, HAFEN, T)
	_sekunde(T + 100)
	haus.api().kai_freigeben(s1, HAFEN)
	assert_int(_double.zuweisungen.size()).is_equal(1)
	assert_int(_double.zuweisungen[0].schiff).is_equal(s2)
	assert_int(_double.zuweisungen[0].sekunde).is_equal(T + 100)
	var p: EngpassZustand.EngpassPaar = haus.zustand().paar(1, HAFEN)
	assert_int(p.belegt).is_equal(1)
	assert_int(p.warteschlange.size()).is_equal(1)
	assert_int(p.stau_seit).is_equal(T)
	haus.api().kai_freigeben(s2, HAFEN)
	assert_array(_double.zugewiesene_schiffe()).is_equal([s2, s3])
	assert_int(p.belegt).is_equal(1)
	assert_bool(p.warteschlange.is_empty()).is_true()
	assert_int(p.stau_seit).is_equal(EngpassZustand.KEINE)
	assert_int(_e.wert).is_equal(0)


# Zuerst da: früheste `anfrage_t`, bei Gleichstand die kleinere `quelle`, nicht die Einreihfolge.
func test_zuerst_da_frueheste_anfrage_dann_kleinere_quelle() -> void:
	var haus: Engpass = _haus()
	var s1: int = _quelle(1, 1)
	_anfragen(haus, s1, HAFEN, T)
	_anfragen(haus, _quelle(1, 9), HAFEN, T + 5)
	_anfragen(haus, _quelle(1, 7), HAFEN, T + 5)
	_anfragen(haus, _quelle(1, 8), HAFEN, T + 1)
	_sekunde(T + 50)
	haus.api().kai_freigeben(s1, HAFEN)
	haus.api().kai_freigeben(_quelle(1, 8), HAFEN)
	haus.api().kai_freigeben(_quelle(1, 7), HAFEN)
	assert_array(_double.zugewiesene_schiffe()).is_equal([_quelle(1, 8), _quelle(1, 7), _quelle(1, 9)])


# Ohne Wartende sinkt nur `belegt`; der leere Eintrag fällt weg.
func test_freigabe_ohne_wartende() -> void:
	var haus: Engpass = _haus()
	var s1: int = _quelle(1, 1)
	_anfragen(haus, s1, HAFEN, T)
	haus.api().kai_freigeben(s1, HAFEN)
	assert_int(_double.zuweisungen.size()).is_equal(0)
	assert_object(haus.zustand().paar(1, HAFEN)).is_null()


# AC-20 Schlusssatz: zwei freie Plätze, zwei Wartende; das erste Schiff sieht den zweiten noch wartend.
func test_ac20_erstes_schiff_sieht_zweiten_wartenden() -> void:
	var haus: Engpass = _haus()
	_anfragen(haus, _quelle(1, 1), HAFEN, T)
	_anfragen(haus, _quelle(1, 2), HAFEN, T + 1)
	_anfragen(haus, _quelle(1, 3), HAFEN, T + 2)
	haus.zustand().paar(1, HAFEN).kais = 3
	_sekunde(T + 10)
	haus.zuweisen(1, HAFEN)
	assert_array(_double.zugewiesene_schiffe()).is_equal([_quelle(1, 2), _quelle(1, 3)])
	assert_array(_double.warteschlange_beim_rueckruf).is_equal([1, 0])
	assert_array(_double.belegt_beim_rueckruf).is_equal([2, 3])
	assert_int(haus.zustand().paar(1, HAFEN).stau_seit).is_equal(EngpassZustand.KEINE)


# Sinkt `kais` unter `belegt`, weist `kai_freigeben` erst bei `belegt < kais` zu.
func test_keine_zuweisung_ueber_der_kaizahl() -> void:
	var haus: Engpass = _haus()
	for i: int in 3:
		_anfragen(haus, _quelle(1, i + 1), 5, T)
	_anfragen(haus, _quelle(1, 4), 5, T + 1)
	haus.zustand().paar(1, 5).kais = 1
	haus.api().kai_freigeben(_quelle(1, 1), 5)
	assert_int(_double.zuweisungen.size()).is_equal(0)
	assert_int(haus.zustand().paar(1, 5).belegt).is_equal(1)
	haus.api().kai_freigeben(_quelle(1, 2), 5)
	assert_array(_double.zugewiesene_schiffe()).is_equal([_quelle(1, 3)])


# Ein `kai_anfragen` im Rückruf für dasselbe Paar ist ein Fehlaufruf: E steigt, der Zustand bleibt.
func test_anfrage_im_rueckruf_fuer_dasselbe_paar_ist_fehlaufruf() -> void:
	var haus: Engpass = _haus()
	var s1: int = _quelle(1, 1)
	_anfragen(haus, s1, HAFEN, T)
	_anfragen(haus, _quelle(1, 2), HAFEN, T + 1)
	_double.anfrage_im_rueckruf = [_quelle(1, 5), HAFEN]
	haus.api().kai_freigeben(s1, HAFEN)
	assert_int(_e.wert).is_equal(1)
	var p: EngpassZustand.EngpassPaar = haus.zustand().paar(1, HAFEN)
	assert_int(p.belegt).is_equal(1)
	assert_bool(p.warteschlange.is_empty()).is_true()


# Tiefe: Schiffe -> Engpass -> Schiffe -> Engpass -> Schiffe sind 4 Ebenen; die fünfte bricht ab.
func test_fuenfte_ebene_bricht_ab() -> void:
	var haus: Engpass = _haus()
	for hafen: int in [1, 2, 3, 4]:
		_anfragen(haus, _quelle(1, hafen), hafen, T)
		_anfragen(haus, _quelle(1, hafen + 10), hafen, T + 1)
	# Die Zuweisung an Hafen k löst im Rückruf die Freigabe an Hafen k + 1 aus.
	for hafen: int in [1, 2, 3]:
		_double.freigabe_im_rueckruf[_quelle(1, hafen + 10)] = [_quelle(1, hafen + 1), hafen + 1]
	haus.api().kai_freigeben(_quelle(1, 1), 1)
	assert_array(_double.zugewiesene_schiffe()).is_equal([_quelle(1, 11), _quelle(1, 12)])
	assert_int(_e.wert).is_equal(1)
	assert_int(haus.zustand().paar(1, 3).warteschlange.size()).is_equal(1)
	assert_int(haus.zustand().paar(1, 3).belegt).is_equal(1)
	# Die Tiefe ist danach zurückgesetzt: eine neue Freigabe läuft wieder.
	haus.api().kai_freigeben(_quelle(1, 3), 3)
	assert_int(_double.zuweisungen.size()).is_equal(4)
	assert_int(_e.wert).is_equal(1)
