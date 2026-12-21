## Leiste der Entscheidungs-Oberfläche mit drei Pillen gleicher Breite (EO Story 001; GDD Regel 2, AC-9).
##
## Von links: Brennpunkte, Kontor, Nah beziehungsweise Welt. Die Leiste hält nur Darstellungszustand (Ziel des nächsten
## Nah/Welt-Tipps) und meldet Tipps als Signale; was ein Tipp öffnet oder ruft, entscheidet die [Oberflaeche]. Alle Wortlaute
## kommen über Sprachschlüssel mit Präfix `eo_` (TR-oberflaeche-012). Maße (Höhe, Pillenbreite) setzt Story 002.
class_name Leiste
extends HBoxContainer

## Schlüssel „{n} Brennpunkte“ bei offenen Brennpunkten; `{n}` wird durch die Zahl ersetzt.
const TEXT_BRENNPUNKTE_N: StringName = &"eo_leiste_brennpunkte_n"
## Schlüssel „Brennpunkte“ ohne offene Brennpunkte.
const TEXT_BRENNPUNKTE: StringName = &"eo_leiste_brennpunkte"
## Schlüssel „Kontor“.
const TEXT_KONTOR: StringName = &"eo_leiste_kontor"
## Schlüssel „Nah“.
const TEXT_NAH: StringName = &"eo_leiste_nah"
## Schlüssel „Welt“.
const TEXT_WELT: StringName = &"eo_leiste_welt"
## Theme-Variante der Pille als Primärknopf (Knochenweiß-Fläche, Art Bible UI-Palette).
const STIL_PRIMAER: StringName = &"EoPillePrimaer"
## Theme-Variante der Pille als Umriss.
const STIL_UMRISS: StringName = &"EoPilleUmriss"

## Tipp auf die Pille Brennpunkte.
signal brennpunkte_getippt
## Tipp auf die Pille Kontor.
signal kontor_getippt
## Tipp auf Nah/Welt; [param nah] ist das Ziel dieses Tipps (wahr: Nah, falsch: Welt).
signal ausschnitt_getippt(nah: bool)

@onready var _brennpunkte: Button = $Brennpunkte
@onready var _kontor: Button = $Kontor
@onready var _ausschnitt: Button = $Ausschnitt

var _texte: Callable = Callable()
var _naechster_nah: bool = true
var _offen: int = 0


func _ready() -> void:
	_brennpunkte.pressed.connect(func() -> void: brennpunkte_getippt.emit())
	_kontor.pressed.connect(func() -> void: kontor_getippt.emit())
	_ausschnitt.pressed.connect(_ausschnitt_getippt)


## Setzt die Textquelle `func(schluessel: StringName) -> String` und zeichnet die Wortlaute neu.
func texte_setzen(texte: Callable) -> void:
	_texte = texte
	_zeichnen()


## Zeichnet die Pille Brennpunkte für [param offen] Brennpunkte ohne gesetzte Maßnahme: bei mehr als 0 als Primärknopf mit
## „N Brennpunkte“, sonst als Umriss mit „Brennpunkte“.
func offene_setzen(offen: int) -> void:
	if offen == _offen:
		return
	_offen = offen
	_zeichnen()


## Die angezeigte Zahl offener Brennpunkte.
func offene() -> int:
	return _offen


## Wahr, wenn der nächste Tipp auf Nah/Welt die Nahsicht ruft (der Knopf zeigt „Nah“).
func naechster_nah() -> bool:
	return _naechster_nah


## Die drei Pillen von links nach rechts.
func pillen() -> Array[Button]:
	return [_brennpunkte, _kontor, _ausschnitt]


func _ausschnitt_getippt() -> void:
	var nah: bool = _naechster_nah
	_naechster_nah = not nah
	_zeichnen()
	ausschnitt_getippt.emit(nah)


func _zeichnen() -> void:
	if not is_node_ready() or not _texte.is_valid():
		return
	if _offen > 0:
		_brennpunkte.text = (_texte.call(TEXT_BRENNPUNKTE_N) as String).format({"n": _offen})
		_brennpunkte.theme_type_variation = STIL_PRIMAER
	else:
		_brennpunkte.text = _texte.call(TEXT_BRENNPUNKTE) as String
		_brennpunkte.theme_type_variation = STIL_UMRISS
	_kontor.text = _texte.call(TEXT_KONTOR) as String
	_ausschnitt.text = _texte.call(TEXT_NAH if _naechster_nah else TEXT_WELT) as String
