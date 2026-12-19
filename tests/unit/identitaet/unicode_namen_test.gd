## Identität Story 006: Modul [UnicodeNamen] und Tabellen (ADR-0011; TR-identitaet-006).
## AC-1: Lader prüft Kopf und Form der Tabellen. AC-2: gleich mit Python (T2) über die erzeugte Referenzdatei
## `unicode_namen_referenz.json` (Einzelzeichen als Text, Paare und Folgen als FNV-1a-Werte, siehe
## `tools/unicode/tabellen_erzeugen.py`). AC-3: Validierungsfälle. Dazu: kein stiller Rückfall ohne gültige Tabellen,
## Standardpfad über [method UnicodeNamen.laden].
extends GdUnitTestSuite

const DATEI: String = "res://assets/data/text/unicode_namen.json"
const REFERENZ: String = "res://tests/unit/identitaet/unicode_namen_referenz.json"
const AKZENT_VON: int = 0x300
const AKZENT_BIS: int = 0x36F
const BASEN_DOPPEL: String = "aeiouAEIOUnsz"
const UNICODE_VERSION: String = "15.1.0"

var _t: UnicodeTabellen = null


func before_test() -> void:
	UnicodeNamen.standard_setzen(null)
	_t = UnicodeTabellen.aus_text(FileAccess.get_file_as_string(DATEI)).tabellen
	assert_object(_t).is_not_null()


func after_test() -> void:
	UnicodeNamen.standard_setzen(null)


func _text(cps: Array) -> String:
	var s: String = ""
	for cp: int in cps:
		s += String.chr(cp)
	return s


func _daten() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(DATEI)) as Dictionary


# --- AC-1 ---------------------------------------------------------------------------------------------------

func test_tabellen_datei_laden_liefert_kopf_und_tabellen() -> void:
	var p: UnicodeTabellen.Pruefung = UnicodeTabellen.aus_text(FileAccess.get_file_as_string(DATEI))
	assert_bool(p.ok()).is_true()
	assert_str(_t.unicode_version).is_equal(String((_daten())["unicode_version"]))
	assert_str(_t.unicode_version).is_not_empty()


# e + U+0323 ergibt U+1EB9 (Ergebnis außerhalb U+017F, ADR-0011 §2).
func test_zusammensetzung_e_mit_punkt_unten_liefert_zeichen_ausserhalb_017f() -> void:
	assert_int(_t.zusammensetzung.get((0x65 << UnicodeTabellen.PAAR_SHIFT) | 0x323, -1)).is_equal(0x1EB9)
	assert_int(_t.zusammensetzung.get((0x1EA1 << UnicodeTabellen.PAAR_SHIFT) | 0x302, -1)).is_not_equal(-1)


func test_tabellen_fehlender_kopf_wird_abgewiesen() -> void:
	var d: Dictionary = _daten()
	d.erase("unicode_version")
	var p: UnicodeTabellen.Pruefung = UnicodeTabellen.aus_text(JSON.stringify(d))
	assert_bool(p.ok()).is_false()
	assert_object(p.tabellen).is_null()
	assert_array(p.fehler).contains([&"unicode_version"])


func test_tabellen_leerer_kopf_wird_abgewiesen() -> void:
	var d: Dictionary = _daten()
	d["unicode_version"] = ""
	assert_bool(UnicodeTabellen.aus_text(JSON.stringify(d)).ok()).is_false()


func test_tabellen_falsche_form_wird_abgewiesen() -> void:
	for schluessel: String in ["erlaubt", "zerlegung", "ccc", "zusammensetzung", "casefold"]:
		var fehlt: Dictionary = _daten()
		fehlt.erase(schluessel)
		assert_bool(UnicodeTabellen.aus_text(JSON.stringify(fehlt)).ok()).override_failure_message("fehlt: " + schluessel).is_false()
		var falsch: Dictionary = _daten()
		falsch[schluessel] = "kein Feld"
		assert_bool(UnicodeTabellen.aus_text(JSON.stringify(falsch)).ok()).override_failure_message("Typ: " + schluessel).is_false()


func test_tabellen_ungueltiger_codepunkt_wird_abgewiesen() -> void:
	var d: Dictionary = _daten()
	(d["zerlegung"] as Array)[0] = ["0.5", ["65"]]
	assert_bool(UnicodeTabellen.aus_text(JSON.stringify(d)).ok()).is_false()
	var d2: Dictionary = _daten()
	(d2["casefold"] as Array)[0] = ["65", ["1114112"]]
	assert_bool(UnicodeTabellen.aus_text(JSON.stringify(d2)).ok()).is_false()


