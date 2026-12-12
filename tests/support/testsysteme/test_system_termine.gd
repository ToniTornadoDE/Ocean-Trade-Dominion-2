## Testsystem, das Ereignisse bei vorgegebenen Zeiten plant (Story 011).
##
## Die Zeiten gibt der Test vor; das System kennt weder Uhr noch Warteschlange. Der Kern oder
## der Test liest [method geplante_ereignisse] und reiht sie ein. Behandelte Ereignisse werden
## gezählt. Abschnitt: [code]behandelt_anzahl[/code], dann die Liste der Zeiten.
class_name TestSystemTermine
extends TestSystemBasis

## Anzahl der behandelten Ereignisse; steht im Abschnitt.
var behandelt_anzahl: int = 0
## Die behandelten Ereignisse in Eingangsreihenfolge (nur Beobachtung, nicht im Abschnitt).
var behandelt: Array[Ereignis] = []

var _art: StringName
var _zeiten: Array[int] = []


## [param art] ist die einzige Ereignisart, [param zeiten] die Zeiten (Sekunden) in der Reihenfolge,
## in der sie geplant werden.
func _init(schluessel_: StringName, art: StringName, zeiten: Array[int], version_: int = 1) -> void:
	super._init(schluessel_, version_)
	_art = art
	_zeiten = zeiten.duplicate()


## Je vorgegebener Zeit ein Ereignis mit [code]nummer[/code] = Index, in vorgegebener Reihenfolge.
func geplante_ereignisse() -> Array[Ereignis]:
	var liste: Array[Ereignis] = []
	for i: int in _zeiten.size():
		var ereignis: Ereignis = Ereignis.new()
		ereignis.zeit = _zeiten[i]
		ereignis.art = _art
		ereignis.nummer = i
		liste.append(ereignis)
	return liste


func ereignisarten() -> Array[StringName]:
	return [_art]


func ereignis_behandeln(ereignis: Ereignis) -> void:
	behandelt.append(ereignis)
	behandelt_anzahl += 1


func abschnitt_schreiben(schreiber: AbschnittSchreiber) -> void:
	schreiber.ganzzahl(behandelt_anzahl)
	schreiber.liste(_zeiten)


func abschnitt_lesen(leser: AbschnittLeser, version_: int) -> bool:
	if version_ > _version:
		return false
	var anzahl: int = leser.ganzzahl()
	var roh: Array = leser.liste()
	if not leser.ok() or not leser.am_ende():
		return false
	var zeiten: Array[int] = []
	for wert: Variant in roh:
		if typeof(wert) != TYPE_INT:
			return false
		zeiten.append(wert)
	behandelt_anzahl = anzahl
	_zeiten = zeiten
	return true


func kopieren() -> Fachsystem:
	var kopie: TestSystemTermine = TestSystemTermine.new(_schluessel, _art, _zeiten, _version)
	kopie.behandelt_anzahl = behandelt_anzahl
	kopie.zustandswert = zustandswert
	kopie._fehler = _fehler
	return kopie
