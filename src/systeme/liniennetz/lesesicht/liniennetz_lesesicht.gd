## Lesesicht des Liniennetzes je Linie (Liniennetz Story 022, GDD Dependencies „Lesesicht für die UI“,
## AC-64, TR-liniennetz-008, ADR-0005 §3 und §7).
##
## Unveränderliche Sicht aus Werten: je Linie [LinienSicht] mit `quelle`, `besitzer`, `haefen`,
## `status`, `takt_h`, `abfahrten_je_tag`, `ist_abstand_h` je Richtung, `lage`, `lage_grund`,
## `frei_ab` je Richtung, `schiffe_bedarf` und `schiffe_bedarf_je_stufe` sowie die Taktdaten für Brennpunkte (`takt_s`,
## je Richtung Abstandsfenster, Summe, Anzahl, kleinster Abstand und letzte Abfahrt, dazu N und Schwelle); je Hafen die anlaufenden
## Linien. Die Sicht hält keine Referenz auf Zustandsobjekte: Beim Bau werden alle Werte berechnet
## und Listen kopiert, jeder Zugriff liefert eine neue Kopie. Der Bau liest nur und ruft nichts mit
## Wirkung: kein Schreiben in den Zustand, kein Fehlerzähler des Kerns, kein Zufallsindex. Die
## Schiffszahl je Linie und die Umlaufquelle liefern Schiffe und Reisen; das Liniennetz hält sie nicht.
##
## Eine Sicht aus dem [LesesichtRegister] trägt `snapshot_id` −1 und gilt nur bis zum Ende des
## Aufrufs; der Aufrufer legt sie nicht ab. Ein Cache je `snapshot_id` ist Sache des Aufrufers.
class_name LiniennetzLesesicht
extends Lesesicht

## Wert für „keine Angabe“ in Zeit-, Stunden- und Lagefeldern (gleich `KEINE` des Kerns).
const KEINE: int = RichtungZustand.KEINE
## Sekunden je Stunde für die `_h`-Felder.
const SEKUNDEN_JE_STUNDE: int = 3600


