## Lesesicht von Engpass im [LesesichtRegister] (Engpass Story 036 und Brennpunkte Story 020; ADR-0005 §3 und §8).
##
## Die Sichten von Engpass brauchen Parameter ([EngpassBesitzerSicht] den Besitzer, [EngpassPaarSicht] Besitzer
## und Hafen), der Hook [method Fachsystem.lesesicht] hat aber keine. Diese Fassade hält das Modul und baut bei
## jedem Aufruf von [method besitzer_sicht] und [method paar_sicht] die Sicht neu: kein Zwischenspeicher,
## kein Schreiben, keine Fehlermeldung außer der fehlenden Fracht-Sicht (siehe [method Engpass.paar_sicht]).
## Die Fassade gilt nur bis zum Ende des Aufrufs, in dem das Register sie lieferte; der Aufrufer legt sie nicht ab.
class_name EngpassRegisterLesesicht
extends Lesesicht

var _haus: Engpass


## [param haus] ist das Modul des Verlaufs, dem das Register gehört.
func _init(haus: Engpass) -> void:
	_haus = haus


## Sicht je Besitzer: Grundsätze und Engpassliste, zum Stand des Verlaufs, neu gebaut.
func besitzer_sicht(besitzer: int) -> EngpassBesitzerSicht:
	return _haus.besitzer_sicht(besitzer)


## Sicht je (Besitzer, Hafen): Kai, Stau, Bremse und Last, zum Stand des Verlaufs, neu gebaut.
func paar_sicht(besitzer: int, hafen: int) -> EngpassPaarSicht:
	return _haus.paar_sicht(besitzer, hafen)


## Nur die Kaizahl von [param besitzer] an [param hafen], gleich `paar_sicht(…).kais`. Sie liest keine fremde Lesesicht;
## wer viele Häfen abfragt und nur die Kais braucht, nimmt sie statt [method paar_sicht].
func kais(besitzer: int, hafen: int) -> int:
	return _haus.kais_von(besitzer, hafen)
