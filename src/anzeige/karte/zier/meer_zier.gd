## Wellen und Brandung der Karte (Karte Regeln 17 und 18, Zierebene Z1; Story karte/029).
##
## Beide liegen als je ein Dreiecksnetz im Referenzraum und werden nur mit der Platzwahl neu gebaut. In jedem Zier-Bild
## ändern sich nur Lage, Maßstab und Shader-Parameter; die Phase kommt aus [KarteZierUhr], nie aus der Shader-Zeit `TIME`
## (sie löste Dauerzeichnen aus). Die Brandung liegt auf einem Raster mit dem Abstand zur Küste je Ecke: Jede Stelle wird
## genau einmal gemalt, so bleibt die Deckkraft auch in Buchten unter `brandung_max`. Ohne Küsten-Daten ist unbekannt, wo
## Meer ist; dann fehlt beides. Die Rechnung läuft in Schritten ([Suche]) mit dem Budget der Platzwahl.
class_name KarteMeerZier
extends Node2D

## Kantenlänge einer Zelle des Brandungs-Rasters in Einheiten des Referenzraums.
const RASTER: float = 5.0
## Feld der Wellen im Referenzraum; es füllt auch die Ränder um die Welt in der Übersicht.
const FELD: Rect2 = Rect2(-60.0, -120.0, 520.0, 1120.0)
## Jeder wievielte Punkt der Küsten und Routen zählt (Bögen sind in 64 Stücke zerlegt).
const JEDER: int = 8
## Reserve in Einheiten für diese Vergröberung.
const RESERVE: float = 1.0
## Breite des Übergangs in dp, in dem die Brandung neben einer Route wiederkommt.
const BLENDE: float = 8.0
## Breite eines Saums an der Küste in Einheiten.
const SAUM_MIN: float = 1.5
## Halbe Höhe der Bahn einer Welle in Einheiten: Hub und halber Strich.
const BAHN_HALB: float = 2.4
## Kantenlänge einer Suchzelle für Küstenstücke in Einheiten.
const FACH: float = 40.0
## Höchstens so viele Lagen je gewünschter Welle probiert die Streuung; Lagen auf Land entfallen.
const VERSUCHE: int = 4
## Größter Versatz gegen die gleichmäßige Streuung in Einheiten (halb nach jeder Seite).
const STREUUNG: float = 24.0
## Punkte je Wellenstrich: vier Stücke je Bogen.
const WELLE_PUNKTE: int = 9
## Unter dieser Höhe (−1 bis 1) ist eine Welle unsichtbar.
const WELLE_AB: float = -0.2

const SHADER_BRANDUNG: String = "shader_type canvas_item;
uniform vec4 farbe; uniform float deckkraft = 1.0; uniform vec2 saum_a; uniform vec2 saum_b;
float saum(vec2 s, float d) { return s.y * (1.0 - smoothstep(s.x - 1.5, s.x, d)); }
void fragment() { COLOR = vec4(farbe.rgb, max(saum(saum_a, UV.x), saum(saum_b, UV.x)) * COLOR.a * deckkraft); }"
# UV: Phase und Tempo der Welle; COLOR.r: Höhe des Punkts (0 bis 1 für −1 bis 1), COLOR.b: Seite des Strichs.
const SHADER_WELLEN: String = "shader_type canvas_item;
uniform vec4 farbe; uniform float deckkraft = 1.0; uniform float winkel; uniform float drift; uniform float hub;
uniform float strich; uniform float pixel; varying float alpha; varying float quer;
void vertex() {
	float w = winkel * UV.y + UV.x; float h = sin(w);
	quer = (COLOR.b * 2.0 - 1.0) * (strich * 0.5 + pixel);
	VERTEX += vec2(drift * fract(w / TAU + 0.25), (COLOR.r * 2.0 - 1.0) * hub * h + quer);
	alpha = max(0.0, (h + 0.2) / 1.2);
}
void fragment() {
	COLOR = vec4(farbe.rgb, alpha * deckkraft * (1.0 - smoothstep(strich * 0.5 - pixel * 0.5, strich * 0.5 + pixel * 0.5, abs(quer))));
}"

