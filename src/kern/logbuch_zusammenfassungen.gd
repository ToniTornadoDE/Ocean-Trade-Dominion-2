## Ring der Logbuch-Zusammenfassungen des Hauptverlaufs (ADR-0007 §3a, Nachtrag 2026-12-21; GDD simulationskern Regel 24,
## zeitraffer-rueckkehr-logbuch Regeln 17 und 18; TR-zeitraffer-008).
##
## Der [EreignisLauf] des Hauptverlaufs füllt den Ring an derselben Stelle wie den [Ereignisstrom], aber unabhängig
## davon, ob ein Abnehmer angemeldet ist, und unabhängig vom Puffer des Stroms. Deshalb ergeben Zuschauen und
## Überspringen dieselben Einträge. Ein [KernFork] hat keinen Ring ([method EreignisLauf.duplizieren] gibt ihn nicht
## weiter).
##
## Inhalt (§3a Punkt 3): `stichtag` nur von Besitzer 1, `ereignis_planen`, `ereignis_beginn`, `ereignis_ende` und die
## KI-Kommandos `linie_kaufen` und `region_erschliessen` (Besitzer ungleich 1). Kein Kredit, keine Spielerkommandos,
## keine Ankünfte. Die Arten stehen hier nur als Namen; ihre Nummern kommen als Klasse-A-Tabellen vom Kern, dieselben
## wie im Strom.
##
## Format (§3a Punkt 4): je Eintrag [constant Ereignisstrom.WERTE_JE_EINTRAG] Ganzzahlen mit derselben Belegung wie im
## Strom. Liefert der Hook `logbuch_werte` des besitzenden Fachsystems Werte, ersetzen sie Wert 4 und 5; bei
## `stichtag` ist das `[saldo, 0]` der eben abgeschlossenen Periode.
##
## Obergrenze (§3a Punkt 7): [method kapazitaet] Einträge (Klasse B `zusammenfassungen_max`). Ist der Ring voll, fällt
## der älteste Eintrag, und [method verworfen] steigt um 1. Der Ring kennt keinen Leser: Lesen löscht nichts und
## ändert keinen Zähler, darum ist [method verworfen] für Zuschauen und Überspringen gleich.
##
## Nicht Zustand (§3a Punkt 8): Der Ring gehört zu keinem Abschnitt, nicht zur Prüfsumme und nicht in den Platz.
##
## Nicht thread-sicher; nur der Kern-Thread (Hauptschleife) liest und schreibt.
##
## Beispiel:
## [codeblock]
## var ring := LogbuchZusammenfassungen.new({&"stichtag": 3}, {&"linie_kaufen": 12}, 256)
## lauf.zusammenfassungen_setzen(ring)
## # ... Lauf ...
## var folge := 0
## var neu: PackedInt64Array = ring.lesen(folge, 64)
## folge += neu.size() / LogbuchZusammenfassungen.WERTE_JE_EINTRAG
## [/codeblock]
class_name LogbuchZusammenfassungen
extends RefCounted

## Zahl der Ganzzahlen je Eintrag; dieselbe wie im Strom.
const WERTE_JE_EINTRAG: int = Ereignisstrom.WERTE_JE_EINTRAG
## Startwert von `zusammenfassungen_max` (Klasse B), wenn die Klasse-B-Datei ihn nicht nennt (2 · `logbuch_zeilen_max`).
const KAPAZITAET_STANDARD: int = 256
## Ereignisart des Stichtags; nur der Stichtag des Spielers steht im Ring.
const ART_STICHTAG: StringName = &"stichtag"
## Ereignisarten, die im Ring stehen (§3a Punkt 3). Für [constant ART_STICHTAG] gilt zusätzlich Besitzer 1.
const EREIGNISARTEN: Array[StringName] = [&"stichtag", &"ereignis_planen", &"ereignis_beginn", &"ereignis_ende"]
## Besitzer des Spielers.
const BESITZER_SPIELER: int = 1

var _ereignisart_ids: Dictionary
var _kommandoart_nummern: Dictionary
var _kapazitaet: int
# Vorab belegt mit _kapazitaet · WERTE_JE_EINTRAG; Eintrag mit Folgenummer f liegt bei (f % _kapazitaet) · 6.
var _werte: PackedInt64Array = PackedInt64Array()
# Folgenummer des ältesten gehaltenen Eintrags und Folgenummer hinter dem neuesten.
var _anfang: int = 0
var _ende: int = 0
var _verworfen: int = 0


