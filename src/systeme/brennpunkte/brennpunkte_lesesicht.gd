## Lesesicht von Brennpunkte und Maßnahmen je Besitzer (Brennpunkte Story 006; GDD Regeln 5 und 13;
## TR-brennpunkte-003, TR-brennpunkte-008; ADR-0005 §3 und §7). Kein Fachsystem: kein Zustandsabschnitt,
## keine Ereignisse, keine Kommandoarten, kein Platz in der Systemordnung. [method lesen] ist eine reine
## Funktion der [BrennpunkteQuellen]: kein Zufall, kein Zähler, keine Wirkung außer dem Fehlerzähler bei
## einer Division durch 0 in `rund_div`.
class_name BrennpunkteLesesicht
extends Lesesicht

## Textschlüssel des Sperrgrunds „Netz holt auf“ (UX-Spec brennpunkt; Text `bm_nicht_live`).
const SPERRE_NICHT_LIVE: StringName = &"bm_nicht_live"


## Feld „Bestätigen gesperrt“ (GDD Regel 14): [constant SPERRE_NICHT_LIVE], solange der Kern nicht in Live
## ist (Laden, Nachholen einschließlich Zeitraffer, Pausiert), sonst `&""`. Liste und Katalog bleiben
## in jedem Zustand lesbar. Der Zustand kommt nur aus `kern_status()`; die Lesesicht sendet nichts und
## hält keinen eigenen Live-Zustand. Liefert den Schlüssel, nicht den Satz.
static func bestaetigen_sperre(kern: LesesichtPort) -> StringName:
	if kern.kern_status().zustand == KernZustand.LIVE:
		return &""
	return SPERRE_NICHT_LIVE


## Kandidaten für die Prognose des geöffneten Brennpunkts (Story 013; GDD Regel 3, AC-22, AC-17 Teil Prognose;
## TR-brennpunkte-007): die angebotenen, nicht gesperrten Katalog-Einträge als tiefe Kopien der
## [Kommando]-Objekte mit absolutem Zielwert, höchstens `massnahmen_je_brennpunkt`. Gesperrte Einträge fehlen.
## Prüft wirkungsfrei über `kommando_pruefen`, rechnet keinen Verlauf und sendet nie. Den Aufruf von
## `PrognosePort.lauf_anfordern` besitzt die Entscheidungs-Oberfläche; beim Öffnen der Liste entsteht kein Kandidat.
static func kandidaten(brennpunkt: Brennpunkt, sichten: BrennpunktKatalogSichten, regeln: BrennpunkteRegeln,
		kommandos: KommandoPort) -> Array[Kommando]:
	var ergebnis: Array[Kommando] = []
	for e: KatalogEintrag in BrennpunktKatalog.geprueft(brennpunkt, sichten, regeln, kommandos):
		if e.zustand == KatalogEintrag.Zustand.ANGEBOTEN:
			ergebnis.append(_kopie(e.kommando))
	return ergebnis


## Kennungen der Verweise auf Investitionen am geöffneten Brennpunkt (GDD Regel 9): die Verweise seiner Art, auch ohne
## gültigen Eintrag, und der Schiffskauf, wenn ein Eintrag nur an `zu_wenig_schiffe` scheitert. Jede Kennung höchstens
## einmal, in der Reihenfolge der Tabelle. Prüft wirkungsfrei und sendet nie.
static func verweise(brennpunkt: Brennpunkt, sichten: BrennpunktKatalogSichten, regeln: BrennpunkteRegeln,
		kommandos: KommandoPort) -> Array[StringName]:
	var ergebnis: Array[StringName] = BrennpunktKatalog.verweise_je_art(brennpunkt, sichten)
	for e: KatalogEintrag in BrennpunktKatalog.geprueft(brennpunkt, sichten, regeln, kommandos):
		for kennung: StringName in e.verweise:
			if not ergebnis.has(kennung):
				ergebnis.append(kennung)
	return ergebnis


## Neuprüfung vor dem Bestätigen (Story 013; GDD Regel 12, AC-25): reicht den Grund des besitzenden Systems
## unverändert durch, zum Beispiel `soll_unveraendert`, `takt_unveraendert` oder `wahl_unveraendert`; `&""`
## heißt angenommen. Brennpunkte fügt keinen eigenen Grund hinzu und sendet nicht. Die nächste Lesung
## ([method kandidaten]) liefert dann den neuen Katalog ohne den abgelehnten Eintrag.
static func neu_pruefen(kommando: Kommando, kommandos: KommandoPort) -> StringName:
	var antwort: PruefErgebnis = kommandos.kommando_pruefen(kommando)
	if antwort.angenommen:
		return &""
	return antwort.grund