var _brandung: Node2D = Node2D.new()
var _wellen_knoten: Node2D = Node2D.new()
var _material_brandung: ShaderMaterial = null
var _material_wellen: ShaderMaterial = null
var _werte: KarteWerte = null
var _suche: Suche = null
var _wellen: Array[Vector4] = []
var _phase_ms: float = -1.0
var _deckkraft: float = -1.0
var _im_bild: bool = false
var _im_bild_schluessel: int = 0


## Was nur von den Küsten abhängt: Raster der Brandung und Wellen auf dem Meer. Einmal je Weltdaten gerechnet.
class Grund extends RefCounted:
	## Ecken des Rasters in Einheiten und je Ecke der Abstand zur Küste (`x`).
	var punkte: PackedVector2Array = PackedVector2Array()
	var abstaende: PackedVector2Array = PackedVector2Array()
	var indizes: PackedInt32Array = PackedInt32Array()
	## Rasterecke → Index in [member punkte].
	var ecken: Dictionary[Vector2i, int] = {}
	## Linke obere Ecken der Zellen.
	var zellen: Array[Vector2i] = []
	## Wellen auf dem Meer: Ort `x`, `y`, Phase `z`, Tempo `w`.
	var wellen: Array[Vector4] = []
	var _land: Array[PackedVector2Array] = []
	var _huellen: Array[Rect2] = []
	var _kanten: PackedVector2Array = PackedVector2Array()
	var _faecher: Dictionary[Vector2i, PackedInt32Array] = {}
	var _abstand: Dictionary[Vector2i, float] = {}
	var _folge: Array[Vector2i] = []
	var _index: int = 0
	var _teil: int = 0

	## Beginnt mit den Umrissen [param land] im Referenzraum.
	static func neu(land: Array[PackedVector2Array]) -> Grund:
		var g: Grund = Grund.new()
		g._land = land
		for u: PackedVector2Array in land:
			g._kanten.append_array(KarteMeerZier.stuecke(u, true))
			var huelle: Rect2 = Rect2(u[0], Vector2.ZERO)
			for p: Vector2 in u:
				huelle = huelle.expand(p)
			g._huellen.append(huelle)
		return g

	## `true`, wenn alles gerechnet ist.
	func fertig() -> bool:
		return _teil >= 3

	## Rechnet ein kleines Stück: eine Küstenkante, eine Zelle oder eine Welle.
	func stueck(w: KarteWerte) -> void:
		match _teil:
			0:
				if _index * 2 < _kanten.size():
					_kante(_kanten[_index * 2], _kanten[_index * 2 + 1], w)
				else:
					_folge = _abstand.keys()
					_weiter()
					return
			1:
				if _index < _folge.size():
					_zelle(_folge[_index], w)
				else:
					_weiter()
					return
			2:
				if wellen.size() < int(w.wellen_zahl) and _index < int(w.wellen_zahl) * VERSUCHE and not _land.is_empty():
					_welle(_index, w)
				else:
					_weiter()
					return
		_index += 1

	func _weiter() -> void:
		_teil += 1
		_index = 0

	# Trägt den Abstand zur Kante in alle Rasterecken ein, die eine Zelle mit Brandung haben kann.
	func _kante(a: Vector2, b: Vector2, w: KarteWerte) -> void:
		KarteMeerZier.eintragen(_abstand, a, b, w.brandung_b * 0.5 + RASTER * sqrt(2.0))
		var r: Rect2 = Rect2(a, Vector2.ZERO).expand(b).grow(BAHN_HALB + RESERVE)
		for f: Vector2i in KarteMeerZier.faecher(r):
			var liste: PackedInt32Array = _faecher.get(f, PackedInt32Array())
			liste.append(_index)
			_faecher[f] = liste

	func _zelle(z: Vector2i, w: KarteWerte) -> void:
		var naechster: float = INF
		var alle: Array[Vector2i] = [z, z + Vector2i(1, 0), z + Vector2i(1, 1), z + Vector2i(0, 1)]
		for e: Vector2i in alle:
			if not _abstand.has(e):
				return
			naechster = minf(naechster, _abstand[e])
		if naechster > w.brandung_b * 0.5:
			return
		zellen.append(z)
		var i: Array[int] = []
		for e: Vector2i in alle:
			if not ecken.has(e):
				ecken[e] = punkte.size()
				punkte.append(Vector2(e) * RASTER)
				abstaende.append(Vector2(_abstand[e], 0.0))
			i.append(ecken[e])
		indizes.append_array(PackedInt32Array([i[0], i[1], i[2], i[0], i[2], i[3]]))

	# Lage, Phase und Tempo aus festen Teilungen (goldener Schnitt und Verwandte): gleichmäßig gestreut, ohne Zufall. Ein
	# fester Versatz je Nummer bricht die Reihen, die dabei entstehen.
	func _welle(n: int, w: KarteWerte) -> void:
		var i: float = float(n)
		var p: Vector2 = FELD.position + FELD.size * Vector2(fposmod(0.5 + i * 0.7548776662, 1.0),
				fposmod(0.5 + i * 0.5698402910, 1.0))
		p += Vector2(float(n * n * 7919 % 101) / 101.0 - 0.5, float(n * n * 6571 % 97) / 97.0 - 0.5) * STREUUNG
		var bahn: Rect2 = KarteMeerZier.bahn(p, w)
		for k: int in _land.size():
			if _huellen[k].has_point(p) and Geometry2D.is_point_in_polygon(p, _land[k]):
				return
		var m: float = bahn.get_center().y
		for f: Vector2i in KarteMeerZier.faecher(bahn):
			for k: int in _faecher.get(f, PackedInt32Array()):
				if KarteMeerZier.strecken_abstand(Vector2(bahn.position.x, m), Vector2(bahn.end.x, m), _kanten[k * 2],
						_kanten[k * 2 + 1]) <= BAHN_HALB + RESERVE:
					return
		wellen.append(Vector4(p.x, p.y, fposmod(i * 0.6180339887, 1.0) * TAU, 0.6 + 0.8 * fposmod(i * 0.4142135624, 1.0)))


