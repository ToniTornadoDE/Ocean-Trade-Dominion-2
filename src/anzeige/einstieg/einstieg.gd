## Ablaufsteuerung des Einstiegs beim Start (einstieg/004; GDD Einstieg Regel 1 und 2, States „Laden“).
##
## Wartet auf das Ende des [Ladebildschirm] und wechselt genau einmal auf den Bildschirm, den [Verteilung]
## für das Ladeergebnis wählt. Ohne Knoten, damit die Logik headless testbar ist; wer die Bildschirme baut,
## hängt sich an [signal bildschirm_gewaehlt]. Tab oder App setzt der Host über [member ist_app] (aus der Lesesicht
## des Spielstands); der Einstieg ruft die Browser-Brücke nie selbst (ADR-0007 §1). Er gibt keine Kommandos.
class_name Einstieg
extends RefCounted

## Zustand "Ohne Speicher" nach L10 (GDD States and Transitions).
const ZUSTAND_OHNE_SPEICHER: StringName = &"ohne_speicher"
## Zustand vor dem Ladeergebnis.
const ZUSTAND_LADEN: StringName = &"laden"

## Der Einstieg hat den Bildschirm gewählt; je Start genau einmal.
signal bildschirm_gewaehlt(wahl: Verteilung.Wahl)
## Der angezeigte Bildschirm hat gewechselt (L10: Sheet, Gründungsblatt, Karte); Wert aus [enum Verteilung.Bildschirm].
signal bildschirm_gewechselt(bildschirm: Verteilung.Bildschirm)
## Der Zustand des Einstiegs hat gewechselt.
signal zustand_gewechselt(zustand: StringName)

## `true` in der installierten App, `false` im Tab. Vor dem Ladeergebnis zu setzen.
var ist_app: bool = false
## Bei einem Programmfehler (Code außerhalb von L1 bis L10, L2 im Tab, L3 in der App) bricht der Testbau mit einer Assertion ab (AC-3). Tests des
## Fehlerwegs schalten das aus, um den Zustand prüfen zu können.
var assert_bei_fehler: bool = true

var _wahl: Verteilung.Wahl = null
var _programmfehler: bool = false
var _bildschirm: Verteilung.Bildschirm = Verteilung.Bildschirm.KEINER
var _zustand: StringName = ZUSTAND_LADEN
var _sheet_offen: bool = false
var _hinweisband: String = ""
var _texte: EinstiegTexte = null


## [param texte] sind die festen Texte; ohne Angabe liest der Einstieg `einstieg_texte.json`. Fehlen sie, meldet
## [method kern_ist_live] einen Fehler und das Hinweisband bleibt leer.
func _init(texte: EinstiegTexte = null) -> void:
	_texte = texte if texte != null else EinstiegTexte.laden()
	if _texte == null:
		push_error("Einstieg: einstieg_texte.json fehlt oder ist ungültig.")


## Hängt den Einstieg an [param beendet] (`Ladebildschirm.beendet`, Parameter der Code `StringName`); danach verteilt er.
func ladebildschirm_verdrahten(beendet: Signal) -> void:
	beendet.connect(auf_ladeergebnis)


## Verteilt auf den Bildschirm für [param code]. Nach dem ersten Aufruf ohne Wirkung (genau ein Wechsel je Start).
## Ein Code außerhalb von L1 bis L10 oder L2 im Tab und L3 in der App ist ein Programmfehler: kein Bildschirm, [method ist_programmfehler] wird wahr.
func auf_ladeergebnis(code: StringName) -> void:
	if _wahl != null or _programmfehler:
		return
	var w: Verteilung.Wahl = Verteilung.waehlen(code, ist_app)
	if w == null:
		_programmfehler = true
		push_error("Einstieg: Ladeergebnis %s passt nicht zu L1 bis L10 in %s." % [String(code), "der App" if ist_app else "dem Tab"])
		assert(not assert_bei_fehler, "Einstieg: Ladeergebnis passt nicht zu L1 bis L10 und dem Modus")
		return
	_wahl = w
	_bildschirm = w.bildschirm
	_zustand = w.zustand
	_sheet_offen = w.bildschirm == Verteilung.Bildschirm.SHEET_SPEICHERN_NICHT_MOEGLICH
	bildschirm_gewaehlt.emit(w)


## `true`, sobald der Einstieg einen Bildschirm gewählt hat.
func ist_verteilt() -> bool:
	return _wahl != null


## `true`, wenn das Ladeergebnis keinen bekannten Code trug.
func ist_programmfehler() -> bool:
	return _programmfehler


## Die gewählte Zeile; `null` vor dem Ergebnis und nach einem Programmfehler.
func wahl() -> Verteilung.Wahl:
	return _wahl


## Der Bildschirm, der gerade steht; `KEINER` vor dem Ladeergebnis.
func bildschirm() -> Verteilung.Bildschirm:
	return _bildschirm


## Zustand des Einstiegs: `&"laden"`, danach der Zustand der gewählten Zeile, nach L10 und Live `&"ohne_speicher"`.
func zustand() -> StringName:
	return _zustand


## Text des Hinweisbands über der Karte; leer, wenn keins steht.
func hinweisband() -> String:
	return _hinweisband


## Schließt das Sheet "Speichern nicht möglich" (L10) und zeigt das Gründungsblatt. Liefert `false`, wenn kein Sheet offen ist.
## Nach [method kern_ist_live] ist das Sheet nie offen ([method kern_ist_live] verlangt es geschlossen); der Aufruf ändert dann nichts.
func sheet_schliessen() -> bool:
	if not _sheet_offen or _wahl == null:
		return false
	_sheet_offen = false
	_bildschirm = _wahl.folge_bildschirm
	bildschirm_gewechselt.emit(_bildschirm)
	return true


## Meldet, dass der Kern nach der Gründung in Live ist (der Host meldet es der Darstellung; der Einstieg fragt den Kern nie).
## Nach L10 und geschlossenem Sheet geht der Einstieg in "Ohne Speicher": Karte mit Hinweisband, bis zum Neuladen.
## Liefert `true`, wenn der Zustand wechselte.
func kern_ist_live() -> bool:
	if _wahl == null or _wahl.folge_zustand != ZUSTAND_OHNE_SPEICHER or _sheet_offen or _zustand == ZUSTAND_OHNE_SPEICHER:
		return false
	_zustand = ZUSTAND_OHNE_SPEICHER
	_bildschirm = Verteilung.Bildschirm.KARTE
	_hinweisband = _texte.hinweisband_ohne_speicher if _texte != null else ""
	zustand_gewechselt.emit(_zustand)
	bildschirm_gewechselt.emit(_bildschirm)
	return true


## `true`, wenn ein Bedienelement das Gründungsblatt öffnen darf: nie ohne Ladeergebnis, nie bei offenem Sheet
## (L10: erst [method sheet_schliessen]) und nie ohne Speicher (bis zum Neuladen).
func darf_gruendungsblatt_oeffnen() -> bool:
	return _wahl != null and not _sheet_offen and _zustand != ZUSTAND_OHNE_SPEICHER


## Öffnet das Gründungsblatt, wenn [method darf_gruendungsblatt_oeffnen]. Liefert `false` und ändert nichts, wenn nicht.
func gruendungsblatt_oeffnen() -> bool:
	if not darf_gruendungsblatt_oeffnen():
		return false
	_sheet_offen = false
	_bildschirm = Verteilung.Bildschirm.GRUENDUNGSBLATT
	bildschirm_gewechselt.emit(_bildschirm)
	return true