## Natürlicher Stopp des Besuchs (Story 012; GDD Regel 11 letzter Satz, Edge Cases „keine eigene Linie“ und
## „kein Katalog-Eintrag gültig“; AC-21, AC-19 Teil Stopp, AC-17 letzter Satz; TR-brennpunkte-004): wahr, wenn
## jeder gemeldete Brennpunkt der [param liste] bearbeitet ist ([method BrennpunkteBearbeitet.ist_bearbeitet],
## gelesen aus dem Log ab der Besuchsgrenze von [param kern]) oder ohne gültige Maßnahme ist (kein angebotener
## Katalog-Eintrag; nur gesperrte Einträge zählen dazu), und wahr bei leerer Liste. Nur `liste.eintraege` zählt:
## Brennpunkte unter „weitere“ (`gesamt` minus Meldung) bleiben außer Acht. Das ist das Feld `stopp_erreicht`
## der Lesesicht; es wird bei jeder Lesung neu gerechnet und nie gespeichert. Prüft wirkungsfrei über
## `kommando_pruefen` (nur für nicht bearbeitete Brennpunkte) und sendet nie.
static func stopp_erreicht(liste: BrennpunktListe, sichten: BrennpunktKatalogSichten, regeln: BrennpunkteRegeln,
		kern: LesesichtPort, kommandos: KommandoPort) -> bool:
	if liste.eintraege.is_empty():
		return true
	var besuch: BrennpunkteBearbeitet.BesuchsMassnahmen = BrennpunkteBearbeitet.lesen(kern)
	for b: Brennpunkt in liste.eintraege:
		if BrennpunkteBearbeitet.ist_bearbeitet(b, besuch, sichten):
			continue
		if not BrennpunktKatalog.ohne_gueltige_massnahme(
				BrennpunktKatalog.geprueft(b, sichten, regeln, kommandos)):
			return false
	return true


static func _kopie(k: Kommando) -> Kommando:
	var kopie: Kommando = Kommando.new()
	kopie.besitzer = k.besitzer
	kopie.art = k.art
	kopie.eingriff_id = k.eingriff_id
	kopie.nutzdaten = k.nutzdaten.duplicate(true)
	return kopie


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
	return _verdecken(liste, quellen)


## Die Liste je Besitzer (GDD Regeln 7 und 8): [method lesen], dann [method ordnen]. Meldet höchstens
## `brennpunkt_max` Einträge; `gesamt` zählt alle erkannten. Reine Funktion, kein gespeicherter Rang.
static func liste_lesen(besitzer: int, quellen: BrennpunkteQuellen, regeln: BrennpunkteRegeln,
		fehler: Fehlerzaehler) -> BrennpunktListe:
	return ordnen(lesen(besitzer, quellen, regeln, fehler).eintraege, regeln)


## Ordnung und Begrenzung (GDD Regel 7). Zuerst die Engpässe in der Reihenfolge der Eingabe (die der
## Engpassliste), dann die übrigen nach Schwere absteigend. Bei Gleichstand entscheidet die Art
## ([enum Brennpunkt.Art]), dann die kleinere Hafenkennung, zuletzt die kleinere `quelle`. Die Ordnung ist
## vollständig und hängt nicht von der Stabilität der Sortierung ab. Die Eingabe bleibt unverändert.
static func ordnen(roh: Array[Brennpunkt], regeln: BrennpunkteRegeln) -> BrennpunktListe:
	var engpaesse: Array[Brennpunkt] = []
	var uebrige: Array[Brennpunkt] = []
	for b: Brennpunkt in roh:
		if b.art == Brennpunkt.Art.ENGPASS:
			engpaesse.append(b)
		else:
			uebrige.append(b)
	uebrige.sort_custom(_vor)
	var liste: BrennpunktListe = BrennpunktListe.new()
	liste.gesamt = roh.size()
	for b: Brennpunkt in engpaesse + uebrige:
		if liste.eintraege.size() >= regeln.brennpunkt_max:
			break
		liste.eintraege.append(b)
	return liste


## Vergleich für [method ordnen]: wahr, wenn `a` vor `b` steht.
static func _vor(a: Brennpunkt, b: Brennpunkt) -> bool:
	if a.schwere != b.schwere:
		return a.schwere > b.schwere
	if a.art != b.art:
		return a.art < b.art
	if a.hafen != b.hafen:
		return a.hafen < b.hafen
	return a.linie < b.linie


## Verdeckung (GDD Regel 6), eigener Schritt nach der Erkennung: Ein Engpass verdeckt den Frachtberg am
## selben Hafen. „Linie aus dem Takt“ verdeckt „leere Linie“ derselben Linie. Ein Engpass mit Grund
## `kai` verdeckt „Linie aus dem Takt“ jeder Linie, die an diesem Hafen ein wartendes Schiff hat.
## Die Wartebedingung der leeren Linie sah den rohen Frachtberg schon bei der Erkennung. Die Reihenfolge
## der übrigen Einträge bleibt.
static func _verdecken(roh: BrennpunktListe, quellen: BrennpunkteQuellen) -> BrennpunktListe:
	var engpass_haefen: Array[int] = []
	var kai_haefen: Array[int] = []
	var takt_linien: Array[int] = []
	for b: Brennpunkt in roh.eintraege:
		if b.art == Brennpunkt.Art.ENGPASS:
			engpass_haefen.append(b.hafen)
			if b.gruende.has(&"kai"):
				kai_haefen.append(b.hafen)
		elif b.art == Brennpunkt.Art.TAKT:
			takt_linien.append(b.linie)
	var liste: BrennpunktListe = BrennpunktListe.new()
	for b: Brennpunkt in roh.eintraege:
		if b.art == Brennpunkt.Art.FRACHTBERG and engpass_haefen.has(b.hafen):
			continue
		if b.art == Brennpunkt.Art.LEER and takt_linien.has(b.linie):
			continue
		if b.art == Brennpunkt.Art.TAKT and _kai_staut(b.linie, kai_haefen, quellen):
			continue
		liste.eintraege.append(b)
	return liste


static func _kai_staut(linie: int, kai_haefen: Array[int], quellen: BrennpunkteQuellen) -> bool:
	for hafen: int in quellen.haefen_der_linie(linie):
		if kai_haefen.has(hafen) and quellen.kai_wartende(linie, hafen) > 0:
			return true
	return false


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
