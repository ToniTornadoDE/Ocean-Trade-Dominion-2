## Prüft FrachtRegeln (Fracht Story 004, GDD Regel 1, AC-7, AC-18; TR-fracht-004, TR-fracht-005).
## Die Regeldaten R0 baut eine Fabrikfunktion inline (Fixture folgt mit Story 005).
extends GdUnitTestSuite

# Hafenkennungen 1 bis 12 in der Reihenfolge der Startwerte-Tabelle (Hamburg ... Perth).
const NAMEN: Array[String] = ["Hamburg", "Rotterdam", "New York", "Savannah", "Santos",
	"Buenos Aires", "Dakar", "Durban", "Singapur", "Schanghai", "Sydney", "Perth"]
const AUFKOMMEN: Array[int] = [480, 620, 460, 280, 320, 200, 140, 240, 640, 700, 260, 160]
const BASEN: Array[int] = [100, 120, 110, 70, 70, 50, 40, 60, 130, 140, 70, 40]
# Paare als Hafenkennungen: Rotterdam-Dakar, Hamburg-Perth, New York-Buenos Aires,
# Savannah-Durban, Singapur-Santos, Schanghai-Sydney.
const PAARE: Array[Vector4i] = [Vector4i(2, 7, 15, 24), Vector4i(1, 12, 15, 26),
	Vector4i(3, 6, 20, 28), Vector4i(4, 8, 20, 30), Vector4i(9, 5, 25, 32),
	Vector4i(10, 11, 25, 34)]


func _haefen() -> Array[int]:
	var r: Array[int] = []
	for i: int in 12:
		r.append(i + 1)
	return r


func _skalare() -> Dictionary[StringName, int]:
	return {&"region_faktor": 4, &"deckel_teu": 600, &"menge_min": 10, &"menge_max": 60,
		&"schritt": 10, &"streu_pm": 500, &"T_min_s": 1800, &"T_max_s": 172800,
		&"wachstum_pm": 50, &"anz_min": 25, &"teu_je_punkt": 120}


func _paare() -> Array[FrachtRegeln.Paar]:
	var r: Array[FrachtRegeln.Paar] = []
	for v: Vector4i in PAARE:
		r.append(FrachtRegeln.Paar.neu(v.x, v.y, v.z, v.w))
	return r


func _start() -> Dictionary[int, FrachtRegeln.Start]:
	var r: Dictionary[int, FrachtRegeln.Start] = {}
	for i: int in 12:
		r[i + 1] = FrachtRegeln.Start.neu(AUFKOMMEN[i], BASEN[i], 2 * AUFKOMMEN[i])
	return r


func _pruefen(s: Dictionary[StringName, int] = _skalare(), p: Array[FrachtRegeln.Paar] = _paare(),
		st: Dictionary[int, FrachtRegeln.Start] = _start(),
		h: Array[int] = _haefen()) -> FrachtRegeln.Pruefung:
	return FrachtRegeln.pruefen(s, p, st, h)


func _abschnitt() -> Dictionary:
	var a: Dictionary = {}
	for k: StringName in _skalare():
		a[String(k)] = str(_skalare()[k])
	var paare: Array = []
	for v: Vector4i in PAARE:
		paare.append({"a": str(v.x), "b": str(v.y), "amp": str(v.z), "periode": str(v.w)})
	a["paare"] = paare
	var st: Dictionary = {}
	for i: int in 12:
		st[str(i + 1)] = {"aufkommen": str(AUFKOMMEN[i]), "basis": str(BASEN[i]),
			"aufkommen_max": str(2 * AUFKOMMEN[i])}
	a["startwerte"] = st
	return a


# R0 ist gültig und liefert unveränderliche Werte.
func test_r0_wird_angenommen() -> void:
	var p: FrachtRegeln.Pruefung = _pruefen()
	assert_bool(p.ok()).is_true()
	assert_int(p.regeldaten.wert(&"region_faktor")).is_equal(4)
	assert_int(p.regeldaten.wert(&"deckel_teu")).is_equal(600)
	assert_int(p.regeldaten.paare().size()).is_equal(6)


