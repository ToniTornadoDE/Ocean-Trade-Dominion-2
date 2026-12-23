## Sicht von Engpass und Grundsätze je (Besitzer, Hafen) (Engpass Story 019, GDD Regeln 13 und
## 15, States and Transitions, TR-engpass-008, ADR-0005 §3 und §7). Die Datei heißt aus historischen
## Gründen `engpass_lesesicht.gd`; der Hook im [LesesichtRegister] ist [EngpassRegisterLesesicht].
##
## Ein Engpass ist kein gespeicherter Zustand, er wird gelesen. Die Sicht trägt `kais`, `belegt`,
## `stau_seit`, die wartende Ladung von b, ob die Bremse greift, `kai_last_pm`, `kais_noetig` und die
## beiden Lagen (Kai-Lage und Bremse). Sie besteht nur aus Ganzzahlen und Aufzählungswerten, hält keine
## Referenz auf Zustandsobjekte und ist eine reine Funktion des Zustands, der Regeldaten und der
## Werte der [Quelle]. Der Bau schreibt nichts, meldet nichts an den Fehlerzähler des Kerns und
## zieht keinen Zufall. `Engpass.paar_sicht` baut sie neu; die Sicht trägt `snapshot_id` −1 und gilt nur
## bis zum Ende des Aufrufs; der Aufrufer legt sie nicht ab.
class_name EngpassPaarSicht
extends Lesesicht

## Wert für „keine Angabe“ in `stau_seit` (gleich `KEINE` des Zustands).
const KEINE: int = EngpassZustand.KEINE

## Besuche einer Linie je Takt an einem Hafen am Ende ihrer Folge (GDD Formel `kai_last_pm`, `besuche_je_umlauf`).
const BESUCHE_WENDEHAFEN: int = 1
## Besuche einer Linie je Takt an einem Hafen in der Mitte ihrer Folge: auf der Hin- und auf der Rückfahrt.
const BESUCHE_ZWISCHENHAFEN: int = 2

## Lage am Kai (GDD States and Transitions), gelesen, nicht gespeichert.
enum Lage { FREI, VOLL, STAU, KAI_ENGPASS }
## Bremse am Hafen (GDD States and Transitions).
enum Bremse { OFFEN, GEBREMST }


## Eine Linie des Besitzers, die den Hafen anläuft: die Werte für `anlaeufe_tag`.
class LinienAnlauf extends RefCounted:
	## Besuche der Linie an diesem Hafen je Takt: 1 (Wendehafen) oder 2 (Zwischenhafen).
	var besuche_je_umlauf: int = 0
	## Taktabstand der Linie in Sekunden.
	var takt_s: int = 0
	## Geplante Liegezeit der Bezugsklasse der Linie in Sekunden (Schiffe und Reisen).
	var halt_s: int = 0


	## Baut einen Eintrag aus den drei Werten.
	static func neu(besuche_je_umlauf_: int, takt_s_: int, halt_s_: int) -> LinienAnlauf:
		var a: LinienAnlauf = LinienAnlauf.new()
		a.besuche_je_umlauf = besuche_je_umlauf_
		a.takt_s = takt_s_
		a.halt_s = halt_s_
		return a


## Woher die Sicht die Werte fremder Systeme liest: wartende Ladung von b (Lesesicht von Fracht)
## und die Linien am Hafen (Lesesicht des Liniennetzes, `halt_s` aus Schiffe und Reisen). Der
## Standard kennt nichts (0, keine Linien). `Engpass` setzt im Kern eine Quelle, die alle drei
## Werte aus den Lesesichten des Registers liest (Story 036, Story entscheidung/016).
class Quelle extends RefCounted:
	## Wartende Ladung von [param besitzer] am Hafen in TEU.
	func wartend_b(_besitzer: int, _hafen: int) -> int:
		return 0


	## Die aktiven Linien von [param besitzer], die [param hafen] anlaufen.
	func linien_am_hafen(_besitzer: int, _hafen: int) -> Array[LinienAnlauf]:
		return []


	## Die Linie des Schiffs (Lesesicht des Liniennetzes oder der Schiffe); 0 heißt keine oder
	## unbekannte Linie: das Schiff zählt dann in keiner Linie (Story 020).
	func linie_von(_schiff: int) -> int:
		return 0


