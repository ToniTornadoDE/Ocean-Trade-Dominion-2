## Hinweisband, solange keine Welt da ist (UX-Spec `einstieg.md`, EI-UX-AC-27; GDD Spielstand Regel 18).
##
## Ladebildschirm, Anleitung und Abdeckung des Gründungsblatts verdecken das Band der Oberfläche. Dieses hier liegt darüber
## und zeigt dasselbe Band. Der Host ordnet es unter dem Gründungsblatt ein, damit das Blatt über der Tastatur frei bleibt.
## Über Meldung und Uhr-Rückfrage steht das Band von [HostMeldung], auf der Karte das der Oberfläche.
class_name HostEinstiegBand
extends Control

const _BILDSCHIRME: Array[Verteilung.Bildschirm] = [
	# Vor dem Ladeergebnis: der Ladebildschirm.
	Verteilung.Bildschirm.KEINER,
	Verteilung.Bildschirm.ANLEITUNG,
	Verteilung.Bildschirm.GRUENDUNGSBLATT,
]

var _einstieg: Einstieg
var _plattform: PlattformPort
var _band: Hinweisband


## [param sicht] sagt, welches Band steht; [param werte] sind gültig.
func _init(einstieg: Einstieg, plattform: PlattformPort, sicht: SpielstandLesesicht, werte: HinweisbandWerte) -> void:
	name = "EinstiegBand"
	_einstieg = einstieg
	_plattform = plattform
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_band = Hinweisband.new()
	_band.name = "Hinweisband"
	add_child(_band)
	# Ohne Welt bewirkt ein Tipp nichts und zeigt keinen Druck.
	_band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_band.einrichten(sicht, werte)
	_plattform.lage_geaendert.connect(_auf_lage)
	resized.connect(func() -> void: _auf_lage(_plattform.lage()))


## Das Band (Diagnose und Tests).
func band() -> Hinweisband:
	return _band


func _process(_delta: float) -> void:
	visible = _BILDSCHIRME.has(_einstieg.bildschirm())
	if visible:
		_band.aktualisieren(false)


func _auf_lage(lage: PlattformLage) -> void:
	_band.bild_setzen({"b": size.x, "h": size.y, "safe_o": lage.safe_o, "safe_u": lage.safe_u})
