## `LT-Double` von Investitionen und Netzstile (Story investitionen/004): ersetzt Liniennetz und Takt. Als System an der
## Stelle `liniennetz` besitzt es das Kommando `linie_aufloesen` (Prüfung mit einstellbarem Grund, leere Wirkung ohne
## Kosten); als [member api] liefert es die [LiniennetzApi] mit der Teilprüfung und Teilwirkung von `linie_anlegen` und
## `linie_aufloesen`. Alles steht mit Argumenten im gemeinsamen Aufrufprotokoll. Der Abschnitt führt nur den
## Zustandswert der Basis.
extends TestSystemBasis

## Kommandoart `linie_aufloesen`.
const ART_AUFLOESEN: StringName = &"linie_aufloesen"
## Nutzdaten-Schlüssel der Linie in `linie_aufloesen`.
const NUTZ_LINIE: StringName = &"linie"

## Grund der Prüfung von `linie_anlegen` und `linie_aufloesen`; `ok` lässt zu.
var pruefgrund: StringName = &"ok"
## Protokoll, in das dieses Double schreibt.
var protokoll: RefCounted = null
## Die Schnittstelle für Investitionen (Rolle `LiniennetzApi`).
var api: LinienApi = null


## Die [LiniennetzApi] des Doubles.
class LinienApi:
	extends LiniennetzApi

	var _haus: Object = null

	func _init(haus: Object) -> void:
		_haus = haus

	func abfahrt_reservieren(_linie: int, _richtung: Linie.Richtung, t_bereit: int) -> Reservierung:
		var r: Reservierung = Reservierung.new()
		r.t_abfahrt = t_bereit
		return r

	func abfahrt_erfolgt(_linie: int, _richtung: Linie.Richtung, _t_jetzt: int) -> void:
		return

	func abfahrten_neu(_linie: int, _richtung: Linie.Richtung, _n: int, _t_jetzt: int) -> Array[int]:
		return []

	func abfahrt_storniert(_linie: int, _richtung: Linie.Richtung, _n: int, _t_jetzt: int) -> Array[int]:
		return []

	func linie_anlegen_pruefen(besitzer: int, haefen: Array[int], stufe: int) -> PruefErgebnis:
		_haus.protokoll.eintragen(&"linie_anlegen_pruefen", [besitzer, haefen, stufe])
		return _haus.ergebnis_bauen()

	func linie_anlegen(quelle: int, besitzer: int, haefen: Array[int], stufe: int, t_jetzt: int) -> void:
		_haus.protokoll.eintragen(&"linie_anlegen", [quelle, besitzer, haefen, stufe, t_jetzt])

	func linie_aufloesen_pruefen(linie: int, besitzer: int) -> PruefErgebnis:
		_haus.protokoll.eintragen(&"linie_aufloesen_pruefen", [linie, besitzer])
		return _haus.ergebnis_bauen()

	func linie_aufloesen(linie: int) -> void:
		_haus.protokoll.eintragen(&"linie_aufloesen", [linie])


## [param protokoll_] ist das gemeinsame Aufrufprotokoll.
func _init(protokoll_: RefCounted, version_: int = 1) -> void:
	super._init(&"liniennetz", version_)
	protokoll = protokoll_
	api = LinienApi.new(self)


## Ergebnis nach [member pruefgrund].
func ergebnis_bauen() -> PruefErgebnis:
	var e: PruefErgebnis = PruefErgebnis.new()
	e.angenommen = pruefgrund == &"ok"
	e.grund = &"" if e.angenommen else pruefgrund
	return e


func kommandoarten() -> Array[StringName]:
	return [ART_AUFLOESEN]


func kommando_pruefen(kommando: Kommando) -> PruefErgebnis:
	protokoll.eintragen(&"linie_aufloesen_pruefen", [kommando.nutzdaten.get(NUTZ_LINIE, 0), kommando.besitzer])
	return ergebnis_bauen()


## Leere Wirkung ohne Kosten; protokolliert die unveränderten Nutzdaten.
func kommando_anwenden(kommando: Kommando) -> Wirkung:
	protokoll.eintragen(&"linie_aufloesen", [kommando.nutzdaten.get(NUTZ_LINIE, 0)])
	return Wirkung.new()


func kopieren() -> Fachsystem:
	var kopie: Object = (get_script() as GDScript).new(protokoll, _version)
	kopie.pruefgrund = pruefgrund
	kopie.zustandswert = zustandswert
	return kopie
