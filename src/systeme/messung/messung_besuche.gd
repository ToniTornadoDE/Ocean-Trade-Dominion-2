## Besuchssätze der Test-Messung (GDD `test-messung.md` Regeln 3 und 4, Edge Cases Uhr; ADR-0003 §2; ADR-0005 §7).
##
## Läuft nur auf der Host-Seite. Wanduhr, Offset, Build-Kennung, `hub_pm` und Regionen reicht der Host über
## [param eingaben] herein, die Kennung `person` eine Host-Zufallsquelle ([param person_quelle]); der Zufall des Kerns
## bleibt unberührt. Ein Öffnen des Kerns ist ein neuer Wert von [member KernStatus.oeffnen_seit] ungleich -1 gegenüber
## dem zuletzt gesehenen (wie im Zeitraffer); je Öffnen entsteht höchstens ein Satz. Die übrigen Auslöser (Weltstart,
## Import) und die Sicherung vor dem Sicherungspunkt verdrahtet der Host (Story 007).
class_name MessungBesuche
extends RefCounted

## Was der Host zu einem Besuchsbeginn liefert. `offset_min` ist `null`, wenn der Host keinen Offset kennt.
class Eingaben:
	extends RefCounted
	## Wanduhr in Sekunden seit der UTC-Epoche.
	var wand_utc_s: int = 0
	## Zeitzonen-Offset in Minuten oder `null`.
	var offset_min: Variant = null
	## Versionstext des Builds; leer heißt unbekannt.
	var build_kennung: String = ""
	## Stilmaß des Spielers in Promille (vor dem Nachholen gelesen).
	var hub_pm: int = 0
	## Zahl der erschlossenen Regionen des Spielers (vor dem Nachholen gelesen).
	var regionen: int = 0


## Wert von [member KernStatus.oeffnen_seit] ohne laufendes Öffnen.
const KEIN_OEFFNEN: int = -1
const _U8_MAX: int = 0xFF
const _U16_MAX: int = 0xFFFF

var _quelle: MessungQuelle = null
var _eingaben: Callable = Callable()
var _person_quelle: Callable = Callable()
var _gesehen: int = KEIN_OEFFNEN


## [param eingaben]: `func() -> MessungBesuche.Eingaben`; [param person_quelle]: `func() -> int` (32 Bit).
func _init(quelle: MessungQuelle, eingaben: Callable, person_quelle: Callable) -> void:
	_quelle = quelle
	_eingaben = eingaben
	_person_quelle = person_quelle


## Liest den Status des Kerns; bei einem neuen Öffnen beginnt ein Besuch. true, wenn ein Satz angehängt wurde.
func status_pruefen(status: KernStatus) -> bool:
	var seit: int = status.oeffnen_seit
	if seit == KEIN_OEFFNEN or seit == _gesehen:
		return false
	_gesehen = seit
	return besuch_aus_eingaben()


## Beginnt einen Besuch mit den aktuellen Eingaben des Hosts.
func besuch_aus_eingaben() -> bool:
	var e: Eingaben = _eingaben.call() as Eingaben
	return besuch_beginnen(e.wand_utc_s, e.offset_min, e.build_kennung, e.hub_pm, e.regionen)


## Hängt einen Besuchssatz an (Regel 3). Der erste Satz einer Messung setzt `start_utc_s`, `start_offset_min` und
## `person` (Regel 4). Build-Liste und Grenzen nach Regeln 9 und 10. Ein Offset `null` gilt als 0 (Edge Case „Host liefert keinen Offset“). Im Zustand Aus false.
func besuch_beginnen(wand_utc_s: int, offset_min: Variant, build_kennung: String, hub_pm: int, regionen: int) -> bool:
	return _quelle.aendern(func(s: MessungStand) -> void:
		_besuch_anhaengen(s, wand_utc_s, offset_min, build_kennung, hub_pm, regionen))


## Hängt einen Satz mit den aktuellen Eingaben des Hosts an [param s] an, ohne die Quelle zu ändern: der Besuchssatz der
## neuen Welt im Wert des Gründungsplatzes (ADR-0002 §15, Nachtrag 2026-12-22).
func besuch_in_stand(s: MessungStand) -> void:
	var e: Eingaben = _eingaben.call() as Eingaben
	_besuch_anhaengen(s, e.wand_utc_s, e.offset_min, e.build_kennung, e.hub_pm, e.regionen)


## Merkt ein gemeldetes Öffnen als gesehen, ohne einen Satz zu schreiben (Übergang der neuen Welt nach Live, Regel 3:
## höchstens ein Satz je Weltstart).
func oeffnen_merken(status: KernStatus) -> void:
	if status.oeffnen_seit != KEIN_OEFFNEN:
		_gesehen = status.oeffnen_seit


func _besuch_anhaengen(s: MessungStand, wand_utc_s: int, offset_min: Variant, build_kennung: String, hub_pm: int,
		regionen: int) -> void:
	var offset: int = offset_min as int if offset_min is int else 0
	if not s.start_gesetzt():
		s.start_utc_s = wand_utc_s
		s.start_offset_min = offset
		s.person = (_person_quelle.call() as int) & 0xFFFFFFFF
	var g: MessungGrenzen = _quelle.grenzen()
	var build: int = s.build_index(build_kennung, g.builds_max)
	s.besuch_aufnehmen(MessungStand.BesuchsSatz.new(wand_utc_s, offset, build, clampi(hub_pm, 0, _U16_MAX),
			clampi(regionen, 0, _U8_MAX)), g)
