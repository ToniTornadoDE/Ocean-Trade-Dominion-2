## Oberkante der Kartenfläche `kf_oben` in der echten Oberfläche (GDD Formeln `sheet_oben`, `bogen_oben`; Karte Regel 14,
## Hinweisband W3): Safe Area plus Rand der Karte, mit stehendem Hinweisband 20 dp mehr.
extends GdUnitTestSuite

const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
const PFAD_BAND: String = "res://assets/data/darstellung/hinweisband.json"
const PFAD_KARTE: String = "res://assets/data/darstellung/karte.json"
## Mindesthöhe der sichtbaren Karte über jedem Sheet in dp (`karte_rest`).
const KARTE_REST: float = 200.0
const SAFE_O: float = 47.0
const H: float = 844.0


## Lesesicht des Spielstands, deren Band sich an- und ausschalten lässt.
class BandSicht extends SpielstandLesesicht:
	var mit_band: bool = false

	func _status() -> SpeicherStatus.Wert:
		return SpeicherStatus.Wert.GESICHERT

	func band() -> StringName:
		return SpielstandLesesicht.BAND_NICHT_GESICHERT if mit_band else SpielstandLesesicht.BAND_KEINS


var _sicht: BandSicht
var _karte: EoFakeKarte
var _o: Oberflaeche


func before_test() -> void:
	var umgebung := SpeicherUmgebung.new(FakeAdapter.new(), AuftragsZaehler.new())
	umgebung.pruefen()
	_sicht = BandSicht.new(umgebung, null, KernStatus.new())
	_karte = auto_free(EoFakeKarte.new())
	var bild: SubViewport = auto_free(SubViewport.new())
	bild.size = Vector2i(390, int(H))
	add_child(bild)
	_o = load(SZENE).instantiate() as Oberflaeche
	bild.add_child(_o)
	_o.set_process(false)
	var text: Callable = func(k: StringName) -> String: return String(k)
	_o.einrichten(EoFakeLs.new(), EoFakeKern.new(), EoFakePrognose.new(), _karte, text, EoFakeLs.brennpunkte_lesen,
			OberflaecheMasse.aus_text(FileAccess.get_file_as_string(HostOberflaeche.PFAD_MASSE)), _sicht,
			HinweisbandWerte.aus_text(FileAccess.get_file_as_string(PFAD_BAND)))
	var karte: KarteWerte = KarteWerte.aus_text(FileAccess.get_file_as_string(PFAD_KARTE))
	_o.kartenrand_setzen(karte.rand_oben, karte.rand_oben_band)
	_o.plattform_verbinden(FestePlattform.new(PlattformLage.new({&"safe_o": SAFE_O})), text)


# Ein Sheet mit sehr hohem Kopf reicht genau bis `kf_oben + karte_rest`.
func _oberkante_hoch() -> float:
	var hoch := Sheet.new(Oberflaeche.HAFEN)
	hoch.kopf_lesezeilen = PackedFloat64Array([H])
	_o.schliessen()
	_o.ebene_ersetzen(hoch)
	return _karte.rufe.filter(func(r: Array) -> bool: return r[0] == &"sheet_oberkante").back()[1]


func test_kf_oben_ohne_band_ist_safe_area_plus_kartenrand() -> void:
	assert_float(_oberkante_hoch()).is_equal_approx(SAFE_O + 24.0 + KARTE_REST, 0.5)


func test_kf_oben_mit_band_liegt_20_dp_tiefer_und_folgt_dem_band() -> void:
	# Act
	_sicht.mit_band = true
	_o._process(0.0)

	# Assert
	assert_float(_oberkante_hoch()).is_equal_approx(SAFE_O + 44.0 + KARTE_REST, 0.5)
	_sicht.mit_band = false
	_o._process(0.0)
	assert_float(_oberkante_hoch()).is_equal_approx(SAFE_O + 24.0 + KARTE_REST, 0.5)
