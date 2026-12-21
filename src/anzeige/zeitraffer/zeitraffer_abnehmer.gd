## Abnehmer des Zeitraffers am Ereignisstrom: Anmeldung, Rechengrenze, Entnahme im Pull-Verfahren und Tipp
## (GDD `zeitraffer-rueckkehr-logbuch.md`, Regeln 3, 4 und 7, Zustand Aufholen; Zeitraffer-Story 005,
## TR-zeitraffer-002, TR-zeitraffer-006; ADR-0007 §3).
##
## Der Abnehmer hält nur Darstellungszustand und kennt keinen `KommandoPort`. Er hängt am Signal
## [signal ZeitrafferZustand.zustand_geaendert]: Beim Eintritt in Lauf (nicht aus Warten) meldet er sich mit
## [method EreignisstromPort.abonnieren] an (`zeitraffer_us` nach F6) und startet die [LaufUhr]. Verlässt die Maschine
## Lauf oder Warten (Tipp, reduzierte Bewegung, Ende, neues Öffnen), meldet er sich mit [method EreignisstromPort.abmelden]
## ab und verwirft seinen Rest-Puffer; der Kern leert dabei seinen Puffer und hebt die Grenze auf.
##
## Je Bild ([method bild]) gilt die Reihenfolge der Story: Snapshot (vom besitzenden Knoten), Zustand, `t_lauf` aus der
## Lauf-Uhr, [method EreignisstromPort.t_lauf_melden], [method EreignisstromPort.entnehmen] mit
## [member ZeitrafferRegeln.strom_max_n]. Es gibt kein Signal je Ereignis: Die Einträge bis zum gezeigten `t_lauf` gehen
## als ein [PackedInt64Array] je Bild zurück. Gemeldet wird der ungekappte Wert von F2 ([method LaufUhr.t_ungekappt]),
## sonst stünde der Kern im Halt für immer (siehe dort). Weil der Kern bis zu einer Scheibe über die Grenze rechnet,
## können entnommene Einträge hinter dem gezeigten `t_lauf` liegen; sie warten im eigenen Rest-Puffer.
##
## Die Pille im Zustand Aufholen zeigt „Netz holt auf · {gerechnete Zeit} von {Zielzeit}“. [KernStatus] trägt beide
## Zeiten nicht; der Abnehmer nimmt die gerechnete Zeit aus dem Snapshot des Bilds und die Zielzeit aus
## [member ZeitrafferZustand.zielzeit_s]. Den Text setzt die Oberfläche, nicht diese Klasse.
class_name ZeitrafferAbnehmer
extends RefCounted

## Werte je Eintrag laut [method EreignisstromPort.entnehmen] (der Abnehmer nennt die Kern-Klasse `Ereignisstrom` nicht).
const WERTE_JE_EINTRAG: int = 6
## Index des Werts „Besitzer“ in einem Eintrag des Stroms.
const WERT_BESITZER: int = 3
## Besitzer, dessen Einträge auf dem Streifen Zeichen werden (ADR-0007 §3: nur Wert 3 = 1).
const BESITZER_ZEICHEN: int = 1

var _strom: EreignisstromPort
var _zustand: ZeitrafferZustand
var _uhr: LaufUhr
var _regeln: ZeitrafferRegeln
var _fehler: Fehlerzaehler
var _angemeldet: bool = false
# Entnommene Einträge hinter dem gezeigten `t_lauf`, in Laufreihenfolge, je 6 Werte.
var _rest: PackedInt64Array = PackedInt64Array()
# Spielzeit des zuletzt gereichten Snapshots (gerechnete Zeit der Pille).
var _gerechnet_s: int = 0


## [param strom]: Ereignisstrom des Kerns. [param zustand]: Zustandsmaschine (Story 004), an deren Signal der Abnehmer
## hängt. [param uhr]: Lauf-Uhr (Story 002) mit ihrer `t_fertig`-Quelle. [param regeln]: Regeldaten mit F6 und
## `strom_max_n`. [param fehler]: Zähler für F6.
func _init(strom: EreignisstromPort, zustand: ZeitrafferZustand, uhr: LaufUhr, regeln: ZeitrafferRegeln,
		fehler: Fehlerzaehler) -> void:
	_strom = strom
	_zustand = zustand
	_uhr = uhr
	_regeln = regeln
	_fehler = fehler
	_zustand.zustand_geaendert.connect(_bei_wechsel)


