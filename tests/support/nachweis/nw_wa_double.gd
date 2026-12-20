## `WA-Double` des Nachweises (GDD nachweis.md, Testvoraussetzungen; Story nachweis/002): Lesesicht von Wirtschaft und
## Abrechnung je Verlauf. Leitet von [WirtschaftLesesicht] ab und überschreibt [method wert_kumuliert] und
## [method wert_gueltig] mit derselben Signatur und Rechenform `S + Σ Z + L` wie die echte Sicht; der Nachweis liest
## also Double und echte Sicht mit derselben Logik. Jeder Summand ist einzeln einstellbar, auch auf 2^63 − 1
## (dann ist der Wert gesättigt und [method wert_gueltig] falsch). Deterministisch, ohne Zufall und Uhr.
## Das Zeitfenster der echten Sicht gilt auch hier (siehe [method zeitfenster_setzen]). Per `preload` laden; kein `class_name`.
extends WirtschaftLesesicht

const Nw1 = preload("res://tests/fixtures/nachweis/nw1.gd")
const _ARTEN: Array[StringName] = [ART_ERLOES, ART_TEU, ART_BETRIEB]

# Gemeinsame Daten aller Ansichten: Verlauf -> Art -> {"s": int, "z": Array[int], "l": Dictionary (Sekunde -> Wert)}.
var _daten: Dictionary = {}
# Zeitfenster je Verlauf: {"periode_beginn_s": int, "naechster_stichtag_s": int}; geteilt wie _daten.
var _zeit: Dictionary = {}
# Verlauf, den diese Ansicht liest.
var _verlauf: int = Nw1.VERLAUF_HAUPT


## Ansicht auf einen Verlauf; sie teilt die Daten mit dem Double, von dem sie stammt.
func ansicht(verlauf: int) -> WirtschaftLesesicht:
	var a: WirtschaftLesesicht = (get_script() as GDScript).new()
	a.set("_daten", _daten)
	a.set("_zeit", _zeit)
	a.set("_verlauf", verlauf)
	return a


## Stellt das Zeitfenster des Verlaufs ein wie die echte Sicht: `periode_beginn_s` und `naechster_stichtag_s`
## (0 heißt „kein Stichtag geplant“, keine obere Grenze). Die Untergrenze `gueltig_ab_s` setzt das Register.
func zeitfenster_setzen(verlauf: int, periode_beginn_s_: int, naechster_stichtag_s_: int) -> void:
	_zeit[verlauf] = {"periode_beginn_s": periode_beginn_s_, "naechster_stichtag_s": naechster_stichtag_s_}


## Stellt `S` (Summe seit Beginn) der Art für den Verlauf ein.
func s_setzen(verlauf: int, art: StringName, wert: int) -> void:
	_eintrag(verlauf, art)["s"] = wert


## Stellt die gehaltenen Zeilen `Z` ein. Mehr als `perioden_max` Zeilen liefert das Double nie: Gibt es mehr,
## ändert der Aufruf nichts und liefert false.
func zeilen_setzen(verlauf: int, art: StringName, zeilen: Array[int]) -> bool:
	if zeilen.size() > Nw1.PERIODEN_MAX:
		return false
	_eintrag(verlauf, art)["z"] = zeilen.duplicate()
	return true


## Stellt `L(t)`, den Wert der laufenden Periode zur Sekunde [param t], ein. Nicht gesetzte Sekunden liefern 0.
func l_setzen(verlauf: int, art: StringName, t: int, wert: int) -> void:
	(_eintrag(verlauf, art)["l"] as Dictionary)[t] = wert


## Setzt `S` der Art auf 2^63 − 1.
func s_saettigen(verlauf: int, art: StringName) -> void:
	s_setzen(verlauf, art, Nw1.INT_MAX)


## Setzt die Zeile [param index] der Art auf 2^63 − 1; false bei einem Index außerhalb der Zeilen.
func zeile_saettigen(verlauf: int, art: StringName, index: int) -> bool:
	var z: Array = _eintrag(verlauf, art)["z"]
	if index < 0 or index >= z.size():
		return false
	z[index] = Nw1.INT_MAX
	return true


## Setzt `L(t)` der Art auf 2^63 − 1.
func l_saettigen(verlauf: int, art: StringName, t: int) -> void:
	l_setzen(verlauf, art, t, Nw1.INT_MAX)


func wert_kumuliert(art: StringName, t: int) -> int:
	return _rechnen(art, t)[0]


func wert_gueltig(art: StringName, t: int) -> bool:
	return _rechnen(art, t)[1]


func _eintrag(verlauf: int, art: StringName) -> Dictionary:
	# Legt an; nur für Schreibwege. Lesen geht über [method _lesen].
	if not _daten.has(verlauf):
		_daten[verlauf] = {}
	var je_art: Dictionary = _daten[verlauf]
	if not je_art.has(art):
		je_art[art] = {"s": 0, "z": [] as Array[int], "l": {}}
	return je_art[art]


## Lesender Zugriff ohne Anlegen von Einträgen.
func _lesen(verlauf: int, art: StringName) -> Dictionary:
	var je_art: Dictionary = _daten.get(verlauf, {})
	return je_art.get(art, {"s": 0, "z": [] as Array[int], "l": {}})


## Liefert [Wert, gültig] der Art zur Sekunde.
func _rechnen(art: StringName, t: int) -> Array:
	if art == ART_BETRIEBSERGEBNIS:
		var e: Array = _rechnen(ART_ERLOES, t)
		var b: Array = _rechnen(ART_BETRIEB, t)
		return [e[0] - b[0], e[1] and b[1]]
	if not _ARTEN.has(art):
		return [0, false]
	# Zeitfenster der echten Sicht (WirtschaftLesesicht._wert): t vor gueltig_ab_s oder vor Periodenbeginn, oder nach
	# dem geplanten Stichtag, ist nicht belastbar.
	var z: Dictionary = _zeit.get(_verlauf, {})
	var beginn: int = z.get("periode_beginn_s", 0)
	var stichtag: int = z.get("naechster_stichtag_s", 0)
	if t < gueltig_ab_s or t < beginn or (stichtag > 0 and t > stichtag):
		return [0, false]
	var d: Dictionary = _lesen(_verlauf, art)
	var summanden: Array[int] = [d["s"]]
	summanden.append_array(d["z"] as Array[int])
	summanden.append((d["l"] as Dictionary).get(t, 0))
	var summe: int = 0
	var gueltig: bool = true
	for s: int in summanden:
		if s >= Nw1.INT_MAX:
			gueltig = false
		if s > 0 and summe > Nw1.INT_MAX - s:
			summe = Nw1.INT_MAX
			gueltig = false
		else:
			summe += s
	return [summe, gueltig]
