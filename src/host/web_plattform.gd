## Adapter des [PlattformPort] im Web-Build (ADR-0009 §2, §9; web-plattform/003).
##
## Deckt die Texteingabe über ein echtes HTML-Feld, die Tastaturhöhe aus `visualViewport`, den Schriftfaktor
## (web-plattform/004, ADR-0009 §11), die Systemgeste Zurück (web-plattform/006, ADR-0009 §5) und die Safe Area
## (web-plattform/005, ADR-0009 §4), das Querformat (web-plattform/009, §12) und den Systemwert der reduzierten Bewegung
## (web-plattform/007, §7) sowie den Geräte-Speicher (web-plattform/008, §8) und die Tippflächen (web-plattform/010, §13) ab. Die übrigen Felder der
## Lage und die übrigen Methoden liefern die neutralen Werte der [DesktopPlattform]. Alle Browser-Zugriffe gehen über
## eine [PlattformBruecke]. Die Regeln für das Ende der Eingabe (ein Ende je Feld, nichts beim Entfernen durch die
## Oberfläche) gelten hier und nicht im Skript, damit sie ohne Browser prüfbar sind. Kein `Node`.
class_name WebPlattform
extends PlattformPort

## Feldart des mehrzeiligen Felds „Import als Text“; jede andere Art ist ein einzeiliges `<input>`.
const ART_IMPORT_TEXT: StringName = &"import_text"
## Grund: Enter bzw. Return im einzeiligen Feld.
const GRUND_BESTAETIGT: StringName = &"bestaetigt"
## Grund: Das Feld hat den Fokus verloren.
const GRUND_VERLASSEN: StringName = &"verlassen"
## Meldung des Skripts: Feldtext geändert.
const MELDUNG_TEXT: StringName = &"text"
## Meldung des Skripts: Eingabe beendet.
const MELDUNG_BEENDET: StringName = &"beendet"
## Meldung des Skripts: Feld hat den Fokus bekommen.
const MELDUNG_FOKUS: StringName = &"fokus"
## Meldung des Skripts: Tastaturhöhe in CSS-Pixeln.
const MELDUNG_TASTATUR: StringName = &"tastatur"
## Meldung des Skripts: gemessene Größe von `-apple-system-body`. Wert: `{"px": Zahl, "unterstuetzt": bool}`.
const MELDUNG_SCHRIFT: StringName = &"schrift"
## Meldung des Skripts: Zurück-Geste über den Verlaufs-Wächter (`popstate`, ADR-0009 §5). Ohne Feldbezug.
const MELDUNG_ZURUECK: StringName = &"zurueck"
## Meldung des Skripts: Safe Area in CSS-Pixeln. Wert: `{"o": Zahl, "r": Zahl, "u": Zahl, "l": Zahl}` (ADR-0009 §4).
const MELDUNG_SAFE: StringName = &"safe"
## Meldung des Skripts: `prefers-reduced-motion: reduce` als bool (ADR-0009 §7).
const MELDUNG_BEWEGUNG: StringName = &"bewegung"
## Meldung des Skripts: Bildpixel je CSS-Pixel als Zahl (ADR-0009 §2), sobald das Canvas zu ihm passt.
const MELDUNG_BILDFAKTOR: StringName = &"bildfaktor"
## Meldung des Skripts: Finger auf der Tippfläche (bool); `feld` ist die Kennung (ADR-0009 §13).
const MELDUNG_TIPP_DRUCK: StringName = &"tipp_druck"
## Meldung des Skripts: Ergebnis eines Tipps, `{"e": Ergebnis, "d": Base64 der Datei}`; `feld` ist die Kennung.
const MELDUNG_TIPP_ERGEBNIS: StringName = &"tipp_ergebnis"
## Einziger Schlüssel des Geräte-Speichers in `localStorage` (ADR-0009 §8; Ausnahme im Control-Manifest).
const GERAET_SCHLUESSEL: String = "otd.geraet.v1"
## Schalter: `true`, sobald der Gerätelauf P8 den Messweg bestätigt und ein Nachtrag zu ADR-0009 §11 die Systemschrift auf
## iOS freigegeben hat. Solange `false`, ist `schrift_system_lesbar` überall falsch und `schrift_faktor_pm` 1000.
const SCHRIFT_P8_BESTAETIGT: bool = false
## iOS-Grundgröße „Body“ in CSS-Pixeln (ADR-0009 §11).
const SCHRIFT_BASIS_PX: float = 17.0

