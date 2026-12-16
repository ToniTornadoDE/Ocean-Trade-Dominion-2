## Lauf des Determinismus-Szenarios von Brennpunkte und Maßnahmen (Story brennpunkte/018, GDD Regel 13, AC-23).
## Echte Systeme Engpass, Fracht und Schiffe über [EngpassSchiffeAufbau], ein eigenes Liniennetz mit Stillstand auf
## einer Linie, 10 Spieltage mit echten Ereignissen der Schiffe. Nach jedem Ereignis liest der Lauf die Liste und
## die Kataloge `lesungen`-mal und hält die erste Lesung fest. Headless-Test und Szene `?szene=brennpunkte`
## rufen dieselbe Rechnung. Das Ergebnis besteht nur aus Text und Ganzzahlen (JSON-fähig).
class_name BmDeterminismusLauf
extends RefCounted

const T: int = EngpassSchiffeAufbau.T
const TAGE: int = 10
const TAG_S: int = 86400
const BESITZER: int = 1
const X: int = 1
const Y: int = 2
const Z: int = 3
const KLASSE_K: int = 1
const ZUFLUSS_ABSTAND: int = 3600
## Grenzfall `teil_still` aus GDD AC-4: `t_jetzt` 2^33 - 1, `letzte_abfahrt` 0, Takt 21600.
const T_GRENZE: int = 8589934591
const TAKT_GRENZE_S: int = 21600


## Das Register der Brennpunkte: Engpass und Fracht über ihre Hooks, Liniennetz mit Stillstand, Schiffe aus dem Aufbau.
class BmRegister extends LesesichtRegister:
	var aufbau: EngpassSchiffeAufbau
	var netz: Liniennetz
	var regeldaten: LiniennetzRegeldaten

	## Sichten des laufenden Standes, wie das Register des Kerns sie je Stand hält; [method stand_wechseln] leert sie.
	var _sichten: Dictionary[StringName, Lesesicht] = {}

	## Verwirft die gemerkten Sichten (nach jedem Ereignis).
	func stand_wechseln() -> void:
		_sichten.clear()

	func sicht(schluessel: StringName) -> Lesesicht:
		if not _sichten.has(schluessel):
			_sichten[schluessel] = _bauen(schluessel)
		return _sichten[schluessel]

	func _bauen(schluessel: StringName) -> Lesesicht:
		if schluessel == &"engpass":
			return aufbau.engpass.lesesicht(self)
		if schluessel == &"fracht":
			return aufbau.fracht.lesesicht(self)
		if schluessel == &"liniennetz":
			var zugeteilt: Dictionary[int, int] = {X: 2, Y: 2, Z: 2}
			return LiniennetzLesesicht.aufbauen(netz.zustand(), regeldaten, EngpassSchiffeAufbau.KeineQuelle.new(),
					zugeteilt, aufbau.register.zeit)
		return aufbau.register.sicht(schluessel)

	func laufzeit_s() -> int:
		return aufbau.register.zeit


## Ergebnis eines Laufs.
class Ergebnis extends RefCounted:
	var listen: Array[String] = []
	var kataloge: Array[String] = []
	var log: Array[String] = []
	var p: Array[int] = []
	var arten: Array[int] = []
	var ereignisse: int = 0
	var lesungen: int = 0
	var abweichende_lesungen: int = 0
	var zufallswerte: int = -1
	## Zahl der Ereignisse, bei denen die Lesungen den Zustand oder die geplanten Ereignisse änderten.
	var lesungen_mit_wirkung: int = 0
	## Prüfsumme der Abschnitte am Ende des Laufs.
	var zustand_nachher: String = ""
	var fehler: int = -1
	## Fehler der Systeme Engpass und Schiffe (ohne Lesungen).
	var fehler_systeme: int = -1
	## Fehler der Lesungen von Brennpunkte (Division durch 0 in `rund_div`).
	var fehler_lesen: int = -1
	var teil_still_grenze: int = -1

	## Ergebnis als Wörterbuch aus Text und Ganzzahlen; Listen, Kataloge, Log und P gehen als Prüfsumme (SHA-256) ein.
	func als_wert(umgebung: String) -> Dictionary:
		return {
			"umgebung": umgebung, "ereignisse": ereignisse, "lesungen": lesungen,
			"abweichende_lesungen": abweichende_lesungen, "arten": arten,
			"listen": "\n".join(listen).sha256_text(), "kataloge": "\n".join(kataloge).sha256_text(),
			"log": "\n".join(log).sha256_text(), "p": str(p).sha256_text(),
			"zufallswerte": zufallswerte, "e": fehler,
			"lesungen_mit_wirkung": lesungen_mit_wirkung, "zustand": zustand_nachher,
			"teil_still_grenze": str(teil_still_grenze),
		}


