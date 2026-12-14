## Lesesicht von Engpass und Grundsätze je Besitzer (Engpass Story 021, GDD Regeln 13 und 14,
## Formel `schwere_pm`, TR-engpass-008, ADR-0005 §3).
##
## Sie trägt die drei Grundsätze, die Engpassliste mit Gründen und Schwere (höchstens
## [constant ENGPASS_MAX], nach `schwere_pm` absteigend, dann nach kleinerer Hafenkennung) und die
## Gesamtzahl aller Engpässe. Ein Engpass ist nie gespeichert, er wird beim Bau aus Zustand,
## Regeldaten und der Quelle für wartende Ladung gerechnet. Die Sicht besteht nur aus Ganzzahlen und
## Aufzählungswerten und gilt nur für den Zeitpunkt `gueltig_ab_s`; im Zeitraffer ist das der Stand
## zur gelesenen Zeit. Der Bau schreibt nichts und zählt keinen Fehler.
class_name EngpassBesitzerSicht
extends Lesesicht

## Höchstzahl gemeldeter Engpässe je Besitzer (GDD `engpass_max`, Art Bible Abschnitt 2).
const ENGPASS_MAX: int = 3

## Grund eines Engpasses. Bei gleicher Schwere steht Kai vor Umstieg.
enum Grund { KAI, UMSTIEG }


## Ein gemeldeter Engpass an einem Hafen.
class Eintrag extends RefCounted:
	## Hafenkennung.
	var hafen: int = 0
	## Rangwert in Promille: das Maximum der Schweren der Gründe.
	var schwere_pm: int = 0
	## Die bestehenden Gründe, der schwerere zuerst, bei gleicher Schwere Kai.
	var gruende: Array[Grund] = []
	## Die Schwere je Grund, in der Reihenfolge von [member gruende].
	var schweren: Array[int] = []


## Wahl des Grundsatzes Am Kai.
var am_kai: StringName = &""
## Wahl des Grundsatzes Beim Laden.
var beim_laden: StringName = &""
## Wahl des Grundsatzes Bei Stau.
var bei_stau: StringName = &""
## Die schwersten Engpässe, höchstens [constant ENGPASS_MAX].
var engpaesse: Array[Eintrag] = []
## Zahl aller Engpässe des Besitzers; die Oberfläche rechnet „und N weitere“ als
## `gesamtzahl − engpaesse.size()`.
var gesamtzahl: int = 0


## Baut den Eintrag eines Hafens, oder `null` ohne Grund. [param nicht_leer] sagt, ob die
## Warteschlange nicht leer ist; [param stau_alter_s] ist `jetzt − stau_seit`.
static func eintrag_bauen(hafen: int, nicht_leer: bool, stau_alter_s: int, wartend_b: int,
		regeldaten: EngpassRegeldaten, fehler: Fehlerzaehler) -> Eintrag:
	var kai: int = EngpassFormeln.schwere_pm(stau_alter_s, nicht_leer, 0, regeldaten, fehler)
	var umstieg: int = EngpassFormeln.schwere_pm(0, false, wartend_b, regeldaten, fehler)
	if kai == 0 and umstieg == 0:
		return null
	var e: Eintrag = Eintrag.new()
	e.hafen = hafen
	e.schwere_pm = maxi(kai, umstieg)
	if kai > 0 and (umstieg == 0 or kai >= umstieg):
		e.gruende.append(Grund.KAI)
		e.schweren.append(kai)
		if umstieg > 0:
			e.gruende.append(Grund.UMSTIEG)
			e.schweren.append(umstieg)
	else:
		e.gruende.append(Grund.UMSTIEG)
		e.schweren.append(umstieg)
		if kai > 0:
			e.gruende.append(Grund.KAI)
			e.schweren.append(kai)
	return e


## Ordnet [param alle] nach `schwere_pm` absteigend, dann nach kleinerer Hafenkennung; setzt
## `gesamtzahl` und kürzt auf [constant ENGPASS_MAX].
func liste_setzen(alle: Array[Eintrag]) -> void:
	alle.sort_custom(func(a: Eintrag, b: Eintrag) -> bool:
		return a.hafen < b.hafen if a.schwere_pm == b.schwere_pm else a.schwere_pm > b.schwere_pm)
	gesamtzahl = alle.size()
	engpaesse = alle.slice(0, ENGPASS_MAX)
