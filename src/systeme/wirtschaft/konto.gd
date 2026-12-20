## Konto eines Besitzers (Story 006, GDD Wirtschaft Regeln 1 bis 4 und 11).
##
## Stammobjekt mit `quelle`, `besitzer`, `kasse` und `schuld`, der laufenden
## Periode, dem Hauptbuch und den Kaufmarken. Der Zustand „Gedeckt“ oder „Im
## Dispo“ wird aus `kasse` abgeleitet und nicht gespeichert. Alle Zahlen sind
## `int`, Summen laufen über [GeldRechnung].
class_name Konto
extends RefCounted

## Zustand aus `kasse`.
enum Zustand { GEDECKT, IM_DISPO }

## Reservierte letzte Laufnummer des Besitzers (ADR-0005 §6).
var quelle: int = Kennungen.KEINE_QUELLE
## Besitzer, ab 1.
var besitzer: int = 0
## Bargeld; negativ heißt Dispo.
var kasse: int = 0
## Offene Kreditsumme.
var schuld: int = 0
## Laufende Periode.
var periode: Periode = Periode.new()
## Hauptbuch-Zeilen, höchstens eine je Periodennummer und Art.
var hauptbuch: Array[HauptbuchZeile] = []
## Kaufmarken der laufenden Periode.
var kaufmarken: Array[Kaufmarke] = []
## Summe seit Spielbeginn je Art.
var summe: SummeSeitBeginn = SummeSeitBeginn.new()
## Sekunde des geplanten Stichtags dieses Kontos; 0, solange keiner geplant ist.
var stichtag_s: int = 0


## `quelle` des Kontos von `besitzer`; für Besitzer 0 und ungültige Besitzer
## [constant Kennungen.KEINE_QUELLE].
static func konto_quelle(besitzer_nr: int) -> int:
	return Kennungen.konto_quelle(besitzer_nr)


## Baut ein Konto für `besitzer_nr` (ab 1) mit `startkasse`. Für Besitzer ohne
## Konto (0 oder ungültig) liefert die Funktion null.
static func neu(besitzer_nr: int, startkasse: int, beginn_s: int) -> Konto:
	var q: int = konto_quelle(besitzer_nr)
	if q == Kennungen.KEINE_QUELLE:
		return null
	var k: Konto = Konto.new()
	k.quelle = q
	k.besitzer = besitzer_nr
	k.kasse = startkasse
	k.periode = Periode.neu(0, beginn_s)
	return k


## Zustand aus `kasse`: unter 0 „Im Dispo“, sonst „Gedeckt“.
func zustand() -> Zustand:
	return Zustand.IM_DISPO if kasse < 0 else Zustand.GEDECKT


## Bucht `betrag` der `art` in die laufende Periode: höchstens eine Zeile je
## Periode und Art, die Beträge summieren sich, `teu_zugang` zählt nur bei
## `erloes`. Ungültige Art oder `betrag` ≤ 0 buchen nichts und liefern false;
## nichts melden. Eine Sättigung der Summen meldet `senke` (FehlerPort). Die Kasse ändert erst
## [method kasse_anwenden].
func buchen(art: int, betrag: int, teu_zugang: int, senke: FehlerPort) -> bool:
	if not HauptbuchZeile.art_gueltig(art) or betrag <= 0:
		return false
	var zeile: HauptbuchZeile = zeile_suchen(periode.nummer, art)
	if zeile == null:
		zeile = HauptbuchZeile.new()
		zeile.konto_quelle = quelle
		zeile.besitzer = besitzer
		zeile.periodennummer = periode.nummer
		zeile.art = art
		_zeile_einfuegen(zeile)
	zeile.betrag = GeldRechnung.geld_addieren(zeile.betrag, betrag, senke)
	var teu_summand: int = teu_zugang if art == HauptbuchZeile.Art.ERLOES and teu_zugang > 0 else 0
	if teu_summand > 0:
		zeile.teu = GeldRechnung.geld_addieren(zeile.teu, teu_summand, senke)
	_zaehler_erhoehen(art, betrag, teu_summand, senke)
	return true


# Fügt [param zeile] in der kanonischen Reihenfolge ein (Periodennummer, dann Art aufsteigend), der Reihenfolge, in der
# der Abschnitt schreibt und das Laden sie verlangt; so gleichen sich Live-Lauf und geladener Stand im Speicher.
func _zeile_einfuegen(zeile: HauptbuchZeile) -> void:
	var stelle: int = hauptbuch.size()
	while stelle > 0:
		var davor: HauptbuchZeile = hauptbuch[stelle - 1]
		if davor.periodennummer < zeile.periodennummer \
				or (davor.periodennummer == zeile.periodennummer and davor.art < zeile.art):
			break
		stelle -= 1
	hauptbuch.insert(stelle, zeile)


## Wendet `betrag` der `art` auf die Kasse an: `erloes` und `kredit` erhöhen sie,
## die übrigen senken sie. Ungültige Art oder `betrag` ≤ 0 ändern nichts (false).
func kasse_anwenden(art: int, betrag: int, senke: FehlerPort) -> bool:
	if not HauptbuchZeile.art_gueltig(art) or betrag <= 0:
		return false
	if HauptbuchZeile.erhoeht_kasse(art):
		kasse = GeldRechnung.geld_addieren(kasse, betrag, senke)
	else:
		kasse = GeldRechnung.geld_subtrahieren(kasse, betrag, senke)
	return true


## Die Zeile zu Periodennummer und Art, oder null.
func zeile_suchen(periodennummer: int, art: int) -> HauptbuchZeile:
	for z: HauptbuchZeile in hauptbuch:
		if z.periodennummer == periodennummer and z.art == art:
			return z
	return null


## Tiefe Kopie des Kontos.
func kopie() -> Konto:
	var k: Konto = Konto.new()
	k.quelle = quelle
	k.besitzer = besitzer
	k.kasse = kasse
	k.schuld = schuld
	k.periode = periode.kopie()
	for z: HauptbuchZeile in hauptbuch:
		k.hauptbuch.append(z.kopie())
	for m: Kaufmarke in kaufmarken:
		k.kaufmarken.append(m.kopie())
	k.summe = summe.kopie()
	k.stichtag_s = stichtag_s
	return k


func _zaehler_erhoehen(art: int, betrag: int, teu_zugang: int, senke: FehlerPort) -> void:
	match art:
		HauptbuchZeile.Art.ERLOES:
			periode.erloese = GeldRechnung.geld_addieren(periode.erloese, betrag, senke)
			periode.teu = GeldRechnung.geld_addieren(periode.teu, teu_zugang, senke)
		HauptbuchZeile.Art.KAUF:
			periode.kaeufe = GeldRechnung.geld_addieren(periode.kaeufe, betrag, senke)
		HauptbuchZeile.Art.KREDIT:
			periode.kredite = GeldRechnung.geld_addieren(periode.kredite, betrag, senke)
		HauptbuchZeile.Art.TILGUNG:
			periode.tilgungen = GeldRechnung.geld_addieren(periode.tilgungen, betrag, senke)
