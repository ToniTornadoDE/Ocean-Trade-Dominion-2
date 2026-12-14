## `SR-Double` des Liniennetzes (Klassenname `LiniennetzSrDouble`, `SrDouble` gehört dem Fracht-Fixture): ersetzt Schiffe und Reisen im Liniennetz-Test (Liniennetz Story 024, ADR-0005 §8,
## ADR-0008). Es ist absichtlich dumm: feste Bereit-Zeiten, `schiffe_zugeteilt` je Linie, Aufrufe
## von `abfahrt_reservieren`, `abfahrt_erfolgt`, `abfahrten_neu` und `abfahrt_storniert` am
## [LiniennetzApi], Empfang von `takt_geaendert` und `linie_aufgeloest`. Keine Kaiplätze, keine
## Reisen, kein Frachtfluss, kein Zufall, keine Uhr. Jeder Aufruf steht mit Argumenten und
## Rückgabe in [member protokoll], in der Reihenfolge des Auftretens.
class_name LiniennetzSrDouble
extends SchiffeApi

## Aufrufe, die das Double an das Liniennetz richtet (Matrix: Schiffe -> Liniennetz).
const AUFRUFE_AN_LINIENNETZ: Array[StringName] = [
	&"abfahrt_reservieren", &"abfahrt_erfolgt", &"abfahrten_neu", &"abfahrt_storniert",
]
## Meldungen, die das Double vom Liniennetz empfängt (Matrix: Liniennetz -> Schiffe).
const EMPFANG_VOM_LINIENNETZ: Array[StringName] = [&"takt_geaendert", &"linie_aufgeloest"]


## Ein Protokolleintrag: Name, Argumente und Rückgabe eines Aufrufs.
class Eintrag:
	extends RefCounted

	## Richtung des Aufrufs: `&"aus"` vom Double an das Liniennetz, `&"ein"` Empfang.
	var richtung: StringName = &"aus"
	var name: StringName = &""
	var argumente: Array = []
	var rueckgabe: Variant = null


## Ein Bereit-Ereignis eines Schiffs: Schlüssel, Spielzeit, Linie und Richtung.
class Bereit:
	extends RefCounted

	var schluessel: int = 0
	var zeit: int = 0
	var linie: int = 0
	var richtung: Linie.Richtung = Linie.Richtung.HIN

	func _init(p_schluessel: int, p_zeit: int, p_linie: int, p_richtung: Linie.Richtung) -> void:
		schluessel = p_schluessel
		zeit = p_zeit
		linie = p_linie
		richtung = p_richtung


## Alle Aufrufe in der Reihenfolge des Auftretens.
var protokoll: Array[Eintrag] = []
## Zahl zugeteilter Schiffe je `quelle` einer Linie; fehlend heißt 0.
var schiffe_zugeteilt: Dictionary[int, int] = {}
## Rückgaben von `abfahrt_reservieren` je Ereignisschlüssel, nach dem Ablaufen.
var abfahrt_je_schluessel: Dictionary[int, int] = {}

var _api: LiniennetzApi
var _bereit: Array[Bereit] = []


## [param api] ist die einzige Verbindung zum Liniennetz.
func _init(api: LiniennetzApi) -> void:
	_api = api


## Zahl zugeteilter Schiffe der Linie.
func zugeteilt(linie: int) -> int:
	return schiffe_zugeteilt.get(linie, 0)


## Reiht ein Bereit-Ereignis ein; die Einfügefolge ist beliebig.
func bereit_einreihen(schluessel: int, zeit: int, linie: int, richtung: Linie.Richtung) -> void:
	_bereit.append(Bereit.new(schluessel, zeit, linie, richtung))


## Reiht Bereit-Zeiten im festen Abstand [param abstand_s] von [param von_s] bis [param bis_s]
## (ausschließlich) je Richtung für jede Linie mit zugeteilten Schiffen ein. Linien ohne Schiff
## erzeugen nichts. Der Schlüssel zählt aufwärts ab [param erster_schluessel].
func bereit_im_abstand(linien: Array[int], von_s: int, bis_s: int, abstand_s: int,
		erster_schluessel: int = 0) -> void:
	var schluessel: int = erster_schluessel
	for linie: int in linien:
		if zugeteilt(linie) <= 0:
			continue
		for r: Linie.Richtung in [Linie.Richtung.HIN, Linie.Richtung.ZURUECK]:
			var t: int = von_s
			while t < bis_s:
				bereit_einreihen(schluessel, t, linie, r)
				schluessel += 1
				t += abstand_s