func test_tabellen_kein_json_wird_abgewiesen() -> void:
	assert_bool(UnicodeTabellen.aus_text("{").ok()).is_false()
	assert_bool(UnicodeTabellen.aus_text("[]").ok()).is_false()


# --- AC-3 ---------------------------------------------------------------------------------------------------

func test_laenge_zaehlt_codepunkte_nach_nfc() -> void:
	assert_int(UnicodeNamen.laenge("e" + String.chr(0x301), _t)).is_equal(1)
	assert_int(UnicodeNamen.laenge("Nordlicht", _t)).is_equal(9)
	assert_int(UnicodeNamen.laenge("", _t)).is_equal(0)
	# e + Punkt unten + Zirkumflex + Akut ergibt ein Zeichen (ế mit Punkt: ệ + Akut bleibt 2).
	assert_int(UnicodeNamen.laenge("e" + _text([0x302, 0x301]), _t)).is_equal(1)


func test_vergleichsform_strasse_gleich_mit_scharfem_s() -> void:
	assert_str(UnicodeNamen.vergleichsform("Straße", _t)).is_equal(UnicodeNamen.vergleichsform("STRASSE", _t))
	assert_str(UnicodeNamen.vergleichsform("Straße", _t)).is_equal("strasse")


func test_vergleichsform_typografischer_apostroph_gleich_mit_geradem() -> void:
	assert_str(UnicodeNamen.vergleichsform("Nordlicht's", _t)) \
			.is_equal(UnicodeNamen.vergleichsform("Nordlicht" + String.chr(0x2019) + "s", _t))


func test_vergleichsform_zerlegt_und_zusammengesetzt_sind_gleich() -> void:
	assert_str(UnicodeNamen.vergleichsform("Süd", _t)).is_equal(UnicodeNamen.vergleichsform("Su" + String.chr(0x308) + "d", _t))
	assert_str(UnicodeNamen.vergleichsform("SÜDKREUZ", _t)).is_equal(UnicodeNamen.vergleichsform("südkreuz", _t))


func test_casefold_sonderfaelle_aus_der_adr_werden_gefaltet() -> void:
	assert_str(UnicodeNamen.casefold("ß", _t)).is_equal("ss")
	assert_str(UnicodeNamen.casefold(String.chr(0x1E9E), _t)).is_equal("ss")
	assert_str(UnicodeNamen.casefold(String.chr(0x17F), _t)).is_equal("s")
	assert_str(UnicodeNamen.casefold(String.chr(0x130), _t)).is_equal("i" + String.chr(0x307))
	assert_str(UnicodeNamen.casefold(String.chr(0x149), _t)).is_equal(String.chr(0x2BC) + "n")


func test_erlaubt_vorrat_wahr_und_fremde_zeichen_falsch() -> void:
	for cp: int in [0x142, 0x301, 0x2019, 0x41, 0x7A, 0x30, 0x39, 0x20, 0x2E, 0x2D, 0x26, 0x27, 0xDF, 0x17F, 0x300, 0x36F]:
		assert_bool(UnicodeNamen.erlaubt(cp, _t)).override_failure_message("erlaubt %x" % cp).is_true()
	for cp: int in [0x416, 0x1F6A2, 0x0A, 0x09, 0x0D, 0x00, 0x180, 0x370, 0x2018, 0x22, 0xD7, 0xF7, 0x5F, -1, 0x110000]:
		assert_bool(UnicodeNamen.erlaubt(cp, _t)).override_failure_message("erlaubt %x" % cp).is_false()


func test_nfc_akzente_in_beiden_reihenfolgen_ergeben_dasselbe_zeichen() -> void:
	# Punkt unten (ccc 220) und Zirkumflex (ccc 230) in beiden Reihenfolgen ergeben dasselbe Zeichen ộ.
	var a: String = "o" + _text([0x323, 0x302])
	var b: String = "o" + _text([0x302, 0x323])
	assert_str(UnicodeNamen.nfc(a, _t)).is_equal(UnicodeNamen.nfc(b, _t))
	assert_int(UnicodeNamen.laenge(a, _t)).is_equal(1)


