## Adapter von [BrennpunkteQuellen] auf das [LesesichtRegister] (Brennpunkte Story 020; ADR-0005 §3 und §8).
## Liest bei jedem Aufruf die Lesesichten des Verlaufs, dem das Register gehört (Hauptverlauf oder
## [KernFork]); nichts wird zwischengespeichert, nichts geschrieben. Fehlt eine Sicht (Modul nicht
## angemeldet oder ohne Hook), liefern alle Lesungen daraus leere Werte, nie einen Fehler.
## Engpass liefert eine Fassade ([EngpassRegisterLesesicht]); ihre Sicht je Besitzer wird ohne Namen ihrer
## Klasse gelesen (Felder `engpaesse` mit `hafen`, `schwere_pm`, `gruende`), weil `EngpassBesitzerSicht` nicht
## zur Matrix von §8 gehört.
class_name BrennpunkteQuellenRegister
extends BrennpunkteQuellen

## Zustandsschlüssel der Fachsysteme, deren Sichten dieser Adapter liest.
const SCHLUESSEL_ENGPASS: StringName = &"engpass"
const SCHLUESSEL_LINIENNETZ: StringName = &"liniennetz"
const SCHLUESSEL_SCHIFFE: StringName = &"schiffe"
const SCHLUESSEL_FRACHT: StringName = &"fracht"
## Besitzer des Spielers (Katalog und Grundsätze gelten nur für ihn).
const BESITZER_SPIELER: int = 1
## `EngpassBesitzerSicht.Grund.KAI` und `.UMSTIEG` in der Reihenfolge ihrer Aufzählung.
const GRUENDE: Array[StringName] = [&"kai", &"umstieg"]

var _register: LesesichtRegister
var _welt: WeltLeser
var _klasse_kennung: Callable


## [param register] ist das Register des Verlaufs, [param welt] liefert Häfen und Klassen,
## [param klasse_kennung] bildet den Klassennamen eines Schiffs auf die Klassenkennung der Weltdaten ab
## (`(klasse: StringName) -> int`; ohne Angabe gilt der Name als Ganzzahl).
func _init(register: LesesichtRegister, welt: WeltLeser, klasse_kennung: Callable = Callable()) -> void:
	_register = register
	_welt = welt
	_klasse_kennung = klasse_kennung if klasse_kennung.is_valid() \
			else func(klasse: StringName) -> int: return String(klasse).to_int()


func engpaesse(besitzer: int) -> Array[Dictionary]:
	var ergebnis: Array[Dictionary] = []
	var fassade: EngpassRegisterLesesicht = _register.sicht(SCHLUESSEL_ENGPASS) as EngpassRegisterLesesicht
	if fassade == null:
		return ergebnis
	var sicht: Lesesicht = fassade.besitzer_sicht(besitzer)
	for e: Object in sicht.get(&"engpaesse") as Array:
		var gruende: Array = e.get(&"gruende")
		ergebnis.append({
			&"hafen": e.get(&"hafen") as int,
			&"grund": GRUENDE[gruende[0] as int],
			&"schwere_pm": e.get(&"schwere_pm") as int,
			&"besitzer": besitzer,
		})
	return ergebnis


func linien_von(besitzer: int) -> Array[int]:
	var ergebnis: Array[int] = []
	var netz: LiniennetzLesesicht = _netz()
	if netz == null:
		return ergebnis
	for ls: LiniennetzLesesicht.LinienSicht in netz.linien():
		if ls.besitzer == besitzer and ls.lage != LiniennetzLesesicht.KEINE:
			ergebnis.append(ls.quelle)
	ergebnis.sort()
	return ergebnis


func haefen_der_linie(linie: int) -> Array[int]:
	var ls: LiniennetzLesesicht.LinienSicht = _linie(linie)
	var ergebnis: Array[int] = []
	if ls != null:
		ergebnis.assign(ls.haefen)
	return ergebnis


func lage(linie: int) -> StringName:
	var ls: LiniennetzLesesicht.LinienSicht = _linie(linie)
	if ls == null or ls.lage == LiniennetzLesesicht.KEINE:
		return &""
	return LAGEN[ls.lage] if ls.lage < LAGEN.size() else &""


## Teile der Schwere „Linie aus dem Takt“: je Richtung `teil_mittel`, `teil_frueh` und `teil_still` aus den Taktdaten
## der [LinienSicht] (Reihenfolge: Hin mittel, früh, still; Zurück mittel, früh, still). Leer für eine unbekannte Linie,
## ohne Liniennetz-Sicht und bei unbekannter Stufe (`takt_s` fehlt). Die Formeln stehen in [BrennpunkteFormeln].
func takt_teile(linie: int) -> Array[int]:
	var ergebnis: Array[int] = []
	var netz: LiniennetzLesesicht = _netz()
	var ls: LiniennetzLesesicht.LinienSicht = null if netz == null else netz.linie(linie)
	if ls == null or ls.takt_s == LiniennetzLesesicht.KEINE:
		return ergebnis
	# Wegwerfzähler: Die Divisoren sind positiv (`takt_s` > 0, Grenze > 0); der Zähler des Kerns bleibt unberührt.
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var t_jetzt: int = netz.gueltig_ab_s
	_richtung_teile(ergebnis, ls, ls.abstaende_summe_hin, ls.abstaende_anzahl_hin, ls.abstand_kleinster_hin,
			ls.letzte_abfahrt_hin, t_jetzt, fehler)
	_richtung_teile(ergebnis, ls, ls.abstaende_summe_zurueck, ls.abstaende_anzahl_zurueck, ls.abstand_kleinster_zurueck,
			ls.letzte_abfahrt_zurueck, t_jetzt, fehler)
	return ergebnis