## Größte Datei in Byte, die „Datei wählen“ liest ([member HostWerte.datei_max_bytes]); 0 heißt: unbekannt, dann legt
## [method tippflaeche_setzen] keine solche Fläche an.
var datei_max_bytes: int = 0

var _bruecke: PlattformBruecke
var _breite_quelle: Callable
var _lage: PlattformLage = PlattformLage.new()
var _bildfaktor: float = 1.0
# Letzte Rohwerte des Skripts in CSS-Pixeln; [method groesse_melden] rechnet sie mit der neuen Breite noch einmal um.
var _safe_roh: Variant = null
var _tastatur_roh: Variant = null
var _offen: bool = false
var _feld: int = 0
var _beendet: bool = false
var _ios_quelle: Callable
var _p8_bestaetigt: bool
# Rechteck je liegender Tippfläche in Godot-Einheiten.
var _tippflaechen: Dictionary[int, Rect2] = {}


## [param bruecke] ist die Naht zum Skript; [param breite_quelle] liefert die sichtbare Breite des Bildes in
## Godot-Einheiten (`func() -> float`, ADR-0005 §1). [param ios_quelle] (`func() -> bool`) sagt, ob das Gerät iOS ist;
## ohne Angabe gilt [method HostIos.erkennen] (einstieg/008). [param p8_bestaetigt] ersetzt in Tests den Schalter
## [constant SCHRIFT_P8_BESTAETIGT].
func _init(bruecke: PlattformBruecke, breite_quelle: Callable, ios_quelle: Callable = Callable(),
		p8_bestaetigt: bool = SCHRIFT_P8_BESTAETIGT) -> void:
	_bruecke = bruecke
	_breite_quelle = breite_quelle
	_ios_quelle = ios_quelle if ios_quelle.is_valid() else HostIos.erkennen
	_p8_bestaetigt = p8_bestaetigt
	_bruecke.rueckruf_anmelden(_schwacher_rueckruf(weakref(self)))


## Schriftfaktor in Promille aus der gemessenen Größe [param groesse_px] in CSS-Pixeln:
## `clamp(round(groesse_px / 17 × 1000), 1000, 2000)`. Nicht endliche oder nicht positive Werte ergeben 1000.
static func schrift_faktor_aus_px(groesse_px: float) -> int:
	if not is_finite(groesse_px) or groesse_px <= 0.0:
		return PlattformLage.SCHRIFT_FAKTOR_MIN_PM
	var roh: float = clampf(groesse_px / SCHRIFT_BASIS_PX * 1000.0, float(PlattformLage.SCHRIFT_FAKTOR_MIN_PM),
			float(PlattformLage.SCHRIFT_FAKTOR_MAX_PM))
	return roundi(roh)


## Rechnet [param css] in Godot-Einheiten um: `css × sichtbare_breite_godot / fenster_breite_css`. Negative Werte, NaN
## und eine Breite ohne positiven endlichen Wert ergeben 0.
static func godot_aus_css(css: float, sichtbare_breite_godot: float, fenster_breite_css: float) -> float:
	if not _umrechenbar(sichtbare_breite_godot, fenster_breite_css) or not is_finite(css):
		return 0.0
	return maxf(0.0, css * sichtbare_breite_godot / fenster_breite_css)


## Rechnet [param rechteck] von Godot-Einheiten in CSS-Pixel um (Umkehrung von [method godot_aus_css]). Ist die
## Umrechnung nicht möglich, bleibt das Rechteck unverändert.
static func rechteck_in_css(rechteck: Rect2, sichtbare_breite_godot: float, fenster_breite_css: float) -> Rect2:
	if not _umrechenbar(sichtbare_breite_godot, fenster_breite_css):
		return rechteck
	var faktor: float = fenster_breite_css / sichtbare_breite_godot
	return Rect2(rechteck.position * faktor, rechteck.size * faktor)


## Die aktuelle Lage; nur Safe Area, `querformat`, `reduzierte_bewegung_system`, `tastatur_hoehe`, `schrift_faktor_pm` und `schrift_system_lesbar` weichen von den
## neutralen Werten ab, die beiden Schriftfelder nur bei bestätigtem P8 auf iOS.
func lage() -> PlattformLage:
	return _lage


## Bildpixel je CSS-Pixel aus der letzten gültigen Meldung des Skripts; 1 davor.
func bildfaktor() -> float:
	return _bildfaktor


