## Abgleich der Kinder eines Panels mit dem nächsten Bild, ohne bestehende Knoten zu ersetzen (EO Stories 017, 018;
## ADR-0007 §2: je Bild ein neuer Snapshot).
##
## Ein Panel, das je Snapshot neu zeichnet, darf seine Knöpfe nicht neu anlegen: Ein Tipp dauert mehrere Bilder, und ein
## entfernter Knopf bekommt das Loslassen nicht mehr (`pressed` bleibt aus, der Fokus geht verloren). Der Abgleich holt
## jedes Kind über seinen Knotennamen, legt nur fehlende an, hält die Reihenfolge der Aufrufe und entfernt am Ende die
## nicht geholten.
##
## Ablauf je Zeichnen: `KnotenAbgleich.new(eltern)`, je Kind [method label], [method knopf] oder [method kasten], dann
## [method fertig].
class_name KnotenAbgleich
extends RefCounted

var _eltern: Node
var _platz: int = 0


## [param eltern] ist der Knoten, dessen Kinder abgeglichen werden.
func _init(eltern: Node) -> void:
	_eltern = eltern


## Das [Label] mit dem Namen [param knoten] an der nächsten Stelle; neu, wenn es fehlt.
func label(knoten: String) -> Label:
	var l: Label = _vorhanden(knoten) as Label
	if l == null:
		l = Label.new()
		_anlegen(l, knoten)
	_einreihen(l)
	return l


## Der [Button] mit dem Namen [param knoten] an der nächsten Stelle; neu, wenn er fehlt. [param ruf] ersetzt den
## bisherigen Empfänger von `pressed`, damit ein Tipp immer mit den Werten des letzten Bildes wirkt.
func knopf(knoten: String, ruf: Callable) -> Button:
	var b: Button = _vorhanden(knoten) as Button
	if b == null:
		b = Button.new()
		_anlegen(b, knoten)
	for v: Dictionary in b.pressed.get_connections():
		b.pressed.disconnect(v["callable"])
	b.pressed.connect(ruf)
	_einreihen(b)
	return b


## Der [BoxContainer] mit dem Namen [param knoten] an der nächsten Stelle, senkrecht bei [param senkrecht]; neu, wenn
## er fehlt. Seine Kinder gleicht ein eigener Abgleich ab.
func kasten(knoten: String, senkrecht: bool) -> BoxContainer:
	var k: BoxContainer = _vorhanden(knoten) as BoxContainer
	if k == null:
		k = BoxContainer.new()
		k.vertical = senkrecht
		_anlegen(k, knoten)
	_einreihen(k)
	return k


## Der [RollBereich] mit dem Namen [param knoten] an der nächsten Stelle mit [param abstand] zwischen seinen Zeilen; neu,
## wenn er fehlt. Seinen Inhalt ([method RollBereich.inhalt]) gleicht ein eigener Abgleich ab.
func rolle(abstand: int, knoten: String = "Rolle") -> RollBereich:
	var r: RollBereich = _vorhanden(knoten) as RollBereich
	if r == null:
		r = RollBereich.new(abstand)
		_anlegen(r, knoten)
	_einreihen(r)
	return r


## Der Knoten mit dem Namen [param knoten] an der nächsten Stelle; fehlt er, baut ihn [param bauen] (`func() -> Node`).
func eigener(knoten: String, bauen: Callable) -> Node:
	var k: Node = _vorhanden(knoten)
	if k == null:
		k = bauen.call()
		_anlegen(k, knoten)
	_einreihen(k)
	return k


## Entfernt alle Kinder, die seit dem Anlegen dieses Abgleichs nicht geholt wurden.
func fertig() -> void:
	while _eltern.get_child_count() > _platz:
		var kind: Node = _eltern.get_child(_platz)
		_eltern.remove_child(kind)
		kind.queue_free()


func _vorhanden(knoten: String) -> Node:
	return _eltern.get_node_or_null(NodePath(knoten))


func _anlegen(kind: Node, knoten: String) -> void:
	kind.name = knoten
	_eltern.add_child(kind)


func _einreihen(kind: Node) -> void:
	if kind.get_index() != _platz:
		_eltern.move_child(kind, _platz)
	_platz += 1
