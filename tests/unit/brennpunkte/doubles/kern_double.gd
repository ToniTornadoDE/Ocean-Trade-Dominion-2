## `Kern-Double`: Double der Ports [LesesichtPort] und [KommandoPort] (kein Kern). Eine Klasse kann nicht
## von beiden erben; deshalb hält das Double zwei innere Unterklassen: [member lesesicht] und [member kommandos].
## Einstellbar: Zustand, Log des Besuchs, Besuchsgrenze (`oeffnen_seit`), Fensterzählung (Einträge mit
## Eingriffs-ID im Log), Prüfungsausgang, Sicherungsantwort und -verzögerung (nur gespeichert; das Verhalten
## gehört dem Presentation-Epic). `kommando_pruefen` vergibt nie eine ID und ändert kein Log.
class_name BmKernDouble
extends RefCounted

## Der Port, über den Brennpunkte liest.
var lesesicht: Lesen = Lesen.new(self)
## Der Port, über den Brennpunkte prüft.
var kommandos: Kommandos = Kommandos.new(self)
## Jedes Kommando, das `kommando_pruefen` erhielt, in Aufrufreihenfolge.
var pruef_protokoll: Array[Kommando] = []
## Jedes Kommando, das `kommando_senden` erhielt; Brennpunkte sendet nie, der Test prüft die Leere.
var sende_protokoll: Array[Kommando] = []
## Antwort und Verzögerung (ms) der Sicherung, nur einstellbar.
var sicherungsantwort: StringName = &"gesichert"
var sicherungsverzoegerung_ms: int = 0

var _status: KernStatus = KernStatus.new()
var _log: Array[LogEintrag] = []
var _angenommen: bool = true
var _grund: StringName = &""
var _ausgang_je_art: Dictionary[StringName, StringName] = {}
var _naechste_id: int = 1
var _aufrufe: Dictionary[StringName, int] = {}


func _init() -> void:
	_status.zustand = &"live"


func zustand_setzen(zustand: StringName, grund: StringName = &"") -> void:
	_status.zustand = zustand
	_status.grund = grund


## Besuchsgrenze: Wanduhrsekunde, seit der das Öffnen läuft ([member KernStatus.oeffnen_seit]).
func besuchsgrenze_setzen(oeffnen_seit: int) -> void:
	_status.oeffnen_seit = oeffnen_seit


## Hängt einen angenommenen Spielereingriff mit neuer Eingriffs-ID ≠ 0 an das Log.
func eingriff_anhaengen(art: StringName, besitzer: int, zeit: int) -> void:
	var e: LogEintrag = LogEintrag.new()
	e.log_index = _log.size()
	e.zeit = zeit
	e.art = art
	e.besitzer = besitzer
	e.eingriff_id = _naechste_id
	_naechste_id += 1
	_log.append(e)


## Zahl der Log-Einträge mit Eingriffs-ID ≠ 0 (Fensterzählung).
func fensterzaehlung() -> int:
	var n: int = 0
	for e: LogEintrag in _log:
		if e.eingriff_id != 0:
			n += 1
	return n


## Stellt den Ausgang von `kommando_pruefen` ein.
func pruefung_setzen(angenommen: bool, grund: StringName = &"") -> void:
	_angenommen = angenommen
	_grund = grund


## Stellt den Ausgang von `kommando_pruefen` für eine Kommandoart ein: leerer [param grund] nimmt an,
## sonst lehnt das Double mit genau diesem Grund ab (Double des besitzenden Systems). Vorrang vor [method pruefung_setzen].
func pruefung_je_art_setzen(art: StringName, grund: StringName = &"") -> void:
	_ausgang_je_art[art] = grund


func sicherung_setzen(antwort: StringName, verzoegerung_ms: int) -> void:
	sicherungsantwort = antwort
	sicherungsverzoegerung_ms = verzoegerung_ms


## Zahl der Aufrufe der Lesesicht-Methode [param name] (`snapshot`, `kern_status`, `log_lesen`).
func lesesicht_aufrufe(name: StringName) -> int:
	return _aufrufe.get(name, 0)


func _zaehlen(name: StringName) -> void:
	_aufrufe[name] = _aufrufe.get(name, 0) + 1


## Lesesicht-Port des Doubles.
class Lesen extends LesesichtPort:
	## Schwacher Verweis, damit Double und Port keinen Zyklus bilden (kein Leck am Testende).
	var _kern_ref: WeakRef

	func _init(kern: BmKernDouble) -> void:
		_kern_ref = weakref(kern)

	func _kern() -> BmKernDouble:
		return _kern_ref.get_ref() as BmKernDouble

	func snapshot() -> Snapshot:
		_kern()._zaehlen(&"snapshot")
		return null

	func kern_status() -> KernStatus:
		_kern()._zaehlen(&"kern_status")
		var kopie: KernStatus = KernStatus.new()
		kopie.zustand = _kern()._status.zustand
		kopie.grund = _kern()._status.grund
		kopie.arbeit_offen = _kern()._status.arbeit_offen
		kopie.oeffnen_seit = _kern()._status.oeffnen_seit
		kopie.fortschritt = _kern()._status.fortschritt
		return kopie

	func log_lesen(ab_index: int, max_n: int) -> Array[LogEintrag]:
		_kern()._zaehlen(&"log_lesen")
		var ergebnis: Array[LogEintrag] = []
		for e: LogEintrag in _kern()._log:
			if e.log_index < ab_index or ergebnis.size() >= max_n:
				continue
			var kopie: LogEintrag = LogEintrag.new()
			kopie.log_index = e.log_index
			kopie.zeit = e.zeit
			kopie.art = e.art
			kopie.besitzer = e.besitzer
			kopie.eingriff_id = e.eingriff_id
			kopie.betrag = e.betrag
			ergebnis.append(kopie)
		return ergebnis


## Kommando-Port des Doubles.
class Kommandos extends KommandoPort:
	## Schwacher Verweis, damit Double und Port keinen Zyklus bilden (kein Leck am Testende).
	var _kern_ref: WeakRef

	func _init(kern: BmKernDouble) -> void:
		_kern_ref = weakref(kern)

	func _kern() -> BmKernDouble:
		return _kern_ref.get_ref() as BmKernDouble

	func kommando_pruefen(kommando: Kommando) -> PruefErgebnis:
		_kern().pruef_protokoll.append(kommando)
		var ergebnis: PruefErgebnis = PruefErgebnis.new()
		if _kern()._ausgang_je_art.has(kommando.art):
			ergebnis.grund = _kern()._ausgang_je_art[kommando.art]
			ergebnis.angenommen = ergebnis.grund == &""
			return ergebnis
		ergebnis.angenommen = _kern()._angenommen
		ergebnis.grund = _kern()._grund
		return ergebnis

	func kommando_senden(kommando: Kommando) -> PruefErgebnis:
		_kern().sende_protokoll.append(kommando)
		var ergebnis: PruefErgebnis = PruefErgebnis.new()
		ergebnis.angenommen = false
		ergebnis.grund = &"double_sendet_nicht"
		return ergebnis
