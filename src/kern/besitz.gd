## Zähler für Besitzer, Stammobjekte, Bewegungsobjekte und Eingriffe im Zustand
## (GDD Regeln 15 und 16, ADR-0005 Abschnitt 6).
##
## Der Besitz ist ein eigener Zustandsabschnitt, getrennt von der geteilten Welt. Er hält:
## - je Besitzer und Bereich den nächsten Laufnummer-Zähler für Stammobjekte,
## - den Zähler der Eingriffs-IDs,
## - je (Stammobjekt, Art) den Zähler der Bewegungsobjekte (Ladung, Reise, Abfahrt, Buchung).
## Eine ID wird nie wiederverwendet; ein erschöpfter Zähler vergibt nichts mehr. Es gibt keine
## Tag-Listen: Die Eingriffs-ID steht nur im Kommando, im Log und im Nachweis-Eintrag.
##
## Vergabe schlägt mit einem Rückgabewert (−1 oder 0) fehl und erhöht den Fehlerzähler um 1.
## Die `vormerken_*`-Funktionen ändern nichts und zählen keinen Fehler: Die Prüfung eines
## Kommandos merkt damit IDs vor (Regel 11), vergeben wird erst bei der Wirkung.
## Die Bewegungszähler liegen in sortierten Feldern (aufsteigend nach Stammobjekt, dann Art),
## nicht in einem `Dictionary`. Der Zustand gehört einem Verlauf; ein Fork nutzt [method duplizieren].
class_name Besitz
extends RefCounted

## Version des Zustandsabschnitts.
const ABSCHNITT_VERSION: int = 1

# Nächste Laufnummer je Besitzer und Bereich, Index `besitzer · 2 + bereich`.
var _naechste: PackedInt64Array = PackedInt64Array()
# Nächste Eingriffs-ID; größer als EINGRIFF_MAX heißt erschöpft.
var _naechster_eingriff: int = 1
# Bewegungszähler: Stammobjekt, Art, nächster Zähler; gleich lang, aufsteigend nach (Stamm, Art).
var _bew_quellen: PackedInt64Array = PackedInt64Array()
var _bew_arten: PackedInt64Array = PackedInt64Array()
var _bew_naechste: PackedInt64Array = PackedInt64Array()


func _init() -> void:
	_naechste.resize((Kennungen.BESITZER_MAX + 1) * 2)
	for besitzer: int in range(Kennungen.BESITZER_MAX + 1):
		_naechste[besitzer * 2] = Kennungen.erste_laufnummer(besitzer, Kennungen.BEREICH_SPIELER)
		_naechste[besitzer * 2 + 1] = Kennungen.erste_laufnummer(besitzer, Kennungen.BEREICH_ANDERE)


## Nächste `quelle`, die [method stammobjekt_vergeben] liefern würde; ändert nichts, zählt keinen
## Fehler. [constant Kennungen.KEINE_QUELLE] bei ungültigem Besitzer oder Bereich und bei
## erschöpftem Bereich.
func stammobjekt_vormerken(besitzer: int, bereich: int) -> int:
	var index: int = _index(besitzer, bereich)
	if index < 0:
		return Kennungen.KEINE_QUELLE
	var laufnummer: int = _naechste[index]
	if laufnummer > Kennungen.letzte_laufnummer(besitzer, bereich):
		return Kennungen.KEINE_QUELLE
	return Kennungen.quelle_bilden(besitzer, laufnummer)


## Vergibt die nächste `quelle` eines Stammobjekts von `besitzer` im `bereich` und zählt den
## Zähler hoch. Ohne gültigen Besitzer (oder bei ungültigem Bereich oder erschöpftem Bereich)
## entsteht nichts: Ergebnis [constant Kennungen.KEINE_QUELLE], `fehler` steigt um 1.
func stammobjekt_vergeben(besitzer: int, bereich: int, fehler: Fehlerzaehler) -> int:
	var quelle: int = stammobjekt_vormerken(besitzer, bereich)
	if quelle == Kennungen.KEINE_QUELLE:
		fehler.erhoehen()
		return Kennungen.KEINE_QUELLE
	_naechste[_index(besitzer, bereich)] += 1
	return quelle


## Nächste Laufnummer von (`besitzer`, `bereich`); −1 bei ungültiger Eingabe.
func naechste_laufnummer(besitzer: int, bereich: int) -> int:
	var index: int = _index(besitzer, bereich)
	return _naechste[index] if index >= 0 else -1


## Setzt den Zähler von (`besitzer`, `bereich`) beim Laden eines Zustands. `laufnummer` darf
## von der ersten Laufnummer bis eins hinter die letzte reichen (hinter der letzten ist der
## Bereich erschöpft). Sonst false und nichts geändert; kein Fehlerzähler (das Laden meldet selbst).
func zaehler_laden(besitzer: int, bereich: int, laufnummer: int) -> bool:
	var index: int = _index(besitzer, bereich)
	if index < 0:
		return false
	if laufnummer < Kennungen.erste_laufnummer(besitzer, bereich) \
			or laufnummer > Kennungen.letzte_laufnummer(besitzer, bereich) + 1:
		return false
	_naechste[index] = laufnummer
	return true


## Nächste Eingriffs-ID, die [method eingriff_vergeben] liefern würde; 0 bei erschöpftem Zähler.
## Ändert nichts.
func eingriff_vormerken() -> int:
	if _naechster_eingriff > Kennungen.EINGRIFF_MAX:
		return Kennungen.KEIN_EINGRIFF
	return _naechster_eingriff


