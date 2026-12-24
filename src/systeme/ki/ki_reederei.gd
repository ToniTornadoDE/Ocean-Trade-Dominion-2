## Modulhülle der KI-Reederei (Story 001, GDD Regel 11; ADR-0005 §1, §2, §6; ADR-0002 §8).
##
## Sitzt in der Systemordnung an der Stelle `ki`. Der Zustand ist je KI-Besitzer der Zeitpunkt der letzten
## Änderung der Fächer Beim Laden und Bei Stau (`grundsatz_seit`), Start 0. Das Ereignis `ki_zug` (Story 004)
## plant je KI-Besitzer genau einen Zug mit der `quelle` seines Kontos: den ersten auf der nächsten vollen Stunde
## nach der Anlage, jeden weiteren `ki_takt_s` nach dem laufenden. Der Zug gibt noch kein Kommando (Ruhe); die
## Prüfleiter und die Lesezugriffe sind spätere Stories. Der nächste Zug steht nicht im Abschnitt: ihn hält der
## Terminkalender des Kerns; die Hülle merkt ihn nur flüchtig für `geplante_ereignisse`.
## Format v1, Feldreihenfolge: Anzahl der Besitzer, dann je Besitzer (aufsteigend): Besitzer,
## `grundsatz_seit` Beim Laden, `grundsatz_seit` Bei Stau (beide Weltsekunden, mindestens 0).
## Fehlaufrufe gehen über [method Fachsystem.fehler_melden]; die Hülle hat keinen eigenen Zähler.
class_name KiReederei
extends Fachsystem

## Zustandsschlüssel in der Systemordnung.
const SCHLUESSEL: StringName = &"ki"
## Version des Abschnitts (endgültiges Format v1).
const VERSION: int = 1
## Fach Beim Laden von `grundsatz_seit`.
const FACH_BEIM_LADEN: int = 0
## Fach Bei Stau von `grundsatz_seit`.
const FACH_BEI_STAU: int = 1
## Fehlaufruf: Kommando an die KI; die Hülle besitzt noch keines.
const FEHLER_KOMMANDOART: StringName = &"ki_unbekannte_kommandoart"
## Fehlaufruf: Ereignis an die KI; die Hülle besitzt noch keines.
const FEHLER_EREIGNISART: StringName = &"ki_unbekannte_ereignisart"
## Ereignisart des Zugs (ID 30, Phase 60 in den Regeldaten).
const EREIGNIS_ZUG: StringName = &"ki_zug"
## Fehlaufruf: ein `ki_zug` mit einer `quelle`, die keinem KI-Besitzer gehört.
const FEHLER_ZUG_OHNE_BESITZER: StringName = &"ki_zug_ohne_besitzer"
## Grund der Ablehnung jedes Kommandos.
const GRUND_UNBEKANNTE_ART: StringName = &"unbekannte_art"

# KI-Besitzer der Gründung, wie übergeben (Besitzer 0 und Doppelte ergeben keinen Eintrag).
var _ki_besitzer: Array[int]
# Besitzer auf [Beim Laden, Bei Stau] (Array[int] der Länge 2).
var _seit: Dictionary = {}
# Regeldaten des Abschnitts `ki`; null: kein Zug wird geplant.
var _regeldaten: KiRegeldaten
# Flüchtig, nicht im Abschnitt: Besitzer auf die Sekunde seines nächsten Zugs (Terminkalender-Spiegel).
var _naechster_zug: Dictionary = {}
# Register des Verlaufs (Hook-Verweis, kein Zustand); null vor Gründung und Laden.
var _lesesichten: LesesichtRegister
## Test-Seam, kein Zustand: hört jeden Lesezugriff des Lagebilds `(sicht, methode, besitzer, argumente)`.
var lese_beobachter: Callable = Callable()
## Test-Seam, kein Zustand: bekommt das Lagebild jedes Zugs (Besitzer, [KiLage]) am Zuganfang.
var lage_beobachter: Callable = Callable()
## Test-Seam, kein Zustand: hört `kauf_vorpruefen` und `kommando_pruefen` jedes Zugs `(besitzer, name, argumente)`.
var aufruf_beobachter: Callable = Callable()
# Weltdaten (Konstruktor-Abhängigkeit, ADR-0005 §1); null: die Leiter greift nie.
var _welt: WeltLeser
# `linien_max` (Liniennetz) und `start_takt_stufe` (Investitionen) für S6; vom Host über [method linienregeln_setzen] gereicht.
var _linien_max: int = 0
var _start_takt_stufe: int = 0
# `kais_max` (Investitionen) für S2 und S3; vom Host über [method kaisregel_setzen] gereicht.
var _kais_max: int = 0
# Kommando-Schnittstelle des Verlaufs (Hauptverlauf: `kommando_port_setzen`, Fork: `fork_verdrahten`); null: kein Senden.
var _kommandos: KommandoPort
# Hauptverlauf: liefert den jeweils gültigen Port `() -> KommandoPort` (der Kern baut seinen Dienst bei Gründung und
# Laden neu); gilt nur, solange `_kommandos` null ist.
var _port_quelle: Callable = Callable()


