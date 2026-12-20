## `KI-Double` von Investitionen und Netzstile (Story investitionen/004): belegt die Stelle `ki` und sendet zu
## vorgegebenen Sekunden je ein Kommando als Besitzer 2 über den [KommandoPort] (Eingriffs-ID 0). Je Sekunde der
## Liste plant es ein Ereignis `ki_double_zug`; das Ereignis mit Nummer i sendet Kommando i. Zwei gleiche Sekunden
## ergeben zwei Kommandos in einer Sekunde (der Fehlerfall aus GDD AC-10).
extends TestSystemTermine

## Ereignisart des Doubles.
const ART: StringName = &"ki_double_zug"
## Besitzer der Kommandos (KI-Reederei).
const BESITZER: int = 2

## Gesendete Ergebnisse in Reihenfolge (Beobachtung).
var ergebnisse: Array[PruefErgebnis] = []

var _port: KommandoPort = null
var _kommandos: Array[Kommando] = []


## [param port] nimmt die Kommandos an; [param kommandos] tragen ihre Sekunde in `zeitstempel`.
func _init(port: KommandoPort, kommandos: Array[Kommando], version_: int = 1) -> void:
	var zeiten: Array[int] = []
	for k: Kommando in kommandos:
		zeiten.append(k.zeitstempel)
	super._init(&"ki", ART, zeiten, version_)
	_port = port
	_kommandos = kommandos.duplicate()


## Verdrahtet auf einen anderen Port, etwa den eines Forks.
func port_setzen(port: KommandoPort) -> void:
	_port = port


func fork_verdrahten(port: KommandoPort) -> void:
	_port = port


func ereignis_behandeln(ereignis: Ereignis) -> void:
	super.ereignis_behandeln(ereignis)
	if ereignis.art != ART or ereignis.nummer < 0 or ereignis.nummer >= _kommandos.size():
		return
	var vorlage: Kommando = _kommandos[ereignis.nummer]
	var k: Kommando = Kommando.new()
	k.zeitstempel = ereignis.zeit
	k.besitzer = BESITZER
	k.art = vorlage.art
	k.nutzdaten = vorlage.nutzdaten.duplicate(true)
	k.eingriff_id = 0
	ergebnisse.append(_port.kommando_senden(k))


func kopieren() -> Fachsystem:
	var kopie: Object = (get_script() as GDScript).new(_port, _kommandos, _version)
	kopie.behandelt_anzahl = behandelt_anzahl
	kopie.zustandswert = zustandswert
	return kopie