## Rechnet den Lauf. [param umgekehrt]: Schiffe werden in umgekehrter Folge angelegt. [param lesungen]: Zahl der
## Lesungen nach einem Ereignis (AC-23: 1000), [param voll_jede]: nach jedem so vielen Ereignis; nach den übrigen
## folgt eine Lesung.
static func laufen(umgekehrt: bool, lesungen: int, voll_jede: int = 1) -> Ergebnis:
	var linien: Array[Array] = [[X, [1, 2] as Array[int]], [Y, [2, 3] as Array[int]], [Z, [3, 4] as Array[int]]]
	var a: EngpassSchiffeAufbau = EngpassSchiffeAufbau.bauen("kurz_laden", false, true, linien)
	var anlegen: Array[Array] = [[1, 1, X], [2, 2, X], [3, 2, Y], [4, 3, Y], [5, 3, Z], [6, 4, Z]]
	if umgekehrt:
		anlegen.reverse()
	for s: Array in anlegen:
		a.schiffe.api().schiff_anlegen(BESITZER * 8388608 + (s[0] as int), BESITZER, s[1] as int, KLASSE_K)
	a.schiffe.schiffszahl_teilwirkung(BESITZER, X, 2)
	a.schiffe.schiffszahl_teilwirkung(BESITZER, Y, 2)
	a.schiffe.schiffszahl_teilwirkung(BESITZER, Z, 2)
	for linie: int in [X, Y, Z]:
		a.fracht.api().linie_angelegt(linie)
		a.fracht.api().linie_bedient(linie, true)
	a.fracht.zustand().ladung_anlegen(1, 2, 400, 0, 1, T)
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(EngpassSchiffeAufbau.STUFEN, 4, 12, 6, 250)
	var reg: BmRegister = BmRegister.new()
	reg.aufbau = a
	reg.regeldaten = ln.regeldaten
	reg.netz = Liniennetz.new(KernEinstellungen.new(), ln.regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()))
	for eintrag: Array in linien:
		reg.netz.zustand().setzen(Linie.new(eintrag[0] as int, BESITZER, eintrag[1] as Array[int], 1))
	reg.netz.zustand().linie(Z).hin.letzte_abfahrt = T - 3 * TAG_S
	var quellen: BrennpunkteQuellenRegister = BrennpunkteQuellenRegister.new(reg, SchiffeFixture.welt_leser())
	var sichten: BrennpunktKatalogSichtenRegister = BrennpunktKatalogSichtenRegister.new(reg, EngpassSchiffeAufbau.STUFEN)
	var regeln: BrennpunkteRegeln = BrennpunkteRegeln.new(3, 3, 1500, 250, 2)
	var lesefehler: Fehlerzaehler = Fehlerzaehler.new()
	var befund: LadeBefund = EreignisseAufbau.regeln_befund()
	var r: Ergebnis = Ergebnis.new()
	var vor_lauf: int = a.stub.protokoll.size()
	a.engpass.lesesichten_setzen(reg)
	var lesen_n: Callable = func(voll: bool) -> void:
		reg.stand_wechseln()
		var n: int = lesungen if voll else 1
		var zustand_vor: String = _zustand(a, reg) if voll else ""
		var geplant_vor: int = a.schiffe.geplante_ereignisse().size()
		var erste: String = ""
		for i: int in n:
			var text: String = _lesen(quellen, sichten, regeln, lesefehler, r)
			r.lesungen += 1
			if i == 0:
				erste = text
				r.listen.append(text.get_slice("\n", 0))
				r.kataloge.append(text.substr(text.find("\n") + 1))
			elif text != erste:
				r.abweichende_lesungen += 1
		if a.schiffe.geplante_ereignisse().size() != geplant_vor or (voll and _zustand(a, reg) != zustand_vor):
			r.lesungen_mit_wirkung += 1
	var messen: Callable = func(e: Ereignis) -> void:
		r.ereignisse += 1
		r.log.append("%d|%s|%d" % [e.zeit, e.art, e.quelle])
		lesen_n.call((r.ereignisse - 1) % voll_jede == 0)
	EngpassEreignisLauf.laufen(a, befund.regeln.ereignisphasen(), T + TAGE * TAG_S, messen)
	# Schluss: Ein Engpass mit Stau an Hafen 3 wird erst nach dem letzten Ereignis angelegt (während des Laufs
	# würde der angelegte Stau die Kai-Freigabe der echten Schiffe stören und E erhöhen); danach lesen die 1000 Lesungen.
	var paar: EngpassZustand.EngpassPaar = EngpassZustand.EngpassPaar.new()
	paar.warteschlange.append(EngpassZustand.EngpassAnfrage.neu(BESITZER * 8388608 + 9, 3, 0))
	paar.stau_seit = a.register.zeit - 4 * 7200
	a.engpass.zustand().paar_setzen(BESITZER, 3, paar)
	lesen_n.call(true)
	r.zustand_nachher = _zustand(a, reg)
	r.zufallswerte = a.stub.protokoll.size() - vor_lauf
	for b: int in a.fracht.zustand().abgeliefert_besitzer():
		r.p.append(b)
		r.p.append(a.fracht.zustand().abgeliefert_gesamt(b))
	r.fehler_systeme = a.fehler_e.wert + a.fehler_s.wert
	r.fehler_lesen = lesefehler.wert
	r.fehler = r.fehler_systeme + r.fehler_lesen
	r.arten.sort()
	var f: Fehlerzaehler = Fehlerzaehler.new()
	r.teil_still_grenze = BrennpunkteFormeln.teil_still(T_GRENZE, 0, TAKT_GRENZE_S, f)
	r.fehler += f.wert
	return r


