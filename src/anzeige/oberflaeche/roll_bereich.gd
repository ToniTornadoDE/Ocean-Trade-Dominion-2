## Scrollender Teil eines Blatts (GDD Entscheidungs-Oberfläche, „Aufbau jeder Oberfläche“; Formeln `sheet_oben`,
## `daumen_oben`; UX `kontor.md` KO-1, `panels.md` PN-3 und PN-4).
##
## Ein Blatt ist eine Spalte aus festen Teilen (Titel, Felder, Knopfzeile) und höchstens einem [RollBereich] als direktem
## Kind. Der Bereich ist so hoch wie sein Inhalt, solange das Blatt damit in [member platz] passt; sonst nimmt er die
## Höhe, die die festen Teile übrig lassen, und scrollt. Die [Oberflaeche] setzt [member platz] und [member deckel] beim
## Öffnen und bei jedem neuen Bild.
class_name RollBereich
extends ScrollContainer

## Größte Höhe der ganzen Spalte in dp; unendlich ohne Vorgabe.
var platz: float = INF:
	set(wert):
		platz = wert
		_anpassen()
## Größte Höhe des Bereichs selbst in dp (Liste ab `daumen_oben`); unendlich ohne Vorgabe.
var deckel: float = INF:
	set(wert):
		deckel = wert
		_anpassen()

## Höhe in dp, die der Bereich auch ohne Platz behält (Lesezeilen im Kopf, GDD `kopf_min`); das Blatt wächst dann über
## [member platz] hinaus.
var mindest: float = 0.0:
	set(wert):
		mindest = wert
		_anpassen()

var _inhalt: VBoxContainer
var _spalte: Control = null


## [param abstand]: Abstand der Zeilen in dp; unter 0 gilt der des Themes.
func _init(abstand: int = -1) -> void:
	name = "Rolle"
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_inhalt = VBoxContainer.new()
	_inhalt.name = "Inhalt"
	_inhalt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inhalt.mouse_filter = Control.MOUSE_FILTER_PASS
	if abstand >= 0:
		_inhalt.add_theme_constant_override(&"separation", abstand)
	add_child(_inhalt)
	_inhalt.minimum_size_changed.connect(_anpassen)
	_inhalt.child_entered_tree.connect(_ziehen_durchreichen)


## Spalte, in die der scrollende Inhalt kommt.
func inhalt() -> VBoxContainer:
	return _inhalt


## Der Bereich des Blatts [param blatt]; `null`, wenn es nicht scrollt.
static func in_blatt(blatt: Node) -> RollBereich:
	for kind: Node in blatt.get_children():
		if kind is RollBereich:
			return kind
	return null


func _notification(was: int) -> void:
	if was == NOTIFICATION_PARENTED:
		_spalte = get_parent() as Control
		if _spalte != null:
			_spalte.minimum_size_changed.connect(_anpassen)
			_anpassen()
	elif was == NOTIFICATION_UNPARENTED and _spalte != null:
		_spalte.minimum_size_changed.disconnect(_anpassen)
		_spalte = null


# Ein Eintrag fängt den Finger; das Ziehen muss trotzdem beim Bereich ankommen.
func _ziehen_durchreichen(kind: Node) -> void:
	if kind is Control and (kind as Control).mouse_filter == Control.MOUSE_FILTER_STOP:
		(kind as Control).mouse_filter = Control.MOUSE_FILTER_PASS


func _anpassen() -> void:
	if _spalte == null or _inhalt == null:
		return
	var fest: float = _spalte.get_combined_minimum_size().y - get_combined_minimum_size().y
	var hoehe: float = minf(_inhalt.get_combined_minimum_size().y, maxf(minf(deckel, platz - fest), mindest))
	if not is_equal_approx(custom_minimum_size.y, hoehe):
		custom_minimum_size.y = hoehe
