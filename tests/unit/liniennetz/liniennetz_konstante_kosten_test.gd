## Prüft, dass `abfahrt_reservieren` und `abfahrt_erfolgt` unabhängig von Linienzahl und Zahl
## bisheriger Reservierungen konstant viele Felder berühren (Liniennetz Story 023, AC-65).
## Gezählt wird über den Zugriffszähler am Zustandscontainer und über den Feldvergleich vor und
## nach dem Aufruf; es gibt keine Zeitmessung und keine µs-Grenze.
extends GdUnitTestSuite

const SPIELER: int = 1
const QUELLE_BASIS: int = 8388608
const T0: int = 1794000000
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const FENSTER_N: int = 6
## Fälle (Linien, Reservierungen) neben dem Basisfall 1 Linie, 0 Reservierungen.
const FAELLE: Array[Vector2i] = [Vector2i(1, 100), Vector2i(12, 0), Vector2i(12, 100)]


func _haus(linien: int, reservierungen: int) -> Liniennetz:
	var p: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, FENSTER_N, 250)
	assert_bool(p.ok()).is_true()
	var haus: Liniennetz = Liniennetz.new(KernEinstellungen.new(), p.regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()))
	haus.fehler_port_setzen(FehlerPort.new())
	for i: int in linien:
		haus.zustand().setzen(Linie.new(QUELLE_BASIS + i, SPIELER, [1, 2] as Array[int], 3))
	# Reservierungen auf der zuletzt angelegten Linie, damit sie vorbelegt ist.
	var ziel: int = QUELLE_BASIS + linien - 1
	for k: int in reservierungen:
		haus.api().abfahrt_reservieren(ziel, Linie.Richtung.HIN, T0 + k)
	return haus


func _richtung_werte(r: RichtungZustand) -> Array:
	return [r.letzte_abfahrt, r.letzte_gefahren, r.abstaende.duplicate()]


func _linie_werte(l: Linie) -> Array:
	return [l.takt_stufe, l.takt_seit, l.status, l.zaehler_abfahrt,
			_richtung_werte(l.hin), _richtung_werte(l.zurueck)]


## Zahl der geänderten Felder einer Linie, Fenstereinträge einzeln gezählt.
func _geaenderte_felder(vorher: Array, nachher: Array) -> int:
	var n: int = 0
	for i: int in 4:
		if vorher[i] != nachher[i]:
			n += 1
	for i: int in [4, 5]:
		var v: Array = vorher[i]
		var a: Array = nachher[i]
		for j: int in 2:
			if v[j] != a[j]:
				n += 1
		var vf: Array = v[2]
		var af: Array = a[2]
		if vf != af:
			n += maxi(vf.size(), af.size())
	return n


## Führt den Aufruf aus; liefert [Zugriffe, geänderte Felder, Fenstergröße danach].
func _messen(linien: int, reservierungen: int, erfolgt: bool) -> Array[int]:
	var haus: Liniennetz = _haus(linien, reservierungen)
	var ziel: int = QUELLE_BASIS + linien - 1
	if erfolgt:
		# Fenster auf N füllen, damit der Höchstfall gemessen wird.
		for k: int in FENSTER_N + 2:
			haus.api().abfahrt_erfolgt(ziel, Linie.Richtung.HIN, T0 + k * 21600)
	var zaehler: LiniennetzZustand.ZaehlenderZugriff = LiniennetzZustand.ZaehlenderZugriff.new()
	haus.zustand().zaehler_setzen(zaehler)
	var vorher: Array = _linie_werte(haus.zustand().linie(ziel))
	zaehler.je_art.clear()
	if erfolgt:
		haus.api().abfahrt_erfolgt(ziel, Linie.Richtung.HIN, T0 + 100 * 21600)
	else:
		haus.api().abfahrt_reservieren(ziel, Linie.Richtung.HIN, T0 + 1000000)
	var zugriffe: int = zaehler.summe()
	assert_int(zaehler.je_art.get(LiniennetzZustand.ZUGRIFF_DURCHLAUF, 0)).is_equal(0)
	assert_int(zaehler.je_art.get(LiniennetzZustand.ZUGRIFF_SETZEN, 0)).is_equal(0)
	var l: Linie = haus.zustand().linie(ziel)
	var felder: int = _geaenderte_felder(vorher, _linie_werte(l))
	assert_int(haus._fehler_port.wert()).is_equal(0)
	var ergebnis: Array[int] = [zugriffe, felder, l.hin.abstaende.size()]
	return ergebnis


