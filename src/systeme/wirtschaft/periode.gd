## Laufende Periode eines Kontos (Story 006, GDD Regel 4).
##
## Sammelt Erlöse, abgelieferte TEU, Käufe, Kreditaufnahmen und Tilgungen seit
## dem Beginn `beginn_s`. Betriebskosten und Zinsen entstehen erst am Stichtag
## und stehen nur als Hauptbuch-Zeile.
class_name Periode
extends RefCounted

## Laufende Nummer der Periode.
var nummer: int = 0
## Weltsekunde, in der die Periode beginnt (`t_s`).
var beginn_s: int = 0
## Erlöse der Periode.
var erloese: int = 0
## Abgelieferte TEU der Periode.
var teu: int = 0
## Käufe der Periode.
var kaeufe: int = 0
## Kreditaufnahmen der Periode.
var kredite: int = 0
## Tilgungen der Periode.
var tilgungen: int = 0


## Baut eine leere Periode.
static func neu(nummer_neu: int, beginn: int) -> Periode:
	var p: Periode = Periode.new()
	p.nummer = nummer_neu
	p.beginn_s = beginn
	return p


## Tiefe Kopie.
func kopie() -> Periode:
	var p: Periode = Periode.neu(nummer, beginn_s)
	p.erloese = erloese
	p.teu = teu
	p.kaeufe = kaeufe
	p.kredite = kredite
	p.tilgungen = tilgungen
	return p
