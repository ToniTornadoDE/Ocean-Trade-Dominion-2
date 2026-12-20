## Lesesicht der Prognose im Snapshot (GDD prognose.md, Regel 9; ADR-0005 §7, ADR-0006 §2): je Kandidat die Stufe am spätesten
## erreichten Messpunkt, „lohnt ab“, der Zustand des Laufs und die Anforderungsnummer des Laufs. Sie trägt nie Betrag, Zahl
## (`delta`) oder Prozent. „Lohnt ab“ kommt als Index des Messpunkts und als Sprachschlüssel, nie als Text; die Wortformen
## baut die Entscheidungs-Oberfläche (GDD AC-43). Eine reine Funktion der Stufen: ohne Wirkung auf Zähler, Zufall und Fehler.
## Dazu die stehenden Strichelungen (Story 017, [member striche]): nur Eingriffs-ID, Stufe und Messpunkt, nie ein Betrag.
## Unveränderlich nach dem Bau: Felder sind nur lesbar, [member kandidaten] gibt eine Kopie heraus.
## `snapshot_id` bleibt −1 (Sicht aus dem Register); `gueltig_ab_s` setzt der Aufrufer (das Register überschreibt es beim Lesen).
class_name PrognoseLesesicht
extends Lesesicht

## Zustandswerte des Laufs. Ruht und Wartet kennt der Aufrufer (kein Lauf, kein Fork); er setzt sie über [method leer].
const ZUSTAND_RUHT: StringName = &"ruht"
const ZUSTAND_WARTET: StringName = &"wartet"
const ZUSTAND_RECHNET: StringName = &"rechnet"
const ZUSTAND_REIFT: StringName = &"reift"
const ZUSTAND_FERTIG: StringName = &"fertig"
const ZUSTAENDE: Array[StringName] = [ZUSTAND_RUHT, ZUSTAND_WARTET, ZUSTAND_RECHNET, ZUSTAND_REIFT, ZUSTAND_FERTIG]


## Die Angaben zu einem Kandidaten; nur lesbar.
class Kandidat extends RefCounted:
	var kandidat_idx: int:
		get:
			return _kandidat_idx
	## Wahr, wenn mindestens ein Messpunkt erreicht ist; sonst gibt es keine Stufe.
	var erreicht: bool:
		get:
			return _erreicht
	## Stufe am spätesten erreichten Messpunkt, −3 bis +3; 0, solange nichts erreicht ist.
	var stufe_idx: int:
		get:
			return _stufe_idx
	var lohnt_ab_da: bool:
		get:
			return _lohnt_ab_da
	## 0-basierter Index des Messpunkts von „lohnt ab“; −1 ohne Angabe.
	var lohnt_ab_idx: int:
		get:
			return _lohnt_ab_idx
	## Sprachschlüssel der Wortform „lohnt …“ des Messpunkts; leer ohne Angabe.
	var lohnt_ab_schluessel: StringName:
		get:
			return _lohnt_ab_schluessel
	## Wahr, solange der Horizont nicht erreicht ist.
	var vorlaeufig: bool:
		get:
			return _vorlaeufig

	var _kandidat_idx: int = 0
	var _erreicht: bool = false
	var _stufe_idx: int = 0
	var _lohnt_ab_da: bool = false
	var _lohnt_ab_idx: int = -1
	var _lohnt_ab_schluessel: StringName = &""
	## Wahr, wenn der Fork den Kandidaten abgelehnt hat: „keine Prognose“, ohne Stufe und ohne „lohnt ab“.
	var keine_prognose: bool:
		get:
			return _keine_prognose

	var _vorlaeufig: bool = false
	var _keine_prognose: bool = false


## Eine stehende Strichelung der Karte (GDD Regel 14): Stufe der Maßnahme an `strich_m`. Nur lesbar. Stufe 0 („kaum Wirkung“)
## erscheint nie; ohne Strich fehlt der Eintrag, und die Karte lässt die Strichelung entfallen.
class Strich extends RefCounted:
	## Eingriffs-ID der bestätigten Maßnahme.
	var eingriffs_id: int:
		get:
			return _eingriffs_id
	## Stufe am Messpunkt `strich_m`, −3 bis −1 oder +1 bis +3.
	var stufe_idx: int:
		get:
			return _stufe_idx
	## 0-basierter Index des Messpunkts `strich_m`.
	var messpunkt_idx: int:
		get:
			return _messpunkt_idx

	var _eingriffs_id: int = 0
	var _stufe_idx: int = 0
	var _messpunkt_idx: int = 0

	## Baut einen Strich.
	static func neu(eingriffs_id_: int, stufe_idx_: int, messpunkt_idx_: int) -> Strich:
		var s: Strich = Strich.new()
		s._eingriffs_id = eingriffs_id_
		s._stufe_idx = stufe_idx_
		s._messpunkt_idx = messpunkt_idx_
		return s


## Zustand des Laufs (eine der fünf Konstanten `ZUSTAND_*`).
var zustand: StringName:
	get:
		return _zustand
## Die Anforderungsnummer, die [method PrognosePort.lauf_anfordern] dem Lauf gab.
var anforderungsnummer: int:
	get:
		return _anforderungsnummer
## Die Angaben je Kandidat in der Reihenfolge des Laufs (Kopie der Liste; die Einträge sind nur lesbar).
var kandidaten: Array[Kandidat]:
	get:
		return _kandidaten.duplicate()