## Sicht auf eine Linie; nur Werte und Kopien. Die Felder gehören der jeweiligen Kopie.
class LinienSicht:
	extends RefCounted

	var quelle: int = 0
	var besitzer: int = 0
	var haefen: Array[int] = []
	var status: Linie.Status = Linie.Status.AKTIV
	## Takt in Stunden (`rund_div(takt_s, 3600)`), `KEINE` bei unbekannter Stufe.
	var takt_h: int = KEINE
	## Abfahrten je Tag und Richtung, `KEINE` bei unbekannter Stufe.
	var abfahrten_je_tag: int = KEINE
	## Mittlerer Abstand der Richtung `HIN` in Stunden, `KEINE` bei leerem Fenster.
	var ist_abstand_h_hin: int = KEINE
	## Mittlerer Abstand der Richtung `ZURUECK` in Stunden, `KEINE` bei leerem Fenster.
	var ist_abstand_h_zurueck: int = KEINE
	## [enum LageUrteil.Lage] als Ganzzahl; `KEINE` bei aufgelöster Linie oder unbekannter Stufe.
	var lage: int = KEINE
	## [enum LageGrund.Grund]; bei aufgelöster Linie `Grund.KEINE`.
	var lage_grund: LageGrund.Grund = LageGrund.Grund.KEINE
	## Frühester Abfahrtszeitpunkt `HIN` in Spielzeit-Sekunden, `KEINE` bei unbekannter Stufe.
	var frei_ab_hin: int = KEINE
	## Frühester Abfahrtszeitpunkt `ZURUECK` in Spielzeit-Sekunden, `KEINE` bei unbekannter Stufe.
	var frei_ab_zurueck: int = KEINE
	## Bedarf an Schiffen bei der aktuellen Stufe, `KEINE` bei Fehler der Umlaufquelle.
	var schiffe_bedarf: int = KEINE
	## Bedarf je Stufe in der Reihenfolge von `takt_stufen_s`; leer bei Fehler der Umlaufquelle.
	var schiffe_bedarf_je_stufe: Array[int] = []
	## Umlauf der Linie in Sekunden, wie ihn der Bedarf nutzt (Nachweis Story 032, ADR-0015 Nachtrag 2026-12-22); `KEINE` bei
	## Fehler der Umlaufquelle oder unbekannter Stufe.
	var umlauf_s: int = KEINE
	## Takt der Stufe in Sekunden, `KEINE` bei unbekannter Stufe (Story 030, B29).
	var takt_s: int = KEINE
	## Index der Taktstufe in `takt_stufen_s` (0 = längster Takt), `KEINE` bei unbekannter Stufe (KI-Reederei Story 010).
	var takt_stufe: int = KEINE
	## Zahl der Taktstufen der Regeldaten; 0 bei unbekannter Stufe (KI-Reederei Story 010).
	var stufenzahl: int = 0
	## `abstaende_fenster` (N) der Regeldaten: Länge des vollen Fensters.
	var abstaende_fenster_n: int = 0
	## `lage_schwelle_pm` der Regeldaten in Promille.
	var lage_schwelle_pm: int = 0
	## Fenster der gefahrenen Abstände `HIN` in Sekunden, älteste zuerst (Kopie).
	var abstaende_hin: Array[int] = []
	## Fenster der gefahrenen Abstände `ZURUECK` in Sekunden, älteste zuerst (Kopie).
	var abstaende_zurueck: Array[int] = []
	## Summe des Fensters `HIN` in Sekunden, 0 bei leerem Fenster.
	var abstaende_summe_hin: int = 0
	## Summe des Fensters `ZURUECK` in Sekunden, 0 bei leerem Fenster.
	var abstaende_summe_zurueck: int = 0
	## Zahl der Abstände im Fenster `HIN`.
	var abstaende_anzahl_hin: int = 0
	## Zahl der Abstände im Fenster `ZURUECK`.
	var abstaende_anzahl_zurueck: int = 0
	## Kleinster Abstand `HIN` in Sekunden, `KEINE` bei leerem Fenster.
	var abstand_kleinster_hin: int = KEINE
	## Kleinster Abstand `ZURUECK` in Sekunden, `KEINE` bei leerem Fenster.
	var abstand_kleinster_zurueck: int = KEINE
	## Spielzeit der letzten Abfahrt `HIN` in Sekunden, `KEINE` bis zur ersten.
	var letzte_abfahrt_hin: int = KEINE
	## Spielzeit der letzten Abfahrt `ZURUECK` in Sekunden, `KEINE` bis zur ersten.
	var letzte_abfahrt_zurueck: int = KEINE


	## Tiefe Kopie (die Listen sind neu).
	func kopieren() -> LinienSicht:
		var k: LinienSicht = LinienSicht.new()
		k.quelle = quelle
		k.besitzer = besitzer
		k.haefen = haefen.duplicate()
		k.status = status
		k.takt_h = takt_h
		k.abfahrten_je_tag = abfahrten_je_tag
		k.ist_abstand_h_hin = ist_abstand_h_hin
		k.ist_abstand_h_zurueck = ist_abstand_h_zurueck
		k.lage = lage
		k.lage_grund = lage_grund
		k.frei_ab_hin = frei_ab_hin
		k.frei_ab_zurueck = frei_ab_zurueck
		k.schiffe_bedarf = schiffe_bedarf
		k.umlauf_s = umlauf_s
		k.schiffe_bedarf_je_stufe = schiffe_bedarf_je_stufe.duplicate()
		k.takt_s = takt_s
		k.takt_stufe = takt_stufe
		k.stufenzahl = stufenzahl
		k.abstaende_fenster_n = abstaende_fenster_n
		k.lage_schwelle_pm = lage_schwelle_pm
		k.abstaende_hin = abstaende_hin.duplicate()
		k.abstaende_zurueck = abstaende_zurueck.duplicate()
		k.abstaende_summe_hin = abstaende_summe_hin
		k.abstaende_summe_zurueck = abstaende_summe_zurueck
		k.abstaende_anzahl_hin = abstaende_anzahl_hin
		k.abstaende_anzahl_zurueck = abstaende_anzahl_zurueck
		k.abstand_kleinster_hin = abstand_kleinster_hin
		k.abstand_kleinster_zurueck = abstand_kleinster_zurueck
		k.letzte_abfahrt_hin = letzte_abfahrt_hin
		k.letzte_abfahrt_zurueck = letzte_abfahrt_zurueck
		return k


var _linien: Dictionary[int, LinienSicht] = {}
var _je_hafen: Dictionary[int, Array] = {}