## [param ki_besitzer] sind die KI-Besitzer der Gründung (MVP: [2]); Besitzer 0 und Doppelte ergeben keinen
## Eintrag. [param regeldaten] liefert `ki_takt_s`; ohne sie plant die Hülle keinen Zug.
func _init(ki_besitzer: Array[int], regeldaten: KiRegeldaten = null, welt: WeltLeser = null) -> void:
	_ki_besitzer = ki_besitzer.duplicate()
	_regeldaten = regeldaten
	_welt = welt


## Nimmt `linien_max` und die Taktstufe einer neuen Linie (Regeldaten anderer Systeme) als Zahlen für S6; ohne sie kauft die KI
## keine Linie. Wird in jede Kopie übernommen.
func linienregeln_setzen(linien_max: int, start_takt_stufe: int) -> void:
	_linien_max = linien_max
	_start_takt_stufe = start_takt_stufe


## Nimmt `kais_max` (Regeldaten von Investitionen) als Zahl für S2 und S3; ohne ihn greift S3 nie. Wird in jede Kopie übernommen.
func kaisregel_setzen(kais_max: int) -> void:
	_kais_max = kais_max


## Verdrahtet den Hauptverlauf mit seinem [KommandoPort] (der Host ruft es nach dem Bau des Kerns); ohne Port sendet die
## KI nichts.
func kommando_port_setzen(port: KommandoPort) -> void:
	_kommandos = port


## Verdrahtet den Hauptverlauf mit einer Quelle `() -> KommandoPort`, die bei jedem Zug den gültigen Port liefert
## (der Kern ersetzt seinen Dienst bei Gründung und Laden). Der Host übergibt `kern.kommando_dienst`.
func kommando_port_quelle_setzen(quelle: Callable) -> void:
	_port_quelle = quelle


## Der Fork sendet über den Port des Forks, nie über den des Originals.
func fork_verdrahten(port: KommandoPort) -> void:
	_kommandos = port
	_port_quelle = Callable()


func schluessel() -> StringName:
	return SCHLUESSEL


func version() -> int:
	return VERSION


## Die Besitzer mit Eintrag, aufsteigend; leer vor Startzustand oder Laden.
func besitzer() -> Array[int]:
	var ergebnis: Array[int] = []
	for b: int in _seit:
		ergebnis.append(b)
	ergebnis.sort()
	return ergebnis


## Zeitpunkt der letzten Änderung des [param fach] ([constant FACH_BEIM_LADEN] oder [constant FACH_BEI_STAU])
## von [param besitzer_]; 0, wenn er keinen Eintrag hat oder das Fach unbekannt ist.
func grundsatz_seit(besitzer_: int, fach: int) -> int:
	if not _seit.has(besitzer_) or fach < 0 or fach > FACH_BEI_STAU:
		return 0
	return (_seit[besitzer_] as Array)[fach]


## Format v1: siehe Kopf der Datei.
func abschnitt_schreiben(schreiber: AbschnittSchreiber) -> void:
	var geordnet: Array[int] = besitzer()
	schreiber.ganzzahl(geordnet.size())
	for b: int in geordnet:
		schreiber.ganzzahl(b)
		schreiber.ganzzahl(grundsatz_seit(b, FACH_BEIM_LADEN))
		schreiber.ganzzahl(grundsatz_seit(b, FACH_BEI_STAU))


## Liest v1 auf einer Kopie. Eine unbekannte Version, ein fehlendes oder überzähliges Feld, ein Besitzer unter 1
## oder nicht aufsteigend, eine negative Anzahl oder ein negativer Zeitpunkt liefert false und lässt den Zustand
## unverändert.
func abschnitt_lesen(leser: AbschnittLeser, version_: int) -> bool:
	if version_ != VERSION:
		return false
	var anzahl: int = leser.ganzzahl()
	var gelesen: Dictionary = {}
	var letzter: int = 0
	for i: int in maxi(anzahl, 0):
		var b: int = leser.ganzzahl()
		var beim_laden: int = leser.ganzzahl()
		var bei_stau: int = leser.ganzzahl()
		if not leser.ok() or b <= letzter or beim_laden < 0 or bei_stau < 0:
			return false
		letzter = b
		gelesen[b] = [beim_laden, bei_stau]
	if anzahl < 0 or not leser.ok() or not leser.am_ende():
		return false
	_seit = gelesen
	_naechster_zug.clear()
	return true