## Liest den Geräte-Speicher (ADR-0009 §8, web-plattform/008): den Text unter [constant GERAET_SCHLUESSEL] oder `""`,
## wenn er fehlt oder der Speicher wirft. Jeder andere Schlüssel liefert `""` mit Warnung, ohne den Speicher zu lesen.
func geraet_lesen(schluessel: String) -> String:
	if not _geraet_schluessel_gilt(schluessel):
		return ""
	return _bruecke.geraet_lesen_roh(schluessel)


## Schreibt [param wert] unverändert in den Geräte-Speicher; `false`, wenn `setItem` wirft (Speicher voll, privater
## Modus, gesperrt). Der Adapter prüft das JSON nicht; Vorgaben und Gültigkeit liegen bei der Oberfläche. Jeder andere
## Schlüssel als [constant GERAET_SCHLUESSEL] liefert `false` mit Warnung, ohne zu schreiben (Ausnahme im
## Control-Manifest gilt nur für diesen Schlüssel).
func geraet_schreiben(schluessel: String, wert: String) -> bool:
	if not _geraet_schluessel_gilt(schluessel):
		return false
	return _bruecke.geraet_schreiben_roh(schluessel, wert)


## Legt das Feld an (siehe [method PlattformBruecke.feld_oeffnen]). Ein offenes Feld wird ersetzt und meldet kein Ende.
## Ist eine der beiden Breiten unbekannt (0), warnt der Adapter und öffnet kein Feld; ein offenes Feld bleibt dann bestehen.
func texteingabe_oeffnen(art: StringName, vorgabe: String, rechteck: Rect2) -> void:
	var sichtbar: float = _sichtbare_breite()
	var canvas: float = _bruecke.fenster_breite_css()
	if not _umrechenbar(sichtbar, canvas):
		push_warning("WebPlattform: Breite nicht bekannt (Godot %s, CSS %s), das Feld wird nicht geöffnet" % [sichtbar, canvas])
		return
	_feld += 1
	_offen = true
	_beendet = false
	_bruecke.feld_oeffnen(_feld, art, vorgabe, rechteck_in_css(rechteck, sichtbar, canvas))


## Schreibt [param text] ins offene Feld; ohne offenes Feld ohne Wirkung. Löst kein [signal texteingabe_geaendert] aus.
func texteingabe_setzen(text: String) -> void:
	if _offen:
		_bruecke.feld_setzen(text)


## Entfernt das Feld; ohne offenes Feld ohne Wirkung. Sendet kein [signal texteingabe_beendet], auch wenn der Browser
## beim Entfernen `blur` auslöst: Das Feld gilt vor dem Aufruf der Brücke als geschlossen.
func texteingabe_schliessen() -> void:
	if not _offen:
		return
	_offen = false
	_bruecke.feld_schliessen()


## Übernimmt die sichtbare Größe des Bildes [param groesse] (Godot-Einheiten, aus `get_visible_rect().size`) als
## `querformat` in die Lage (ADR-0009 §12; web-plattform/009). Sendet [signal lage_geaendert] genau dann, wenn sich
## `querformat` ändert. Der Host ruft das beim Start und bei jedem `size_changed` des Viewports. Liegende Tippflächen
## rücken an die Stelle, die ihr Rechteck in der neuen Breite hat; Safe Area und Tastaturhöhe werden neu umgerechnet und
## melden sich, wenn sie sich dadurch ändern.
func groesse_melden(groesse: Vector2) -> void:
	for kennung: int in _tippflaechen:
		tippflaeche_bewegen(kennung, _tippflaechen[kennung])
	_safe_melden(_safe_roh)
	_tastatur_melden(_tastatur_roh)
	var quer: bool = PlattformLage.ist_querformat(groesse)
	if quer == _lage.querformat:
		return
	_lage = _lage.mit({&"querformat": quer})
	lage_geaendert.emit(_lage)


## Ohne Wirkung; die Ansage über den Host folgt mit ADR-0009 §10.
func live_ansage(_text: String) -> void:
	pass