## Baut die Sicht zur Spielzeit [param t_jetzt] (Sekunden, `laufzeit_s()`); sie trägt
## `gueltig_ab_s = t_jetzt` und [param snapshot_id] (−1 für eine Sicht aus dem Register).
## [param schiffe_zugeteilt] bildet `quelle` auf die Zahl zugeteilter Schiffe ab (aus der Lesesicht
## von Schiffe und Reisen); eine fehlende Linie zählt als 0 und ist `ohne_schiffe`.
## [param bezugsklassen] bildet `quelle` auf die Bezugsklasse ab; fehlt sie, gilt
## [constant UmlaufQuelle.OHNE_KLASSE]. [param umlauf_quelle] liefert den Umlauf je Hafenfolge.
static func aufbauen(zustand: LiniennetzZustand, regeldaten: LiniennetzRegeldaten,
		umlauf_quelle: UmlaufQuelle, schiffe_zugeteilt: Dictionary[int, int], t_jetzt: int,
		snapshot_id_: int = -1, bezugsklassen: Dictionary[int, int] = {}) -> LiniennetzLesesicht:
	var sicht: LiniennetzLesesicht = LiniennetzLesesicht.new()
	sicht.snapshot_id = snapshot_id_
	sicht.gueltig_ab_s = t_jetzt
	var stufen: Taktstufen = Taktstufen.new(regeldaten)
	var bedarf: SchiffeBedarf = SchiffeBedarf.new(stufen, umlauf_quelle)
	var laengster: int = 0
	for s: int in regeldaten.takt_stufen_s():
		laengster = maxi(laengster, s)
	# Wegwerfzähler: die Divisoren sind Konstanten ungleich 0, der Zähler des Kerns bleibt unberührt.
	var wegwerf: Fehlerzaehler = Fehlerzaehler.new()
	for l: Linie in zustand.linien():
		var ls: LinienSicht = _linie_bauen(l, regeldaten, stufen, bedarf, umlauf_quelle, laengster,
				schiffe_zugeteilt.get(l.quelle, 0), bezugsklassen.get(l.quelle, UmlaufQuelle.OHNE_KLASSE),
				t_jetzt, wegwerf)
		sicht._linien[l.quelle] = ls
		if l.status != Linie.Status.AKTIV:
			continue
		for hafen: int in l.haefen:
			var liste: Array = sicht._je_hafen.get(hafen, [])
			liste.append(l.quelle)
			sicht._je_hafen[hafen] = liste
	for liste: Array in sicht._je_hafen.values():
		liste.sort()
	return sicht


## Sichten aller Linien, aufsteigend nach `quelle` (neue Kopien).
func linien() -> Array[LinienSicht]:
	var ergebnis: Array[LinienSicht] = []
	var quellen: Array[int] = _linien.keys()
	quellen.sort()
	for q: int in quellen:
		ergebnis.append(_linien[q].kopieren())
	return ergebnis


## Zahl der Linien in der Sicht.
func anzahl() -> int:
	return _linien.size()


## Ob die Sicht die Linie [param quelle] kennt.
func hat(quelle: int) -> bool:
	return _linien.has(quelle)


## Sicht der Linie [param quelle] (neue Kopie), `null` bei unbekannter Linie.
func linie(quelle: int) -> LinienSicht:
	if not _linien.has(quelle):
		return null
	return _linien[quelle].kopieren()


## `quelle`-Werte der aktiven Linien, die [param hafen] anlaufen, aufsteigend (neue Liste).
## Aufgelöste Linien laufen nicht mehr an; ein unbekannter Hafen liefert eine leere Liste.
func linien_je_hafen(hafen: int) -> Array[int]:
	var ergebnis: Array[int] = []
	for q: int in _je_hafen.get(hafen, []):
		ergebnis.append(q)
	return ergebnis


