## Leser der Darstellungsdaten (`weltkarte.json`; ADR-0004 Abschnitte 4 und 5, Stufe 6).
## Gehört nicht zu `Regeldaten` und geht nicht an den Kern. Nie blockierend: Ist ein Bogen oder
## die ganze Datei fehlerhaft, liefert der Leser für das Paar eine leere Bogenliste (Gerade), führt
## das Paar in `darstellungsfehler()` und legt einen Protokolleintrag an. Er liest nur und ändert
## weder Regeldaten noch Abdruck. Zahlen sind Strings und laufen über `Ganzzahl.lesen`.
##
## Aufbau der Datei: `{"haefen": [{"id", "karte_x", "karte_y", "namen_seite"}],
## "distanzen": [{"hafen_a", "hafen_b", "boegen": [{"a": P, "k": P, "b": P}]}]}` mit
## `P = {"x": "…", "y": "…"}`. Die Küstenlinien stehen in `kuesten.json` (`{"umrisse": [{"name", "stuecke": [{"a": P,
## "k": P, "b": P}]}]}`, Nachtrag 2026-12-22 zu ADR-0004 Abschnitt 1) und gehen über `kuesten()` an die Karte. Die Hausfarben stehen in
## `hausfarben.json` (`{"hausfarben": {"<schluessel>": "#RRGGBB"}}`) und gehen über `hausfarben()`
## als `HausfarbenLeser` an den Kern.
class_name Darstellung
extends RefCounted

## Art im Protokoll: Die Darstellungsdaten fehlen ganz oder sind kein Objekt.
const ART_FEHLT: StringName = &"darstellung_fehlt"
## Art im Protokoll: Ein Hafen oder ein Paar ist fehlerhaft (Feld fehlt, Typ, Bereich, Bogenzahl).
const ART_FEHLERHAFT: StringName = &"darstellung_fehlerhaft"
## Schlüssel eines Umrisses in [method kuesten]: Name der Landmasse (String).
const UMRISS_NAME: String = "name"
## Schlüssel eines Umrisses in [method kuesten]: Bézier-Stücke, je Stück `Array[Vector2i]` [A, K, B] in Karten-dp.
const UMRISS_STUECKE: String = "stuecke"

const _STUFE: int = 6
const _ABSCHNITT: StringName = &"darstellung"
const _MAX_BOEGEN: int = 2
const _SEITEN: Array[String] = ["land", "see"]
# Bereiche in dp (GDD Formeln, Kartenlänge): Endpunkte im Referenzraum, Kontrollpunkt weiter.
const _ENDE_X: Vector2i = Vector2i(0, 390)
const _ENDE_Y: Vector2i = Vector2i(0, 844)
const _KONTROLL_X: Vector2i = Vector2i(-250, 650)
const _KONTROLL_Y: Vector2i = Vector2i(-200, 1100)

var _lagen: Dictionary = {}
var _seiten: Dictionary = {}
var _boegen: Dictionary = {}
var _fehler: Array[Vector2i] = []
var _protokoll: Array[Verstoss] = []
var _hausfarben: HausfarbenLeser = null
var _hausfarben_protokoll: Array[Verstoss] = []
var _kuesten: Array = []
var _kuesten_protokoll: Array[Verstoss] = []


## Liest `roh` (Text von `weltkarte.json`) gegen die Häfen und Paare von `welt`. Jeder Fehler
## bleibt lokal; die Eingaben ändert der Aufruf nicht. `hausfarben_roh` ist der Text von
## `hausfarben.json`; ein leerer Text gilt als fehlende Datei (jeder Schlüssel ergibt `""`). `kuesten_roh` ist der Text
## von `kuesten.json`; ein leerer Text gilt als fehlende Datei (`kuesten()` leer, Eintrag in `kuesten_protokoll()`).
static func aus_text(roh: String, welt: WeltLeser, hausfarben_roh: String = "", kuesten_roh: String = "") -> Darstellung:
	var d: Darstellung = Darstellung.new()
	d._hausfarben = HausfarbenLeser.aus_text(hausfarben_roh, d._hausfarben_protokoll)
	d._kuesten_lesen(kuesten_roh)
	var json: JSON = JSON.new()
	var wurzel: Variant = json.data if json.parse(roh) == OK else null
	if not (wurzel is Dictionary):
		d._protokoll.append(Verstoss.neu(_STUFE, ART_FEHLT, _ABSCHNITT))
		d._fehler = welt.distanz_paare()
		return d
	var w: Dictionary = wurzel as Dictionary
	d._haefen_lesen(w.get("haefen"), welt)
	d._paare_lesen(w.get("distanzen"), welt)
	return d


## Hat der Hafen eine gültige Lage? Ohne Lage erscheint er nicht auf der Karte.
func hat_lage(hafen: int) -> bool:
	return _lagen.has(hafen)


## Lage des Hafens in dp; `Vector2i.ZERO` ohne Lage (vorher `hat_lage` fragen).
func lage(hafen: int) -> Vector2i:
	return _lagen.get(hafen, Vector2i.ZERO)


