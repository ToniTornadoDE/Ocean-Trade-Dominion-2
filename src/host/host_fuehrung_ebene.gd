## Gemeinsame Ebene der beiden Führungsteile im Spiel (einstieg/014 bis 020): Textkarte und Umriss über Karte, Oberfläche und
## Zeitraffer, unter Meldung und Gründungsblatt. Solange ein Schritt steht, fängt die Ebene jede Eingabe ab; nur die Knöpfe
## der Textkarte wirken.
class_name HostFuehrungEbene
extends Control

var _plattform: PlattformPort
var _ruhe: HostTeil2Quellen
var _werte: TextkarteWerte
var _schrift_faktor_pm: Callable
var _textkarte: Textkarte
var _umriss: FuehrungUmriss


## [param werte] sind gültig; [param schrift_faktor_pm] ist `func() -> int`.
func _init(plattform: PlattformPort, ruhe: HostTeil2Quellen, werte: TextkarteWerte, schrift_faktor_pm: Callable) -> void:
	_plattform = plattform
	_ruhe = ruhe
	_werte = werte
	_schrift_faktor_pm = schrift_faktor_pm
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_umriss = FuehrungUmriss.new()
	_umriss.name = "Umriss"
	_umriss.einrichten(werte)
	_umriss.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_umriss)
	_textkarte = Textkarte.new()
	_textkarte.name = "Textkarte"
	_textkarte.einrichten(werte)
	_textkarte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_textkarte)


## Die Textkarte (Diagnose und Tests).
func textkarte() -> Textkarte:
	return _textkarte


## Der Umriss um ein Element der Oberfläche (Diagnose und Tests).
func umriss() -> FuehrungUmriss:
	return _umriss


## Zeigt [param schritt] und sperrt die Eingaben unter der Ebene.
func karte_zeigen(schritt: EinstiegTeil1.Schritt) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var sofort: bool = _ruhe.bewegung_reduziert()
	_textkarte.zeigen(schritt, sofort)
	var wechsel: bool = _umriss.ziel().has_area()
	_umriss.einblenden(0.0 if sofort else (_werte.umriss_wechsel_ms if wechsel else _werte.umriss_ein_ms))


## Nimmt die Karte weg. Nach einer Unterbrechung steht das Nächste allein; nur das reguläre Ende blendet aus.
func karte_verbergen() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_textkarte.verbergen(_ruhe.bewegung_reduziert() or _ruhe.verdeckt() or _ruhe.lauf_aktiv())
	_umriss.ziel_setzen(Rect2())


## Gleicht Textgröße, [param unterkante] der Karte und Umriss um [param ziel] ab. Der Querformat-Hinweis der Oberfläche
## liegt unter dieser Ebene; quer geht sie weg, der Schritt bleibt stehen.
func lage_abgleichen(unterkante: float, ziel: Rect2) -> void:
	visible = not _plattform.lage().querformat
	_textkarte.schrift_setzen(_schrift_faktor_pm.call())
	_textkarte.unterkante_setzen(unterkante)
	_umriss.ziel_setzen(ziel)
