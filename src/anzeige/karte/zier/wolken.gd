## Wolken mit versetztem Schatten (Karte Regeln 17 und 18, Zierebene Z2; Story karte/030).
##
## Jede Wolke zieht in ihrer eigenen waagrechten Bahn von links nach rechts; die Bahnen teilen das Feld auf, deshalb
## überlagern sich zwei Wolken nie. Sie beginnt und endet außerhalb des Felds. Eine Wolke besteht aus drei weichen Flecken,
## die der Shader zu einer Deckung von höchstens 1 vereint: Aufhellung und Schatten halten so ihre Grenze auch dort, wo
## sich Flecken überlappen. Je Bild ändert sich nur die Lage der Knoten.
class_name KarteWolken
extends KarteZierElement

## Flecken einer Wolke: Mitte (`x`, `y`) und Halbmesser (`z`) in Vielfachen ihrer Größe.
const FLECKEN: Array[Vector3] = [Vector3(0.0, 0.0, 1.0), Vector3(0.8, 0.15, 0.7), Vector3(-0.75, 0.2, 0.6)]
## Versatz des Schattens in Vielfachen der Größe.
const SCHATTEN: Vector2 = Vector2(0.17, 0.25)
## Hülle einer Wolke samt Schatten in Vielfachen der Größe.
const HUELLE: Rect2 = Rect2(-1.35, -1.0, 3.02, 2.25)

const SHADER: String = "shader_type canvas_item;
uniform vec4 farbe; uniform vec4 schatten; uniform float deckkraft_hell = 0.0; uniform float deckkraft_schatten = 0.0;
varying vec2 ort;
float fleck(vec2 p, vec2 m, float r) { return 1.0 - smoothstep(0.0, r, distance(p, m)); }
float deckung(vec2 p) { return 1.0 - (1.0 - fleck(p, vec2(0.0), 1.0)) * (1.0 - fleck(p, vec2(0.8, 0.15), 0.7)) * (1.0 - fleck(p, vec2(-0.75, 0.2), 0.6)); }
void vertex() { ort = VERTEX; }
void fragment() {
	float h = deckung(ort) * deckkraft_hell; float s = deckung(ort - vec2(0.17, 0.25)) * deckkraft_schatten;
	float a = h + s * (1.0 - h);
	COLOR = vec4(mix(schatten.rgb, farbe.rgb, a > 0.0 ? h / a : 0.0), a);
}"

var _werte: KarteWerte = null
var _material: ShaderMaterial = null
var _feld: Rect2 = Rect2()
var _massstab_ue: float = 1.0
var _knoten: Array[Node2D] = []
var _hell: float = -1.0
var _schatten: float = -1.0


func _init() -> void:
	name = "Wolken"


## Setzt die Werte und legt den Shader an; einmal vor allem anderen.
func einrichten(w: KarteWerte) -> void:
	_werte = w
	var s: Shader = Shader.new()
	s.code = SHADER
	_material = ShaderMaterial.new()
	_material.shader = s
	_material.set_shader_parameter(&"farbe", w.wolken_farbe)
	_material.set_shader_parameter(&"schatten", w.petrol_tief)
	for k: Node2D in _knoten:
		k.free()
	_knoten.clear()
	for i: int in int(w.wolken_zahl):
		var k: Node2D = Node2D.new()
		k.material = _material
		k.draw.connect(func() -> void: k.draw_rect(HUELLE, Color.WHITE))
		add_child(k)
		_knoten.append(k)


## Setzt das Feld [param feld] im Referenzraum, über das die Wolken ziehen (mindestens das Bild der Übersicht), und den
## Maßstab der Übersicht [param massstab_ue].
func feld_setzen(feld: Rect2, massstab_ue: float) -> void:
	_massstab_ue = massstab_ue
	if feld == _feld:
		return
	_feld = feld
	for i: int in _knoten.size():
		_knoten[i].scale = Vector2.ONE * groesse(i)


## Zahl der Wolken.
func zahl() -> int:
	return _knoten.size()