## Siehe [method PlattformPort.tippflaeche_setzen]. Falsch mit Warnung bei unbekannter Art, unbekannter Breite oder ohne
## [member datei_max_bytes] für „Datei wählen“; falsch auch, wenn das Skript die Fläche nicht anlegt.
func tippflaeche_setzen(kennung: int, art: StringName, rechteck: Rect2, name: String, inhalt: PackedByteArray) -> bool:
	tippflaeche_entfernen(kennung)
	var sichtbar: float = _sichtbare_breite()
	var canvas: float = _bruecke.fenster_breite_css()
	if not art in [TIPP_DATEI_SICHERN, TIPP_TEXT_KOPIEREN, TIPP_DATEI_WAEHLEN] or not _umrechenbar(sichtbar, canvas) \
			or (art == TIPP_DATEI_WAEHLEN and datei_max_bytes <= 0):
		push_warning("WebPlattform: keine Tippfläche %s (Breite Godot %s, CSS %s, Grenze %d)" % [art, sichtbar, canvas,
				datei_max_bytes])
		return false
	if not _bruecke.tippflaeche_setzen(kennung, art, rechteck_in_css(rechteck, sichtbar, canvas), name, inhalt,
			datei_max_bytes):
		return false
	_tippflaechen[kennung] = rechteck
	return true


## Rückt die Fläche; rechnet immer mit der jetzigen Breite des Canvas um.
func tippflaeche_bewegen(kennung: int, rechteck: Rect2) -> void:
	if not _tippflaechen.has(kennung):
		return
	_tippflaechen[kennung] = rechteck
	_bruecke.tippflaeche_bewegen(kennung, rechteck_in_css(rechteck, _sichtbare_breite(), _bruecke.fenster_breite_css()))


## Entfernt die Fläche. Das Ergebnis eines schon begonnenen Tipps kommt noch.
func tippflaeche_entfernen(kennung: int) -> void:
	if _tippflaechen.erase(kennung):
		_bruecke.tippflaeche_entfernen(kennung)


# Rückruf, der den Adapter nur schwach hält: Brücke und Adapter bilden so keinen Referenzzyklus. Statisch, damit das
# Callable nichts außer dem WeakRef fängt.
static func _schwacher_rueckruf(ziel: WeakRef) -> Callable:
	return func(art: StringName, wert: Variant, feld: int) -> void:
		var p: Object = ziel.get_ref()
		if p != null:
			p._auf_meldung(art, wert, feld)


static func _geraet_schluessel_gilt(schluessel: String) -> bool:
	if schluessel == GERAET_SCHLUESSEL:
		return true
	push_warning("WebPlattform: Geräte-Speicher nur unter %s, nicht unter %s" % [GERAET_SCHLUESSEL, schluessel])
	return false


static func _umrechenbar(sichtbare_breite_godot: float, fenster_breite_css: float) -> bool:
	return is_finite(sichtbare_breite_godot) and is_finite(fenster_breite_css) \
			and sichtbare_breite_godot > 0.0 and fenster_breite_css > 0.0


func _sichtbare_breite() -> float:
	if not _breite_quelle.is_valid():
		return 0.0
	var breite: Variant = _breite_quelle.call()
	return float(breite) if breite is int or breite is float else 0.0


func _feld_gilt(feld: int) -> bool:
	return _offen and feld == _feld


# Rückruf der Brücke; Meldungen eines ersetzten oder geschlossenen Felds fallen weg.
func _auf_meldung(art: StringName, wert: Variant, feld: int) -> void:
	match art:
		MELDUNG_ZURUECK:
			zurueck_geste.emit()
		MELDUNG_BILDFAKTOR:
			_bildfaktor_melden(wert)
		MELDUNG_TASTATUR:
			_tastatur_roh = wert
			_tastatur_melden(wert)
		MELDUNG_SAFE:
			_safe_roh = wert
			_safe_melden(wert)
		MELDUNG_BEWEGUNG:
			if wert is bool and wert != _lage.reduzierte_bewegung_system:
				_lage = _lage.mit({&"reduzierte_bewegung_system": wert})
				lage_geaendert.emit(_lage)
		MELDUNG_SCHRIFT:
			_schrift_melden(wert)
		MELDUNG_TEXT:
			if _feld_gilt(feld) and wert is String:
				texteingabe_geaendert.emit(wert)
		MELDUNG_TIPP_DRUCK:
			if wert is bool and _tippflaechen.has(feld):
				tippflaeche_gedrueckt.emit(feld, wert)
		MELDUNG_TIPP_ERGEBNIS:
			_tipp_ergebnis_melden(feld, wert)
		MELDUNG_FOKUS:
			if _feld_gilt(feld):
				_beendet = false
		MELDUNG_BEENDET:
			if _feld_gilt(feld):
				_ende_melden(StringName(str(wert)))