## [param ereignisart_ids] und [param kommandoart_nummern] sind die Tabellen des Stroms (Klasse A, Name auf Nummer);
## der Ring hält sie als Verweis, [method tabellen_setzen] ersetzt sie. [param kapazitaet] ist `zusammenfassungen_max`,
## mindestens 1.
func _init(ereignisart_ids: Dictionary, kommandoart_nummern: Dictionary,
		kapazitaet: int = KAPAZITAET_STANDARD) -> void:
	_ereignisart_ids = ereignisart_ids
	_kommandoart_nummern = kommandoart_nummern
	_kapazitaet = maxi(1, kapazitaet)
	_werte.resize(_kapazitaet * WERTE_JE_EINTRAG)


## Ersetzt die Tabellen Ereignisart auf ID und Kommandoart auf Nummer; gehaltene Einträge bleiben.
func tabellen_setzen(ereignisart_ids: Dictionary, kommandoart_nummern: Dictionary) -> void:
	_ereignisart_ids = ereignisart_ids
	_kommandoart_nummern = kommandoart_nummern


## Setzt die Obergrenze auf [param kapazitaet] (mindestens 1). Die neuesten Einträge bleiben, soweit sie passen; die
## übrigen zählen als verworfen. Folgenummern bleiben.
func kapazitaet_setzen(kapazitaet: int) -> void:
	var neu: int = maxi(1, kapazitaet)
	if neu == _kapazitaet:
		return
	var gehalten: int = mini(_ende - _anfang, neu)
	var behalten: PackedInt64Array = lesen(_ende - gehalten, gehalten)
	_verworfen += (_ende - _anfang) - gehalten
	_kapazitaet = neu
	_werte = PackedInt64Array()
	_werte.resize(_kapazitaet * WERTE_JE_EINTRAG)
	_anfang = _ende - gehalten
	for i: int in gehalten:
		var ziel: int = ((_anfang + i) % _kapazitaet) * WERTE_JE_EINTRAG
		for j: int in WERTE_JE_EINTRAG:
			_werte[ziel + j] = behalten[i * WERTE_JE_EINTRAG + j]


## Obergrenze in Einträgen.
func kapazitaet() -> int:
	return _kapazitaet


## Leert den Ring (Gründung einer neuen Welt, §3a Punkt 10): keine Einträge, Folgenummer und [method verworfen] auf 0.
func leeren() -> void:
	_anfang = 0
	_ende = 0
	_verworfen = 0


## true, wenn ein gelaufenes Ereignis dieser Art und Quelle in den Ring gehört (§3a Punkt 3). Der [EreignisLauf]
## fragt erst dann den Hook `logbuch_werte` ab.
func ereignis_gehoert(ereignis: Ereignis) -> bool:
	if not EREIGNISARTEN.has(ereignis.art):
		return false
	return ereignis.art != ART_STICHTAG or Kennungen.besitzer_von(ereignis.quelle) == BESITZER_SPIELER


## Nimmt ein gelaufenes Ereignis auf, wenn es in den Ring gehört ([method ereignis_gehoert]) und seine Art eine ID hat.
## Wert 0 bis 3 wie im Strom (Sekunde, ID, Quelle, Besitzer der Quelle). Wert 4 und 5 sind [param logbuch_werte][0] und
## [1], wenn der Hook welche geliefert hat, sonst `werte[0]` und `werte[1]` des Ereignisses (0, wenn es sie nicht trägt).
## Gibt true zurück, wenn ein Eintrag entstand. Eine Art ohne ID ergibt keinen Eintrag und zählt nicht als verworfen.
func ereignis_aufnehmen(ereignis: Ereignis, logbuch_werte: PackedInt64Array = PackedInt64Array()) -> bool:
	if not ereignis_gehoert(ereignis) or not _ereignisart_ids.has(ereignis.art):
		return false
	var quelle_werte: PackedInt64Array = logbuch_werte if not logbuch_werte.is_empty() else ereignis.werte
	_anhaengen(ereignis.zeit, _ereignisart_ids[ereignis.art] as int, ereignis.quelle,
			maxi(0, Kennungen.besitzer_von(ereignis.quelle)), _wert(quelle_werte, 0), _wert(quelle_werte, 1))
	return true


