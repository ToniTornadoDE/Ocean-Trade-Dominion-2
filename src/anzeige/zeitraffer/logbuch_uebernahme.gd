## Übernahme der Logbuch-Zusammenfassungen des Kerns in den Abschnitt `logbuch` (Zeitraffer-Story 010; GDD
## `zeitraffer-rueckkehr-logbuch.md` Regeln 17 und 18, Edge Case „überspringt statt zuzuschauen“; ADR-0007 §3a Punkte
## 6, 8, 9; TR-zeitraffer-008).
##
## Liest den Ring nur über [method LesesichtPort.zusammenfassungen_lesen] ab der gemerkten Folgenummer, nie aus dem
## Ereignisstrom, und reicht die Zeilen über [method LogbuchHaltung.eintraege_aufnehmen] (Story 009) in die
## [LogbuchQuelle]. Der Host ruft [method uebernehmen] je Bild auf, gleich ob zugeschaut oder übersprungen wird;
## zusätzlich übernimmt die Klasse vor jeder Abgabe des Abschnitts ([signal LogbuchQuelle.vor_abgabe]) alle offenen
## Einträge (§3a Punkt 9). Deshalb ergeben Zuschauen und Überspringen ein byte-gleiches `logbuch` (ZR AC-13).
##
## Laden (L-4): Die Folgenummer gehört nicht in den Abschnitt. Der gesicherte Platz enthält schon alle Zeilen bis zu
## seiner Spielzeit; nach [signal LogbuchQuelle.geladen] gilt deshalb alles, was der Ring jetzt hält, als übernommen
## (gemerkte Folge = [method LesesichtPort.zusammenfassungen_ende]). Nur Einträge, die das Nachholen danach erzeugt,
## kommen hinzu. Fällt [method LesesichtPort.zusammenfassungen_ende] unter die gemerkte Folge (Gründung oder neuer
## Ring), beginnt das Lesen bei 0.
##
## Zeile (16 B, Belegung siehe [LogbuchQuelle]): Abrechnung A = Besitzer, B = Saldo (Wert 4); Ereignis A = Phase,
## B = Wert 4 · 2^32 + Wert 5 (32 Bit); KI A = Besitzer, B = KI-Art · 2^48 + Hub · 2^24 + Ziel bzw. Region.
## Einträge unbekannter Nummer ergeben keine Zeile.
##
## Beispiel:
## [codeblock]
## var uebernahme := LogbuchUebernahme.new(quelle, haltung, kern.lesesicht_port(), ereignisart_ids,
##         kommandoart_nummern, func() -> int: return snapshot_s, func() -> int: return t0_s)
## # je Bild:
## uebernahme.uebernehmen()
## [/codeblock]
class_name LogbuchUebernahme
extends RefCounted

## Einträge je Leseaufruf (Lesen je Scheibe klein halten); gelesen wird in Schritten bis zum Ende des Rings.
const LESEN_MAX_N: int = 64
## Art einer Abrechnungszeile (Stichtag des Spielers).
const ART_ABRECHNUNG: int = 1
## Art einer Ereigniszeile.
const ART_EREIGNIS: int = 2
## Art einer KI-Zeile.
const ART_KI: int = 3
## Phase einer Ereigniszeile „Angekündigt“ (`ereignis_planen`).
const PHASE_ANGEKUENDIGT: int = 0
## Phase einer Ereigniszeile „Begonnen“ (`ereignis_beginn`).
const PHASE_BEGONNEN: int = 1
## Phase einer Ereigniszeile „Beendet“ (`ereignis_ende`).
const PHASE_BEENDET: int = 2
## KI-Art `linie_kaufen` in Bezug B.
const KI_LINIE_KAUFEN: int = 1
## KI-Art `region_erschliessen` in Bezug B.
const KI_REGION_ERSCHLIESSEN: int = 2

const _PHASEN: Dictionary = {&"ereignis_planen": PHASE_ANGEKUENDIGT, &"ereignis_beginn": PHASE_BEGONNEN,
		&"ereignis_ende": PHASE_BEENDET}
const _KI_ARTEN: Dictionary = {&"linie_kaufen": KI_LINIE_KAUFEN, &"region_erschliessen": KI_REGION_ERSCHLIESSEN}
const _MASKE_24: int = 0xFFFFFF
const _MASKE_32: int = 0xFFFFFFFF

