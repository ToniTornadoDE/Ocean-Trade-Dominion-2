## Attrappe von Liniennetz und Takt für die Phasentests von Schiffe und Reisen (Schiffe Story 027, GDD AC-37 bis AC-39).
## Erbt die wirkungslosen Antworten des Fakes und stellt die Zeiten ein, die ein Taktwechsel und ein Reservieren liefern:
## [member neu_zeit_s] für `abfahrten_neu` (0: die Kommandosekunde, also `t_jetzt`), [member reservierung_s] für
## `abfahrt_reservieren` (0: die Bereitzeit). Zeichnet alle Aufrufe auf. Keine Uhr, kein Zufall.
class_name LiniennetzDouble
extends "res://tests/fixtures/schiffe/liniennetz_api_fake.gd"

## Zeit, die `abfahrten_neu` je Schiff liefert; 0 liefert `t_jetzt`.
var neu_zeit_s: int = 0
## Zeit, die `abfahrt_reservieren` liefert; 0 liefert `t_bereit`.
var reservierung_s: int = 0
## Aufrufe von `abfahrten_neu`: `linie`, `richtung`, `n`, `t`.
var neu_aufrufe: Array[Dictionary] = []
## Aufrufe von `abfahrt_reservieren`: `linie`, `richtung`, `t_bereit`.
var reservierungen: Array[Dictionary] = []
## Zeiten der Aufrufe von `abfahrt_erfolgt`.
var erfolge: Array[int] = []


func abfahrt_reservieren(linie: int, richtung: Linie.Richtung, t_bereit: int) -> Reservierung:
	reservierungen.append({"linie": linie, "richtung": richtung, "t_bereit": t_bereit})
	var r: Reservierung = Reservierung.new()
	r.t_abfahrt = reservierung_s if reservierung_s != 0 else t_bereit
	return r


func abfahrt_erfolgt(_linie: int, _richtung: Linie.Richtung, t_jetzt: int) -> void:
	erfolge.append(t_jetzt)


func abfahrten_neu(linie: int, richtung: Linie.Richtung, n: int, t_jetzt: int) -> Array[int]:
	neu_aufrufe.append({"linie": linie, "richtung": richtung, "n": n, "t": t_jetzt})
	var liste: Array[int] = []
	for i: int in n:
		liste.append(neu_zeit_s if neu_zeit_s != 0 else t_jetzt)
	return liste