## Größe der Wolke [param i] in Einheiten: zwischen `wolken_klein` und `wolken_gross`, höchstens so hoch wie ihre Bahn.
func groesse(i: int) -> float:
	return minf(lerpf(_werte.wolken_klein, _werte.wolken_gross, fposmod(0.35 + float(i) * 0.6180339887, 1.0)),
			_feld.size.y / float(zahl()) / HUELLE.size.y * 0.98)


## Dauer des Zugs der Wolke [param i] über das Feld in ms, zwischen `wolken_ms_min` und `wolken_ms_max`.
func dauer_ms(i: int) -> float:
	return lerpf(_werte.wolken_ms_min, _werte.wolken_ms_max, fposmod(0.2 + float(i) * 0.4142135624, 1.0))


## Ort der Wolke [param i] (Mitte des großen Flecks) in Einheiten zur Phase [param phase] in ms.
func ort(i: int, phase: float) -> Vector2:
	var r: float = groesse(i)
	var bahn: float = _feld.size.y / float(zahl())
	var links: float = _feld.position.x - HUELLE.end.x * r
	var rechts: float = _feld.end.x - HUELLE.position.x * r
	var q: float = fposmod(0.3 + float(i) * 0.6180339887 + phase / dauer_ms(i), 1.0)
	return Vector2(lerpf(links, rechts, q), _feld.position.y + bahn * (float(i) + 0.5) - HUELLE.get_center().y * r)


## Alles, was die Wolke [param i] samt Schatten zur Phase [param phase] bedeckt, in Einheiten.
func huelle(i: int, phase: float) -> Rect2:
	var r: float = groesse(i)
	return Rect2(ort(i, phase) + HUELLE.position * r, HUELLE.size * r)


## Anteil von Aufhellung (`x`) und Schatten (`y`) an [param p] in Einheiten zur Phase [param phase], je 0 bis 1. Dieselbe
## Rechnung steht im Shader.
func deckung(p: Vector2, phase: float) -> Vector2:
	var aus: Vector2 = Vector2.ZERO
	for i: int in zahl():
		var o: Vector2 = (p - ort(i, phase)) / groesse(i)
		aus = aus.max(Vector2(_deckung(o), _deckung(o - SCHATTEN)))
	return aus


static func _deckung(p: Vector2) -> float:
	var frei: float = 1.0
	for f: Vector3 in FLECKEN:
		frei *= smoothstep(0.0, f.z, p.distance_to(Vector2(f.x, f.y)))
	return 1.0 - frei


## Höchste Aufhellung beim [param faktor] der Nahsicht (1 Übersicht bis `nah_faktor`): in der Nahsicht die Hälfte.
static func hell(faktor: float, w: KarteWerte) -> float:
	return w.wolken_hell * lerpf(1.0, 0.5, clampf((faktor - 1.0) / maxf(w.nah_faktor - 1.0, 0.001), 0.0, 1.0))


## Orte aller Wolken im gezeigten Bild in Einheiten; für Tests.
func orte() -> PackedVector2Array:
	var aus: PackedVector2Array = PackedVector2Array()
	for k: Node2D in _knoten:
		aus.append(k.position)
	return aus


# Eine Bahn im Bild reicht: Stünde die Uhr, bis eine Wolke sichtbar ist, käme sie nie an.
func im_bild(t: KarteTransform, bild: Rect2) -> bool:
	return zahl() > 0 and _feld.intersects(Rect2((bild.position - t.versatz) / t.massstab, bild.size / t.massstab))


func _stellen(t: KarteTransform, phase: float, anteil: float) -> void:
	for i: int in _knoten.size():
		var p: Vector2 = ort(i, phase)
		if _knoten[i].position != p:
			_knoten[i].position = p
	var h: float = hell(t.massstab / _massstab_ue, _werte) * anteil
	if h != _hell:
		_hell = h
		_material.set_shader_parameter(&"deckkraft_hell", h)
	if _werte.wolken_schatten * anteil != _schatten:
		_schatten = _werte.wolken_schatten * anteil
		_material.set_shader_parameter(&"deckkraft_schatten", _schatten)
