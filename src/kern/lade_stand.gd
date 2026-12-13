## Der gelesene Stand, den der Spielstand dem Kern für die Schritte 7 bis 11 der Ladereihenfolge
## übergibt (ADR-0002 §9, Story 049). Reine Werteklasse ohne Verhalten.
##
## VORLÄUFIG: Die Form ist die kerneigene Entsprechung zu [code]PlatzFormat.Abschnitt[/code]; der Kern
## kennt den Spielstand nicht (Architekturscan). Die Angleichung leistet spielstand/story-030.
class_name LadeStand
extends RefCounted


## Ein gelesener Abschnitt eines Systems: Version und Werte in Schreibreihenfolge.
class Abschnitt:
	extends RefCounted
	## Version, mit der der Abschnitt geschrieben wurde.
	var version: int = 0
	## Die Werte in der Reihenfolge des [AbschnittSchreiber].
	var werte: Array = []


	## Legt einen Abschnitt mit [param version_] und [param werte_] an.
	func _init(version_: int = 0, werte_: Array = []) -> void:
		version = version_
		werte = werte_


## Schlüssel des Systems (Text) auf [LadeStand.Abschnitt].
var abschnitte: Dictionary = {}
## Kopf des gewählten Platzes: Spielzeit, Regeldaten-Version, [code]journal_basis[/code].
var kopf: PlatzKopf = PlatzKopf.new()
## Erster Log-Index, den der Platz nicht mehr enthält.
var log_ende: int = 0
## Das Log des Platzes: genau [member log_ende] Kommandos, in Log-Index-Reihenfolge.
var log: Array[Kommando] = []
## Journal-Einträge aus Schritt 6; sie wirken erst nach dem Wechsel nach Nachholen.
var eintraege: Array[JournalWiedergabe.Eintrag] = []
## [code]func(log_index: int) -> void[/code]: Löschweg für beschädigte Einträge; darf leer sein.
var loeschen_ab: Callable = Callable()
## [code]func(lauf: EreignisLauf) -> void[/code]: reiht die gespeicherten Termine ein; darf leer sein.
## VORLÄUFIG, bis die Warteschlange im Platz steht.
var termine: Callable = Callable()
