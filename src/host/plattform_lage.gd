## Unveränderliche Lage der Plattform (ADR-0009 §2): Safe Area, Tastatur, Ausrichtung, Gerät und Systemvorgaben.
##
## Ein Wertobjekt, unveränderlich per Konvention: Es gibt keinen öffentlichen Setter, die Werte entstehen nur in
## [method _init] oder [method mit] und liegen in einem privaten Dictionary, das nie herausgegeben wird. Godot hat für
## `RefCounted` keinen echten Schreibschutz; wer `_werte` direkt schreibt, bricht die Konvention. Eine Änderung der Lage
## ist ein neues Objekt ([method mit]). Längen sind Godot-Bildeinheiten, nicht CSS-Pixel. Kein `Node`, damit die Lage headless und
## im Golden-Run ohne Szene läuft.
class_name PlattformLage
extends RefCounted

## Untergrenze des Schriftfaktors in Promille (keine Skalierung).
const SCHRIFT_FAKTOR_MIN_PM: int = 1000
## Obergrenze des Schriftfaktors in Promille (200 %).
const SCHRIFT_FAKTOR_MAX_PM: int = 2000
## Zulässige Schlüssel von [method _init] und [method mit]; entspricht den Feldern.
const SCHLUESSEL: Array[StringName] = [
	&"safe_o", &"safe_u", &"safe_l", &"safe_r", &"tastatur_hoehe", &"querformat", &"ist_ios", &"ist_app",
	&"reduzierte_bewegung_system", &"schrift_faktor_pm", &"schrift_system_lesbar", &"ansage_ueber_host",
]

## Safe Area oben in Godot-Bildeinheiten.
var safe_o: float:
	get: return _werte[&"safe_o"]
## Safe Area unten in Godot-Bildeinheiten.
var safe_u: float:
	get: return _werte[&"safe_u"]
## Safe Area links in Godot-Bildeinheiten.
var safe_l: float:
	get: return _werte[&"safe_l"]
## Safe Area rechts in Godot-Bildeinheiten.
var safe_r: float:
	get: return _werte[&"safe_r"]
## Höhe der Bildschirmtastatur in Godot-Bildeinheiten; 0 ohne Tastatur.
var tastatur_hoehe: float:
	get: return _werte[&"tastatur_hoehe"]
## Das Fenster ist breiter als hoch.
var querformat: bool:
	get: return _werte[&"querformat"]
## Das Gerät ist ein iPhone oder iPad (ADR-0009 §6).
var ist_ios: bool:
	get: return _werte[&"ist_ios"]
## Das Spiel läuft als Home-Screen-App.
var ist_app: bool:
	get: return _werte[&"ist_app"]
## Das System verlangt reduzierte Bewegung (ADR-0009 §7).
var reduzierte_bewegung_system: bool:
	get: return _werte[&"reduzierte_bewegung_system"]
## Schriftfaktor in Promille, 1000 bis 2000 (ADR-0009 §11).
var schrift_faktor_pm: int:
	get: return _werte[&"schrift_faktor_pm"]
## Die Systemschrift ist lesbar skalierbar (ADR-0009 §11).
var schrift_system_lesbar: bool:
	get: return _werte[&"schrift_system_lesbar"]
## Ansagen laufen über den Host (ADR-0009 §10).
var ansage_ueber_host: bool:
	get: return _werte[&"ansage_ueber_host"]

## Die Werte; nur [method _init] schreibt sie, und das Dictionary wird nie herausgegeben.
var _werte: Dictionary = {}


## Baut die Lage aus [param werte] (Schlüssel aus [constant SCHLUESSEL]). Fehlende Schlüssel haben den neutralen
## Wert der Desktop-Lage; unbekannte Schlüssel, Werte falschen Typs sowie NaN und INF werden ignoriert (neutraler Wert). `schrift_faktor_pm` wird auf
## 1000 bis 2000 begrenzt.
func _init(werte: Dictionary = {}) -> void:
	_werte = {
		&"safe_o": _zahl(werte, &"safe_o"),
		&"safe_u": _zahl(werte, &"safe_u"),
		&"safe_l": _zahl(werte, &"safe_l"),
		&"safe_r": _zahl(werte, &"safe_r"),
		&"tastatur_hoehe": maxf(0.0, _zahl(werte, &"tastatur_hoehe")),
		&"querformat": _wahr(werte, &"querformat"),
		&"ist_ios": _wahr(werte, &"ist_ios"),
		&"ist_app": _wahr(werte, &"ist_app"),
		&"reduzierte_bewegung_system": _wahr(werte, &"reduzierte_bewegung_system"),
		&"schrift_faktor_pm": clampi(_ganz(werte, &"schrift_faktor_pm", SCHRIFT_FAKTOR_MIN_PM),
				SCHRIFT_FAKTOR_MIN_PM, SCHRIFT_FAKTOR_MAX_PM),
		&"schrift_system_lesbar": _wahr(werte, &"schrift_system_lesbar"),
		&"ansage_ueber_host": _wahr(werte, &"ansage_ueber_host"),
	}


## Liefert ein neues Objekt mit allen Feldern dieser Lage, überschrieben durch [param aenderungen]. Diese Lage bleibt
## unverändert.
func mit(aenderungen: Dictionary) -> PlattformLage:
	var werte: Dictionary = {}
	for schluessel: StringName in SCHLUESSEL:
		werte[schluessel] = get(schluessel)
	werte.merge(aenderungen, true)
	return PlattformLage.new(werte)


## Querformat-Regel (ADR-0009 §12): `true` genau dann, wenn die sichtbare Breite größer als die Höhe ist. Die Größe kommt
## aus `get_viewport().get_visible_rect().size`; ein Quadrat und eine leere Größe sind Hochformat.
static func ist_querformat(groesse: Vector2) -> bool:
	return groesse.x > groesse.y


## Gleiche Felder wie [param andere]; `null` ist nie gleich.
func gleich(andere: PlattformLage) -> bool:
	if andere == null:
		return false
	for schluessel: StringName in SCHLUESSEL:
		if get(schluessel) != andere.get(schluessel):
			return false
	return true


static func _zahl(werte: Dictionary, schluessel: StringName) -> float:
	var v: Variant = werte.get(schluessel, 0.0)
	if (v is float or v is int) and is_finite(float(v)):
		return float(v)
	return 0.0


static func _ganz(werte: Dictionary, schluessel: StringName, vorgabe: int) -> int:
	var v: Variant = werte.get(schluessel, vorgabe)
	if v is int:
		return v
	return vorgabe


static func _wahr(werte: Dictionary, schluessel: StringName) -> bool:
	var v: Variant = werte.get(schluessel, false)
	if v is bool:
		return v
	return false
