## Basisklasse jedes Fachsystems (ADR-0005 §1, Key Interfaces; Nachtrag 2026-12-12).
##
## Kein Knoten, keine Singletons der Laufzeit. Ein System tritt beim Kern nur in dieser Form auf und
## meldet sich mit [method Kern.modul_registrieren] an. Die abstrakten Methoden sind Pflicht;
## die sieben Hooks haben Standardrümpfe und werden vom Kern in Systemordnung gerufen
## ([constant Kern.SYSTEMORDNUNG]). Ports und Objekte des Hosts kommen per Konstruktor, die APIs
## anderer Fachsysteme nur im Hook [method apis_verdrahten] über das [ApiRegister].
##
## Tests bauen nie [code]mock()[/code] oder [code]new()[/code] auf dieser Klasse (@abstract),
## sondern leiten von ihr ab.
@abstract
class_name Fachsystem
extends RefCounted

## Fehler-Port des Verlaufs, in dem dieses System läuft; setzt der Kern bei der Registrierung, der
## Fork für seine Kopien (Story 046). null, solange das System keinem Verlauf angehört.
var _fehler_port: FehlerPort = null


## Zustandsschlüssel des Abschnitts, zum Beispiel [code]&"liniennetz"[/code]. Muss in der
## Systemordnung stehen.
@abstract func schluessel() -> StringName
## Aktuelle Version des Abschnitts.
@abstract func version() -> int
## Schreibt den Abschnitt in fester, im Code dokumentierter Feldreihenfolge.
@abstract func abschnitt_schreiben(schreiber: AbschnittSchreiber) -> void
## Liest den Abschnitt auf einer Kopie, migriert Version für Version; false bei Scheitern.
@abstract func abschnitt_lesen(leser: AbschnittLeser, version: int) -> bool
## Tiefe Kopie des Zustands für einen Fork, unverdrahtet; unveränderliche Ableitungen dürfen geteilt werden.
@abstract func kopieren() -> Fachsystem
## Ereignisarten dieses Systems, nur Namen; IDs und Phasen kommen aus den Regeldaten.
@abstract func ereignisarten() -> Array[StringName]
## Kommandoarten, die dieses System besitzt.
@abstract func kommandoarten() -> Array[StringName]
## Wirkungsfreie Prüfung; gibt Annahme oder den ersten Grund in Tabellenreihenfolge zurück.
@abstract func kommando_pruefen(kommando: Kommando) -> PruefErgebnis
## Wiederholt die Prüfung, wendet das Kommando an und liefert die Wirkung (gezahlter Betrag).
@abstract func kommando_anwenden(kommando: Kommando) -> Wirkung
## Behandelt ein Ereignis der eigenen Ereignisarten.
@abstract func ereignis_behandeln(ereignis: Ereignis) -> void


## Hook: Startzustand einer neuen Welt (ADR-0001 Entscheidung 7), in Systemordnung.
## Standard: tut nichts (leerer Abschnitt). Nur identitaet wertet [param gruendung] aus.
func startzustand_anlegen(_gruendung: Gruendung, _lesesichten: LesesichtRegister) -> void:
	return


## Hook: Verwirft den Startzustand einer Gründung, die gescheitert ist (ADR-0001 Entscheidung 7: Der Kern
## verwirft den neuen Startzustand, die Lesesichten bleiben bis zum Neuladen leer). Der Kern ruft ihn für jedes
## System, wenn die Gründung nicht mit `ok` oder `nicht_verfuegbar` endet. Standard: tut nichts.
func startzustand_verwerfen() -> void:
	return


## Hook: Rechnet die Spielzeit der Gründung aus dem gelesenen Zustand zurück (ADR-0002 §7, Nachtrag 2026-12-22); 0, wenn das
## System sie nicht bestimmen kann (Standard). Wirkungsfrei. Der Kern ruft ihn einmal je Laden, wenn der Platz keine
## Gründungszeit trägt, und nimmt den ersten Wert über 0. [param spielzeit_s] ist die Spielzeit des Platzes.
func gruendungszeit_zurueckrechnen(_spielzeit_s: int) -> int:
	return 0