## Spielt die eingereihten Ereignisse in Schlüsselreihenfolge (Zeit, dann Schlüssel) ab und ruft
## je Ereignis `abfahrt_reservieren`. Danach ist die Warteschlange leer.
func ablaufen() -> void:
	_bereit.sort_custom(func(a: Bereit, b: Bereit) -> bool:
		return a.zeit < b.zeit or (a.zeit == b.zeit and a.schluessel < b.schluessel))
	for b: Bereit in _bereit:
		var r: LiniennetzApi.Reservierung = reservieren(b.linie, b.richtung, b.zeit)
		abfahrt_je_schluessel[b.schluessel] = r.t_abfahrt
	_bereit.clear()


## Ruft `abfahrt_reservieren` und protokolliert Aufruf und Rückgabe (`t_abfahrt`).
func reservieren(linie: int, richtung: Linie.Richtung, t_bereit: int) -> LiniennetzApi.Reservierung:
	var r: LiniennetzApi.Reservierung = _api.abfahrt_reservieren(linie, richtung, t_bereit)
	_aus(&"abfahrt_reservieren", [linie, richtung, t_bereit], r.t_abfahrt)
	return r


## Ruft `abfahrt_erfolgt` und protokolliert den Aufruf.
func erfolgt(linie: int, richtung: Linie.Richtung, t_jetzt: int) -> void:
	_api.abfahrt_erfolgt(linie, richtung, t_jetzt)
	_aus(&"abfahrt_erfolgt", [linie, richtung, t_jetzt], null)


## Ruft `abfahrten_neu` und protokolliert Aufruf und Rückgabe.
func neu(linie: int, richtung: Linie.Richtung, n: int, t_jetzt: int) -> Array[int]:
	var zeiten: Array[int] = _api.abfahrten_neu(linie, richtung, n, t_jetzt)
	_aus(&"abfahrten_neu", [linie, richtung, n, t_jetzt], zeiten.duplicate())
	return zeiten


## Ruft `abfahrt_storniert` und protokolliert Aufruf und Rückgabe.
func storniert(linie: int, richtung: Linie.Richtung, n: int, t_jetzt: int) -> Array[int]:
	var zeiten: Array[int] = _api.abfahrt_storniert(linie, richtung, n, t_jetzt)
	_aus(&"abfahrt_storniert", [linie, richtung, n, t_jetzt], zeiten.duplicate())
	return zeiten


## Namen der Protokolleinträge in Reihenfolge.
func namen() -> Array[StringName]:
	var ergebnis: Array[StringName] = []
	for e: Eintrag in protokoll:
		ergebnis.append(e.name)
	return ergebnis


func takt_geaendert(linie: int) -> void:
	_ein(&"takt_geaendert", [linie])


func linie_aufgeloest(linie: int) -> void:
	_ein(&"linie_aufgeloest", [linie])


func kai_zugewiesen(schiff: int) -> void:
	_ein(&"kai_zugewiesen", [schiff])


func schiff_anlegen_pruefen(besitzer: int, hafen: int, klasse: int) -> PruefErgebnis:
	_ein(&"schiff_anlegen_pruefen", [besitzer, hafen, klasse])
	return PruefErgebnis.new()


func schiff_anlegen(quelle: int, besitzer: int, hafen: int, klasse: int) -> void:
	_ein(&"schiff_anlegen", [quelle, besitzer, hafen, klasse])


func _aus(name: StringName, argumente: Array, rueckgabe: Variant) -> void:
	_eintragen(&"aus", name, argumente, rueckgabe)


func _ein(name: StringName, argumente: Array) -> void:
	_eintragen(&"ein", name, argumente, null)


func _eintragen(richtung: StringName, name: StringName, argumente: Array, rueckgabe: Variant) -> void:
	var e: Eintrag = Eintrag.new()
	e.richtung = richtung
	e.name = name
	e.argumente = argumente
	e.rueckgabe = rueckgabe
	protokoll.append(e)