## Ob die Migration einen fehlenden Abschnitt `ki` mit dem Startzustand anlegen darf (ADR-0002 §8, GDD Regel 11):
## für jede gespeicherte Schema-Version ja.
func startzustand_vorgesehen(_schema_version: int) -> bool:
	return true


## Der Abschnitt `ki` v1 im Startzustand als Werteliste (Format wie [method abschnitt_schreiben]): je KI-Besitzer
## aufsteigend `grundsatz_seit` 0 für beide Fächer. [param konto_besitzer] (`Array[int]`) sind die Besitzer mit Konto in
## der Welt; wer dort fehlt, bekommt keinen Eintrag, eine KI wird nie nachträglich angelegt. `null` heißt: nicht geprüft,
## alle Besitzer der Gründung. Ändert keinen Zustand.
func startzustand_werte(konto_besitzer: Variant = null) -> Array:
	var geordnet: Array[int] = []
	for b: int in _ki_besitzer:
		if b >= 1 and not geordnet.has(b) and (konto_besitzer == null or (konto_besitzer as Array).has(b)):
			geordnet.append(b)
	geordnet.sort()
	var werte: Array = [geordnet.size()]
	for b: int in geordnet:
		werte.append_array([b, 0, 0])
	return werte


func kopieren() -> Fachsystem:
	var kopie: KiReederei = KiReederei.new(_ki_besitzer, _regeldaten, _welt)
	kopie._naechster_zug = _naechster_zug.duplicate()
	kopie.linienregeln_setzen(_linien_max, _start_takt_stufe)
	kopie.kaisregel_setzen(_kais_max)
	# Die Kopie dient dem Fork (der `fork_verdrahten` ruft) oder der Ladeprüfung und wird nie Hauptverlauf: Sie erbt keinen
	# Port, sonst sendete eine unverdrahtete Kopie in den Hauptverlauf.
	for b: int in _seit:
		kopie._seit[b] = (_seit[b] as Array).duplicate()
	return kopie


func ereignisarten() -> Array[StringName]:
	return [EREIGNIS_ZUG]


func kommandoarten() -> Array[StringName]:
	return []


## Lehnt jedes Kommando ab; die Hülle besitzt keines.
func kommando_pruefen(_kommando: Kommando) -> PruefErgebnis:
	var ergebnis: PruefErgebnis = PruefErgebnis.new()
	ergebnis.grund = GRUND_UNBEKANNTE_ART
	ergebnis.angenommen = false
	return ergebnis


## Wirkt nie; ein Aufruf ist ein Fehlaufruf.
func kommando_anwenden(kommando: Kommando) -> Wirkung:
	fehler_melden(FEHLER_KOMMANDOART, kommando.besitzer)
	return Wirkung.new()


## Behandelt einen `ki_zug`: plant den nächsten Zug [code]ereignis.zeit + ki_takt_s[/code] (mit dem jetzt gültigen
## Takt) für den Besitzer, dessen Kontoquelle das Ereignis trägt. Der Zug gibt hier kein Kommando (Ruhe). Eine
## andere Art oder eine fremde `quelle` ist ein Fehlaufruf.
func ereignis_behandeln(ereignis: Ereignis) -> void:
	if ereignis.art != EREIGNIS_ZUG:
		fehler_melden(FEHLER_EREIGNISART, ereignis.nummer)
		return
	var b: int = _besitzer_zu_quelle(ereignis.quelle)
	if b == 0:
		fehler_melden(FEHLER_ZUG_OHNE_BESITZER, ereignis.quelle)
		return
	if _lesesichten != null:
		# Einmal je Zug für Lagebild und Vorprüfung: Bis zum Senden ändert der Zug keinen Zustand (ADR-0005 §3).
		var investitionen: InvestitionenLesesicht = _lesesichten.sicht(KiLage.SICHT_INVESTITIONEN) as InvestitionenLesesicht
		var lage: KiLage = lage_bauen(b, investitionen)
		if lage_beobachter.is_valid():
			lage_beobachter.call(b, lage)
		_zug_senden(b, lage, ereignis.zeit, investitionen)
	if _regeldaten != null:
		_naechster_zug[b] = KiTakt.naechster_zug(ereignis.zeit, _regeldaten.takt_s())


## Die Ereignisse, die der Kern einreiht: je KI-Besitzer genau ein `ki_zug` mit der Kontoquelle, aufsteigend nach
## Besitzer. Leer ohne Regeldaten oder vor dem Startzustand.
func geplante_ereignisse() -> Array[Ereignis]:
	var liste: Array[Ereignis] = []
	for b: int in besitzer():
		if _naechster_zug.has(b):
			var ereignis: Ereignis = Ereignis.new()
			ereignis.zeit = _naechster_zug[b] as int
			ereignis.art = EREIGNIS_ZUG
			ereignis.quelle = Kennungen.konto_quelle(b)
			liste.append(ereignis)
	return liste