var _quelle: LogbuchQuelle
var _haltung: LogbuchHaltung
var _port: LesesichtPort
var _jetzt_s: Callable
var _t0_s: Callable
var _max_n: int
# Nummer auf Name, umgekehrt aus den Klasse-A-Tabellen des Stroms.
var _ereignis_namen: Dictionary = {}
var _kommando_namen: Dictionary = {}
var _folge: int = 0


## Neue Übernahme in [param quelle] über [param haltung] (F7), lesend über [param port]. [param ereignisart_ids] und
## [param kommandoart_nummern] sind dieselben Klasse-A-Tabellen (Name auf Nummer), die der Kern mit
## `ereignis_tabellen_setzen` bekommt. [param jetzt_s] liefert die Spielzeit für F7, [param t0_s] die Spielzeit des
## geladenen Stands (Regel 18a). Verbindet sich mit [signal LogbuchQuelle.vor_abgabe] und
## [signal LogbuchQuelle.geladen]. Die gemerkte Folgenummer beginnt bei 0.
func _init(quelle: LogbuchQuelle, haltung: LogbuchHaltung, port: LesesichtPort, ereignisart_ids: Dictionary,
		kommandoart_nummern: Dictionary, jetzt_s: Callable, t0_s: Callable, max_n: int = LESEN_MAX_N) -> void:
	_quelle = quelle
	_haltung = haltung
	_port = port
	_jetzt_s = jetzt_s
	_t0_s = t0_s
	_max_n = maxi(1, max_n)
	for name: StringName in ereignisart_ids:
		_ereignis_namen[int(ereignisart_ids[name])] = name
	for name: StringName in kommandoart_nummern:
		_kommando_namen[int(kommandoart_nummern[name])] = name
	_quelle.vor_abgabe.connect(_vor_abgabe)
	_quelle.geladen.connect(_nach_laden)


## Löst die Verbindungen zur Quelle (Abbau der Darstellung).
func trennen() -> void:
	if _quelle.vor_abgabe.is_connected(_vor_abgabe):
		_quelle.vor_abgabe.disconnect(_vor_abgabe)
	if _quelle.geladen.is_connected(_nach_laden):
		_quelle.geladen.disconnect(_nach_laden)


## Die nächste zu lesende Folgenummer.
func folge() -> int:
	return _folge


## Gründung einer neuen Welt: gemerkte Folgenummer auf 0 (Ring und `logbuch` beginnen leer, ADR-0002 §15).
func zuruecksetzen() -> void:
	_folge = 0


## Übernimmt alle Einträge ab der gemerkten Folgenummer bis zum Ende des Rings in `logbuch` und wendet F7 an.
## Setzt „verworfen“, wenn der Ring ungelesene Einträge überschrieben hat. Liefert die Zahl der neuen Zeilen.
func uebernehmen() -> int:
	return _uebernehmen(false)


## Zeilen „Beendet“ für abgelehnte Ereignisse (Ereignisse (klein), Edge Case „Fracht lehnt ab“; ZR Regel 17, Quelle der
## Ereigniszeilen; ADR-0007 §3): Lehnt Fracht den Faktor ab, wird das Ereignis sofort Beendet mit Ende = Beginn, und es
## steht kein `ereignis_ende` in den Zusammenfassungen. Jedes solche Ereignis aus [param ereignisse] (Lesesicht von
## Ereignisse (klein)) gibt eine Zeile wie aus `ereignis_ende` (Zeit = Ende, Phase Beendet, Bezug B = k · 2^32), sofern
## `logbuch` sie noch nicht hält; F7 gilt wie bei [method uebernehmen]. Liefert die Zahl der neuen Zeilen.
func abgelehnte_beenden(ereignisse: Array[EreignisseLesesicht.EreignisSicht]) -> int:
	var vorhanden: Dictionary = {}
	for z: LogbuchQuelle.Zeile in _quelle.zeilen():
		if z.art == ART_EREIGNIS and z.a == PHASE_BEENDET:
			vorhanden[[z.zeit, z.b]] = true
	var neue: Array[LogbuchQuelle.Zeile] = []
	for e: EreignisseLesesicht.EreignisSicht in ereignisse:
		if e.zustand != EreignisEintrag.BEENDET or e.ende != e.beginn:
			continue
		var b: int = e.kennung << 32
		if vorhanden.has([e.ende, b]):
			continue
		var z: LogbuchQuelle.Zeile = LogbuchQuelle.Zeile.new(e.ende, ART_EREIGNIS, PHASE_BEENDET, b)
		if z.gueltig():
			neue.append(z)
			vorhanden[[e.ende, b]] = true
	if neue.is_empty():
		return 0
	# Einsortieren hinter die letzte Zeile mit Zeit ≤ Ende: Die Zusammenfassungen kommen in Zeitfolge, und das Ereignis
	# steht erst in der Lesesicht, wenn der Kern sein Ende gerechnet hat. So hängt die Lage der Zeile nicht davon ab, in
	# welchem Bild sie entsteht, und Zuschauen und Überspringen ergeben dasselbe `logbuch` (ZR AC-13).
	var alle: Array[LogbuchQuelle.Zeile] = _quelle.zeilen()
	for z: LogbuchQuelle.Zeile in neue:
		var i: int = alle.size()
		while i > 0 and alle[i - 1].zeit > z.zeit:
			i -= 1
		alle.insert(i, z)
	if not _quelle.zeilen_setzen(alle):
		return 0
	_haltung.halten(int(_jetzt_s.call()), int(_t0_s.call()))
	return neue.size()


