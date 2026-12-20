## Adapter des [PlattformPort] im Web-Build (ADR-0009 §2, §9; web-plattform/003).
##
## Deckt die Texteingabe über ein echtes HTML-Feld und die Tastaturhöhe aus `visualViewport` ab. Die übrigen Felder der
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

var _bruecke: PlattformBruecke
var _breite_quelle: Callable
var _lage: PlattformLage = PlattformLage.new()
var _offen: bool = false
var _feld: int = 0
var _beendet: bool = false


## [param bruecke] ist die Naht zum Skript; [param breite_quelle] liefert die sichtbare Breite des Bildes in
## Godot-Einheiten (`func() -> float`, ADR-0005 §1).
func _init(bruecke: PlattformBruecke, breite_quelle: Callable) -> void:
	_bruecke = bruecke
	_breite_quelle = breite_quelle
	_bruecke.rueckruf_anmelden(_schwacher_rueckruf(weakref(self)))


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


## Die aktuelle Lage; nur `tastatur_hoehe` weicht von den neutralen Werten ab.
func lage() -> PlattformLage:
	return _lage


## Liefert `""`; der Geräte-Speicher folgt mit ADR-0009 §8.
func geraet_lesen(_schluessel: String) -> String:
	return ""


## Speichert nichts und liefert `false`; der Geräte-Speicher folgt mit ADR-0009 §8.
func geraet_schreiben(_schluessel: String, _wert: String) -> bool:
	return false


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


## Ohne Wirkung; die Ansage über den Host folgt mit ADR-0009 §10.
func live_ansage(_text: String) -> void:
	pass


# Rückruf, der den Adapter nur schwach hält: Brücke und Adapter bilden so keinen Referenzzyklus. Statisch, damit das
# Callable nichts außer dem WeakRef fängt.
static func _schwacher_rueckruf(ziel: WeakRef) -> Callable:
	return func(art: StringName, wert: Variant, feld: int) -> void:
		var p: Object = ziel.get_ref()
		if p != null:
			p._auf_meldung(art, wert, feld)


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
		MELDUNG_TASTATUR:
			_tastatur_melden(wert)
		MELDUNG_TEXT:
			if _feld_gilt(feld) and wert is String:
				texteingabe_geaendert.emit(wert)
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


func _tastatur_melden(roh_css: Variant) -> void:
	if not (roh_css is int or roh_css is float):
		return
	var hoehe: float = godot_aus_css(float(roh_css), _sichtbare_breite(), _bruecke.fenster_breite_css())
	if is_equal_approx(hoehe, _lage.tastatur_hoehe):
		return
	_lage = _lage.mit({&"tastatur_hoehe": hoehe})
	lage_geaendert.emit(_lage)