## Ein Lauf nach der Platzwahl: erst der [Grund], dann die Wellen mit Abstand zu den Zeichen und die Brandung ohne Routen.
class Suche extends RefCounted:
	var grund: Grund = null
	## Wellen, deren ganze Bahn frei ist (wie [member Grund.wellen]).
	var wellen: Array[Vector4] = []
	## Je Rasterecke der Anteil der Brandung: 0 an Routen, sonst 1.
	var anteile: PackedColorArray = PackedColorArray()
	var _routen: PackedVector2Array = PackedVector2Array()
	var _baender: PackedVector2Array = PackedVector2Array()
	var _sperren: Array[Rect2] = []
	var _einheit: float = 1.0
	var _routen_abstand: Dictionary[Vector2i, float] = {}
	var _index: int = 0
	var _teil: int = 0

	## [param g] darf aus einem früheren Lauf stammen. [param routen] sind alle Routen, [param baender] die Mittellinien der
	## Bahnenbänder eigener Routen, [param sperren] Namen, Zahlen, Frachtpunkte, Marken und Kerben, alles im Referenzraum;
	## [param massstab] ist der Maßstab der Ruhe-Transformation (dp je Einheit).
	static func starten(g: Grund, routen: Array[PackedVector2Array], baender: Array[PackedVector2Array], sperren: Array[Rect2],
			massstab: float, w: KarteWerte) -> Suche:
		var s: Suche = Suche.new()
		s.grund = g
		s._einheit = 1.0 / massstab
		for r: PackedVector2Array in routen:
			s._routen.append_array(KarteMeerZier.stuecke(r, false))
		for r: PackedVector2Array in baender:
			s._baender.append_array(KarteMeerZier.stuecke(r, false))
		for r: Rect2 in sperren:
			s._sperren.append(r.grow(w.zier_luft * s._einheit))
		return s

	## Rechnet Stücke, bis [param budget_us] erreicht ist, mindestens eines. [param messgeraet] ist `func() -> int` in µs.
	func schritt(w: KarteWerte, budget_us: int, messgeraet: Callable) -> void:
		var beginn: int = messgeraet.call() as int
		while not fertig():
			_stueck(w)
			if (messgeraet.call() as int) - beginn >= budget_us:
				return

	## `true`, wenn alles gerechnet ist.
	func fertig() -> bool:
		return _teil >= 3

	func _stueck(w: KarteWerte) -> void:
		if not grund.fertig():
			grund.stueck(w)
			return
		# Eine Ecke zählt erst ab einer Zellendiagonale mehr als `zier_luft`: So ist jede Zelle, die näher an eine Route
		# reicht, an allen vier Ecken aus.
		var ab: float = w.zier_luft * _einheit + RASTER * sqrt(2.0) + RESERVE
		match _teil:
			0:
				if _index < grund.wellen.size():
					if _frei(grund.wellen[_index], w):
						wellen.append(grund.wellen[_index])
				else:
					_weiter()
					return
			1:
				if _index * 2 < _routen.size():
					KarteMeerZier.eintragen(_routen_abstand, _routen[_index * 2], _routen[_index * 2 + 1], ab + BLENDE * _einheit)
				else:
					_weiter()
					return
			2:
				anteile.resize(grund.punkte.size())
				anteile.fill(Color.WHITE)
				for e: Vector2i in _routen_abstand:
					if grund.ecken.has(e):
						anteile[grund.ecken[e]].a = clampf((_routen_abstand[e] - ab) / (BLENDE * _einheit), 0.0, 1.0)
				_weiter()
				return
		_index += 1

	func _weiter() -> void:
		_teil += 1
		_index = 0

	func _frei(welle: Vector4, w: KarteWerte) -> bool:
		var bahn: Rect2 = KarteMeerZier.bahn(Vector2(welle.x, welle.y), w)
		for r: Rect2 in _sperren:
			if r.intersects(bahn, true):
				return false
		var weit: float = (w.bahnenband * 0.5 + w.zier_luft) * _einheit + BAHN_HALB + RESERVE
		var grob: Rect2 = bahn.grow(weit)
		var m: float = bahn.get_center().y
		for i: int in range(0, _baender.size(), 2):
			var a: Vector2 = _baender[i]
			var b: Vector2 = _baender[i + 1]
			if grob.intersects(Rect2(a, Vector2.ZERO).expand(b), true) \
					and KarteMeerZier.strecken_abstand(Vector2(bahn.position.x, m), Vector2(bahn.end.x, m), a, b) < weit:
				return false
		return true


