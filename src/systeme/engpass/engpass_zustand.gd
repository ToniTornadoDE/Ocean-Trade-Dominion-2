## Zustandsbehälter von Engpass und Grundsätze (Engpass Story 005; GDD Regeln 1, 2, 7, 17;
## ADR-0005 §2; TR-engpass-001, TR-engpass-006).
##
## Hält je (Besitzer, Hafen) ein [EngpassPaar] und je Besitzer die drei Grundsätze
## ([EngpassGrundsaetze]). Die Klassen halten Werte, keine Regeln: Zuweisung, Prüfung und
## Schreiben des Abschnitts folgen in den Stories 006 bis 023. Nur ganze Zahlen. Ein Paar ohne
## Schiffe hat keinen Eintrag. Besitzer 0 (Welt) hat weder Paar noch Grundsätze; gültig sind
## Besitzer 1 bis 255. Der Fehlerweg läuft nicht über diese Klassen, sie melden nichts.
##
## Die drei Hilfsklassen liegen als innere Klassen hier, weil die Story nur diese Datei vorsieht.
class_name EngpassZustand
extends RefCounted

## Kleinster gültiger Besitzer.
const BESITZER_MIN: int = 1
## Größter gültiger Besitzer.
const BESITZER_MAX: int = 255
## Marke für „kein Wert“: `stau_seit` ohne Stau und `kais` ohne Abweichung von `start_kais`.
const KEINE: int = -1

## Wahlen Am Kai (Regel 7). Die erste ist der Standard. Der Index einer Wahl in ihrer Liste ist der Grundsatz-Code in
## `Wirkung.alter_wert` (Story simulationskern/070) und im Nachweis-Eintrag: nur am Ende anhängen, nie umsortieren,
## nie entfernen (ein Test hält die Reihenfolge fest).
const AM_KAI_WAHLEN: Array[StringName] = [&"zuerst_da", &"dichter_takt", &"wenig_arbeit"]
## Wahlen Beim Laden. Die erste ist der Standard.
const BEIM_LADEN_WAHLEN: Array[StringName] = [&"aelteste", &"direkt", &"wertvoll"]
## Wahlen Bei Stau. Die erste ist der Standard.
const BEI_STAU_WAHLEN: Array[StringName] = [&"voll_laden", &"kurz_laden"]

## Schlüssel: `besitzer * PAAR_FAKTOR + hafen`, damit die Reihenfolge nach (Besitzer, Hafen) stimmt.
const PAAR_FAKTOR: int = 1 << 32

var _paare: Dictionary[int, EngpassPaar] = {}
var _grundsaetze: Dictionary[int, EngpassGrundsaetze] = {}


## Eine Anfrage in der Warteschlange eines Paars (Regel 2).
class EngpassAnfrage extends RefCounted:
	## Kennung des Schiffs.
	var schiff: int = 0
	## Quelle (Reederei-Herkunft) des Schiffs; Ordnungsschlüssel der Warteschlange.
	var quelle: int = 0
	## Sekunde der Anfrage.
	var anfrage_t: int = 0

	## Legt eine Anfrage an.
	static func neu(schiff_: int, quelle_: int, anfrage_t_: int) -> EngpassAnfrage:
		var a: EngpassAnfrage = EngpassAnfrage.new()
		a.schiff = schiff_
		a.quelle = quelle_
		a.anfrage_t = anfrage_t_
		return a

	## Tiefe Kopie.
	func kopieren() -> EngpassAnfrage:
		return EngpassAnfrage.neu(schiff, quelle, anfrage_t)


## Der Zustand eines (Besitzer, Hafen)-Paars (Regel 2).
class EngpassPaar extends RefCounted:
	## Zahl der Kais, nur bei Abweichung von `start_kais`; sonst [constant EngpassZustand.KEINE].
	var kais: int = EngpassZustand.KEINE
	## Zahl der Schiffe Am Kai.
	var belegt: int = 0
	## Wartende Schiffe als Menge, aufsteigend nach `quelle` gehalten (Story 006).
	var warteschlange: Array[EngpassAnfrage] = []
	## Beginn des ununterbrochenen Staus in Sekunden oder [constant EngpassZustand.KEINE].
	var stau_seit: int = EngpassZustand.KEINE

	## Tiefe Kopie: eigene Anfragen, eigene Liste.
	func kopieren() -> EngpassPaar:
		var p: EngpassPaar = EngpassPaar.new()
		p.kais = kais
		p.belegt = belegt
		p.stau_seit = stau_seit
		for a: EngpassAnfrage in warteschlange:
			p.warteschlange.append(a.kopieren())
		return p