## Die stehenden Strichelungen der bestätigten Maßnahmen, aufsteigend nach Eingriffs-ID (Kopie der Liste; die Einträge sind
## nur lesbar). Ein Eintrag, der in der Sicht fehlt, hat keine Strichelung: Die Karte lässt sie ohne Übergang entfallen.
var striche: Array[Strich]:
	get:
		return _striche.duplicate()

var _zustand: StringName = ZUSTAND_RUHT
var _anforderungsnummer: int = 0
var _kandidaten: Array[Kandidat] = []
var _striche: Array[Strich] = []


## Sicht für Ruht oder Wartet: kein Messpunkt erreicht, [param kandidaten_anzahl] Kandidaten mit `erreicht` falsch.
static func leer(zustand_: StringName, anforderungsnummer_: int, kandidaten_anzahl: int = 0,
		gueltig_ab_s_: int = 0) -> PrognoseLesesicht:
	assert(ZUSTAENDE.has(zustand_), "Unbekannter Zustand des Laufs: %s" % zustand_)
	var s: PrognoseLesesicht = PrognoseLesesicht.new()
	s._zustand = zustand_
	s._anforderungsnummer = anforderungsnummer_
	s.gueltig_ab_s = gueltig_ab_s_
	for i: int in kandidaten_anzahl:
		var k: Kandidat = Kandidat.new()
		k._kandidat_idx = i
		s._kandidaten.append(k)
	return s


## Der Strich der Maßnahme [param eingriffs_id]; `null`, wenn keine Strichelung steht.
func strich(eingriffs_id: int) -> Strich:
	for s: Strich in _striche:
		if s._eingriffs_id == eingriffs_id:
			return s
	return null


## Setzt die Strichelungen in die eben gebaute Sicht [param sicht] (nur beim Bau; danach ist die Sicht unveränderlich) und gibt
## sie zurück. [param striche_] sind nach Eingriffs-ID aufsteigend geordnet.
static func mit_strichen(sicht: PrognoseLesesicht, striche_: Array[Strich]) -> PrognoseLesesicht:
	sicht._striche = striche_.duplicate()
	return sicht


## Wahr, wenn zu jedem Messpunkt ein Sprachschlüssel gehört (mindestens so viele Schlüssel wie Messpunkte).
static func schluessel_passen(messpunkte_s: Array[int], lohnt_schluessel: Array[StringName]) -> bool:
	return lohnt_schluessel.size() >= messpunkte_s.size()


## Baut die Sicht eines laufenden Laufs. [param stufen_je_kandidat]: je Kandidat die Stufen der erreichten Messpunkte (wegen
## der Reihum-Rechnung bei allen gleich viele; bei Abweichung gilt der kleinste Wert). [param messpunkte_s] und
## [param lohnt_schluessel] (gleiche Reihenfolge, mindestens so viele Einträge, siehe [method schluessel_passen]) sind die
## Einstellungen der Prognose. Zustand: `rechnet` ohne erreichten Messpunkt, `reift` bis zum Horizont, `fertig` am Horizont.
## Fehlt zu einem Messpunkt der Schlüssel (Programmfehler), bleibt der Schlüssel leer.
## [param keine_prognose]: je Kandidat wahr, wenn der Fork ihn abgelehnt hat (GDD Edge Cases); solche Kandidaten bleiben
## ohne Stufe, zählen nicht für den Zustand und halten die anderen nicht auf. Ist keiner übrig, ist der Lauf fertig.
static func aus_lauf(nummer: int, stufen_je_kandidat: Array[Array], messpunkte_s: Array[int],
		lohnt_schluessel: Array[StringName], gueltig_ab_s_: int = 0,
		keine_prognose: Array[bool] = []) -> PrognoseLesesicht:
	assert(schluessel_passen(messpunkte_s, lohnt_schluessel), "Weniger Sprachschlüssel als Messpunkte")
	if stufen_je_kandidat.is_empty():
		return leer(ZUSTAND_RUHT, nummer, 0, gueltig_ab_s_)
	var r: int = messpunkte_s.size()
	for i: int in stufen_je_kandidat.size():
		if not _ohne_prognose(keine_prognose, i):
			r = mini(r, (stufen_je_kandidat[i] as Array).size())
	var zustand_: StringName = ZUSTAND_RECHNET if r == 0 else (ZUSTAND_FERTIG if r >= messpunkte_s.size() else ZUSTAND_REIFT)
	var s: PrognoseLesesicht = leer(zustand_, nummer, stufen_je_kandidat.size(), gueltig_ab_s_)
	for i: int in stufen_je_kandidat.size():
		s._kandidaten[i]._keine_prognose = _ohne_prognose(keine_prognose, i)
	if r == 0:
		return s
	for i: int in stufen_je_kandidat.size():
		if _ohne_prognose(keine_prognose, i):
			continue
		var stufen: Array[int] = []
		stufen.assign((stufen_je_kandidat[i] as Array).slice(0, r))
		var k: Kandidat = s._kandidaten[i]
		k._erreicht = true
		k._stufe_idx = stufen[r - 1]
		var ab: PrognoseLohntAb.Ergebnis = PrognoseLohntAb.rechnen(stufen, messpunkte_s)
		k._lohnt_ab_da = ab.da
		k._lohnt_ab_idx = ab.messpunkt_idx
		k._vorlaeufig = ab.vorlaeufig
		if ab.da and ab.messpunkt_idx < lohnt_schluessel.size():
			k._lohnt_ab_schluessel = lohnt_schluessel[ab.messpunkt_idx]
	return s


static func _ohne_prognose(keine_prognose: Array[bool], index: int) -> bool:
	return index < keine_prognose.size() and keine_prognose[index]
