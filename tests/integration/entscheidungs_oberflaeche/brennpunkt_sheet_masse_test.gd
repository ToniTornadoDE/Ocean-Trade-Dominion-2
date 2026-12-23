## EO Story 023 (Nachzug Beleg): Das Brennpunkt-Sheet eines Hafens trägt in der echten [Oberflaeche] seine Maße
## (`n_felder`, `zeile_h`, Knopfzeile, `liste_min` 60 für „Hafen ansehen“), damit `daumen_oben` der GDD-Formel folgt
## (Formel `daumen_oben`, Example Brennpunkt-Sheet eines Hafens: Referenz 304 dp Daumenbereich).
extends GdUnitTestSuite

const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
const EO_REF_BILD: Vector2i = Vector2i(390, 844)
const HAFEN_R: int = 7
const SCHWERE: int = 1000
## GDD-Beispiel: 3 · 60 + 64 + 60 = 304 dp Daumenbereich; bei safe_u 34 (Referenz 810) ergibt das 506 dp.
const DAUMEN_H_REF: float = 304.0
const SAFE_U_REF: float = 34.0
const DAUMEN_OBEN_REF: float = 506.0

var _o: Oberflaeche


func before_test() -> void:
	var ls := EoFakeLs.new()
	var bild: SubViewport = auto_free(SubViewport.new())
	bild.size = EO_REF_BILD
	add_child(bild)
	_o = load(SZENE).instantiate() as Oberflaeche
	bild.add_child(_o)
	_o.set_process(false)
	var masse: OberflaecheMasse = OberflaecheMasse.aus_text(FileAccess.get_file_as_string(HostOberflaeche.PFAD_MASSE))
	_o.einrichten(ls, EoFakeKernJournal.new(), EoFakePrognose.new(), auto_free(EoFakeKarte.new()),
			func(s: StringName) -> String: return String(s), EoFakeLs.brennpunkte_lesen, masse)
	_o.zeit_quelle_setzen(func() -> int: return 0)
	var schiffs_roh: String = FileAccess.get_file_as_string(HostOberflaeche.PFAD_SCHIFFS_PANEL)
	_o.karte_zweig_werte_setzen(ErgebniskarteWerte.aus_text(FileAccess.get_file_as_string(HostOberflaeche.PFAD_ERGEBNISKARTE)),
			LinienPanel.Texte.aus_text(FileAccess.get_file_as_string(HostOberflaeche.PFAD_LINIEN_PANEL)),
			SchiffsPanel.Texte.aus_text(schiffs_roh),
			HafenPanel.Texte.aus_text(FileAccess.get_file_as_string(HostOberflaeche.PFAD_HAFEN_PANEL)),
			InfokarteFremdeLinie.Texte.aus_text(schiffs_roh),
			PrognoseZeile.Werte.aus_text(FileAccess.get_file_as_string(HostOberflaeche.PFAD_PROGNOSE_ZEILE)))
	_o.karte_zweig_quellen_setzen(_liste, Callable(), Callable(), Callable(), Callable())
	_o.brennpunkt_quellen_setzen(func(_bp: Brennpunkt) -> Array[Kommando]: return _kandidaten(), 3)


# Schrift, deren Zeichen um [param dp] enger stehen: Die Messung der GDD-Beispiele gilt für eine schmalere Schrift als die
# vorläufige der Engine (UX `brennpunkt.md`, BP-OQ-4).
func _schrift_enger(dp: int) -> void:
	var schmal := FontVariation.new()
	schmal.base_font = ThemeDB.fallback_font
	schmal.spacing_glyph = -dp
	var thema := Theme.new()
	thema.default_font = schmal
	_o.theme = thema


func _liste(_s: Snapshot) -> BrennpunktListe:
	var l := BrennpunktListe.new()
	l.eintraege.assign([Brennpunkt.neu(Brennpunkt.Art.ENGPASS, HAFEN_R, 0, SCHWERE, [] as Array[StringName])])
	l.gesamt = 1
	return l


func _kandidaten() -> Array[Kommando]:
	var r: Array[Kommando] = []
	for i: int in 3:
		var k := Kommando.new()
		k.art = EngpassApi.ART_GRUNDSATZ_SETZEN
		k.nutzdaten = {EngpassApi.NUTZ_WAHL: &"kurz_laden"}
		r.append(k)
	return r


func test_brennpunkt_sheet_eines_hafens_traegt_felder_knopfzeile_und_liste_min() -> void:
	# Act
	_o.brennpunkt_sheet_oeffnen(HAFEN_R)
	# Assert
	var s: Sheet = _o.stapel().oben()
	assert_int(s.n_felder).is_equal(3)
	assert_bool(s.mit_knopfzeile).is_true()
	assert_float(s.liste_min()).is_equal(60.0)


func test_k10_felder_werden_80_hoch_wenn_die_laengste_prognose_zeile_nicht_passt() -> void:
	# Arrange: Die Schrift der Engine braucht für die längste Zeile 318 dp, Platz sind 293 dp.
	# Act
	_o.brennpunkt_sheet_oeffnen(HAFEN_R)
	# Assert
	assert_float(_o.stapel().oben().zeile_h).is_equal(80.0)
	assert_float(_o.stapel().oben().liste_min()).is_equal(60.0)


func test_daumen_oben_folgt_dem_gdd_beispiel_der_referenz() -> void:
	_schrift_enger(1)
	_o.brennpunkt_sheet_oeffnen(HAFEN_R)
	var m: OberflaecheMasse = OberflaecheMasse.aus_text(FileAccess.get_file_as_string(HostOberflaeche.PFAD_MASSE))
	var s: Sheet = _o.stapel().oben()
	assert_float(s.bedien_h(m) + s.liste_min()).is_equal(DAUMEN_H_REF)
	assert_float(s.daumen_oben(m, {"b": 390.0, "h": 844.0, "safe_o": 0.0, "safe_u": SAFE_U_REF})).is_equal(DAUMEN_OBEN_REF)


func test_grundsatz_feldname_kommt_aus_den_werten_des_grundsaetze_blatts() -> void:
	# Arrange: Werte des Grundsätze-Blatts wie im Host (`kontor_werte_setzen`).
	var darstellung: DarstellungSheet.Werte = DarstellungSheet.Werte.aus_text(
			FileAccess.get_file_as_string(HostOberflaeche.PFAD_DARSTELLUNG))
	var gw: GrundsaetzeBlatt.Werte = GrundsaetzeBlatt.Werte.aus_text(
			FileAccess.get_file_as_string(HostOberflaeche.PFAD_GRUNDSAETZE))
	_o.kontor_werte_setzen(Abrechnungsbogen.Werte.aus_text(FileAccess.get_file_as_string(HostOberflaeche.PFAD_BOGEN)),
			gw, KreditSheet.Werte.aus_text(FileAccess.get_file_as_string(HostOberflaeche.PFAD_KREDIT)),
			KreditSheet.Gruende.aus_text(FileAccess.get_file_as_string(HostOberflaeche.PFAD_GRUENDE)), darstellung,
			darstellung.feld_h)

	# Act
	_o.brennpunkt_sheet_oeffnen(HAFEN_R)

	# Assert: Name der Wahl `kurz_laden` aus `grundsaetze_blatt.json`.
	assert_str(_o.brennpunkt_sheet().feld_name(0)).is_equal(gw.namen["kurz_laden"])