# Je Fokus höchstens ein `verlassen`; `bestaetigt` kommt je Enter, danach ist das Feld „beendet“.
func _ende_melden(grund: StringName) -> void:
	if grund == GRUND_BESTAETIGT:
		_beendet = true
		texteingabe_beendet.emit(grund)
	elif grund == GRUND_VERLASSEN and not _beendet:
		_beendet = true
		texteingabe_beendet.emit(grund)


# Bildfaktor (ADR-0009 §2): Ein Wert, der keine positive endliche Zahl ist, ändert nichts.
func _bildfaktor_melden(wert: Variant) -> void:
	if not (wert is int or wert is float) or not is_finite(float(wert)) or float(wert) <= 0.0 \
			or is_equal_approx(float(wert), _bildfaktor):
		return
	_bildfaktor = float(wert)
	bildfaktor_geaendert.emit(_bildfaktor)


func _tastatur_melden(roh_css: Variant) -> void:
	if not (roh_css is int or roh_css is float):
		return
	var hoehe: float = godot_aus_css(float(roh_css), _sichtbare_breite(), _bruecke.fenster_breite_css())
	if is_equal_approx(hoehe, _lage.tastatur_hoehe):
		return
	_lage = _lage.mit({&"tastatur_hoehe": hoehe})
	lage_geaendert.emit(_lage)


# Safe Area (ADR-0009 §4): vier Werte in Godot-Einheiten; ein fehlender, negativer oder nicht endlicher Wert ergibt 0.
func _safe_melden(wert: Variant) -> void:
	if not wert is Dictionary:
		return
	var roh: Dictionary = wert
	var sichtbar: float = _sichtbare_breite()
	var canvas: float = _bruecke.fenster_breite_css()
	var neu: Dictionary = {}
	for paar: Array in [["o", &"safe_o"], ["r", &"safe_r"], ["u", &"safe_u"], ["l", &"safe_l"]]:
		var v: Variant = roh.get(paar[0], 0.0)
		neu[paar[1]] = godot_aus_css(float(v), sichtbar, canvas) if v is int or v is float else 0.0
	if is_equal_approx(neu[&"safe_o"], _lage.safe_o) and is_equal_approx(neu[&"safe_r"], _lage.safe_r) \
			and is_equal_approx(neu[&"safe_u"], _lage.safe_u) and is_equal_approx(neu[&"safe_l"], _lage.safe_l):
		return
	_lage = _lage.mit(neu)
	lage_geaendert.emit(_lage)


# Schriftfaktor (ADR-0009 §11): Ohne bestätigtes P8, außerhalb von iOS oder ohne `CSS.supports` bleibt die Lage neutral
# (1000 ‰, nicht lesbar), unabhängig vom Messwert.
func _schrift_melden(wert: Variant) -> void:
	var lesbar: bool = false
	var faktor: int = PlattformLage.SCHRIFT_FAKTOR_MIN_PM
	if _p8_bestaetigt and wert is Dictionary and _ios_quelle.is_valid() and bool(_ios_quelle.call()):
		var roh: Dictionary = wert
		var px: Variant = roh.get("px", 0.0)
		if roh.get("unterstuetzt", false) == true and (px is int or px is float):
			lesbar = true
			faktor = schrift_faktor_aus_px(float(px))
	if faktor == _lage.schrift_faktor_pm and lesbar == _lage.schrift_system_lesbar:
		return
	_lage = _lage.mit({&"schrift_faktor_pm": faktor, &"schrift_system_lesbar": lesbar})
	lage_geaendert.emit(_lage)


# Ergebnis eines Tipps (ADR-0009 §13); auch von einer inzwischen entfernten Fläche. Dass je Tipp nur eines kommt, sichert
# das Skript.
func _tipp_ergebnis_melden(kennung: int, wert: Variant) -> void:
	if not wert is Dictionary:
		return
	var ergebnis: StringName = StringName(str((wert as Dictionary).get("e", "")))
	if not ergebnis in [TIPP_OK, TIPP_ABGEBROCHEN, TIPP_GESCHEITERT, TIPP_ZU_GROSS]:
		return
	var text: String = str((wert as Dictionary).get("d", ""))
	tippflaeche_ergebnis.emit(kennung, ergebnis, Marshalls.base64_to_raw(text) if text != "" else PackedByteArray())
