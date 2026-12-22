## Sperre über der Karte: „Woanders geöffnet“ und „Sichern hängt“ (GDD Spielstand, Zustand Gesperrt, UI Requirements,
## AC-40; UX-Spec `spielstand.md`, Zustand Gesperrt).
##
## Deckt das ganze Bild mit dem Scrim ab und fängt jeden Tipp; unten stehen Titel, Satz und die Aktionen aus
## [method SpielstandLesesicht.sperre_aktionen]. Texte, Farben und Maße kommen aus [SpielstandMeldungenWerte]. Der Knoten
## liegt in der [Oberflaeche] unter dem Sheet: „Exportieren“ öffnet sich darüber, die Sperre bleibt darunter stehen.
class_name SpielstandSperre
extends ColorRect

## Eine Aktion wurde getippt; [param aktion] stammt aus [constant SpielstandLesesicht.SPERRE_AKTIONEN].
signal aktion_getippt(aktion: StringName)

var _werte: SpielstandMeldungenWerte = null
var _kennung: StringName = SpielstandLesesicht.SPERRE_KEINE
var _spalte: VBoxContainer = null
var _titel: Label = null
var _satz: Label = null
var _knoepfe: Dictionary[StringName, Button] = {}
var _safe_u: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP


## Übergibt Texte, Farben und Maße; vor dem ersten [method zeigen].
func einrichten(werte: SpielstandMeldungenWerte) -> void:
	_werte = werte
	color = werte.scrim


## Zeigt die Sperre [param kennung] mit den Knöpfen [param aktionen_neu]; [constant SpielstandLesesicht.SPERRE_KEINE]
## blendet sie aus. Baut nur bei einem Wechsel der Kennung neu.
func zeigen(kennung: StringName, aktionen_neu: Array[StringName]) -> void:
	if kennung == _kennung or _werte == null:
		return
	_kennung = kennung
	visible = kennung != SpielstandLesesicht.SPERRE_KEINE
	if _spalte != null:
		_spalte.queue_free()
		remove_child(_spalte)
		_spalte = null
	_knoepfe.clear()
	if visible:
		_aufbauen(aktionen_neu)


## Setzt die Safe Area unten in dp; die Knöpfe enden darüber.
func safe_u_setzen(safe_u: float) -> void:
	_safe_u = safe_u
	_rand_setzen()


## Titel der Sperre; leer ohne.
func titel_text() -> String:
	return _titel.text if _spalte != null else ""


## Rechteck des Titels im Bild; leer ohne Sperre.
func titel_rechteck() -> Rect2:
	return _titel.get_global_rect() if _spalte != null else Rect2()


## Satz der Sperre; leer ohne.
func satz_text() -> String:
	return _satz.text if _spalte != null else ""


## Die Aktionen in der Reihenfolge der Darstellung.
func aktionen() -> Array[StringName]:
	return _knoepfe.keys()


## Knopf der Aktion [param aktion]; `null`, wenn die Sperre sie nicht zeigt.
func knopf(aktion: StringName) -> Button:
	return _knoepfe.get(aktion) as Button


func _aufbauen(aktionen_neu: Array[StringName]) -> void:
	_spalte = VBoxContainer.new()
	_spalte.name = "Spalte"
	_spalte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_spalte.alignment = BoxContainer.ALIGNMENT_END
	_spalte.add_theme_constant_override(&"separation", _werte.rand)
	_spalte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_spalte)
	_titel = _label(_werte.sperre_titel(_kennung), _werte.titel_groesse)
	_satz = _label(_werte.sperre_text(_kennung), _werte.text_groesse)
	for aktion: StringName in aktionen_neu:
		var k := Button.new()
		k.name = String(aktion)
		k.text = _werte.aktion_text(aktion)
		k.custom_minimum_size.y = _werte.knopf_hoehe
		k.add_theme_font_size_override(&"font_size", _werte.text_groesse)
		k.pressed.connect(aktion_getippt.emit.bind(aktion))
		_spalte.add_child(k)
		_knoepfe[aktion] = k
	_rand_setzen()


func _label(text: String, groesse: int) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override(&"font_size", groesse)
	l.add_theme_color_override(&"font_color", _werte.schrift)
	_spalte.add_child(l)
	return l


func _rand_setzen() -> void:
	if _spalte == null:
		return
	_spalte.offset_left = _werte.rand
	_spalte.offset_right = -_werte.rand
	_spalte.offset_bottom = -_werte.rand - _safe_u