## Baut das Lagebild von [param besitzer_] frisch aus den Lesesichten des Verlaufs; leer ohne Register. Die KI
## hält es nicht ab (Regel 11). [param investitionen]: siehe [method KiLage.bauen].
func lage_bauen(besitzer_: int, investitionen: InvestitionenLesesicht = null) -> KiLage:
	if _lesesichten == null:
		return KiLage.new()
	var lage: KiLage = KiLage.bauen(_lesesichten, besitzer_, lese_beobachter, investitionen)
	lage.seit_beim_laden = grundsatz_seit(besitzer_, FACH_BEIM_LADEN)
	lage.seit_bei_stau = grundsatz_seit(besitzer_, FACH_BEI_STAU)
	return lage


## Merkt das Register des Verlaufs (auch nach Laden und Fork); es ist kein Zustand.
func nach_laden_ableiten(lesesichten: LesesichtRegister) -> void:
	_lesesichten = lesesichten


# Läuft die Prüfleiter und sendet das angenommene Kommando (höchstens eines, Eingriffs-ID 0, ohne Journal).
func _zug_senden(b: int, lage: KiLage, zeit: int, investitionen: InvestitionenLesesicht) -> void:
	var port: KommandoPort = _kommandos
	if port == null and _port_quelle.is_valid():
		port = _port_quelle.call() as KommandoPort
	if _regeldaten == null or _welt == null or port == null:
		return
	var leiter: KiPruefleiter = KiPruefleiter.new(_welt, _regeldaten, _lesesichten, port)
	leiter.fehler = fehler_melden
	leiter.investitionen_setzen(investitionen)
	leiter.linienregeln_setzen(_linien_max, _start_takt_stufe)
	leiter.kaisregel_setzen(_kais_max)
	if aufruf_beobachter.is_valid():
		leiter.beobachter = func(name: StringName, argumente: Array) -> void: aufruf_beobachter.call(b, name, argumente)
	var k: Kommando = leiter.laufen(lage, zeit)
	if k != null:
		# Eine Ablehnung hier bleibt ohne Wirkung und ohne Fehlerzähler (GDD Regel 10, Investitionen Regel 3).
		var e: PruefErgebnis = port.kommando_senden(k)
		if e != null and e.angenommen and k.art == KiPruefleiter.ART_GRUNDSATZ_SETZEN:
			_grundsatz_seit_setzen(b, k.nutzdaten.get(KiPruefleiter.NUTZ_FACH) as StringName, zeit)


# Schreibt `grundsatz_seit` des Fachs in der Wirkung des Zugs (Zeitpunkt des Zugs); Am Kai hat kein Fach im Abschnitt.
func _grundsatz_seit_setzen(b: int, fach: StringName, zeit: int) -> void:
	if not _seit.has(b):
		return
	if fach == KiPruefleiter.FACH_BEIM_LADEN:
		(_seit[b] as Array)[FACH_BEIM_LADEN] = zeit
	elif fach == KiPruefleiter.FACH_BEI_STAU:
		(_seit[b] as Array)[FACH_BEI_STAU] = zeit


# Besitzer mit Eintrag, dessen Kontoquelle [param quelle] ist; 0, wenn keiner.
func _besitzer_zu_quelle(quelle: int) -> int:
	for b: int in _seit:
		if Kennungen.konto_quelle(b) == quelle:
			return b
	return 0


## Legt je KI-Besitzer `grundsatz_seit` mit 0 für beide Fächer an (GDD Regel 11) und plant den ersten Zug auf der
## nächsten vollen Stunde nach dem Ende des Vorlaufs (Regel 3, Story 019), sofern Regeldaten da sind. Aus
## [param gruendung] liest die KI nur `vorlauf_s`.
func startzustand_anlegen(gruendung: Gruendung, lesesichten: LesesichtRegister) -> void:
	_lesesichten = lesesichten
	_seit.clear()
	_naechster_zug.clear()
	var vorlauf_s: int = gruendung.vorlauf_s if gruendung != null else 0
	for b: int in _ki_besitzer:
		if b >= 1 and not _seit.has(b):
			_seit[b] = [0, 0]
			if _regeldaten != null:
				_naechster_zug[b] = KiTakt.erster_zug(lesesichten.laufzeit_s(), vorlauf_s)


## Verwirft den Startzustand einer gescheiterten Gründung: kein KI-Besitzer, kein geplanter Zug.
func startzustand_verwerfen() -> void:
	_seit.clear()
	_naechster_zug.clear()