## Strecken (je zwei Punkte) aus jedem [constant JEDER]. Punkt von [param punkte]; [param geschlossen] verbindet Ende und
## Anfang.
static func stuecke(punkte: PackedVector2Array, geschlossen: bool) -> PackedVector2Array:
	var aus: PackedVector2Array = PackedVector2Array()
	var n: int = punkte.size()
	var letzter: int = n if geschlossen else n - 1
	var i: int = 0
	while i < letzter:
		var z: int = mini(i + JEDER, letzter)
		aus.append(punkte[i])
		aus.append(punkte[z % n])
		i = z
	return aus


## Trägt in [param ziel] je Rasterecke den kleinsten Abstand zur Strecke [param a]–[param b] ein, bis [param weit] Einheiten.
static func eintragen(ziel: Dictionary[Vector2i, float], a: Vector2, b: Vector2, weit: float) -> void:
	var r: Rect2 = Rect2(a, Vector2.ZERO).expand(b).grow(weit)
	for y: int in range(ceili(r.position.y / RASTER), floori(r.end.y / RASTER) + 1):
		for x: int in range(ceili(r.position.x / RASTER), floori(r.end.x / RASTER) + 1):
			var p: Vector2 = Vector2(x, y) * RASTER
			var d: float = p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b))
			var e: Vector2i = Vector2i(x, y)
			if d <= weit and d < (ziel.get(e, INF) as float):
				ziel[e] = d


## Suchzellen der Größe [constant FACH], die [param r] berührt.
static func faecher(r: Rect2) -> Array[Vector2i]:
	var aus: Array[Vector2i] = []
	for y: int in range(floori(r.position.y / FACH), floori(r.end.y / FACH) + 1):
		for x: int in range(floori(r.position.x / FACH), floori(r.end.x / FACH) + 1):
			aus.append(Vector2i(x, y))
	return aus


## Kleinster Abstand der Strecken [param a]–[param b] und [param c]–[param d].
static func strecken_abstand(a: Vector2, b: Vector2, c: Vector2, d: Vector2) -> float:
	var paar: PackedVector2Array = Geometry2D.get_closest_points_between_segments(a, b, c, d)
	return paar[0].distance_to(paar[1])