# Rechnet alle Felder einer Linie; nur lesend.
static func _linie_bauen(l: Linie, regeldaten: LiniennetzRegeldaten, stufen: Taktstufen,
		bedarf: SchiffeBedarf, umlauf_quelle: UmlaufQuelle, laengster: int, zugeteilt: int, bezugsklasse: int, t_jetzt: int,
		fehler: Fehlerzaehler) -> LinienSicht:
	var ls: LinienSicht = LinienSicht.new()
	ls.quelle = l.quelle
	ls.besitzer = l.besitzer
	ls.haefen = l.haefen.duplicate()
	ls.status = l.status
	ls.ist_abstand_h_hin = _stunden(AbstandsFenster.ist_abstand_s(l.hin.abstaende, fehler), fehler)
	ls.ist_abstand_h_zurueck = _stunden(AbstandsFenster.ist_abstand_s(l.zurueck.abstaende, fehler), fehler)
	_taktdaten(ls, l, regeldaten)
	var takt: Taktstufen.Ergebnis = stufen.takt_s(l.takt_stufe)
	if not takt.ok:
		return ls
	ls.takt_s = takt.wert
	ls.takt_stufe = l.takt_stufe
	ls.stufenzahl = stufen.stufenzahl()
	ls.takt_h = _stunden(takt.wert, fehler)
	ls.abfahrten_je_tag = stufen.abfahrten_je_tag(l.takt_stufe).wert
	ls.frei_ab_hin = _frei_ab(l.hin.letzte_abfahrt, takt.wert, t_jetzt)
	ls.frei_ab_zurueck = _frei_ab(l.zurueck.letzte_abfahrt, takt.wert, t_jetzt)
	if l.status == Linie.Status.AKTIV:
		var urteil: LageUrteil.Lage = LageUrteil.lage(l.hin, l.zurueck, takt.wert, laengster,
				regeldaten.abstaende_fenster(), regeldaten.lage_schwelle_pm(), t_jetzt, zugeteilt)
		ls.lage = urteil
		ls.lage_grund = LageGrund.grund(urteil, l.hin, l.zurueck, takt.wert,
				regeldaten.abstaende_fenster(), regeldaten.lage_schwelle_pm())
	var umlauf: int = umlauf_quelle.umlauf_s(l.haefen.duplicate(), bezugsklasse)
	if umlauf != UmlaufQuelle.KEINE:
		ls.umlauf_s = umlauf
		ls.schiffe_bedarf_je_stufe = bedarf.schiffe_bedarf_je_stufe(umlauf)
		ls.schiffe_bedarf = SchiffeBedarf.bedarf(umlauf, takt.wert)
	return ls


# Taktdaten für die Takt-Teile der Brennpunkte (Story 030): je Richtung Fenster, Summe, Anzahl, kleinster Abstand und
# letzte Abfahrt, dazu N und Schwelle der Regeldaten. Nur Kopien und Ganzzahlen.
static func _taktdaten(ls: LinienSicht, l: Linie, regeldaten: LiniennetzRegeldaten) -> void:
	ls.abstaende_fenster_n = regeldaten.abstaende_fenster()
	ls.lage_schwelle_pm = regeldaten.lage_schwelle_pm()
	ls.abstaende_hin = l.hin.abstaende.duplicate()
	ls.abstaende_zurueck = l.zurueck.abstaende.duplicate()
	ls.abstaende_anzahl_hin = ls.abstaende_hin.size()
	ls.abstaende_anzahl_zurueck = ls.abstaende_zurueck.size()
	for a: int in ls.abstaende_hin:
		ls.abstaende_summe_hin += a
		ls.abstand_kleinster_hin = a if ls.abstand_kleinster_hin == KEINE else mini(ls.abstand_kleinster_hin, a)
	for a: int in ls.abstaende_zurueck:
		ls.abstaende_summe_zurueck += a
		ls.abstand_kleinster_zurueck = a if ls.abstand_kleinster_zurueck == KEINE \
				else mini(ls.abstand_kleinster_zurueck, a)
	ls.letzte_abfahrt_hin = l.hin.letzte_abfahrt
	ls.letzte_abfahrt_zurueck = l.zurueck.letzte_abfahrt


# `frei_ab = max(t_jetzt, letzte_abfahrt + takt_s)`; bei `KEINE` gilt `t_jetzt`.
static func _frei_ab(letzte_abfahrt: int, takt_s: int, t_jetzt: int) -> int:
	if letzte_abfahrt == KEINE:
		return t_jetzt
	return maxi(t_jetzt, letzte_abfahrt + takt_s)


# Sekunden in Stunden, gerundet; `KEINE` bleibt `KEINE`.
static func _stunden(sekunden: int, fehler: Fehlerzaehler) -> int:
	if sekunden == KEINE:
		return KEINE
	return Festkomma.rund_div(sekunden, SEKUNDEN_JE_STUNDE, fehler)
