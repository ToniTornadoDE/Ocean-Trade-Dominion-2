## Lesesicht von Brennpunkte und Maßnahmen je Besitzer (Brennpunkte Story 006; GDD Regeln 5 und 13;
## TR-brennpunkte-003, TR-brennpunkte-008; ADR-0005 §3 und §7). Kein Fachsystem: kein Zustandsabschnitt,
## keine Ereignisse, keine Kommandoarten, kein Platz in der Systemordnung. [method lesen] ist eine reine
## Funktion der [BrennpunkteQuellen]: kein Zufall, kein Zähler, keine Wirkung außer dem Fehlerzähler bei
## einer Division durch 0 in `rund_div`.
class_name BrennpunkteLesesicht
extends Lesesicht


## Liest die vier Befundarten des Besitzers. Reihenfolge: Engpässe in Listenreihenfolge, dann je Linie
## (aufsteigend nach `quelle`) Frachtberge je Hafen, Takt, leere Linie.
static func lesen(besitzer: int, quellen: BrennpunkteQuellen, regeln: BrennpunkteRegeln,
		fehler: Fehlerzaehler) -> BrennpunktListe:
	var liste: BrennpunktListe = BrennpunktListe.new()
	for e: Dictionary in quellen.engpaesse(besitzer):
		var gruende: Array[StringName] = [e[&"grund"] as StringName]
		liste.eintraege.append(Brennpunkt.neu(Brennpunkt.Art.ENGPASS, e[&"hafen"], 0,
				e[&"schwere_pm"], gruende))
	for linie: int in quellen.linien_von(besitzer):
		var schwelle: int = BrennpunkteFormeln.frachtberg_teu(
				quellen.bezugskapazitaet(linie), regeln.frachtberg_pm, fehler)
		var berg: bool = _frachtberge(besitzer, linie, schwelle, quellen, fehler, liste)
		_takt(linie, quellen, liste)
		_leer(linie, regeln, quellen, berg, fehler, liste)
	return liste


static func _frachtberge(besitzer: int, linie: int, schwelle: int, quellen: BrennpunkteQuellen,
		fehler: Fehlerzaehler, liste: BrennpunktListe) -> bool:
	var gefunden: bool = false
	var gesehen: Array[int] = []
	for hafen: int in quellen.haefen_der_linie(linie):
		if gesehen.has(hafen):
			continue
		gesehen.append(hafen)
		var teu: Array[int] = []
		var erste: Array[int] = []
		for ziel: int in quellen.ziele():
			teu.append(quellen.wartend(hafen, ziel))
			erste.append(quellen.erste_linie(besitzer, hafen, ziel))
		var wartend: int = BrennpunkteFormeln.wartend_hl(linie, teu, erste)
		if BrennpunkteFormeln.ist_frachtberg(wartend, schwelle):
			gefunden = true
			liste.eintraege.append(Brennpunkt.neu(Brennpunkt.Art.FRACHTBERG, hafen, linie,
					BrennpunkteFormeln.schwere_frachtberg(wartend, schwelle, fehler), []))
	return gefunden


static func _takt(linie: int, quellen: BrennpunkteQuellen,
		liste: BrennpunktListe) -> void:
	var lage: StringName = quellen.lage(linie)
	if lage != &"hinkt" and lage != &"unterbesetzt":
		return
	var gruende: Array[StringName] = [lage]
	liste.eintraege.append(Brennpunkt.neu(Brennpunkt.Art.TAKT, 0, linie,
			BrennpunkteFormeln.schwere_takt(quellen.takt_teile(linie)), gruende))


static func _leer(linie: int, regeln: BrennpunkteRegeln, quellen: BrennpunkteQuellen,
		berg: bool, fehler: Fehlerzaehler, liste: BrennpunktListe) -> void:
	var ladung: Array[int] = quellen.fahrt_ladung(linie)
	var kapazitaet: Array[int] = quellen.fahrt_kapazitaet(linie)
	if not BrennpunkteFormeln.leere_linie(ladung, kapazitaet, regeln.leer_min_schiffe,
			regeln.leer_schwelle_pm, berg, fehler):
		return
	var fuellung: int = BrennpunkteFormeln.fuellung_pm(ladung, kapazitaet, fehler)
	liste.eintraege.append(Brennpunkt.neu(Brennpunkt.Art.LEER, 0, linie,
			BrennpunkteFormeln.schwere_leer(fuellung, regeln.leer_schwelle_pm, fehler), []))