## Die drei Grundsätze eines Besitzers (Regel 7). Gespeichert wird der Name, nie eine Nummer.
class EngpassGrundsaetze extends RefCounted:
	## Wahl Am Kai.
	var am_kai: StringName = EngpassZustand.AM_KAI_WAHLEN[0]
	## Wahl Beim Laden.
	var beim_laden: StringName = EngpassZustand.BEIM_LADEN_WAHLEN[0]
	## Wahl Bei Stau.
	var bei_stau: StringName = EngpassZustand.BEI_STAU_WAHLEN[0]

	## Tiefe Kopie.
	func kopieren() -> EngpassGrundsaetze:
		var g: EngpassGrundsaetze = EngpassGrundsaetze.new()
		g.am_kai = am_kai
		g.beim_laden = beim_laden
		g.bei_stau = bei_stau
		return g


## Die Wahlen eines Fachs (`am_kai`, `beim_laden`, `bei_stau`), die erste ist der Standard; für ein
## unbekanntes Fach leer.
static func wahlen_des_fachs(fach: StringName) -> Array[StringName]:
	match fach:
		&"am_kai":
			return AM_KAI_WAHLEN
		&"beim_laden":
			return BEIM_LADEN_WAHLEN
		&"bei_stau":
			return BEI_STAU_WAHLEN
	var leer: Array[StringName] = []
	return leer


## Wahr, wenn `besitzer` zwischen 1 und 255 liegt.
static func besitzer_gueltig(besitzer: int) -> bool:
	return besitzer >= BESITZER_MIN and besitzer <= BESITZER_MAX


## Die Grundsätze von `besitzer`; ein Besitzer ohne Eintrag erhält die Standardwahl.
## Für einen ungültigen Besitzer (0 oder außerhalb 1 bis 255) `null`.
func grundsaetze(besitzer: int) -> EngpassGrundsaetze:
	if not besitzer_gueltig(besitzer):
		return null
	if not _grundsaetze.has(besitzer):
		_grundsaetze[besitzer] = EngpassGrundsaetze.new()
	return _grundsaetze[besitzer]


## Die gespeicherten Grundsätze von `besitzer` oder `null`, wenn er keinen Eintrag hat; legt nie einen an
## (anders als [method grundsaetze]), also für lesende Aufrufe.
func grundsaetze_lesen(besitzer: int) -> EngpassGrundsaetze:
	return _grundsaetze.get(besitzer, null)


## Das Paar (`besitzer`, `hafen`) oder `null`, wenn es keinen Eintrag hat.
func paar(besitzer: int, hafen: int) -> EngpassPaar:
	return _paare.get(_schluessel(besitzer, hafen), null)


## Setzt das Paar. Für einen ungültigen Besitzer tut es nichts.
func paar_setzen(besitzer: int, hafen: int, p: EngpassPaar) -> void:
	if besitzer_gueltig(besitzer):
		_paare[_schluessel(besitzer, hafen)] = p


## Entfernt den Eintrag des Paars.
func paar_entfernen(besitzer: int, hafen: int) -> void:
	_paare.erase(_schluessel(besitzer, hafen))


## Zahl der Paare mit Eintrag.
func paar_anzahl() -> int:
	return _paare.size()


## Besitzer des Paarschlüssels (siehe [method paar_schluessel]).
static func schluessel_besitzer(schluessel: int) -> int:
	return schluessel / PAAR_FAKTOR


## Hafenkennung des Paarschlüssels.
static func schluessel_hafen(schluessel: int) -> int:
	return schluessel % PAAR_FAKTOR


## Schlüssel aller Paare, aufsteigend nach (Besitzer, Hafen).
func paar_schluessel() -> Array[int]:
	var liste: Array[int] = []
	liste.assign(_paare.keys())
	liste.sort()
	return liste


## Besitzer mit eigenem Grundsätze-Eintrag, aufsteigend.
func grundsatz_besitzer() -> Array[int]:
	var liste: Array[int] = []
	liste.assign(_grundsaetze.keys())
	liste.sort()
	return liste


## Das Paar zum Schlüssel aus [method paar_schluessel].
func paar_zu_schluessel(schluessel: int) -> EngpassPaar:
	return _paare.get(schluessel, null)


## Setzt die Grundsätze eines gültigen Besitzers; ein ungültiger Besitzer wird ignoriert.
func grundsaetze_setzen(besitzer: int, g: EngpassGrundsaetze) -> void:
	if besitzer_gueltig(besitzer):
		_grundsaetze[besitzer] = g


## Entfernt den Grundsätze-Eintrag von [param besitzer]; ohne Eintrag geschieht nichts.
func grundsaetze_entfernen(besitzer: int) -> void:
	_grundsaetze.erase(besitzer)


## Tiefe Kopie des ganzen Zustands für den Fork.
func kopieren() -> EngpassZustand:
	var z: EngpassZustand = EngpassZustand.new()
	for k: int in _paare:
		z._paare[k] = _paare[k].kopieren()
	for b: int in _grundsaetze:
		z._grundsaetze[b] = _grundsaetze[b].kopieren()
	return z


func _schluessel(besitzer: int, hafen: int) -> int:
	return besitzer * PAAR_FAKTOR + hafen
