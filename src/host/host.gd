## Wurzelknoten der Hauptszene und Besitzer der Hauptschleife (ADR-0003 §2).
##
## Der Host ruft in [method _process] genau einmal [method Kern.bild] auf und ist der einzige Knoten,
## der das tut. Seine [member Node.process_priority] liegt unter der jedes Darstellungsknotens, damit
## die Kern-Scheibe eines Bildes vor der Darstellung läuft und diese den Snapshot dieses Bildes liest.
## `application/run/low_processor_mode=true` steht dauerhaft in `project.godot`.
##
## Schleifenreihenfolge (ADR-0003, Diagramm): Takt messen, Budget, [code]Kern.bild()[/code]. Die Schritte
## Sichtbarkeit und Lücke, Drossel-Fenster, Fristen und Leerlauf ergänzen die Stories 012 bis 017 an
## den mit "Platz für Story" markierten Stellen.
##
## Verdrahtung von Kern, Ports und Spielstand ist Story 009: Bis [method verdrahten] gerufen wurde,
## tut [method _process] nichts.
class_name Host
extends Node

## Priorität des Hosts. Darstellungsknoten behalten die Standardpriorität 0 oder höher.
const HOST_PRIORITAET: int = -1000

var _kern: Kern
var _scheiben: HostScheiben
## Zeitstempel der vorigen Iteration in Mikrosekunden; -1 bis zur ersten Iteration.
var _letzter_takt_us: int = -1


func _init() -> void:
	process_priority = HOST_PRIORITAET


## Übergibt Kern und Scheiben. [param kern] und [param scheiben] dürfen nicht `null` sein; die
## Scheiben sind dieselbe Instanz, die der Kern als [ScheibenPort] erhielt.
func verdrahten(kern: Kern, scheiben: HostScheiben) -> void:
	assert(kern != null and scheiben != null, "Host braucht Kern und HostScheiben")
	_kern = kern
	_scheiben = scheiben
	_letzter_takt_us = -1


## Meldet Zusatzkosten in Mikrosekunden für das nächste Bild (ADR-0003 §4; Darstellung, ADR-0007).
## Die Meldung greift im nächsten [method Kern.bild]. Der Host schließt sein Bild gleich nach
## [code]Kern.bild()[/code] ab; die Darstellung läuft danach und meldet damit für das Bild danach.
## Vor [method verdrahten] geht die Meldung verloren.
func bildkosten_anmelden(us: int) -> void:
	if _scheiben != null:
		_scheiben.bildkosten_anmelden(us)


## Meldet, ob das nächste Bild zeichnet ([code]true[/code]: `render_us`, sonst `render_leer_us`).
## Gilt wie [method bildkosten_anmelden] für das nächste Bild.
func zeichnen_angekuendigt(ja: bool) -> void:
	if _scheiben != null:
		_scheiben.zeichnen_angekuendigt(ja)


func _process(_delta: float) -> void:
	if _kern == null or _scheiben == null:
		return
	_takt_messen()
	# Platz für Story 013 bis 015: Sichtbarkeit und Lücke; Story 016 und 017: Drossel-Fenster.
	_kern_scheibe()
	# Platz für Story 014: Fristen; Story 012: arbeit_offen und Engine.max_fps.


## Meldet den Abstand zur vorigen Iteration an [HostScheiben]; das stößt dort die Auswertung der
## Überzugsregel alle 60 Abstände an. Die erste Iteration meldet nichts.
func _takt_messen() -> void:
	var jetzt_us: int = _scheiben.messen_us()
	if _letzter_takt_us >= 0:
		_scheiben.abstand_melden(jetzt_us - _letzter_takt_us)
	_letzter_takt_us = jetzt_us


## Genau ein [method Kern.bild] je Iteration, danach endet das Bild für die Scheiben.
func _kern_scheibe() -> void:
	_kern.bild()
	_scheiben.bild_abschliessen()
