## Ladebildschirm des Einstiegs (einstieg/003; GDD Einstieg Regel 1; UX-Spec `einstieg.md`, Wireframe 1).
##
## Vollbild in Petrol-Grund mit dem Schriftzug „Ocean Trade Dominion“ in Knochenweiß, gesperrt gesetzt, Mittelpunkt in der
## Bildmitte. Ohne Bewegung, ohne Bedienelement, ohne Eingabe: Er nimmt weder Maus noch Fokus an, damit die
## Hinweisbänder darüber stehen dürfen und kein Tipp auf ihn wirkt. Er liest nichts aus dem Kern (ADR-0007 §1); er
## wartet nur auf [signal SpeicherPort.geladen], das der Host weiterreicht ([method verdrahten]). Mit dem Ergebnis
## verschwindet er im selben Bild und meldet [signal beendet]; die Verteilung auf die Bildschirme (L1 bis L10) folgt
## in einer späteren Story.
class_name Ladebildschirm
extends Control

## Das Ladeergebnis kam; der Ladebildschirm ist weg. [param code] ist der Code L1 bis L10 des Ergebnisses.
signal beendet(code: StringName)

var _werte: LadebildschirmWerte = null
var _grund: ColorRect = null
var _schriftzug: Label = null
var _beendet: bool = false


## Baut Grund und Schriftzug aus [param werte]. Einmal vor `add_child` oder danach rufen.
func einrichten(werte: LadebildschirmWerte) -> void:
	_werte = werte
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE
	set_process(false)
	set_physics_process(false)
	_grund = ColorRect.new()
	_grund.name = "Grund"
	_grund.color = werte.grund
	_grund.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_grund.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_grund)
	_schriftzug = Label.new()
	_schriftzug.name = "Schriftzug"
	_schriftzug.text = werte.text
	_schriftzug.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_schriftzug.focus_mode = Control.FOCUS_NONE
	_schriftzug.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_schriftzug.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_schriftzug.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_schriftzug.offset_left = werte.rand_px
	_schriftzug.offset_right = -werte.rand_px
	_schriftzug.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var schrift: FontVariation = FontVariation.new()
	schrift.base_font = ThemeDB.fallback_font
	schrift.variation_embolden = werte.schrift_halbfett
	schrift.spacing_glyph = werte.abstand_px
	_schriftzug.add_theme_font_override(&"font", schrift)
	_schriftzug.add_theme_font_size_override(&"font_size", werte.schrift_groesse)
	_schriftzug.add_theme_color_override(&"font_color", werte.schrift)
	add_child(_schriftzug)


## Hängt den Ladebildschirm an [param geladen] (`SpeicherPort.geladen`, Parameter [LadeErgebnis]). Produktiv ist das
## Signal immer gesetzt (der Host ruft nur mit einem Speicher); ohne Aufruf bliebe der Ladebildschirm stehen.
func verdrahten(geladen: Signal) -> void:
	geladen.connect(_auf_geladen, CONNECT_ONE_SHOT)


## `true`, sobald das Ladeergebnis kam.
func ist_beendet() -> bool:
	return _beendet


## Der Schriftzug (Diagnose und Tests); `null` vor [method einrichten].
func schriftzug() -> Label:
	return _schriftzug


func _auf_geladen(ergebnis: LadeErgebnis) -> void:
	if _beendet:
		return
	_beendet = true
	visible = false
	var code: StringName = ergebnis.code if ergebnis != null else &""
	beendet.emit(code)
	queue_free()
