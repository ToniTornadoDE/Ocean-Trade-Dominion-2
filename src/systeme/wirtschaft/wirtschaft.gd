## Modulhülle von Wirtschaft und Abrechnung (Story 008, ADR-0005 §1, §4, §5, §6, §8).
##
## Sitzt in der Systemordnung an der Stelle `wirtschaft`. Die Hülle hält die Konten, legt sie im
## Startzustand an und plant den ersten `stichtag`. Kommandoarten und Ereignisarten stehen nur als
## Namen da; die Fachlogik folgen die Stories 009 bis 019, bis dahin sind die Methoden Rümpfe.
## Fehlaufrufe gehen über [method Fachsystem.fehler_melden]; die Hülle hat keinen eigenen Zähler.
class_name Wirtschaft
extends Fachsystem

## Zustandsschlüssel in der Systemordnung.
const SCHLUESSEL: StringName = &"wirtschaft"
## Version des Abschnitts (vorläufig, bis Story 019 das Format festlegt).
const VERSION: int = 1
## Kommandoart: Kredit aufnehmen.
const KOMMANDO_KREDIT_AUFNEHMEN: StringName = &"kredit_aufnehmen"
## Kommandoart: Kredit tilgen.
const KOMMANDO_KREDIT_TILGEN: StringName = &"kredit_tilgen"
## Ereignisart des Stichtags.
const EREIGNIS_STICHTAG: StringName = &"stichtag"
## Art der Fehlermeldung für ein Kommando fremder Art.
const FEHLER_KOMMANDOART: StringName = &"wirtschaft_unbekannte_kommandoart"
## Art der Fehlermeldung für ein Ereignis fremder Art.
const FEHLER_EREIGNISART: StringName = &"wirtschaft_unbekannte_ereignisart"
## Grund der Ablehnung eines Kommandos fremder Art.
const GRUND_UNBEKANNTE_ART: StringName = &"unbekannte_art"

## Konten, aufsteigend nach Besitzer.
var konten: Array[Konto] = []

var _einstellungen: KernEinstellungen
var _regeldaten: WirtschaftRegeldaten
var _weltdaten: RefCounted
var _flotte_quelle: RefCounted
var _besitzer: Array[int]
var _stichtag_s: int = 0
var _api: WirtschaftApi = null


## [param einstellungen] wird nur gelesen. [param regeldaten] sind die geprüften Regeldaten,
## [param weltdaten] die Weltdaten-API (`distanz`, `kaufpreis`, `betriebskosten_tag`) und
## [param flotte_quelle] die Lesesicht-Quelle der Flotte. [param besitzer] sind die Besitzer
## der Gründung (ab 1); Besitzer 0 und doppelte Einträge ergeben kein Konto.
func _init(einstellungen: KernEinstellungen, regeldaten: WirtschaftRegeldaten, weltdaten: RefCounted,
		flotte_quelle: RefCounted, besitzer: Array[int]) -> void:
	_einstellungen = einstellungen
	_regeldaten = regeldaten
	_weltdaten = weltdaten
	_flotte_quelle = flotte_quelle
	_besitzer = besitzer.duplicate()


## Das Konto von `besitzer`; null, wenn er keines hat (Besitzer 0 oder unbekannt).
func konto(besitzer: int) -> Konto:
	for k: Konto in konten:
		if k.besitzer == besitzer:
			return k
	return null


## Sekunde des nächsten geplanten Stichtags; 0, solange keiner geplant ist.
func naechster_stichtag_s() -> int:
	return _stichtag_s


## Die Ereignisse, die der Host nach dem Startzustand einreiht: der nächste `stichtag`.
func geplante_ereignisse() -> Array[Ereignis]:
	var liste: Array[Ereignis] = []
	if _stichtag_s > 0:
		var ereignis: Ereignis = Ereignis.new()
		ereignis.zeit = _stichtag_s
		ereignis.art = EREIGNIS_STICHTAG
		liste.append(ereignis)
	return liste


## Das Objekt für die Rolle `WirtschaftApi`; dieselbe Instanz bei jedem Aufruf.
func api() -> WirtschaftApi:
	if _api == null:
		_api = Zugang.new(self)
	return _api


func schluessel() -> StringName:
	return SCHLUESSEL


func version() -> int:
	return VERSION