func _pruefen(erfolgt: bool, name: String) -> void:
	var basis: Array[int] = _messen(1, 0, erfolgt)
	for fall: Vector2i in FAELLE:
		var m: Array[int] = _messen(fall.x, fall.y, erfolgt)
		assert_int(m[0]).override_failure_message(
				"%s: Zugriffe bei %d Linien, %d Reservierungen" % [name, fall.x, fall.y]).is_equal(basis[0])
		assert_int(m[1]).override_failure_message(
				"%s: geänderte Felder bei %d Linien, %d Reservierungen" % [name, fall.x, fall.y]).is_equal(basis[1])
		assert_int(m[2]).is_less_equal(FENSTER_N)
	print("AC-65 %s: %d Containerzugriffe, %d geänderte Felder" % [name, basis[0], basis[1]])


func test_ac65_reservieren_beruehrt_konstant_viele_felder() -> void:
	_pruefen(false, "abfahrt_reservieren")


func test_ac65_abfahrt_erfolgt_beruehrt_konstant_viele_felder() -> void:
	_pruefen(true, "abfahrt_erfolgt")


func test_ac65_reservieren_beruehrt_eine_linie_und_eine_richtung() -> void:
	var haus: Liniennetz = _haus(12, 100)
	var ziel: int = QUELLE_BASIS + 11
	var vorher: Array = []
	for l: Linie in haus.zustand().linien():
		vorher.append(_linie_werte(l))
	haus.api().abfahrt_reservieren(ziel, Linie.Richtung.HIN, T0 + 1000000)
	var i: int = 0
	for l: Linie in haus.zustand().linien():
		var w: Array = _linie_werte(l)
		if l.quelle == ziel:
			assert_array(w[5]).is_equal(vorher[i][5])
			assert_int(w[3]).is_equal(vorher[i][3] + 1)
		else:
			assert_array(w).is_equal(vorher[i])
		i += 1


func test_ac65_zaehler_sieht_wachsende_suche() -> void:
	# Wächter: ein Durchlauf über alle Linien würde mit der Linienzahl wachsen und müsste auffallen.
	var haus: Liniennetz = _haus(12, 0)
	var zaehler: LiniennetzZustand.ZaehlenderZugriff = LiniennetzZustand.ZaehlenderZugriff.new()
	haus.zustand().zaehler_setzen(zaehler)
	haus.zustand().linien()
	assert_int(zaehler.je_art[LiniennetzZustand.ZUGRIFF_DURCHLAUF]).is_equal(12)


func test_null_objekt_zaehlt_nicht_und_aendert_den_zustand_nicht() -> void:
	var haus: Liniennetz = _haus(2, 0)
	haus.zustand().zaehler_setzen(null)
	assert_bool(haus.zustand().hat(QUELLE_BASIS)).is_true()
	assert_int(haus.zustand().anzahl()).is_equal(2)


# Der Zähler ist nur ein Seam: Abschnitt (Prüfsummen-Eingabe) und Kopie bleiben mit und ohne Zähler gleich.
func test_zaehler_aendert_abschnitt_und_kopie_nicht() -> void:
	var ohne: Liniennetz = _haus(3, 5)
	var mit: Liniennetz = _haus(3, 5)
	mit.zustand().zaehler_setzen(LiniennetzZustand.ZaehlenderZugriff.new())
	var s_ohne: AbschnittSchreiber = AbschnittSchreiber.new()
	var s_mit: AbschnittSchreiber = AbschnittSchreiber.new()
	ohne.abschnitt_schreiben(s_ohne)
	mit.abschnitt_schreiben(s_mit)
	assert_array(s_mit.werte()).is_equal(s_ohne.werte())
	var kopie: Liniennetz = mit.kopieren() as Liniennetz
	var s_kopie: AbschnittSchreiber = AbschnittSchreiber.new()
	kopie.abschnitt_schreiben(s_kopie)
	assert_array(s_kopie.werte()).is_equal(s_ohne.werte())
