## Prüft die Namensformeln `name_live`, `name_normalisiert`, `name_gueltig` und die Hinweisreihenfolge
## (Reederei-Identität Story 007; GDD Formeln, AC-2, AC-3, AC-4, AC-22 erster Teil; ADR-0011).
extends GdUnitTestSuite

const DATEI: String = "res://assets/data/text/unicode_namen.json"
const NAME_MAX: int = 24
const SCHIFF: int = 0x1F6A2
const ZEILENUMBRUCH: int = 0x0A
const ZHE: int = 0x0416
const L_STRICH: int = 0x0142
const LEERZEICHEN: int = 0x20
const APOSTROPH_TYP: String = "’"

var _t: UnicodeTabellen = null


func before_test() -> void:
	var p: UnicodeTabellen.Pruefung = UnicodeTabellen.aus_text(FileAccess.get_file_as_string(DATEI))
	assert_bool(p.ok()).is_true()
	_t = p.tabellen


func _live(alt: String, z: int, max_: int = NAME_MAX) -> String:
	return Namensregeln.name_live(alt, z, max_, _t)


func _ki(namen: Array[String]) -> PackedStringArray:
	return Namensregeln.ki_vergleichsformen(namen, _t)


func _gueltig(n: String, ki: Array[String] = ["Südkreuz"], max_: int = NAME_MAX) -> bool:
	return Namensregeln.name_gueltig(n, max_, _ki(ki), _t)


# AC-1 (name_live): Leerzeichen am Anfang und doppelte Leerzeichen entfallen, eines am Ende bleibt.
func test_name_live_leerzeichen_regeln() -> void:
	assert_str(_live("", LEERZEICHEN)).is_equal("")
	assert_str(_live("Nordlicht", LEERZEICHEN)).is_equal("Nordlicht ")
	assert_str(_live("Nordlicht ", LEERZEICHEN)).is_equal("Nordlicht ")


# AC-1: Unerlaubte Zeichen werden nicht angenommen, erlaubte Latin-Extended-A-Zeichen schon.
func test_name_live_unerlaubte_zeichen_fallen_weg() -> void:
	assert_str(_live("A", SCHIFF)).is_equal("A")
	assert_str(_live("A", ZEILENUMBRUCH)).is_equal("A")
	assert_str(_live("A", ZHE)).is_equal("A")
	assert_str(_live("A", L_STRICH)).is_equal("Ał")


# AC-1: Bei name_max Zeichen bleibt der Text unverändert; 30 eingefügte „a“ ergeben 24.
func test_name_live_hoechstlaenge_gilt() -> void:
	var voll: String = "a".repeat(NAME_MAX)
	assert_str(_live(voll, "x".unicode_at(0))).is_equal(voll)
	var feld: String = ""
	for i: int in 30:
		feld = _live(feld, "a".unicode_at(0))
	assert_str(feld).is_equal(voll)


# AC-2 (name_normalisiert): Leerzeichen am Ende entfällt, e + U+0301 wird é.
func test_name_normalisiert_kuerzt_rechts_und_setzt_nfc() -> void:
	var n: String = Namensregeln.name_normalisiert("Nordlicht ", _t)
	assert_str(n).is_equal("Nordlicht")
	assert_int(n.length()).is_equal(9)
	var e: String = Namensregeln.name_normalisiert("é", _t)
	assert_str(e).is_equal("é")
	assert_int(e.length()).is_equal(1)


# AC-3 (name_gueltig): leer, nur Satzzeichen und KI-Name sind ungültig.
func test_name_gueltig_lehnt_leer_satzzeichen_und_ki_name_ab() -> void:
	assert_bool(_gueltig("")).is_false()
	assert_bool(_gueltig("---")).is_false()
	assert_bool(_gueltig("SÜDKREUZ")).is_false()
	assert_bool(_gueltig("südkreuz")).is_false()


# AC-3: gültig sind ein Name mit Sonderzeichen und einer mit genau name_max Zeichen.
func test_name_gueltig_nimmt_gueltige_namen_an() -> void:
	assert_bool(_gueltig("Müller & Söhne")).is_true()
	assert_bool(_gueltig("a".repeat(NAME_MAX))).is_true()


# AC-3: Bei name_max 16 ist ein Name mit 17 Zeichen ungültig, mit 16 gültig.
func test_name_gueltig_beachtet_name_max() -> void:
	assert_bool(_gueltig("a".repeat(17), ["Südkreuz"], 16)).is_false()
	assert_bool(_gueltig("a".repeat(16), ["Südkreuz"], 16)).is_true()


