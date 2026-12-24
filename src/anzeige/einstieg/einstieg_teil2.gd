## Ablauf von Teil 2 der Führung (einstieg/018 und 019; GDD Einstieg Regeln 10 und 11, AC-11, AC-17, AC-18): T2-1 zeigt den
## Brennpunkt auf der Karte, T2-2 die Prognose-Zeile im Brennpunkt-Sheet. Wann der Teil beginnt, entscheidet
## [Teil2Bedingung]. Der Ablauf wählt nie eine Maßnahme und bestätigt nie.
class_name EinstiegTeil2
extends RefCounted

## Brennpunkt auf der Karte (T2-1).
const ART_MARKE: StringName = &"t2_marke"
## Prognose-Zeile im Brennpunkt-Sheet (T2-2).
const ART_PROGNOSE: StringName = &"t2_prognose"
const _ANZAHL: int = 2

## Ein Schritt steht; die Textkarte zeigt ihn.
signal schritt_gezeigt(schritt: EinstiegTeil1.Schritt)
## Der Teil ist zu Ende, die Textkarte geht weg.
signal beendet

var _einstieg: Einstieg
var _anschluss: Teil2Anschluss
var _werte: TextkarteWerte
var _schritt: EinstiegTeil1.Schritt = null


## [param einstieg] erhält das Ende des Teils, [param anschluss] die Rufe an Karte und Oberfläche.
func _init(einstieg: Einstieg, anschluss: Teil2Anschluss, werte: TextkarteWerte) -> void:
	_einstieg = einstieg
	_anschluss = anschluss
	_werte = werte


## Beginnt bei T2-1 mit dem Brennpunkt an [param index] der Liste. Läuft der Teil schon, ohne Wirkung.
func beginnen(index: int) -> void:
	if laeuft():
		return
	var ort: Teil2Anschluss.Ort = _anschluss.waehlen(index)
	if ort == null or not _einstieg.teil2_beginnen():
		return
	_anschluss.welt_zeigen()
	_anschluss.marke_zeigen()
	_zeigen(ART_MARKE, StringName("t2_" + ort.art), {"hafen": ort.hafen, "linie": ort.linie}, 1)


## „Ansehen“ öffnet das Sheet, „Verstanden“ beendet den Teil.
func weiter() -> void:
	if not laeuft():
		return
	if _schritt.art == ART_PROGNOSE:
		_beenden()
		return
	_anschluss.sheet_oeffnen()
	_zeigen(ART_PROGNOSE, ART_PROGNOSE, {}, 2)


## „Überspringen“ in T2-1 beendet den Teil wie „Verstanden“ (Regel 11).
func ueberspringen() -> void:
	if laeuft() and _schritt.art == ART_MARKE:
		_beenden()


## Prüft, ob der Brennpunkt aus T2-1 noch in der Liste steht (GDD Edge Case, AC-18). Ist er weg, endet der Schritt ohne
## `teil2_fertig`, und die Bedingung aus Regel 9 wird neu geprüft. In T2-2 bleibt der Schritt stehen.
func liste_pruefen() -> void:
	if laeuft() and _schritt.art == ART_MARKE and not _anschluss.steht_noch():
		abbrechen()


## Eine Unterbrechung beendet den Schritt; `teil2_fertig` bleibt, und der Teil beginnt später wieder bei T2-1.
func abbrechen() -> void:
	if laeuft():
		_schliessen()
		_einstieg.teil2_abbrechen()


## `true`, solange ein Schritt steht.
func laeuft() -> bool:
	return _schritt != null


## Der stehende Schritt oder `null`.
func schritt() -> EinstiegTeil1.Schritt:
	return _schritt


func _beenden() -> void:
	_schliessen()
	_einstieg.teil2_beenden()


func _schliessen() -> void:
	_schritt = null
	_anschluss.beenden()
	beendet.emit()


func _zeigen(art: StringName, text_art: StringName, werte: Dictionary, n: int) -> void:
	var s: EinstiegTeil1.Schritt = EinstiegTeil1.Schritt.new()
	s.art = art
	s.titel = _werte.titel(text_art)
	s.text = _werte.text(text_art, werte)
	s.zaehler = _werte.zaehler.format({"n": n, "anzahl": _ANZAHL})
	s.links = _werte.ueberspringen if art == ART_MARKE else ""
	s.rechts = _werte.ansehen if art == ART_MARKE else _werte.verstanden
	_schritt = s
	schritt_gezeigt.emit(s)