## Vorläufiges Format bis Story 019: Anzahl der Konten, dann je Konto Besitzer, Kasse, Schuld.
func abschnitt_schreiben(schreiber: AbschnittSchreiber) -> void:
	schreiber.ganzzahl(konten.size())
	for k: Konto in konten:
		schreiber.ganzzahl(k.besitzer)
		schreiber.ganzzahl(k.kasse)
		schreiber.ganzzahl(k.schuld)


func abschnitt_lesen(leser: AbschnittLeser, version_: int) -> bool:
	if version_ > VERSION:
		return false
	var anzahl: int = leser.ganzzahl()
	var gelesen: Array[Konto] = []
	for i: int in maxi(anzahl, 0):
		var besitzer: int = leser.ganzzahl()
		var kasse: int = leser.ganzzahl()
		var schuld: int = leser.ganzzahl()
		var k: Konto = Konto.neu(besitzer, kasse, 0)
		if k == null:
			return false
		k.schuld = schuld
		gelesen.append(k)
	if anzahl < 0 or not leser.ok() or not leser.am_ende():
		return false
	konten = gelesen
	return true


func kopieren() -> Fachsystem:
	var kopie: Wirtschaft = Wirtschaft.new(_einstellungen, _regeldaten, _weltdaten, _flotte_quelle,
			_besitzer)
	for k: Konto in konten:
		kopie.konten.append(k.kopie())
	kopie._stichtag_s = _stichtag_s
	return kopie


func ereignisarten() -> Array[StringName]:
	return [EREIGNIS_STICHTAG]


func kommandoarten() -> Array[StringName]:
	return [KOMMANDO_KREDIT_AUFNEHMEN, KOMMANDO_KREDIT_TILGEN]


## Rumpf bis Story 011 und 012: lehnt jede Art mit dem Grund `unbekannte_art` ab.
func kommando_pruefen(_kommando: Kommando) -> PruefErgebnis:
	var ergebnis: PruefErgebnis = PruefErgebnis.new()
	ergebnis.angenommen = false
	ergebnis.grund = GRUND_UNBEKANNTE_ART
	return ergebnis


## Rumpf bis Story 011 und 012: nichts wird angewendet, der Aufruf zählt als Fehlaufruf.
func kommando_anwenden(kommando: Kommando) -> Wirkung:
	fehler_melden(FEHLER_KOMMANDOART, kommando.besitzer)
	return Wirkung.new()


## Rumpf bis Story 017: der `stichtag` bewirkt noch nichts; jede andere Art ist ein Fehlaufruf.
func ereignis_behandeln(ereignis: Ereignis) -> void:
	if ereignis.art != EREIGNIS_STICHTAG:
		fehler_melden(FEHLER_EREIGNISART, ereignis.nummer)


## Legt je Besitzer ab 1 ein Konto mit `startkapital` an und plant den ersten Stichtag nach der
## Laufzeit des Verlaufs.
func startzustand_anlegen(_gruendung: Gruendung, lesesichten: LesesichtRegister) -> void:
	var t: int = lesesichten.laufzeit_s()
	konten.clear()
	var sortiert: Array[int] = _besitzer.duplicate()
	sortiert.sort()
	for besitzer: int in sortiert:
		if konto(besitzer) == null:
			var k: Konto = Konto.neu(besitzer, _regeldaten.startkapital, t)
			if k != null:
				konten.append(k)
	var zaehler: Fehlerzaehler = _fehler_port.zaehler() if _fehler_port != null else Fehlerzaehler.new()
	_stichtag_s = WirtschaftFormeln.naechster_stichtag(t, zaehler)


## Zugang für andere Systeme; Rümpfe bis Story 009 und 010.
class Zugang extends WirtschaftApi:
	var _huelle: Wirtschaft

	func _init(huelle: Wirtschaft) -> void:
		_huelle = huelle

	func kauf_pruefen(_besitzer: int, _betrag: int) -> bool:
		return false

	func kauf_buchen(_besitzer: int, _betrag: int, _art: int, _klasse: int) -> bool:
		return false

	func erloes_je_teu(_herkunft: int, _ziel: int) -> int:
		return 0

	func fracht_abgeliefert(_besitzer: int, _herkunft: int, _ziel: int, _menge: int) -> int:
		return 0