func bezugskapazitaet(linie: int) -> int:
	return _welt.feld(WeltLeser.ART_KLASSE, _bezugsklasse(linie), &"kapazitaet")


## Alle Häfen der Weltdaten, aufsteigend: Ladung wartet an einem Hafen mit Ziel in jedem anderen Hafen, auch in
## einem, an dem selbst nichts wartet. Ohne Fracht-Sicht leer.
func ziele() -> Array[int]:
	var ergebnis: Array[int] = []
	if _fracht() == null:
		return ergebnis
	ergebnis.assign(_welt.haefen())
	return ergebnis


func wartend(hafen: int, ziel: int) -> int:
	var fracht: FrachtLesesicht = _fracht()
	if fracht == null:
		return 0
	return fracht.wartend_je_ziel(hafen).get(ziel, 0)


func erste_linie(besitzer: int, hafen: int, ziel: int) -> int:
	var fracht: FrachtLesesicht = _fracht()
	return 0 if fracht == null else fracht.erste_linie_kennung(besitzer, hafen, ziel)


func fahrt_ladung(linie: int) -> Array[int]:
	var ergebnis: Array[int] = []
	for s: SchiffeLesesicht.SchiffSicht in _fahrt(linie):
		ergebnis.append(s.ladung_teu)
	return ergebnis


func fahrt_kapazitaet(linie: int) -> Array[int]:
	var ergebnis: Array[int] = []
	var kapazitaet: int = bezugskapazitaet(linie)
	for _s: SchiffeLesesicht.SchiffSicht in _fahrt(linie):
		ergebnis.append(kapazitaet)
	return ergebnis


func kai_wartende(linie: int, hafen: int) -> int:
	return BrennpunkteSichtenLesen.kai_wartende(_schiffe(), linie, hafen)


## Namen der Lagen in der Reihenfolge von `LageUrteil.Lage` (IM_TAKT, HINKT, UNTERBESETZT, WIRD_GEMESSEN,
## OHNE_SCHIFFE).
const LAGEN: Array[StringName] = [&"im_takt", &"hinkt", &"unterbesetzt", &"wird_gemessen", &"ohne_schiffe"]


func _richtung_teile(ziel: Array[int], ls: LiniennetzLesesicht.LinienSicht, summe: int, anzahl: int,
		kleinster: int, letzte_abfahrt: int, t_jetzt: int, fehler: Fehlerzaehler) -> void:
	ziel.append(BrennpunkteFormeln.teil_mittel(summe, anzahl, ls.abstaende_fenster_n, ls.takt_s,
			ls.lage_schwelle_pm, fehler))
	# `teil_frueh` braucht nur das Minimum des Fensters; ein leeres Fenster (`KEINE`) ergibt eine leere Liste.
	var minimum: Array[int] = []
	if kleinster != LiniennetzLesesicht.KEINE:
		minimum.append(kleinster)
	ziel.append(BrennpunkteFormeln.teil_frueh(minimum, ls.takt_s, ls.lage_schwelle_pm, fehler))
	ziel.append(BrennpunkteFormeln.teil_still(t_jetzt, letzte_abfahrt, ls.takt_s, fehler))


func _netz() -> LiniennetzLesesicht:
	return _register.sicht(SCHLUESSEL_LINIENNETZ) as LiniennetzLesesicht


func _schiffe() -> SchiffeLesesicht:
	return _register.sicht(SCHLUESSEL_SCHIFFE) as SchiffeLesesicht


func _fracht() -> FrachtLesesicht:
	return _register.sicht(SCHLUESSEL_FRACHT) as FrachtLesesicht


func _linie(linie: int) -> LiniennetzLesesicht.LinienSicht:
	var netz: LiniennetzLesesicht = _netz()
	return null if netz == null else netz.linie(linie)


func _fahrt(linie: int) -> Array[SchiffeLesesicht.SchiffSicht]:
	var ergebnis: Array[SchiffeLesesicht.SchiffSicht] = []
	var schiffe: SchiffeLesesicht = _schiffe()
	if schiffe == null:
		return ergebnis
	for s: SchiffeLesesicht.SchiffSicht in schiffe.schiffe():
		if s.linie == linie and s.zustand == SchiffeLesesicht.ZUSTAND_FAEHRT and not s.ausscheidend:
			ergebnis.append(s)
	return ergebnis


# Klasse mit den meisten zugeteilten Schiffen der Linie; Gleichstand und leere Linie regelt `Bezugsklasse`.
func _bezugsklasse(linie: int) -> int:
	var zugeteilt: Dictionary[int, int] = {}
	var schiffe: SchiffeLesesicht = _schiffe()
	if schiffe != null:
		for s: SchiffeLesesicht.SchiffSicht in schiffe.schiffe():
			if s.linie == linie and not s.ausscheidend:
				var id: int = _klasse_kennung.call(s.klasse)
				zugeteilt[id] = zugeteilt.get(id, 0) + 1
	return BrennpunkteSichtenLesen.bezugsklasse(_welt, zugeteilt)