## Kaizahl von b am Hafen; 0 bei unbekanntem Hafen oder Besitzer.
var kais: int = 0
## Zahl der Schiffe Am Kai.
var belegt: int = 0
## Zeit, seit der die Warteschlange ohne Unterbrechung nicht leer ist, sonst [constant KEINE].
var stau_seit: int = KEINE
## Wartende Ladung von b am Hafen in TEU.
var wartend_b: int = 0
## Ob die Umsteige-Bremse greift (`wartend_b >= umstieg_grenze_teu`).
var bremse_greift: bool = false
## Geplante Anläufe je Tag: Summe über die Linien von `besuche_je_umlauf · rund_div(86400, takt_s)`.
var anlaeufe_tag: int = 0
## Geplante Kai-Auslastung in Promille (GDD `kai_last_pm`).
var kai_last_pm: int = 0
## Kleinste Kaizahl mit höchstens 1000 ‰ (GDD `kais_noetig`).
var kais_noetig: int = 0
## Die Schiffe der Warteschlange (`quelle`-Werte) in der Reihenfolge der nächsten Zuweisungen
## (Story 020): dieselbe Wahl wie `zuweisen`, bei fester Zeit [member gueltig_ab_s] wiederholt.
var warteschlange: Array[int] = []
## Die Schiffe aus [member warteschlange], die über die Alterssicherung vorgehen (Wartezeit ab
## `stau_dauer_s`), in der Reihenfolge `anfrage_t`, `quelle`. Sie stehen am Anfang der Folge.
var vorgehend: Array[int] = []
## Lage am Kai.
var lage: Lage = Lage.FREI
## Bremszustand.
var bremse: Bremse = Bremse.OFFEN


## Baut die Sicht für ein Paar. [param paar] ist der gespeicherte Eintrag oder `null`; [param kais_]
## die geltende Kaizahl; [param jetzt] die Laufzeit in Sekunden; [param quelle] darf `null` sein.
## Rechnet nur; ändert weder [param paar] noch einen Zähler.
static func bauen(paar: EngpassZustand.EngpassPaar, kais_: int, besitzer: int, hafen: int,
		jetzt: int, regeldaten: EngpassRegeldaten, quelle: Quelle) -> EngpassPaarSicht:
	var s: EngpassPaarSicht = EngpassPaarSicht.new()
	s.snapshot_id = -1
	s.gueltig_ab_s = jetzt
	s.kais = kais_
	if paar != null:
		s.belegt = paar.belegt
		s.stau_seit = paar.stau_seit
	var q: Quelle = quelle if quelle != null else Quelle.new()
	s.wartend_b = q.wartend_b(besitzer, hafen)
	s.bremse_greift = s.wartend_b >= regeldaten.umstieg_grenze_teu
	s.bremse = Bremse.GEBREMST if s.bremse_greift else Bremse.OFFEN
	s._last_rechnen(q.linien_am_hafen(besitzer, hafen))
	var nicht_leer: bool = paar != null and not paar.warteschlange.is_empty()
	s.lage = _lage(s, nicht_leer, jetzt, regeldaten)
	return s


# Lage am Kai: Warteschlange nicht leer ist Stau, ab `stau_dauer_s` Kai-Engpass; sonst Frei bei
# `belegt < kais`, sonst Voll.
static func _lage(s: EngpassPaarSicht, warteschlange_nicht_leer: bool, jetzt: int,
		regeldaten: EngpassRegeldaten) -> Lage:
	if warteschlange_nicht_leer:
		if jetzt - s.stau_seit >= regeldaten.stau_dauer_s:
			return Lage.KAI_ENGPASS
		return Lage.STAU
	return Lage.FREI if s.belegt < s.kais else Lage.VOLL


# `anlaeufe_tag` und die beiden Planwerte. Die Linien dürfen verschiedene `halt_s` haben: die Last
# rechnet mit der Summe der Anlaufzeiten (`Σ anlaeufe_i · halt_i`), als wären es ein Anlauf mit
# dieser Dauer; das ist für `kai_last_pm` und `kais_noetig` dasselbe wie `anlaeufe_tag · halt_s`
# bei gleichem Halt, ohne einen Mittelwert zu runden. Die Rechnung nutzt einen eigenen
# Fehlerzähler: Lesen ändert den Zähler des Kerns nicht.
func _last_rechnen(linien: Array[LinienAnlauf]) -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var summe_s: int = 0
	for a: LinienAnlauf in linien:
		if a.takt_s <= 0:
			continue
		var je_linie: int = a.besuche_je_umlauf * Festkomma.rund_div(EngpassFormeln.TAG_S, a.takt_s, fehler)
		anlaeufe_tag += je_linie
		summe_s += je_linie * a.halt_s
	kais_noetig = EngpassFormeln.kais_noetig(1, summe_s, fehler)
	if kais > 0:
		kai_last_pm = EngpassFormeln.kai_last_pm(1, summe_s, kais, fehler)