## Hook: Abgeleitetes neu aufbauen, nach Laden, Gründung und Fork, in Systemordnung.
func nach_laden_ableiten(_lesesichten: LesesichtRegister) -> void:
	return


## Hook: Lesesicht dieses Systems zum aktuellen Stand seines Verlaufs; null ohne Lesesicht (Standard).
## [param register] ist das Register desselben Verlaufs (Laufzeit, Sichten anderer Systeme nach Matrix §8).
## Der Hook legt das Register nicht ab und liest nur Richtungen der Matrix; ein Zyklus liefert dem inneren
## Aufruf null.
func lesesicht(_register: LesesichtRegister) -> Lesesicht:
	return null


## Hook: nach jedem abgeschlossenen Ereignis oder Kommando (Fracht: Wegplan genau einmal).
func abschluss_nach_aufruf() -> void:
	return


## Hook (ADR-0005 §7, Nachtrag 2026-12-21; ADR-0007 §3a Punkt 5): Werte 4 und 5 des Eintrags im Ring der
## Logbuch-Zusammenfassungen für das eben gelaufene [param _ereignis]. Der Kern ruft ihn nur im Hauptverlauf, nur nach
## dem Lauf eines Ereignisses der Arten `stichtag` (nur Besitzer 1), `ereignis_planen`, `ereignis_beginn` und
## `ereignis_ende`, und nur beim besitzenden System. Leer (Standard) heißt: Wert 4 und 5 bleiben wie im Strom.
## Der Hook liest nur und wirkt nie auf Zustand, Fehlerzähler oder Prüfsumme.
## [codeblock]
## func logbuch_werte(ereignis: Ereignis) -> PackedInt64Array:
##     return PackedInt64Array([saldo_der_periode, 0])
## [/codeblock]
func logbuch_werte(_ereignis: Ereignis) -> PackedInt64Array:
	return PackedInt64Array()


## Invarianten, die über Systemgrenzen gelten; nur Lesesichten lesen. Standard: keine.
func invarianten() -> Array[Invariante]:
	return []


## Setzt den Fehler-Port des Verlaufs. Ruft der Kern bei [method Kern.modul_registrieren], der
## Fork für jede Kopie mit dem Port des Forks.
func fehler_port_setzen(port: FehlerPort) -> void:
	_fehler_port = port


## Meldet einen Fehlaufruf an den Kern ([method FehlerPort.melden]): E des eigenen Verlaufs steigt
## um 1, der Zustand bleibt. Ohne Port (System außerhalb eines Verlaufs) geschieht nichts.
func fehler_melden(art: StringName, schluessel: int) -> void:
	if _fehler_port != null:
		_fehler_port.melden(art, schluessel)


## Hook: Der Fork ruft ihn für jede Kopie, nachdem er seinen [KommandoPort] gebaut hat. Ein System,
## das Kommandos sendet (KI), verdrahtet sich hier auf [param port] statt auf den Port, den die Kopie
## vom Original mitbringt. Standard: tut nichts. Der Hauptverlauf ruft ihn nie.
func fork_verdrahten(_port: KommandoPort) -> void:
	return


## Eigener Fehlerzähler, den die CI zusätzlich zu E prüft. Standard: 0.
func fehlerzaehler() -> int:
	return 0


## Hook: einmal beim Start, in Systemordnung, vor Laden und Gründung; holt über [param register]
## die APIs anderer Systeme, die die Matrix (ADR-0005 §8) diesem System erlaubt.
## Ein zweiter Aufruf ist ein Startfehler.
func apis_verdrahten(_register: ApiRegister) -> void:
	return


## Hook: nur beim Laden, in Systemordnung, nach allen [method nach_laden_ableiten]; trägt
## Schritt 9 der Ladefolge (ADR-0002 §9). Nicht nach Gründung oder Fork.
func nach_laden(_ladekontext: Ladekontext) -> void:
	return