## Bahn einer Welle ab [param p] über alle Phasen in Einheiten: Länge und Drift, Hub und Strich.
static func bahn(p: Vector2, w: KarteWerte) -> Rect2:
	return Rect2(p.x, p.y - BAHN_HALB, w.wellen_laenge + w.wellen_drift, 2.0 * BAHN_HALB)


## Stand einer Welle mit Phase [param p] und Tempo [param s]: Drift in Einheiten (`x`) und Höhe −1 bis 1 (`y`). Die Drift
## beginnt je Hebung neu, wenn die Welle ganz unten und damit unsichtbar ist. Dieselbe Rechnung steht im Shader.
static func welle(phase: float, p: float, s: float, w: KarteWerte) -> Vector2:
	var winkel: float = TAU * phase / w.wellen_ms * s + p
	return Vector2(w.wellen_drift * fposmod(winkel / TAU + 0.25, 1.0), sin(winkel))


## Deckkraft einer Welle bei der Höhe [param hoehe].
static func wellen_alpha(hoehe: float, w: KarteWerte) -> float:
	return w.wellen_deckkraft * maxf(0.0, (hoehe - WELLE_AB) / (1.0 - WELLE_AB))


## Die zwei Säume der Brandung zur Phase [param phase]: halbe Breite in Einheiten (`x`) und Deckkraft (`y`). Der Shader malt
## je Stelle nur den stärkeren.
static func saeume(phase: float, w: KarteWerte) -> Array[Vector2]:
	var aus: Array[Vector2] = []
	for i: int in 2:
		var r: float = fposmod(phase / w.brandung_ms + float(i) * 0.5, 1.0)
		aus.append(Vector2(lerpf(w.brandung_b, SAUM_MIN, r) * 0.5, w.brandung_max * sin(PI * r)))
	return aus


func _init() -> void:
	name = "Meer"
	_brandung.name = "Brandung"
	_wellen_knoten.name = "Wellen"
	add_child(_brandung)
	add_child(_wellen_knoten)
	_brandung.draw.connect(_brandung_zeichnen)
	_wellen_knoten.draw.connect(_wellen_zeichnen)


## Setzt die Werte und legt die Shader an; einmal vor allem anderen.
func einrichten(w: KarteWerte) -> void:
	_werte = w
	_material_brandung = _material(SHADER_BRANDUNG, w)
	_material_wellen = _material(SHADER_WELLEN, w)
	_material_wellen.set_shader_parameter(&"drift", w.wellen_drift)
	_material_wellen.set_shader_parameter(&"hub", w.wellen_hub)
	_brandung.material = _material_brandung
	_wellen_knoten.material = _material_wellen


static func _material(code: String, w: KarteWerte) -> ShaderMaterial:
	var s: Shader = Shader.new()
	s.code = code
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = s
	m.set_shader_parameter(&"farbe", w.kueste)
	return m


## Übernimmt das Ergebnis der fertigen [param s]; `null` leert Wellen und Brandung.
func suche_setzen(s: Suche) -> void:
	_suche = s
	_wellen = []
	if s != null:
		_wellen = s.wellen
	_im_bild_schluessel = 0
	_brandung.queue_redraw()
	_wellen_knoten.queue_redraw()


## Stellt die Zier auf das Bild ein: Lage nach [param t], Phase [param phase] in ms, Anteil [param anteil] unter einer
## Abdeckung. Setzt nur, was sich geändert hat, denn jede Änderung löst ein Bild aus.
func anwenden(t: KarteTransform, phase: float, anteil: float, sichtbar: bool) -> void:
	if visible != sichtbar:
		visible = sichtbar
	if not sichtbar:
		return
	if position != t.versatz:
		position = t.versatz
	if scale.x != t.massstab:
		scale = Vector2.ONE * t.massstab
		_material_wellen.set_shader_parameter(&"strich", _werte.wellen_strich / t.massstab)
		_material_wellen.set_shader_parameter(&"pixel", 1.0 / t.massstab)
	if anteil != _deckkraft:
		_deckkraft = anteil
		_material_brandung.set_shader_parameter(&"deckkraft", anteil)
		_material_wellen.set_shader_parameter(&"deckkraft", anteil * _werte.wellen_deckkraft)
	if phase != _phase_ms:
		_phase_ms = phase
		var s: Array[Vector2] = saeume(phase, _werte)
		_material_brandung.set_shader_parameter(&"saum_a", s[0])
		_material_brandung.set_shader_parameter(&"saum_b", s[1])
		_material_wellen.set_shader_parameter(&"winkel", TAU * phase / _werte.wellen_ms)