## Nimmt ein gelaufenes Kommando auf, wenn es ein KI-Kommando aus [constant Ereignisstrom.KOMMANDOS_IM_STROM] ist
## (Besitzer ungleich 1) und seine Art eine Nummer hat. Belegung wie [method Ereignisstrom.kommando_aufnehmen]: Wert 1
## ist 65 536 + Nummer, Wert 2 die erste neue `quelle` (sonst `quelle` aus den Nutzdaten, sonst 0), Wert 3 der
## Besitzer, Wert 4 und 5 die ersten beiden `haefen` (bei `region_erschliessen` Wert 4 = `region`).
## Gibt true zurück, wenn ein Eintrag entstand.
func kommando_aufnehmen(kommando: Kommando) -> bool:
	if kommando.besitzer == BESITZER_SPIELER or not Ereignisstrom.KOMMANDOS_IM_STROM.has(kommando.art):
		return false
	if not _kommandoart_nummern.has(kommando.art):
		return false
	var hafen_liste: Array = kommando.nutzdaten.get(&"haefen", []) as Array
	var wert4: int = int(kommando.nutzdaten.get(&"region", 0))
	var wert5: int = 0
	if not hafen_liste.is_empty():
		wert4 = int(hafen_liste[0])
		wert5 = int(hafen_liste[1]) if hafen_liste.size() > 1 else 0
	var quelle: int = int(kommando.nutzdaten.get(&"quelle", 0))
	var neue: Variant = kommando.nutzdaten.get(KommandoDienst.NUTZ_NEUE_QUELLEN, [])
	if neue is Array and not (neue as Array).is_empty():
		quelle = int((neue as Array)[0])
	_anhaengen(kommando.zeitstempel, Ereignisstrom.KOMMANDO_VERSATZ + (_kommandoart_nummern[kommando.art] as int),
			quelle, kommando.besitzer, wert4, wert5)
	return true


## Kopien der Einträge ab Folgenummer [param ab_folge], höchstens [param max_n], als flaches Array zu je
## [constant WERTE_JE_EINTRAG] Werten. Liegt [param ab_folge] vor dem ältesten gehaltenen Eintrag, beginnt die Kopie
## beim ältesten. Leer, wenn nichts ab [param ab_folge] vorliegt. Lesen ändert nichts.
func lesen(ab_folge: int, max_n: int) -> PackedInt64Array:
	var start: int = maxi(ab_folge, _anfang)
	var n: int = mini(maxi(0, max_n), _ende - start)
	var ergebnis: PackedInt64Array = PackedInt64Array()
	if n <= 0:
		return ergebnis
	ergebnis.resize(n * WERTE_JE_EINTRAG)
	for i: int in n:
		var von: int = ((start + i) % _kapazitaet) * WERTE_JE_EINTRAG
		for j: int in WERTE_JE_EINTRAG:
			ergebnis[i * WERTE_JE_EINTRAG + j] = _werte[von + j]
	return ergebnis


## Folgenummer hinter dem neuesten Eintrag; streng steigend, nach [method leeren] ab 0.
func ende() -> int:
	return _ende


## Folgenummer des ältesten gehaltenen Eintrags (gleich [method ende], wenn der Ring leer ist).
func anfang() -> int:
	return _anfang


## Zahl der Einträge, die der volle Ring überschrieben hat (seit Gründung bzw. Aufbau).
func verworfen() -> int:
	return _verworfen


func _anhaengen(t: int, art: int, quelle: int, besitzer: int, wert4: int, wert5: int) -> void:
	if _ende - _anfang >= _kapazitaet:
		_anfang += 1
		_verworfen += 1
	var ziel: int = (_ende % _kapazitaet) * WERTE_JE_EINTRAG
	_werte[ziel] = t
	_werte[ziel + 1] = art
	_werte[ziel + 2] = quelle
	_werte[ziel + 3] = besitzer
	_werte[ziel + 4] = wert4
	_werte[ziel + 5] = wert5
	_ende += 1


func _wert(liste: PackedInt64Array, index: int) -> int:
	return liste[index] if index < liste.size() else 0