func _vor_abgabe() -> void:
	_uebernehmen(true)


func _nach_laden() -> void:
	_folge = _port.zusammenfassungen_ende()


func _uebernehmen(immer_halten: bool) -> int:
	var ende: int = _port.zusammenfassungen_ende()
	if ende < _folge:
		_folge = 0
	var neue: Array[LogbuchQuelle.Zeile] = []
	var verloren: bool = false
	while _folge < ende:
		var werte: PackedInt64Array = _port.zusammenfassungen_lesen(_folge, _max_n)
		var n: int = werte.size() / LogbuchZusammenfassungen.WERTE_JE_EINTRAG
		if n == 0:
			break
		# Der Ring hält ab Folgenummer `verworfen` (ältester Eintrag = Zahl der überschriebenen); liegt sie über der
		# gemerkten Folge, sind ungelesene Einträge gefallen, und das Lesen begann beim ältesten.
		var start: int = maxi(_folge, _port.zusammenfassungen_verworfen())
		verloren = verloren or start > _folge
		for i: int in n:
			var z: LogbuchQuelle.Zeile = _zeile(werte, i * LogbuchZusammenfassungen.WERTE_JE_EINTRAG)
			if z != null:
				neue.append(z)
		_folge = start + n
	if verloren:
		_quelle.verworfen_setzen(true)
	if not neue.is_empty() or immer_halten:
		var jetzt: int = int(_jetzt_s.call())
		if _haltung.eintraege_aufnehmen(neue, jetzt, int(_t0_s.call())) == LogbuchHaltung.UNGUELTIG:
			return 0
	return neue.size()


# Eine Zeile aus dem Eintrag ab [param p]; null, wenn die Nummer unbekannt ist oder ein Feld nicht passt.
func _zeile(werte: PackedInt64Array, p: int) -> LogbuchQuelle.Zeile:
	var zeit: int = werte[p]
	var nummer: int = werte[p + 1]
	var besitzer: int = werte[p + 3]
	var w4: int = werte[p + 4]
	var w5: int = werte[p + 5]
	var z: LogbuchQuelle.Zeile = null
	if nummer >= Ereignisstrom.KOMMANDO_VERSATZ:
		var kommando: StringName = _kommando_namen.get(nummer - Ereignisstrom.KOMMANDO_VERSATZ, &"")
		if _KI_ARTEN.has(kommando):
			var ki_art: int = _KI_ARTEN[kommando]
			var b: int = (ki_art << 48) | (w4 & _MASKE_24)
			if ki_art == KI_LINIE_KAUFEN:
				b = (ki_art << 48) | ((w4 & _MASKE_24) << 24) | (w5 & _MASKE_24)
			z = LogbuchQuelle.Zeile.new(zeit, ART_KI, besitzer, b)
	else:
		var art: StringName = _ereignis_namen.get(nummer, &"")
		if art == LogbuchZusammenfassungen.ART_STICHTAG:
			z = LogbuchQuelle.Zeile.new(zeit, ART_ABRECHNUNG, besitzer, w4)
		elif _PHASEN.has(art):
			z = LogbuchQuelle.Zeile.new(zeit, ART_EREIGNIS, _PHASEN[art], (w4 << 32) | (w5 & _MASKE_32))
	if z != null and not z.gueltig():
		push_warning("LogbuchUebernahme: Eintrag passt nicht in eine Zeile, übersprungen")
		return null
	return z
