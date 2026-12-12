## Testsystem, das Kommandos annimmt oder ablehnt (Story 011).
##
## Kommando [constant ART_A] wird mit [constant GRUND_ABGELEHNT] abgelehnt, [constant ART_B]
## angenommen und liefert eine [Wirkung] über den eingestellten Betrag. Jede andere Art lehnt es
## mit [constant GRUND_UNBEKANNT] ab. Abschnitt: [code]angewendet_anzahl[/code].
class_name TestSystemKommandos
extends TestSystemBasis

## Kommandoart, die immer abgelehnt wird.
const ART_A: StringName = &"test_kommando_a"
## Kommandoart, die immer angenommen wird.
const ART_B: StringName = &"test_kommando_b"
## Ablehnungsgrund von [constant ART_A].
const GRUND_ABGELEHNT: StringName = &"test_abgelehnt"
## Ablehnungsgrund einer fremden Art.
const GRUND_UNBEKANNT: StringName = &"test_unbekannte_art"
## Betrag der Wirkung von [constant ART_B], wenn der Test keinen anderen vorgibt.
const STANDARD_BETRAG: int = 100

## Anzahl angewendeter, angenommener Kommandos; steht im Abschnitt.
var angewendet_anzahl: int = 0

var _betrag: int


## [param betrag] ist der gezahlte Betrag der Wirkung von [constant ART_B].
func _init(schluessel_: StringName, betrag: int = STANDARD_BETRAG, version_: int = 1) -> void:
	super._init(schluessel_, version_)
	_betrag = betrag


func kommandoarten() -> Array[StringName]:
	return [ART_A, ART_B]


func kommando_pruefen(kommando: Kommando) -> PruefErgebnis:
	var ergebnis: PruefErgebnis = PruefErgebnis.new()
	if kommando.art == ART_B:
		ergebnis.angenommen = true
	elif kommando.art == ART_A:
		ergebnis.grund = GRUND_ABGELEHNT
	else:
		ergebnis.grund = GRUND_UNBEKANNT
	return ergebnis


func kommando_anwenden(kommando: Kommando) -> Wirkung:
	var wirkung: Wirkung = Wirkung.new()
	if not kommando_pruefen(kommando).angenommen:
		return wirkung
	angewendet_anzahl += 1
	wirkung.betrag = _betrag
	return wirkung


func abschnitt_schreiben(schreiber: AbschnittSchreiber) -> void:
	schreiber.ganzzahl(angewendet_anzahl)


func abschnitt_lesen(leser: AbschnittLeser, version_: int) -> bool:
	if version_ > _version:
		return false
	var anzahl: int = leser.ganzzahl()
	if not leser.ok() or not leser.am_ende():
		return false
	angewendet_anzahl = anzahl
	return true


func kopieren() -> Fachsystem:
	var kopie: TestSystemKommandos = TestSystemKommandos.new(_schluessel, _betrag, _version)
	kopie.angewendet_anzahl = angewendet_anzahl
	kopie.zustandswert = zustandswert
	kopie._fehler = _fehler
	return kopie