## Seite des Namens (`&"land"` oder `&"see"`); `&""` ohne gültigen Eintrag.
func namen_seite(hafen: int) -> StringName:
	return _seiten.get(hafen, &"")


## Bögen des Paars, je Bogen `Array[Vector2i]` [A, K, B]. Leer heißt Gerade (auch bei Fehler).
## Die Reihenfolge der Häfen ist gleich. Frische Kopie.
func boegen(hafen_a: int, hafen_b: int) -> Array:
	var liste: Array = _boegen.get(_paar(hafen_a, hafen_b), [])
	var kopie: Array = []
	for b: Array in liste:
		var punkte: Array[Vector2i] = []
		punkte.assign(b)
		kopie.append(punkte)
	return kopie


## Schmale Teilsicht der Hausfarben für den Kern (ADR-0004 Abschnitt 4). Immer gültig, auch ohne Datei.
func hausfarben() -> HausfarbenLeser:
	return _hausfarben


## Protokolleinträge der Stufe 6 zu `hausfarben.json` (Art `ART_FEHLT` oder `ART_FEHLERHAFT`,
## Kennung `hausfarben` oder der Schlüssel). Getrennt vom Protokoll der Karte. Frische Kopie.
func hausfarben_protokoll() -> Array[Verstoss]:
	return _hausfarben_protokoll.duplicate()


## Küstenlinien (Umrisse der Landmassen) als frische Kopie: je Umriss ein Dictionary mit [constant UMRISS_NAME] (String)
## und [constant UMRISS_STUECKE] (Array der Stücke, je Stück `Array[Vector2i]` [A, K, B] in Karten-dp). Leer, wenn
## `kuesten.json` fehlt oder fehlerhaft ist; ein fehlerhafter Umriss fehlt allein. Ob ein Umriss geschlossen und
## überschneidungsfrei ist, prüft das Bauwerkzeug, nicht dieser Leser. Die Karte liest Küste und Land nur hierüber.
func kuesten() -> Array:
	var kopie: Array = []
	for u: Dictionary in _kuesten:
		var stuecke: Array = []
		for s: Array in u[UMRISS_STUECKE] as Array:
			var punkte: Array[Vector2i] = []
			punkte.assign(s)
			stuecke.append(punkte)
		kopie.append({UMRISS_NAME: String(u[UMRISS_NAME]), UMRISS_STUECKE: stuecke})
	return kopie


## Protokolleinträge der Stufe 6 zu `kuesten.json` (Art `ART_FEHLT`, Feld `kuesten`; oder `ART_FEHLERHAFT`, Feld
## `kuesten`, Kennung gleich dem Namen des Umrisses). Getrennt vom Protokoll der Weltkarte, wie die Hausfarben. Frische Kopie.
func kuesten_protokoll() -> Array[Verstoss]:
	return _kuesten_protokoll.duplicate()


## Paare (x = `hafen_a`, y = `hafen_b`) mit fehlerhaften Darstellungsdaten. Frische Kopie.
func darstellungsfehler() -> Array[Vector2i]:
	return _fehler.duplicate()


## Protokolleinträge der Stufe 6 (Art `ART_FEHLT` oder `ART_FEHLERHAFT`, Kennung `id` oder `a:b`).
func protokoll() -> Array[Verstoss]:
	return _protokoll.duplicate()


static func _paar(a: int, b: int) -> Vector2i:
	return Vector2i(mini(a, b), maxi(a, b))


func _kuesten_lesen(roh: String) -> void:
	var json: JSON = JSON.new()
	var wurzel: Variant = json.data if roh != "" and json.parse(roh) == OK else null
	if not (wurzel is Dictionary) or not ((wurzel as Dictionary).get("umrisse") is Array):
		_kuesten_protokoll.append(Verstoss.neu(_STUFE, ART_FEHLT, _ABSCHNITT, &"kuesten"))
		return
	for e: Variant in (wurzel as Dictionary)["umrisse"] as Array:
		var umriss: Variant = _umriss_lesen(e)
		if umriss == null:
			var name: Variant = (e as Dictionary).get(UMRISS_NAME) if e is Dictionary else null
			_kuesten_protokoll.append(Verstoss.neu(_STUFE, ART_FEHLERHAFT, _ABSCHNITT, &"kuesten",
					name as String if name is String else ""))
		else:
			_kuesten.append(umriss)


# Ein Umriss oder null bei einem Feld-, Typ- oder Bereichsfehler. Punkte dürfen über den Kartenrand reichen (Bereich der
# Kontrollpunkte), denn ein Umriss schließt außerhalb des Bildes (GDD Weltdaten, Küstenlinien).
func _umriss_lesen(roh: Variant) -> Variant:
	if not (roh is Dictionary):
		return null
	var name: Variant = (roh as Dictionary).get(UMRISS_NAME)
	var liste: Variant = (roh as Dictionary).get(UMRISS_STUECKE)
	if not (name is String) or (name as String).is_empty() or not (liste is Array) or (liste as Array).is_empty():
		return null
	var stuecke: Array = []
	for s: Variant in liste as Array:
		if not (s is Dictionary):
			return null
		var a: Variant = _punkt((s as Dictionary).get("a"), _KONTROLL_X, _KONTROLL_Y)
		var k: Variant = _punkt((s as Dictionary).get("k"), _KONTROLL_X, _KONTROLL_Y)
		var b: Variant = _punkt((s as Dictionary).get("b"), _KONTROLL_X, _KONTROLL_Y)
		if a == null or k == null or b == null:
			return null
		var punkte: Array[Vector2i] = [a as Vector2i, k as Vector2i, b as Vector2i]
		stuecke.append(punkte)
	return {UMRISS_NAME: name as String, UMRISS_STUECKE: stuecke}