## Je Bild mit dem [param snapshot], den der besitzende Knoten in diesem Bild gelesen hat. Gibt die neu fälligen
## Einträge bis zum gezeigten `t_lauf` zurück (6 Werte je Eintrag, Laufreihenfolge, ungefiltert; siehe
## [method nur_zeichen]); außerhalb von Lauf und Warten ein leeres Feld.
func bild(snapshot: Snapshot) -> PackedInt64Array:
	if snapshot == null:
		push_error("ZeitrafferAbnehmer.bild: kein Snapshot")
		return PackedInt64Array()
	_gerechnet_s = snapshot.spielzeit_s
	_zustand.bild(snapshot)
	if not _angemeldet:
		return PackedInt64Array()
	# Kern Pausiert (Tab versteckt, Zeitraffer-Story 006): die Lauf-Uhr ruht, `t_lauf` wird unverändert weiter gemeldet.
	if _zustand.kern_pausiert():
		_uhr.ruhen()
	else:
		_uhr.bild()
	_zustand.lauf_stand_melden(_uhr.t_lauf())
	_strom.t_lauf_melden(_uhr.t_ungekappt())
	_rest.append_array(_strom.entnehmen(_regeln.strom_max_n))
	return _faellige_nehmen(_uhr.t_lauf())


## Tipp im Lauf oder auf den Streifen (Regel 7). Ist der Kern nicht Live, folgt Aufholen, sonst Einsetzen; das Abmelden
## geschieht beim Zustandswechsel. true, wenn ein Übergang stattfand.
func tipp() -> bool:
	return _zustand.tipp()


## true, solange der Abnehmer am Strom angemeldet ist.
func angemeldet() -> bool:
	return _angemeldet


## Zahl der entnommenen, noch nicht gezeigten Einträge im eigenen Rest-Puffer.
func rest_eintraege() -> int:
	return _rest.size() / WERTE_JE_EINTRAG


## Gerechnete Zeit der Pille in Spielsekunden: Spielzeit des zuletzt gereichten Snapshots.
func pille_gerechnet_s() -> int:
	return _gerechnet_s


## Zielzeit der Pille in Spielsekunden ([member ZeitrafferZustand.zielzeit_s] des letzten Öffnens).
func pille_zielzeit_s() -> int:
	return _zustand.zielzeit_s


## Nur die Einträge aus [param eintraege], die Zeichen werden (Wert 3 = 1, ADR-0007 §3); für den Streifen (Story 011).
static func nur_zeichen(eintraege: PackedInt64Array) -> PackedInt64Array:
	var ergebnis: PackedInt64Array = PackedInt64Array()
	var w: int = WERTE_JE_EINTRAG
	for i: int in range(0, eintraege.size() - w + 1, w):
		if eintraege[i + WERT_BESITZER] == BESITZER_ZEICHEN:
			ergebnis.append_array(eintraege.slice(i, i + w))
	return ergebnis


# Lauf beginnt (aus Ruhe, nicht aus Warten): anmelden und Lauf-Uhr starten. Lauf oder Warten endet: abmelden.
func _bei_wechsel(alt: ZeitrafferZustand.Zustand, neu: ZeitrafferZustand.Zustand) -> void:
	var war_lauf: bool = alt == ZeitrafferZustand.Zustand.LAUF or alt == ZeitrafferZustand.Zustand.WARTEN
	var ist_lauf: bool = neu == ZeitrafferZustand.Zustand.LAUF or neu == ZeitrafferZustand.Zustand.WARTEN
	if war_lauf and not ist_lauf:
		_abmelden()
	elif ist_lauf and not war_lauf:
		_anmelden()


func _anmelden() -> void:
	_rest.clear()
	var zeitraffer_us: int = _regeln.zeitraffer_us(_zustand.abw_s, false, _fehler)
	_angemeldet = _strom.abonnieren(zeitraffer_us)
	if not _angemeldet:
		push_error("ZeitrafferAbnehmer: Anmeldung am Ereignisstrom abgelehnt")
		return
	_uhr.starten(_zustand.geladen_s, _zustand.abw_s)


func _abmelden() -> void:
	if _angemeldet:
		_strom.abmelden()
	_angemeldet = false
	_rest.clear()


# Nimmt die Einträge mit Spielsekunde ≤ [param t_lauf] vom Anfang des Rest-Puffers.
func _faellige_nehmen(t_lauf: int) -> PackedInt64Array:
	var w: int = WERTE_JE_EINTRAG
	var ende: int = 0
	while ende < _rest.size() and _rest[ende] <= t_lauf:
		ende += w
	if ende == 0:
		return PackedInt64Array()
	var faellig: PackedInt64Array = _rest.slice(0, ende)
	_rest = _rest.slice(ende)
	return faellig