# AC-7: deckel_teu 120 und 3000 angenommen, 119 und 3001 abgelehnt.
func test_ac7_deckel_grenzen() -> void:
	for d: int in [120, 3000]:
		var s: Dictionary[StringName, int] = _skalare()
		s[&"deckel_teu"] = d
		var p: FrachtRegeln.Pruefung = _pruefen(s)
		assert_bool(p.ok()).is_true()
		assert_int(p.regeldaten.wert(&"deckel_teu")).is_equal(d)
	for d: int in [119, 3001]:
		var s: Dictionary[StringName, int] = _skalare()
		s[&"deckel_teu"] = d
		var p: FrachtRegeln.Pruefung = _pruefen(s)
		assert_bool(p.ok()).is_false()
		assert_array(p.fehler).is_equal([&"deckel_teu"])
		assert_object(p.regeldaten).is_null()


# AC-7 (Rest): Der Deckel-Wert 120 steht unverändert zur Verfügung; die Mengenformel
# (AC-4 Zeile 1, min(.., 120 - 110) = 10) gehört zu Story 006.
func test_ac7_deckel_120_minus_wartend_110_ist_10() -> void:
	var s: Dictionary[StringName, int] = _skalare()
	s[&"deckel_teu"] = 120
	var r: FrachtRegeln = _pruefen(s).regeldaten
	assert_int(mini(r.wert(&"menge_min"), r.wert(&"deckel_teu") - 110)).is_equal(10)


# AC-18: 40 - 16 < 25 abgelehnt, amp 15 angenommen.
func test_ac18_amp_16_bei_dakar_abgelehnt() -> void:
	var paare: Array[FrachtRegeln.Paar] = _paare()
	paare[0] = FrachtRegeln.Paar.neu(2, 7, 16, 24)
	var p: FrachtRegeln.Pruefung = _pruefen(_skalare(), paare)
	assert_bool(p.ok()).is_false()
	assert_array(p.fehler).is_equal([&"paar.0"])
	assert_bool(_pruefen().ok()).is_true()


# AC-18: Hafen in zwei Paaren oder in keinem lässt das Laden scheitern.
func test_ac18_hafen_in_zwei_paaren_scheitert() -> void:
	var paare: Array[FrachtRegeln.Paar] = _paare()
	paare[1] = FrachtRegeln.Paar.neu(2, 12, 15, 26)  # Rotterdam doppelt, Hamburg fehlt
	var p: FrachtRegeln.Pruefung = _pruefen(_skalare(), paare)
	assert_bool(p.ok()).is_false()
	assert_array(p.fehler).contains([&"paarung.2", &"paarung.1"])


func test_ac18_hafen_in_keinem_paar_scheitert() -> void:
	var paare: Array[FrachtRegeln.Paar] = _paare()
	paare.remove_at(5)  # Schanghai und Sydney ohne Paar
	var p: FrachtRegeln.Pruefung = _pruefen(_skalare(), paare)
	assert_bool(p.ok()).is_false()
	assert_array(p.fehler).is_equal([&"paarung.10", &"paarung.11"])


# AC-18: schritt muss die Spanne ohne Rest teilen.
func test_ac18_schritt_teilt_spanne_nicht() -> void:
	var s: Dictionary[StringName, int] = _skalare()
	s[&"schritt"] = 20  # Spanne 50
	var p: FrachtRegeln.Pruefung = _pruefen(s)
	assert_array(p.fehler).is_equal([&"schritt"])
	s[&"schritt"] = 25
	assert_bool(_pruefen(s).ok()).is_true()


# Grenzen der übrigen Stellschrauben (GDD Tuning Knobs): Rand innen angenommen, außen abgelehnt.
func test_grenzen_aller_skalare() -> void:
	var grenzen: Dictionary[StringName, Vector2i] = {
		&"region_faktor": Vector2i(1, 8), &"streu_pm": Vector2i(0, 900),
		&"T_min_s": Vector2i(600, 7200), &"T_max_s": Vector2i(43200, 259200),
		&"wachstum_pm": Vector2i(0, 150), &"anz_min": Vector2i(0, 40),
		&"teu_je_punkt": Vector2i(60, 240)}
	for name: StringName in grenzen:
		var b: Vector2i = grenzen[name]
		for v: int in [b.x, b.y]:
			var s: Dictionary[StringName, int] = _skalare()
			s[name] = v
			var p: FrachtRegeln.Pruefung = _pruefen(s)
			if name == &"anz_min" and v == 40:
				continue  # 40 verletzt die Paar-Grenze, nicht die Skalargrenze
			assert_bool(p.ok()).is_true()
		for v: int in [b.x - 1, b.y + 1]:
			var s: Dictionary[StringName, int] = _skalare()
			s[name] = v
			assert_bool(_pruefen(s).fehler.has(name)).is_true()