# AC-3 (AC-22 erster Teil): Der typografische Apostroph gleicht dem geraden, auch in Großbuchstaben.
func test_name_gueltig_faltet_den_apostroph_beim_ki_vergleich() -> void:
	var ki: Array[String] = ["Nordlicht's"]
	assert_bool(_gueltig("Nordlicht" + APOSTROPH_TYP + "s", ki)).is_false()
	assert_bool(_gueltig("NORDLICHT" + APOSTROPH_TYP + "S", ki)).is_false()
	assert_bool(_gueltig("Nordlicht", ki)).is_true()


# AC-3: ß und ss sind für den Vergleich gleich (name_vergleich).
func test_vergleichsform_gleicht_ss_und_scharfes_s() -> void:
	assert_str(UnicodeNamen.vergleichsform("Straße", _t)).is_equal(UnicodeNamen.vergleichsform("STRASSE", _t))


# AC-3: Ohne KI-Namen entfällt nur die Gleichheitsprüfung.
func test_name_gueltig_ohne_ki_namen_prueft_nur_zeichen_und_laenge() -> void:
	var leer: Array[String] = []
	assert_bool(_gueltig("Südkreuz", leer)).is_true()
	assert_bool(_gueltig("---", leer)).is_false()
	assert_bool(_gueltig("", leer)).is_false()


# AC-3: Die Prüfung ändert den Eingabetext nicht (die Vergleichsform landet nie im Ergebnis).
func test_name_gueltig_aendert_den_namen_nicht() -> void:
	var name_: String = "Nordlicht" + APOSTROPH_TYP + "s"
	var kopie: String = name_
	_gueltig(name_)
	assert_str(name_).is_equal(kopie)
	assert_bool(name_.contains(APOSTROPH_TYP)).is_true()


# AC-4: genau ein Grund in der Reihenfolge leer, ohne Buchstabe oder Ziffer, gleich KI-Name; gültig ohne Grund.
func test_hinweis_grund_folgt_der_reihenfolge_von_regel_4() -> void:
	var ki: PackedStringArray = _ki(["Südkreuz"])
	assert_str(String(Namensregeln.hinweis_grund("", NAME_MAX, ki, _t))).is_equal("leer")
	assert_str(String(Namensregeln.hinweis_grund("---", NAME_MAX, ki, _t))).is_equal("ohne_buchstabe_oder_ziffer")
	assert_str(String(Namensregeln.hinweis_grund("südkreuz", NAME_MAX, ki, _t))).is_equal("gleich_ki_name")
	assert_str(String(Namensregeln.hinweis_grund("Nordlicht", NAME_MAX, ki, _t))).is_equal("")


# Datenanschluss (ADR-0011 §5): KI-Namen außerhalb NFC erkennt die Prüfung.
func test_ki_namen_in_nfc_erkennt_zerlegte_namen() -> void:
	var gut: Array[String] = ["Südkreuz"]
	var schlecht: Array[String] = ["Südkreuz"]
	assert_bool(Namensregeln.ki_namen_in_nfc(gut, _t)).is_true()
	assert_bool(Namensregeln.ki_namen_in_nfc(schlecht, _t)).is_false()


# AC-4: Treffen mehrere Gründe zu, gilt der erste der Reihenfolge: ohne Buchstabe vor gleich KI-Name.
func test_hinweis_grund_nimmt_bei_mehreren_gruenden_den_ersten() -> void:
	var ki: PackedStringArray = _ki(["---"])
	assert_str(String(Namensregeln.hinweis_grund("---", NAME_MAX, ki, _t))).is_equal("ohne_buchstabe_oder_ziffer")


# AC-4: Ein zu langer Name, der zugleich einem KI-Namen gleicht, meldet den KI-Namen vor `zu_lang`.
func test_hinweis_grund_meldet_ki_name_vor_zu_lang() -> void:
	var lang: String = "a".repeat(NAME_MAX + 1)
	var ki: PackedStringArray = _ki([lang])
	assert_str(String(Namensregeln.hinweis_grund(lang, NAME_MAX, ki, _t))).is_equal("gleich_ki_name")


# AC-4: Ein zu langer Name ohne weiteren Grund meldet `zu_lang`, und er ist ungültig.
func test_hinweis_grund_meldet_zu_lang() -> void:
	var lang: String = "a".repeat(NAME_MAX + 1)
	assert_str(String(Namensregeln.hinweis_grund(lang, NAME_MAX, _ki(["Südkreuz"]), _t))).is_equal("zu_lang")
	assert_bool(_gueltig(lang)).is_false()
