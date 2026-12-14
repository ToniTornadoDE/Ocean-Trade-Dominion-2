## Bauschalter des Kerns (ADR-0001 Entscheidung 1 und Key Interfaces, ADR-0008 §6 und §7).
##
## Der Kern erfährt nur über dieses Objekt, ob ein Testbau oder Messbau läuft;
## die Abfrage des Feature-Tags ist im Kern verboten. Host bzw. Testgerüst erzeugen es, setzen die
## Felder, rufen einfrieren() (der Kern tut das in Kern._init) und übergeben dieselbe
## Instanz an Kern und Fachsysteme, die sie nur lesen.
##
## Nur lesbar nach dem Start: nach einfrieren() ist jede Zuweisung an testbau oder
## messbau wirkungslos (der Setter verwirft sie ohne Fehlermeldung). Es gibt keinen Weg zurück.
##
## testbau und messbau zugleich sind ein Programmfehler: ist_gueltig() liefert false,
## und Kern._init (Story 013) bricht den Start darauf ab.
class_name KernEinstellungen
extends RefCounted

## Setzt nur das Testgerüst; der Host übergibt immer false (ADR-0008 §6).
var testbau: bool = false:
	set(wert):
		if not _eingefroren:
			testbau = wert

## Setzt der Host aus dem Feature-Tag messbau; das Testgerüst nur mit testbau = false (ADR-0008 §7).
var messbau: bool = false:
	set(wert):
		if not _eingefroren:
			messbau = wert

## Setzt Golden-Run- und CI-Bau: Das Log des Platzes bleibt ab dem ersten Eintrag vollständig (GDD Regel 14,
## `log_voll`). Der Spielerbetrieb lässt es false. Der Kern übernimmt den Wert in [member Kern.log_voll].
var log_voll: bool = false:
	set(wert):
		if not _eingefroren:
			log_voll = wert

var _eingefroren: bool = false


## Die Einstellungen des Golden-Run-Baus (Story simulationskern/043): Testbau mit vollem Log.
static func golden_run() -> KernEinstellungen:
	var e: KernEinstellungen = KernEinstellungen.new()
	e.testbau = true
	e.log_voll = true
	return e


## Friert die Werte ein. Wiederholter Aufruf ist ohne Wirkung.
func einfrieren() -> void:
	_eingefroren = true


## Gibt true zurück, sobald einfrieren() gerufen wurde.
func ist_eingefroren() -> bool:
	return _eingefroren


## Gibt false zurück, wenn testbau und messbau zugleich gesetzt sind (Programmfehler, Start scheitert).
func ist_gueltig() -> bool:
	return not (testbau and messbau)
