## Der Abschnitt `kern` (Story spielstand/044, ADR-0002 §9, ADR-0005 §1): Fehlerzähler E, Besitz-Zähler
## und Warteschlange in ganzzahliger, deterministischer Form. Welt-Seed und Zufallszustand stehen ab Version 3
## nur im Platz (Story simulationskern/054, AC-B13; Entscheidung nach Empfehlung, ADR-0002 §6 nennt sie nicht).
##
## Werte in Schreibreihenfolge: [code][E, besitz, schlange, laufend][/code].
## - `besitz`: Liste wie [method Besitz.abschnitt_schreiben] (Eingriffs-Zähler, 512 Laufnummern, Anzahl, Tripel).
## - `schlange`: Liste je Ereignis [code][phase, zeit, art, quelle, nummer, werte][/code] in Schlüsselordnung.
## - `laufend`: leer oder [code][hoch, tief][/code], die untere Grenze des laufenden Ereignisses.
## - `zufall` (ab Version 3, nur im Platz): [code][welt_seed, quelle, ereignisart, letzter_index, ...][/code] als
##   Liste, vor den Log-Grenzen.
## - Prüfsummen-Sicht (ohne Seed, Story simulationskern/055 AC-B7, Entscheidung TD 2026-12-14): Der Zufall steht
##   dort als Liste [code][quelle, ereignisart, letzter_index, ...][/code] an derselben Stelle, aber ohne den
##   führenden Seed (der Seed ist Eingabe wie das Log). Ohne Ziehung entfällt die Liste. Die Log-Grenzen fehlen
##   in dieser Sicht weiter; das Versionswort geht in die Prüfsumme. [constant VERSION] bleibt 3: Das
##   Speicherformat des Platzes ändert sich nicht, nur die Prüfsumme.
## Version 2 hängt im Platz [code][log_ende, log_beginn][/code] an (ADR-0002 §6, Nachtrag 2026-12-14). Die
## Prüfsummen-Sicht des Kerns lässt sie weg: Das Log zählt nicht zur Prüfsumme. Ein Platz der Version 1 hat sie nicht.
class_name KernAbschnitt
extends RefCounted

## Schlüssel des Abschnitts.
const SCHLUESSEL: StringName = &"kern"
## Version des Abschnitts.
const VERSION: int = 3

## Fehlerzähler E; -1, wenn nicht gelesen.
var fehler_wert: int = -1
## Besitz-Zähler; null, wenn nicht gelesen.
var besitz: Besitz = null
## Warteschlange; null, wenn nicht gelesen.
var schlange: EreignisWarteschlange = null
## Erster Log-Index, den der Platz nicht mehr enthält; -1, wenn der Abschnitt ihn nicht trägt (Version 1).
var log_ende: int = -1
## Erster Log-Index, den das Log des Platzes enthält (GDD Regel 14); -1, wenn nicht gelesen.
var log_beginn: int = -1
## Welt-Seed des Platzes (0 bis 2^32−1); -1, wenn der Abschnitt ihn nicht trägt (Version 1 und 2).
var welt_seed: int = -1
## Zufallszustand des Platzes; null, wenn der Abschnitt ihn nicht trägt (Version 1 und 2).
var zufall: ZufallZustand = null
## Wartende Kommandos eines Zwischenstand-Datensatzes (Wertbaum-Zeilen, ADR-0015 Regel 9); leer bei einem Platz.
var kommandos: Array = []
## `besuch_log_beginn` eines Zwischenstand-Datensatzes; -1 bei einem Platz.
var besuch_log_beginn: int = -1


## Schreibt E, Besitz und Warteschlange in [param schreiber]; mit [param log_ende_] >= 0 folgen die
## Log-Grenzen [param log_ende_] und [param log_beginn_]. Mit [param zufall_] und [param welt_seed_] >= 0 steht
## davor die Zufalls-Liste mit Seed (Platz-Sicht, Version 3). Mit [param zufall_] und [param welt_seed_] < 0
## (Prüfsummen-Sicht) steht dort die Indexliste ohne Seed, wenn der Zufall schon gezogen hat.
static func schreiben(schreiber: AbschnittSchreiber, fehler: int, besitz_: Besitz,
		schlange_: EreignisWarteschlange, log_ende_: int = -1, log_beginn_: int = -1,
		welt_seed_: int = -1, zufall_: ZufallZustand = null, kommandos_: Array = [],
		besuch_log_beginn_: int = -1) -> void:
	schreiber.ganzzahl(fehler)
	var teil: AbschnittSchreiber = AbschnittSchreiber.new()
	besitz_.abschnitt_schreiben(teil)
	schreiber.liste(teil.werte())
	var liste: Array = []
	var phasen: PackedInt64Array = schlange_.phasen()
	var eintraege: Array[Ereignis] = schlange_.eintraege_kopieren()
	for i: int in eintraege.size():
		var e: Ereignis = eintraege[i]
		liste.append([phasen[i], e.zeit, String(e.art), e.quelle, e.nummer, Array(e.werte)])
	schreiber.liste(liste)
	var laufend: EreignisSchluessel = schlange_.laufender_schluessel()
	schreiber.liste([] if laufend == null else [laufend.hoch, laufend.tief])
	if welt_seed_ >= 0 and zufall_ != null:
		schreiber.liste([welt_seed_] + zufall_.als_liste())
	elif zufall_ != null and welt_seed_ < 0 and not zufall_.als_liste().is_empty():
		schreiber.liste(zufall_.als_liste())
	if log_ende_ >= 0:
		schreiber.ganzzahl(log_ende_)
		schreiber.ganzzahl(log_beginn_)
		# Nur ein Zwischenstand-Datensatz (ADR-0015 Regel 9): wartende Kommandos und Besuchsgrenze folgen am Ende.
		if besuch_log_beginn_ >= 0:
			schreiber.liste(kommandos_)
			schreiber.ganzzahl(besuch_log_beginn_)