## Vergibt die nächste Eingriffs-ID (1 bis 2^32−1). Bei erschöpftem Zähler: 0 und `fehler`
## steigt um 1.
func eingriff_vergeben(fehler: Fehlerzaehler) -> int:
	var eingriff_id: int = eingriff_vormerken()
	if eingriff_id == Kennungen.KEIN_EINGRIFF:
		fehler.erhoehen()
		return Kennungen.KEIN_EINGRIFF
	_naechster_eingriff += 1
	return eingriff_id


## Nächster Eingriffs-Zähler (1 bis 2^32; 2^32 heißt erschöpft).
func naechster_eingriff() -> int:
	return _naechster_eingriff


## Setzt den Eingriffs-Zähler beim Laden. Erlaubt sind 1 bis 2^32; sonst false.
func eingriff_laden(naechster: int) -> bool:
	if naechster < 1 or naechster > Kennungen.EINGRIFF_MAX + 1:
		return false
	_naechster_eingriff = naechster
	return true


## Vergibt den Zähler eines Bewegungsobjekts der `art` zu Stammobjekt `quelle`; die Kennung
## ist das Paar (`quelle`, Ergebnis). Der erste Zähler ist 0, der letzte 2^32−1. Bei
## ungültiger `quelle`, ungültiger `art` (0 bis 2^32−1) oder erschöpftem Zähler entsteht nichts:
## Ergebnis −1, `fehler` steigt um 1.
func bewegung_vergeben(quelle: int, art: int, fehler: Fehlerzaehler) -> int:
	if not Kennungen.quelle_gueltig(quelle) or art < 0 or art > Kennungen.ZAEHLER_MAX:
		fehler.erhoehen()
		return -1
	var position: int = _bew_position(quelle, art)
	var vorhanden: bool = _bew_vorhanden(position, quelle, art)
	var zaehler: int = _bew_naechste[position] if vorhanden else 0
	if zaehler > Kennungen.ZAEHLER_MAX:
		fehler.erhoehen()
		return -1
	if vorhanden:
		_bew_naechste[position] = zaehler + 1
	else:
		_bew_quellen.insert(position, quelle)
		_bew_arten.insert(position, art)
		_bew_naechste.insert(position, 1)
	return zaehler


## Setzt den nächsten Bewegungszähler von (`quelle`, `art`) beim Laden; erlaubt sind 0 bis 2^32
## (2^32 heißt erschöpft). Sonst false.
func bewegung_laden(quelle: int, art: int, naechster: int) -> bool:
	if not Kennungen.quelle_gueltig(quelle) or art < 0 or art > Kennungen.ZAEHLER_MAX \
			or naechster < 0 or naechster > Kennungen.ZAEHLER_MAX + 1:
		return false
	var position: int = _bew_position(quelle, art)
	if _bew_vorhanden(position, quelle, art):
		_bew_naechste[position] = naechster
	else:
		_bew_quellen.insert(position, quelle)
		_bew_arten.insert(position, art)
		_bew_naechste.insert(position, naechster)
	return true


## Nächster Bewegungszähler von (`quelle`, `art`); 0, solange noch keiner vergeben wurde.
func naechste_bewegung(quelle: int, art: int) -> int:
	var position: int = _bew_position(quelle, art)
	if _bew_vorhanden(position, quelle, art):
		return _bew_naechste[position]
	return 0


## Unabhängige Kopie für einen Fork oder Kontrollverlauf.
func duplizieren() -> Besitz:
	var kopie: Besitz = Besitz.new()
	kopie._naechste = _naechste.duplicate()
	kopie._naechster_eingriff = _naechster_eingriff
	kopie._bew_quellen = _bew_quellen.duplicate()
	kopie._bew_arten = _bew_arten.duplicate()
	kopie._bew_naechste = _bew_naechste.duplicate()
	return kopie


## Schreibt den Zustand in `schreiber`: Eingriffs-Zähler, dann die Stammobjekt-Zähler aller
## 512 (Besitzer, Bereich) in aufsteigender Reihenfolge, dann Anzahl und Einträge der
## Bewegungszähler (Stammobjekt, Art, nächster Zähler), aufsteigend sortiert.
func abschnitt_schreiben(schreiber: AbschnittSchreiber) -> void:
	schreiber.ganzzahl(_naechster_eingriff)
	for wert: int in _naechste:
		schreiber.ganzzahl(wert)
	schreiber.ganzzahl(_bew_naechste.size())
	for k: int in range(_bew_naechste.size()):
		schreiber.ganzzahl(_bew_quellen[k])
		schreiber.ganzzahl(_bew_arten[k])
		schreiber.ganzzahl(_bew_naechste[k])


# Index in `_naechste`; −1 bei ungültigem Besitzer oder Bereich.
func _index(besitzer: int, bereich: int) -> int:
	if not Kennungen.besitzer_gueltig(besitzer):
		return -1
	if bereich != Kennungen.BEREICH_SPIELER and bereich != Kennungen.BEREICH_ANDERE:
		return -1
	return besitzer * 2 + bereich


# Erste Position, deren Schlüssel nicht kleiner als (quelle, art) ist.
func _bew_position(quelle: int, art: int) -> int:
	var unten: int = 0
	var oben: int = _bew_naechste.size()
	while unten < oben:
		var mitte: int = (unten + oben) >> 1
		if _bew_quellen[mitte] < quelle or (_bew_quellen[mitte] == quelle and _bew_arten[mitte] < art):
			unten = mitte + 1
		else:
			oben = mitte
	return unten


# Ob an `position` der Eintrag von (quelle, art) steht.
func _bew_vorhanden(position: int, quelle: int, art: int) -> bool:
	return position < _bew_naechste.size() and _bew_quellen[position] == quelle \
			and _bew_arten[position] == art
