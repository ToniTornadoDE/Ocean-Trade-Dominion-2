## Adapter von [BrennpunktKatalogSichten] auf das [LesesichtRegister] (Brennpunkte Story 020; ADR-0005 §3 und §8).
## Alles gilt für den Spieler. Liest bei jedem Aufruf aus dem Register des Verlaufs (im Fork aus dem des
## Forks), ohne Zwischenspeicher. Fehlt eine Sicht, liefern die Lesungen 0, `&""` oder leere Listen.
## Engpass liefert eine Fassade ([EngpassRegisterLesesicht]); ihre Sicht für den Spieler wird ohne Namen
## ihrer Klasse gelesen (Felder `am_kai`, `beim_laden`, `bei_stau`,
## `engpaesse` mit `hafen`, `schwere_pm`, `gruende`, `schweren`).
class_name BrennpunktKatalogSichtenRegister
extends BrennpunktKatalogSichten

const _GRUENDE: Dictionary[StringName, int] = {&"kai": 0, &"umstieg": 1}

var _register: LesesichtRegister
var _takt_stufen_s: Array[int]


## [param takt_stufen_s] ist `takt_stufen_s` der Liniennetz-Regeldaten (Index 0 der längste Takt); die
## Lesesicht von Liniennetz trägt die Stufe nur als `takt_h`, daraus folgt der Index.
func _init(register: LesesichtRegister, takt_stufen_s: Array[int]) -> void:
	_register = register
	_takt_stufen_s = takt_stufen_s.duplicate()


func takt_stufen_s() -> Array[int]:
	return _takt_stufen_s.duplicate()


func stufe(linie: int) -> int:
	var ls: LiniennetzLesesicht.LinienSicht = _linie(linie)
	if ls == null or ls.takt_h == LiniennetzLesesicht.KEINE:
		return 0
	for i: int in _takt_stufen_s.size():
		if _takt_stufen_s[i] / LiniennetzLesesicht.SEKUNDEN_JE_STUNDE == ls.takt_h \
				or (_takt_stufen_s[i] + LiniennetzLesesicht.SEKUNDEN_JE_STUNDE / 2) \
				/ LiniennetzLesesicht.SEKUNDEN_JE_STUNDE == ls.takt_h:
			return i
	return 0


func schiffe_zugeteilt(linie: int) -> int:
	var schiffe: SchiffeLesesicht = _register.sicht(&"schiffe") as SchiffeLesesicht
	return 0 if schiffe == null else schiffe.schiffe_zugeteilt(linie)


func schiffe_bedarf(linie: int) -> int:
	var ls: LiniennetzLesesicht.LinienSicht = _linie(linie)
	if ls == null or ls.schiffe_bedarf == LiniennetzLesesicht.KEINE:
		return 0
	return ls.schiffe_bedarf


func linien_am_hafen(hafen: int) -> Array[int]:
	var ergebnis: Array[int] = []
	var netz: LiniennetzLesesicht = _netz()
	if netz == null:
		return ergebnis
	for q: int in netz.linien_je_hafen(hafen):
		if netz.linie(q).besitzer == BrennpunkteQuellenRegister.BESITZER_SPIELER:
			ergebnis.append(q)
	ergebnis.sort()
	return ergebnis


func wartend_hl(hafen: int, linie: int) -> int:
	var fracht: FrachtLesesicht = _register.sicht(&"fracht") as FrachtLesesicht
	if fracht == null:
		return 0
	return fracht.linie_wartend(linie, LiniennetzApi.Richtung.HIN, hafen) \
			+ fracht.linie_wartend(linie, LiniennetzApi.Richtung.ZURUECK, hafen)


func kai_wartende(linie: int, hafen: int) -> int:
	return BrennpunkteSichtenLesen.kai_wartende(_register.sicht(&"schiffe") as SchiffeLesesicht, linie, hafen)


func grund_schwere(hafen: int, grund: StringName) -> int:
	var sicht: Lesesicht = _engpass_sicht()
	if sicht == null or not _GRUENDE.has(grund):
		return 0
	for e: Object in sicht.get(&"engpaesse") as Array:
		if e.get(&"hafen") != hafen:
			continue
		var gruende: Array = e.get(&"gruende")
		var index: int = gruende.find(_GRUENDE[grund])
		return 0 if index < 0 else (e.get(&"schweren") as Array)[index] as int
	return 0


func grundsatz(fach: StringName) -> StringName:
	var sicht: Lesesicht = _engpass_sicht()
	if sicht == null or not (fach in [&"am_kai", &"beim_laden", &"bei_stau"]):
		return &""
	return sicht.get(fach) as StringName


# Sicht von Engpass für den Spieler, über die Fassade neu gebaut; null ohne Modul oder Hook.
func _engpass_sicht() -> Lesesicht:
	var fassade: EngpassRegisterLesesicht = _register.sicht(&"engpass") as EngpassRegisterLesesicht
	return null if fassade == null else fassade.besitzer_sicht(BrennpunkteQuellenRegister.BESITZER_SPIELER)


func _netz() -> LiniennetzLesesicht:
	return _register.sicht(&"liniennetz") as LiniennetzLesesicht


func _linie(linie: int) -> LiniennetzLesesicht.LinienSicht:
	var netz: LiniennetzLesesicht = _netz()
	return null if netz == null else netz.linie(linie)