## Gezeigte Phase in ms.
func phase_ms() -> float:
	return _phase_ms


## Gezeigter Anteil der Deckkraft (1 ohne Abdeckung).
func deckkraft() -> float:
	return _deckkraft


## `true`, wenn bei der Transformation [param t] eine Welle oder Brandung im Bild [param bild] (dp) liegt.
func im_bild(t: KarteTransform, bild: Rect2) -> bool:
	if _suche == null:
		return false
	var schluessel: int = hash([t.versatz, t.massstab, bild])
	if schluessel != _im_bild_schluessel:
		_im_bild_schluessel = schluessel
		_im_bild = _liegt_in(Rect2((bild.position - t.versatz) / t.massstab, bild.size / t.massstab))
	return _im_bild


func _liegt_in(r: Rect2) -> bool:
	for v: Vector4 in _wellen:
		if r.intersects(bahn(Vector2(v.x, v.y), _werte)):
			return true
	for i: int in _suche.grund.punkte.size():
		if _suche.anteile[i].a > 0.0 and r.has_point(_suche.grund.punkte[i]):
			return true
	return false


## Bahnen aller Wellen in Einheiten des Referenzraums; für Tests.
func wellen_bahnen() -> Array[Rect2]:
	var aus: Array[Rect2] = []
	for v: Vector4 in _wellen:
		aus.append(bahn(Vector2(v.x, v.y), _werte))
	return aus


## Zellen der Brandung in Einheiten des Referenzraums; mit [param nur_sichtbare] ohne die an Routen; für Tests.
func brandung_felder(nur_sichtbare: bool = false) -> Array[Rect2]:
	var aus: Array[Rect2] = []
	if _suche == null:
		return aus
	for i: int in _suche.grund.zellen.size():
		var hoechster: float = 0.0
		for k: int in 6:
			hoechster = maxf(hoechster, _suche.anteile[_suche.grund.indizes[i * 6 + k]].a)
		if hoechster > 0.0 or not nur_sichtbare:
			aus.append(Rect2(Vector2(_suche.grund.zellen[i]) * RASTER, Vector2.ONE * RASTER))
	return aus


func _brandung_zeichnen() -> void:
	if _suche != null and not _suche.grund.indizes.is_empty():
		RenderingServer.canvas_item_add_triangle_array(_brandung.get_canvas_item(), _suche.grund.indizes, _suche.grund.punkte,
				_suche.anteile, _suche.grund.abstaende)


# Alle Wellen in einem Aufruf: je Welle ein Band aus zwei Bögen, einer hinauf und einer hinab.
func _wellen_zeichnen() -> void:
	if _wellen.is_empty():
		return
	var punkte: PackedVector2Array = PackedVector2Array()
	var uv: PackedVector2Array = PackedVector2Array()
	var farben: PackedColorArray = PackedColorArray()
	var indizes: PackedInt32Array = PackedInt32Array()
	for v: Vector4 in _wellen:
		var n: int = punkte.size()
		for i: int in WELLE_PUNKTE:
			var q: float = float(i) / float(WELLE_PUNKTE - 1)
			var hoehe: float = 0.5 - 0.5 * sin(TAU * q)
			for seite: float in [0.0, 1.0]:
				punkte.append(Vector2(v.x + _werte.wellen_laenge * q, v.y))
				uv.append(Vector2(v.z, v.w))
				farben.append(Color(hoehe, 0.0, seite))
			if i > 0:
				var j: int = n + 2 * i
				indizes.append_array(PackedInt32Array([j - 2, j - 1, j, j, j - 1, j + 1]))
	RenderingServer.canvas_item_add_triangle_array(_wellen_knoten.get_canvas_item(), indizes, punkte, farben, uv)