# Eine Lesung: erste Zeile die Liste, danach die Kataloge. Vermerkt die Arten in [param r].
static func _lesen(q: BrennpunkteQuellenRegister, s: BrennpunktKatalogSichtenRegister, regeln: BrennpunkteRegeln,
		fehler: Fehlerzaehler, r: Ergebnis) -> String:
	var liste: BrennpunktListe = BrennpunkteLesesicht.liste_lesen(BESITZER, q, regeln, fehler)
	var kopf: PackedStringArray = []
	var katalog: PackedStringArray = []
	for b: Brennpunkt in liste.eintraege:
		kopf.append("%d/%d/%d/%d/%s" % [b.art, b.hafen, b.linie, b.schwere, str(b.gruende)])
		if not r.arten.has(b.art):
			r.arten.append(b.art)
		for e: KatalogEintrag in BrennpunktKatalog.eintraege(b, s, regeln):
			katalog.append("%d:%s:%s" % [b.linie, e.kommando.art, str(e.kommando.nutzdaten)])
	return "%d;%s\n%s" % [liste.gesamt, ",".join(kopf), "|".join(katalog)]


# Zustand der drei Systeme mit Abschnitt als Text.
static func _zustand(a: EngpassSchiffeAufbau, reg: BmRegister) -> String:
	var teile: PackedStringArray = []
	for system: Fachsystem in [a.engpass, a.fracht, a.schiffe, reg.netz]:
		var s: AbschnittSchreiber = AbschnittSchreiber.new()
		system.abschnitt_schreiben(s)
		teile.append(str(s.werte()))
	return "\n".join(teile).sha256_text()
