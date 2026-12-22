## Ortszeit der Anzeige (zeitraffer/019; GDD `zeitraffer-rueckkehr-logbuch.md` UI Requirements, F3; GDD
## `wirtschaft-und-abrechnung.md` UI Requirements). Der Versatz ist fest injiziert, nie die Zeitzone des Rechners.
extends GdUnitTestSuite

const PFAD_BILD: String = "res://assets/data/darstellung/zeitraffer_bild.json"
const TAG: int = 86400
const STUNDE: int = 3600
## Sonntag, 8. November 2026, 00:00 UTC.
const SONNTAG_S: int = 1_794_096_000
## Versätze in s: UTC, +1 h, +2 h, −5 h und +5 h 30 min.
const VERSAETZE: Array[int] = [0, 3600, 7200, -18000, 19800]


func _ortszeit(versatz_s: int) -> Ortszeit:
	return Ortszeit.new(func() -> int: return versatz_s)


func _bild_werte(versatz_s: int) -> ZeitrafferBildWerte:
	var w: ZeitrafferBildWerte = ZeitrafferBildWerte.aus_text(FileAccess.get_file_as_string(PFAD_BILD))
	w.ortszeit = _ortszeit(versatz_s)
	return w


func _bogen_werte(versatz_s: int) -> Abrechnungsbogen.Werte:
	var w: Abrechnungsbogen.Werte = Abrechnungsbogen.Werte.aus_text(
			FileAccess.get_file_as_string(Abrechnungsbogen.Werte.DATEI))
	w.ortszeit = _ortszeit(versatz_s)
	return w


func test_ohne_quelle_gilt_weltzeit() -> void:
	assert_int(Ortszeit.new().lokal(SONNTAG_S)).is_equal(SONNTAG_S)


func test_auffrischen_liest_den_versatz_neu() -> void:
	var versatz: Array[int] = [3600]
	var o: Ortszeit = Ortszeit.new(func() -> int: return versatz[0])
	versatz[0] = 7200
	assert_int(o.versatz_s).is_equal(3600)
	o.auffrischen()
	assert_int(o.lokal(0)).is_equal(7200)


func test_zeit_text_mit_versatz_und_tageswechsel() -> void:
	# Sonntag 22:45 UTC: ab +1 h 15 min beginnt der Montag.
	var t: int = SONNTAG_S + 22 * STUNDE + 45 * 60
	var erwartet: Array[String] = ["So 22:45", "So 23:45", "Mo 00:45", "So 17:45", "Mo 04:15"]
	for i: int in VERSAETZE.size():
		assert_str(_bild_werte(VERSAETZE[i]).zeit_text(t)).is_equal(erwartet[i])
	# Westlich von UTC liegt der Tag zurück.
	assert_str(_bild_werte(-18000).zeit_text(SONNTAG_S)).is_equal("Sa 19:00")


func test_uhr_text_mit_versatz() -> void:
	var erwartet: Array[String] = ["06:00", "07:00", "08:00", "01:00", "11:30"]
	for i: int in VERSAETZE.size():
		assert_str(_bild_werte(VERSAETZE[i]).uhr_text(SONNTAG_S + 6 * STUNDE)).is_equal(erwartet[i])


func test_stichtag_im_bogen_mit_versatz() -> void:
	var morgens: Array[String] = ["06:00", "07:00", "08:00", "01:00", "11:30"]
	var abends: Array[String] = ["18:00", "19:00", "20:00", "13:00", "23:30"]
	for i: int in VERSAETZE.size():
		var w: Abrechnungsbogen.Werte = _bogen_werte(VERSAETZE[i])
		assert_str(Abrechnungsbogen.uhrzeit(SONNTAG_S + 6 * STUNDE, w)).is_equal(morgens[i])
		assert_str(Abrechnungsbogen.uhrzeit(SONNTAG_S + 18 * STUNDE, w)).is_equal(abends[i])


func test_tageskopf_wechselt_um_mitternacht_ortszeit() -> void:
	# 23:30 UTC und 00:30 UTC: bei UTC zwei Tage, bei +1 h ein Tag, bei −5 h ein Tag.
	var spaet: int = SONNTAG_S + 23 * STUNDE + 1800
	var jetzt: int = spaet + STUNDE
	assert_str(LogbuchBlatt.tag_text(_bild_werte(0), spaet, jetzt)).is_equal("GESTERN")
	assert_str(LogbuchBlatt.tag_text(_bild_werte(3600), spaet, jetzt)).is_equal("HEUTE")
	assert_str(LogbuchBlatt.tag_text(_bild_werte(-18000), spaet, jetzt)).is_equal("HEUTE")
	assert_str(LogbuchBlatt.tag_text(_bild_werte(0), spaet, jetzt + 3 * TAG)).is_equal("SO")
	assert_str(LogbuchBlatt.tag_text(_bild_werte(3600), spaet, jetzt + 3 * TAG)).is_equal("MO")


func test_striche_liegen_auf_der_ortszeit() -> void:
	for versatz: int in VERSAETZE:
		var f: Fehlerzaehler = Fehlerzaehler.new()
		var liste: Array = StreifenGeometrie.strich_liste(SONNTAG_S, 2 * TAG, f, versatz)
		assert_int(f.wert).is_equal(0)
		assert_int(liste.size()).is_equal(8)
		var lange: int = 0
		for strich: Array in liste:
			var t: int = strich[0]
			assert_bool(t > SONNTAG_S and t <= SONNTAG_S + 2 * TAG).is_true()
			assert_int(posmod(t + versatz, 6 * STUNDE)).is_equal(0)
			assert_bool(strich[1]).is_equal(posmod(t + versatz, TAG) == 0)
			lange += 1 if strich[1] else 0
		assert_int(lange).is_equal(2)


func test_streifen_zeichnet_den_langen_strich_zur_ortszeit() -> void:
	var w: ZeitrafferBildWerte = _bild_werte(3600)
	var z: LogstreifenZeichen = LogstreifenZeichen.new()
	z.t0 = SONNTAG_S
	z.abw_s = 2 * TAG
	z.t_lauf = SONNTAG_S + 2 * TAG
	z.bild = LogstreifenZeichen.Bild.LAUF
	var lang: Array[float] = []
	for b: Dictionary in z.rechnen(w, 4, 390, 844, Fehlerzaehler.new()):
		if b.get("rolle") == &"strich" and (b["rect"] as Rect2).size.x == w.strich_lang:
			lang.append((b["rect"] as Rect2).position.y + w.strich_dicke / 2.0)
	var f: Fehlerzaehler = Fehlerzaehler.new()
	assert_array(lang).is_equal([
			float(StreifenGeometrie.y_von(SONNTAG_S + 23 * STUNDE, SONNTAG_S, 2 * TAG, 844, f)),
			float(StreifenGeometrie.y_von(SONNTAG_S + 47 * STUNDE, SONNTAG_S, 2 * TAG, 844, f))])