func test_nfd_und_nfc_zerlegen_und_setzen_zusammen() -> void:
	assert_str(UnicodeNamen.nfd("é", _t)).is_equal("e" + String.chr(0x301))
	assert_str(UnicodeNamen.nfc("e" + String.chr(0x301), _t)).is_equal("é")


func test_nfc_und_casefold_fremde_zeichen_bleiben_unveraendert() -> void:
	var s: String = "Ж" + String.chr(0x1F6A2)
	assert_str(UnicodeNamen.nfc(s, _t)).is_equal(s)
	assert_str(UnicodeNamen.casefold("1-2", _t)).is_equal("1-2")


# --- AC-2 ---------------------------------------------------------------------------------------------------

func _referenz() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(REFERENZ)) as Dictionary


func _zeile(text: String) -> String:
	return "|".join([UnicodeNamen.nfc(text, _t), UnicodeNamen.casefold(text, _t), UnicodeNamen.vergleichsform(text, _t)])


func _erlaubte() -> Array[int]:
	var liste: Array[int] = []
	for cp: int in 0x180:
		if UnicodeNamen.erlaubt(cp, _t):
			liste.append(cp)
	for cp: int in range(AKZENT_VON, AKZENT_BIS + 1):
		liste.append(cp)
	for cp: int in [0x2019]:
		liste.append(cp)
	return liste


func _ist_akzent(cp: int) -> bool:
	return cp >= AKZENT_VON and cp <= AKZENT_BIS


# FNV-1a über die Codepunkte, 32 Bit, acht Hexzeichen (derselbe Wert wie `fnv` im Werkzeug).
func _fnv(text: String) -> String:
	var h: int = 0x811C9DC5
	for i: int in text.length():
		h = ((h ^ text.unicode_at(i)) * 16777619) & 0xFFFFFFFF
	return "%08x" % h


func _gleich_text(erwartet: Array, eingaben: Array[String], ueberschrift: String) -> void:
	assert_int(eingaben.size()).override_failure_message(ueberschrift + ": Anzahl").is_equal(erwartet.size())
	var fehler: int = 0
	for i: int in mini(eingaben.size(), erwartet.size()):
		var ist: String = _zeile(eingaben[i])
		if ist != String(erwartet[i]):
			fehler += 1
			if fehler <= 5:
				fail("%s #%d: Eingabe %s ist %s erwartet %s" % [ueberschrift, i, _hex(eingaben[i]), _hex(ist), _hex(String(erwartet[i]))])
	assert_int(fehler).override_failure_message(ueberschrift + ": Abweichungen").is_equal(0)


func _gleich_fnv(erwartet: String, eingaben: Array[String], ueberschrift: String) -> void:
	assert_int(erwartet.length()).override_failure_message(ueberschrift + ": Anzahl").is_equal(eingaben.size() * 8)
	var fehler: int = 0
	for i: int in mini(eingaben.size(), erwartet.length() / 8):
		if _fnv(_zeile(eingaben[i])) != erwartet.substr(i * 8, 8):
			fehler += 1
			if fehler <= 5:
				fail("%s #%d: Eingabe %s weicht von Python ab" % [ueberschrift, i, _hex(eingaben[i])])
	assert_int(fehler).override_failure_message(ueberschrift + ": Abweichungen").is_equal(0)


func _hex(s: String) -> String:
	var teile: PackedStringArray = []
	for i: int in s.length():
		teile.append("%X" % s.unicode_at(i))
	return " ".join(teile)


func test_referenz_unicode_version_stimmt() -> void:
	assert_str(String(_referenz()["unicode_version"])).is_equal(_t.unicode_version)
	assert_str(_t.unicode_version).is_equal(UNICODE_VERSION)


func test_referenz_jedes_erlaubte_zeichen_allein_gleich_mit_python() -> void:
	var ref: Dictionary = _referenz()
	var eingaben: Array[String] = []
	for cp: int in _erlaubte():
		eingaben.append(String.chr(cp))
	_gleich_text(ref["einzeln"] as Array, eingaben, "einzeln")


func test_referenz_jedes_paar_grundzeichen_und_akzent_gleich_mit_python() -> void:
	var ref: Dictionary = _referenz()
	var eingaben: Array[String] = []
	for a: int in _erlaubte():
		if _ist_akzent(a):
			continue
		for b: int in range(AKZENT_VON, AKZENT_BIS + 1):
			eingaben.append(String.chr(a) + String.chr(b))
	_gleich_fnv(String(ref["paare"]), eingaben, "paare")