func _haefen_lesen(roh: Variant, welt: WeltLeser) -> void:
	var je_id: Dictionary = {}
	var doppelt: Dictionary = {}
	if roh is Array:
		for e: Variant in roh as Array:
			if e is Dictionary:
				var id: GanzzahlErgebnis = Ganzzahl.lesen((e as Dictionary).get("id"))
				if id.ok and je_id.has(id.wert):
					doppelt[id.wert] = true
				if id.ok:
					je_id[id.wert] = e
	for hafen: int in welt.haefen():
		var ok: bool = je_id.has(hafen) and not doppelt.has(hafen) and _hafen_eintragen(hafen, je_id[hafen] as Dictionary)
		if not ok:
			_protokoll.append(Verstoss.neu(_STUFE, ART_FEHLERHAFT, _ABSCHNITT, &"haefen", str(hafen)))


func _hafen_eintragen(hafen: int, e: Dictionary) -> bool:
	var x: GanzzahlErgebnis = Ganzzahl.lesen(e.get("karte_x"))
	var y: GanzzahlErgebnis = Ganzzahl.lesen(e.get("karte_y"))
	var seite: Variant = e.get("namen_seite")
	if not (x.ok and y.ok and seite is String and _SEITEN.has(seite)):
		return false
	if not (_im(x.wert, _ENDE_X) and _im(y.wert, _ENDE_Y)):
		return false
	_lagen[hafen] = Vector2i(x.wert, y.wert)
	_seiten[hafen] = StringName(seite as String)
	return true


func _paare_lesen(roh: Variant, welt: WeltLeser) -> void:
	var je_paar: Dictionary = {}
	var doppelt: Dictionary = {}
	if roh is Array:
		for e: Variant in roh as Array:
			if not (e is Dictionary):
				continue
			var a: GanzzahlErgebnis = Ganzzahl.lesen((e as Dictionary).get("hafen_a"))
			var b: GanzzahlErgebnis = Ganzzahl.lesen((e as Dictionary).get("hafen_b"))
			if not (a.ok and b.ok):
				continue
			var p: Vector2i = _paar(a.wert, b.wert)
			if je_paar.has(p):
				doppelt[p] = true
			je_paar[p] = e
	for p: Vector2i in welt.distanz_paare():
		var gelesen: Variant = null
		if je_paar.has(p) and not doppelt.has(p):
			gelesen = _boegen_lesen((je_paar[p] as Dictionary).get("boegen"))
		if gelesen == null:
			_fehler.append(p)
			_protokoll.append(Verstoss.neu(_STUFE, ART_FEHLERHAFT, _ABSCHNITT, &"boegen", "%d:%d" % [p.x, p.y]))
		else:
			_boegen[p] = gelesen


# Liste der Bögen oder null bei einem Fehler. Ein Paar hat einen oder zwei Bögen (GDD Regel 11);
# eine gerade Strecke ist ein Bogen mit `k` gleich `a`. Eine leere Liste in der Datei ist fehlerhaft.
func _boegen_lesen(roh: Variant) -> Variant:
	if not (roh is Array) or (roh as Array).is_empty() or (roh as Array).size() > _MAX_BOEGEN:
		return null
	var liste: Array = []
	for b: Variant in roh as Array:
		if not (b is Dictionary):
			return null
		var a: Variant = _punkt((b as Dictionary).get("a"), _ENDE_X, _ENDE_Y)
		var k: Variant = _punkt((b as Dictionary).get("k"), _KONTROLL_X, _KONTROLL_Y)
		var e: Variant = _punkt((b as Dictionary).get("b"), _ENDE_X, _ENDE_Y)
		if a == null or k == null or e == null:
			return null
		var punkte: Array[Vector2i] = [a as Vector2i, k as Vector2i, e as Vector2i]
		liste.append(punkte)
	return liste


func _punkt(roh: Variant, bx: Vector2i, by: Vector2i) -> Variant:
	if not (roh is Dictionary):
		return null
	var x: GanzzahlErgebnis = Ganzzahl.lesen((roh as Dictionary).get("x"))
	var y: GanzzahlErgebnis = Ganzzahl.lesen((roh as Dictionary).get("y"))
	if not (x.ok and y.ok and _im(x.wert, bx) and _im(y.wert, by)):
		return null
	return Vector2i(x.wert, y.wert)


static func _im(wert: int, grenzen: Vector2i) -> bool:
	return wert >= grenzen.x and wert <= grenzen.y