## `log_beginn` nach GDD Regel 14 an einer einzigen Stelle ([method Journal.log_beginn] ruft sie). Ohne
## [param log_voll]: das kleinste von [param log_ende] und allen [param starts] (Zwischenstände und offene
## Aufträge), nicht unter [param untergrenze]. Mit [param log_voll]: [param untergrenze], höchstens
## [param log_ende]. [param untergrenze] ist der erste echte Eintrag eines geladenen Logs (davor stehen nur
## Platzhalter); bei einer neuen Welt 0.
static func log_beginn_berechnen(log_voll: bool, log_ende: int, starts: Array[int], untergrenze: int = 0) -> int:
	var boden: int = mini(untergrenze, log_ende)
	if log_voll:
		return boden
	var beginn: int = log_ende
	for start: int in starts:
		beginn = mini(beginn, start)
	return clampi(beginn, boden, log_ende)


## Liest den Abschnitt; null, wenn er beschädigt ist (Form, Typ oder Wertebereich verletzt).
static func lesen(werte: Array) -> KernAbschnitt:
	var leser: AbschnittLeser = AbschnittLeser.new(werte)
	var ergebnis: KernAbschnitt = KernAbschnitt.new()
	ergebnis.fehler_wert = leser.ganzzahl()
	var besitz_werte: Array = leser.liste()
	var eintraege: Array = leser.liste()
	var laufend: Array = leser.liste()
	if leser.ok() and not leser.am_ende() and werte[4] is Array:
		var zufall_liste: Array = leser.liste()
		if zufall_liste.is_empty() or not zufall_liste[0] is int \
				or (zufall_liste[0] as int) < 0 or (zufall_liste[0] as int) > Zufall.MASKE_32:
			return null
		ergebnis.welt_seed = zufall_liste[0]
		ergebnis.zufall = ZufallZustand.aus_liste(zufall_liste.slice(1))
		if ergebnis.zufall == null:
			return null
	if leser.ok() and not leser.am_ende():
		ergebnis.log_ende = leser.ganzzahl()
		ergebnis.log_beginn = leser.ganzzahl()
		if ergebnis.log_beginn < 0 or ergebnis.log_beginn > ergebnis.log_ende:
			return null
		if leser.ok() and not leser.am_ende():
			ergebnis.kommandos = leser.liste()
			ergebnis.besuch_log_beginn = leser.ganzzahl()
	if not leser.ok() or not leser.am_ende() or ergebnis.fehler_wert < 0:
		return null
	ergebnis.besitz = _besitz_lesen(besitz_werte)
	if ergebnis.besitz == null:
		return null
	ergebnis.schlange = _schlange_lesen(eintraege, laufend)
	if ergebnis.schlange == null:
		return null
	return ergebnis


static func _besitz_lesen(werte: Array) -> Besitz:
	var besitz_: Besitz = Besitz.new()
	var leser: AbschnittLeser = AbschnittLeser.new(werte)
	if not besitz_.eingriff_laden(leser.ganzzahl()):
		return null
	for besitzer: int in range(Kennungen.BESITZER_MAX + 1):
		for bereich: int in [Kennungen.BEREICH_SPIELER, Kennungen.BEREICH_ANDERE]:
			if not leser.ok() or not besitz_.zaehler_laden(besitzer, bereich, leser.ganzzahl()):
				return null
	var anzahl: int = leser.ganzzahl()
	if not leser.ok() or anzahl < 0 or anzahl > werte.size():
		return null
	for _k: int in anzahl:
		var quelle: int = leser.ganzzahl()
		var art: int = leser.ganzzahl()
		var naechster: int = leser.ganzzahl()
		if not leser.ok() or not besitz_.bewegung_laden(quelle, art, naechster):
			return null
	if not leser.ok() or not leser.am_ende():
		return null
	return besitz_


static func _schlange_lesen(eintraege: Array, laufend: Array) -> EreignisWarteschlange:
	var schlange_: EreignisWarteschlange = EreignisWarteschlange.new()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var vorher: EreignisSchluessel = null
	for roh: Variant in eintraege:
		if not roh is Array or (roh as Array).size() != 6:
			return null
		var teil: Array = roh
		for i: int in [0, 1, 3, 4]:
			if not teil[i] is int:
				return null
		if not teil[2] is String or not teil[5] is Array:
			return null
		var e: Ereignis = Ereignis.new()
		e.zeit = teil[1]
		e.art = StringName(teil[2] as String)
		e.quelle = teil[3]
		e.nummer = teil[4]
		# Die geplante Zeit steht nicht im Abschnitt: nach dem Laden unbekannt (Story simulationskern/063).
		e.geplant_s = Ereignis.GEPLANT_UNBEKANNT
		for w: Variant in teil[5] as Array:
			if not w is int:
				return null
			e.werte.append(w as int)
		var s: EreignisSchluessel = EreignisSchluessel.bilden(e.zeit, teil[0], e.quelle, e.nummer)
		if s == null or (vorher != null and EreignisSchluessel.vergleichen(vorher, s) > 0):
			return null
		vorher = s
		if not schlange_.planen(e, teil[0], fehler):
			return null
	if not laufend.is_empty():
		if laufend.size() != 2 or not laufend[0] is int or not laufend[1] is int:
			return null
		schlange_.laufenden_setzen(laufend[0], laufend[1])
	return schlange_
