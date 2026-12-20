## Wirtschaft für die Logic-ACs von Investitionen und Netzstile (Story investitionen/004): schreibt `kauf_pruefen` und
## `kauf_buchen` in das gemeinsame Aufrufprotokoll und führt eine einfache Kasse je Besitzer. Keine Fachlogik von
## Wirtschaft: `kauf_pruefen` ist wahr, wenn die Kasse reicht; `kauf_buchen` zieht den Betrag ab und merkt Art und
## Klasse. Die Ablieferung erlöst [member erloes] und wird nicht protokolliert (das tut `FA-Double`).
extends WirtschaftApi

## Protokoll, in das dieses Double schreibt.
var protokoll: RefCounted = null
## Kasse je Besitzer; ein fehlender Besitzer hat [member standard_kasse].
var kassen: Dictionary[int, int] = {}
## Kasse eines Besitzers ohne Eintrag (Startkapital `WA0`).
var standard_kasse: int = 10_000_000
## Erlös, den `fracht_abgeliefert` zurückgibt und gutschreibt.
var erloes: int = 0
## Gebuchte Käufe: je Eintrag `besitzer`, `betrag`, `art`, `klasse`.
var gebucht: Array[Dictionary] = []


## [param protokoll_] ist das gemeinsame Aufrufprotokoll.
func _init(protokoll_: RefCounted) -> void:
	protokoll = protokoll_


## Kasse von [param besitzer].
func kasse(besitzer: int) -> int:
	return kassen.get(besitzer, standard_kasse)


func kauf_pruefen(besitzer: int, betrag: int) -> bool:
	protokoll.eintragen(&"kauf_pruefen", [besitzer, betrag])
	return kasse(besitzer) >= betrag


func kauf_buchen(besitzer: int, betrag: int, art: int, klasse: int) -> bool:
	protokoll.eintragen(&"kauf_buchen", [besitzer, betrag, art, klasse])
	if kasse(besitzer) < betrag:
		return false
	kassen[besitzer] = kasse(besitzer) - betrag
	gebucht.append({&"besitzer": besitzer, &"betrag": betrag, &"art": art, &"klasse": klasse})
	return true


func erloes_je_teu(_herkunft: int, _ziel: int) -> int:
	return 0


func fracht_abgeliefert(besitzer: int, _herkunft: int, _ziel: int, _menge: int) -> int:
	kassen[besitzer] = kasse(besitzer) + erloes
	return erloes
