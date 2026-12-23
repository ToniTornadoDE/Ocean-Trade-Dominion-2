## EO Story 033, eingehängt: Zeitzeile in der echten Szene `oberflaeche.tscn` (Regel 26, AC-49, HB-15 und HB-17): Lage,
## Wechsel mit dem Hinweisband, Lauf, Kern ohne Welt und Tipp durch die Zeile auf die Karte.
extends GdUnitTestSuite

const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
## Kopie von `assets/data/darstellung/hinweisband.json` als Fixture (kein Datei-I/O im Test).
const HINWEISBAND: String = """{"baender": {"probe_im_browser": "Probe im Browser", "nicht_gesichert": "Nicht gesichert",
"speicher_voll": "Speicher voll · Exportieren", "speichern_nicht_moeglich": "Speichern nicht möglich"},
"grund": "#184C58", "kante": "#648084", "kante_px": 1, "druck_grund": "#0C3440", "druck_kante": "#ECE4D4",
"druck_kante_px": 2, "schrift": "#ECE4D4", "schrift_groesse": 13, "pfeil": "›", "pille_hoehe": 32,
"treffer_hoehe": 44, "rand": 16, "radius": 16, "oben": 47, "hintergrund": "#0C3440"}"""
const WERTE: String = '{"grund": "#082C38", "kante": "#184C58", "kante_px": 1, "uhr_farbe": "#ECE4D4", ' \
		+ '"ereignis_farbe": "#C8C0B0", "schrift_groesse": 13, "halbfett": 0.5, "rand": 16, "luecke": 12, "hoehe": 24}'
const BILD: Dictionary = {"b": 390.0, "h": 844.0, "safe_o": 47.0, "safe_u": 34.0}
const MELDUNGEN: String = "res://assets/data/darstellung/spielstand_meldungen.json"
const KF_OBEN: float = 71.0
const JETZT: int = 5 * 86400 + 22 * 3600 + 14 * 60


## Lesesicht des Spielstands, deren Band und Sperre der Test stellt.
class BandSicht extends SpielstandLesesicht:
	var stehend: StringName = SpielstandLesesicht.BAND_KEINS
	var gesperrt: StringName = SpielstandLesesicht.SPERRE_KEINE

	func sperre() -> StringName:
		return gesperrt

	func band() -> StringName:
		return stehend


## Lesesicht des Kerns mit einstellbarem Zustand und fester Spielzeit.
class ZeitLs extends EoFakeLs:
	var zustand: StringName = KernZustand.LIVE

	func snapshot() -> Snapshot:
		var s: Snapshot = super()
		s.spielzeit_s = JETZT
		return s

	func kern_status() -> KernStatus:
		var s: KernStatus = KernStatus.new()
		s.zustand = zustand
		return s


var _ls: ZeitLs
var _sicht: BandSicht
var _o: Oberflaeche


func before_test() -> void:
	var umgebung: SpeicherUmgebung = SpeicherUmgebung.new(FakeAdapter.new(), AuftragsZaehler.new())
	umgebung.pruefen()
	_sicht = BandSicht.new(umgebung, null, KernStatus.new())
	_ls = ZeitLs.new()
	var bild: SubViewport = auto_free(SubViewport.new())
	bild.size = Vector2i(int(BILD["b"]), int(BILD["h"]))
	add_child(bild)
	_o = load(SZENE).instantiate() as Oberflaeche
	bild.add_child(_o)
	_o.set_process(false)
	_o.einrichten(_ls, EoFakeKern.new(), EoFakePrognose.new(), auto_free(EoFakeKarte.new()),
			EoFakeLs.schluessel_als_text, EoFakeLs.brennpunkte_lesen, null, _sicht, HinweisbandWerte.aus_text(HINWEISBAND),
			SpielstandMeldungenWerte.aus_text(FileAccess.get_file_as_string(MELDUNGEN)))
	_o.zeitzeile_setzen(EoZeitzeile.Werte.aus_text(WERTE), _quellen())
	_o.bild_setzen(BILD, KF_OBEN)


func _quellen() -> ZeitzeileText.Quellen:
	var q: ZeitzeileText.Quellen = ZeitzeileText.Quellen.new()
	q.schiffe = func(_s: Snapshot) -> Array[SchiffeLesesicht.SchiffSicht]:
		var leer: Array[SchiffeLesesicht.SchiffSicht] = []
		return leer
	q.zeiten = ZeitrafferBildWerte.new()
	q.zeiten.wochentage = PackedStringArray(["Mo", "Di", "Mi", "Do", "Fr", "Sa", "So"])
	q.zeiten.texte = {ZeitrafferBildWerte.TEXT_ZEIT: "{tag} {hh}:{mm}"}
	return q


func test_ohne_band_steht_die_zeile_bis_zur_kartenflaeche() -> void:
	_o._process(0.0)

	assert_bool(_o.zeitzeile().visible).is_true()
	assert_str(_o.zeitzeile().uhr_text()).is_equal("Di 22:14")
	assert_that(_o.zeitzeile().get_global_rect()).is_equal(Rect2(0.0, 0.0, 390.0, KF_OBEN))


func test_band_verdraengt_die_zeile_und_gibt_sie_wieder_frei() -> void:
	_sicht.stehend = SpielstandLesesicht.BAND_NICHT_GESICHERT
	_o._process(0.0)
	assert_bool(_o.zeitzeile().visible).is_false()

	_sicht.stehend = SpielstandLesesicht.BAND_KEINS
	_o._process(0.0)

	assert_bool(_o.zeitzeile().visible).is_true()


func test_im_lauf_und_ohne_welt_steht_die_zeile_nicht() -> void:
	_o.lauf_beginnt()
	_o._process(0.0)
	assert_bool(_o.zeitzeile().visible).is_false()
	_o.ende_der_rueckkehr()
	_o._process(0.0)
	assert_bool(_o.zeitzeile().visible).is_true()

	_ls.zustand = KernZustand.LADEN
	_o._process(0.0)

	assert_bool(_o.zeitzeile().visible).is_false()


# HB-17: „Woanders geöffnet“ und „Sichern hängt“ liegen über der Karte; ohne die Sperre steht die Zeile sofort wieder.
func test_unter_der_sperre_des_spielstands_steht_die_zeile_nicht() -> void:
	for grund: StringName in [SpielstandLesesicht.SPERRE_WOANDERS_GEOEFFNET, SpielstandLesesicht.SPERRE_SICHERN_HAENGT]:
		# Arrange
		_sicht.gesperrt = SpielstandLesesicht.SPERRE_KEINE
		_o._process(0.0)
		assert_bool(_o.zeitzeile().visible).is_true()

		# Act
		_sicht.gesperrt = grund
		_o._process(0.0)

		# Assert
		assert_bool(_o.zeitzeile().visible).override_failure_message(String(grund)).is_false()

		_sicht.gesperrt = SpielstandLesesicht.SPERRE_KEINE
		_o._process(0.0)
		assert_bool(_o.zeitzeile().visible).is_true()


func test_zeile_liegt_unter_den_sheets_und_bleibt_bei_offenem_sheet() -> void:
	_o._process(0.0)
	_o.leiste().kontor_getippt.emit()
	_o._process(0.0)

	assert_bool(_o.zeitzeile().visible).is_true()
	assert_int(_o.zeitzeile().get_index()).is_less(_o.get_node("Sheet").get_index())
