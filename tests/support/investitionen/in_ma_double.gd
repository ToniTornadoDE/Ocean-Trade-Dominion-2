## `MA-Double` von Investitionen und Netzstile (Story investitionen/004): eine Testmaßnahme mit Eingriffs-ID ohne
## Kosten. Das Kommando `test_massnahme` wird angenommen, hat keine Kosten und keine Wirkung außer dem Zähler im
## Abschnitt; die Eingriffs-ID vergibt der Kern. Die Stelle der Systemordnung wählt der Test (Standard `fracht`).
extends TestSystemBasis

## Kommandoart der Testmaßnahme.
const ART: StringName = &"test_massnahme"

## Besitzer und Eingriffs-ID der angewendeten Kommandos in Reihenfolge (Beobachtung).
var angewendet: Array[Dictionary] = []


## [param schluessel_] ist die Stelle der Systemordnung, die das Double belegt.
func _init(schluessel_: StringName = &"fracht", version_: int = 1) -> void:
	super._init(schluessel_, version_)


func kommandoarten() -> Array[StringName]:
	return [ART]


func kommando_pruefen(kommando: Kommando) -> PruefErgebnis:
	var e: PruefErgebnis = PruefErgebnis.new()
	e.angenommen = kommando.art == ART
	if not e.angenommen:
		e.grund = &"test_unbekannte_art"
	return e


func kommando_anwenden(kommando: Kommando) -> Wirkung:
	if kommando.art == ART:
		angewendet.append({&"besitzer": kommando.besitzer, &"eingriff_id": kommando.eingriff_id})
		zustandswert += 1
	return Wirkung.new()


func kopieren() -> Fachsystem:
	var kopie: Object = (get_script() as GDScript).new(_schluessel, _version)
	kopie.zustandswert = zustandswert
	kopie.angewendet = angewendet.duplicate(true)
	return kopie