func test_menge_grenzen() -> void:
	var s: Dictionary[StringName, int] = _skalare()
	s[&"menge_min"] = 9
	assert_bool(_pruefen(s).fehler.has(&"menge_min")).is_true()
	s = _skalare()
	s[&"menge_max"] = 201
	assert_bool(_pruefen(s).fehler.has(&"menge_max")).is_true()
	s = _skalare()
	s[&"menge_max"] = 0
	assert_bool(_pruefen(s).fehler.has(&"menge_max")).is_true()
	s = _skalare()
	s[&"menge_min"] = 70  # größer als menge_max 60
	assert_bool(_pruefen(s).fehler.has(&"menge_max")).is_true()


func test_fehlender_skalar_ist_fehler() -> void:
	var s: Dictionary[StringName, int] = _skalare()
	s.erase(&"streu_pm")
	assert_array(_pruefen(s).fehler).is_equal([&"streu_pm"])


# AC-18 Startwerte: aufkommen und anziehung je Hafenkennung wie in der Tabelle.
func test_ac18_startwerte_im_zustand() -> void:
	var r: FrachtRegeln = _pruefen().regeldaten
	var z: FrachtZustand = FrachtZustand.new()
	r.startwerte_laden(z)
	for i: int in 12:
		assert_int(z.aufkommen(i + 1)).is_equal(AUFKOMMEN[i])
		assert_int(z.anziehung(i + 1)).is_equal(BASEN[i])
	assert_array(z.gewichts_haefen()).is_equal(_haefen())


# AC-18 Startwerte: unbekannte Hafenkennung scheitert, ebenso ein Hafen ohne Startwerte.
func test_ac18_unbekannte_hafenkennung_scheitert() -> void:
	var st: Dictionary[int, FrachtRegeln.Start] = _start()
	st[99] = FrachtRegeln.Start.neu(100, 40, 200)
	var p: FrachtRegeln.Pruefung = _pruefen(_skalare(), _paare(), st)
	assert_bool(p.ok()).is_false()
	assert_bool(p.fehler.has(&"startwerte.99")).is_true()
	assert_object(p.regeldaten).is_null()


func test_hafen_ohne_startwerte_scheitert() -> void:
	var st: Dictionary[int, FrachtRegeln.Start] = _start()
	st.erase(5)
	var p: FrachtRegeln.Pruefung = _pruefen(_skalare(), _paare(), st)
	assert_bool(p.fehler.has(&"startwerte.5")).is_true()


func test_basis_summe_und_aufkommen_max() -> void:
	var st: Dictionary[int, FrachtRegeln.Start] = _start()
	st[1] = FrachtRegeln.Start.neu(480, 101, 960)
	assert_bool(_pruefen(_skalare(), _paare(), st).fehler.has(&"basis_summe")).is_true()
	st = _start()
	st[1] = FrachtRegeln.Start.neu(480, 100, 961)
	assert_bool(_pruefen(_skalare(), _paare(), st).fehler.has(&"startwerte.1")).is_true()


# Lesen aus dem Abschnitt (Zahlen als Text, ADR-0004 Abschnitt 2).
func test_aus_abschnitt_liest_r0() -> void:
	var p: FrachtRegeln.Pruefung = FrachtRegeln.aus_abschnitt(_abschnitt(), _haefen())
	assert_bool(p.ok()).is_true()
	assert_int(p.regeldaten.start_aufkommen(10)).is_equal(700)
	assert_int(p.regeldaten.start_basis(10)).is_equal(140)
	assert_int(p.regeldaten.aufkommen_max(10)).is_equal(1400)


func test_aus_abschnitt_rohe_zahl_und_fehlende_werte() -> void:
	var a: Dictionary = _abschnitt()
	a["deckel_teu"] = 600  # rohe Zahl statt Text
	a.erase("schritt")
	var p: FrachtRegeln.Pruefung = FrachtRegeln.aus_abschnitt(a, _haefen())
	assert_bool(p.ok()).is_false()
	assert_array(p.fehler).is_equal([&"deckel_teu", &"schritt"])
	assert_object(p.regeldaten).is_null()
	var b: Dictionary = _abschnitt()
	b.erase("paare")
	assert_array(FrachtRegeln.aus_abschnitt(b, _haefen()).fehler).is_equal([&"paare"])