func test_referenz_folgen_grundzeichen_und_zwei_akzente_gleich_mit_python() -> void:
	var ref: Dictionary = _referenz()
	var akzente: Array = ref["doppel_akzente"] as Array
	var eingaben: Array[String] = []
	for i: int in BASEN_DOPPEL.length():
		for b: int in akzente:
			for c: int in akzente:
				eingaben.append(BASEN_DOPPEL[i] + String.chr(b) + String.chr(c))
	_gleich_fnv(String(ref["folgen"]), eingaben, "folgen")


# --- Randfälle, Standardpfad, kein stiller Rückfall ---------------------------------------------------------

func test_laenge_nur_akzente_zaehlt_jeden_akzent() -> void:
	assert_int(UnicodeNamen.laenge(_text([0x301, 0x302]), _t)).is_equal(2)
	assert_str(UnicodeNamen.nfc(_text([0x301]), _t)).is_equal(_text([0x301]))
	assert_str(UnicodeNamen.vergleichsform(_text([0x301]), _t)).is_equal(_text([0x301]))


func test_laenge_akzent_am_anfang_verbindet_sich_nicht() -> void:
	assert_int(UnicodeNamen.laenge(_text([0x301, 0x65]), _t)).is_equal(2)
	assert_str(UnicodeNamen.nfc(_text([0x301, 0x65]), _t)).is_equal(_text([0x301, 0x65]))
	assert_int(UnicodeNamen.laenge(_text([0x65, 0x301, 0x301]), _t)).is_equal(2)


func test_standard_laden_setzt_die_standardtabellen_fuer_aufrufe_ohne_tabellen() -> void:
	var p: UnicodeTabellen.Pruefung = UnicodeNamen.laden(FileAccess.get_file_as_string(UnicodeNamen.PFAD_TABELLEN))
	assert_bool(p.ok()).is_true()
	assert_int(UnicodeNamen.laenge("e" + String.chr(0x301))).is_equal(1)
	assert_str(UnicodeNamen.vergleichsform("Straße")).is_equal("strasse")
	assert_bool(UnicodeNamen.erlaubt(0x142)).is_true()


func test_standard_setzen_mit_eigenen_tabellen_gilt_fuer_aufrufe_ohne_tabellen() -> void:
	UnicodeNamen.standard_setzen(_t)
	assert_int(UnicodeNamen.laenge("e" + String.chr(0x301))).is_equal(1)
	UnicodeNamen.standard_setzen(null)


func test_standard_laden_mit_abgewiesener_datei_meldet_fehler_und_setzt_nichts() -> void:
	var d: Dictionary = _daten()
	d.erase("unicode_version")
	var p: UnicodeTabellen.Pruefung = UnicodeNamen.laden(JSON.stringify(d))
	assert_bool(p.ok()).is_false()
	assert_array(p.fehler).contains([&"unicode_version"])
	assert_object(p.tabellen).is_null()


# Eine abgewiesene Datei lässt keine Standardtabelle zurück, auch keine alte: nie ein leerer Vorrat als Ersatz.
func test_standard_laden_nach_gueltigem_laden_und_abgewiesener_datei_behaelt_die_gueltigen() -> void:
	UnicodeNamen.laden(FileAccess.get_file_as_string(DATEI))
	var kaputt: Dictionary = _daten()
	kaputt["casefold"] = "kaputt"
	assert_bool(UnicodeNamen.laden(JSON.stringify(kaputt)).ok()).is_false()
	assert_str(UnicodeNamen.vergleichsform("Straße")).is_equal("strasse")


# Ohne gültige Tabellen liefern die Funktionen Werte, die keine Namensprüfung besteht, statt mit leerem Vorrat zu laufen.
func test_ohne_gueltige_tabellen_liefern_funktionen_unbrauchbare_werte() -> void:
	assert_bool(UnicodeNamen.erlaubt(0x41)).is_false()
	assert_int(UnicodeNamen.laenge("Nordlicht")).is_equal(-1)
	assert_str(UnicodeNamen.vergleichsform("Nordlicht")).is_empty()
	assert_str(UnicodeNamen.nfc("Nordlicht")).is_empty()
	assert_str(UnicodeNamen.casefold("Nordlicht")).is_empty()
	assert_str(UnicodeNamen.nfd("Nordlicht")).is_empty()
