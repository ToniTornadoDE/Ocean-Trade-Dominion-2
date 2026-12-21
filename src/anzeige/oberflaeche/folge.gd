## Folge nach dem Zeitraffer (EO Story 010; GDD Regel 18, Zustand Folge; TR-oberflaeche-006; ADR-0007 §1, ADR-0013
## Entscheidung 4 mit Nachtrag 2026-12-21).
##
## Kleine Zustandsmaschine Ruhe, Nachweis, Bogen, Liste, Ruhe. Sie entscheidet nur, welche Oberfläche als Nächstes öffnet;
## die [Oberflaeche] öffnet sie und meldet Weiter, Abkürzen und Ende. 16 meldet nur „Ende der Rückkehr“ und ruft keine
## Oberfläche der EO selbst.
##
## Liegt beim Ende der Rückkehr ein Nachweis in Bereit (fertig bei offenem Halbblatt), wartet die Folge ab dem Wechsel nach
## Gesehen die Wartezeit [method wartezeit_ms] ab: Halten plus Obergrenze des Schließens bei zwei Fenstern aus
## [NachweisSchliesszeiten] (vom Host), bei reduzierter Bewegung 0. Die Formel gehört der EO. Ein Kartentreffer kürzt ab.
## Danach öffnet der Abrechnungsbogen, wenn seit `neu_ab_s` ein Stichtag lag, sonst die Brennpunktliste bei offenen
## Brennpunkten, sonst Ruhe. Aus dem Bogen führt [method weiter] (auch Griff und Systemgeste, KZ4) zur Liste oder in Ruhe.
class_name FolgeNachZeitraffer
extends RefCounted

## Schritt der Folge.
enum Schritt { RUHE, NACHWEIS, BOGEN, LISTE }
## Zustand des Nachweises in der Lesesicht, so wie die Quelle der Oberfläche ihn meldet.
enum NachweisStand { KEINER, BEREIT, GESEHEN }

var _schliesszeiten: NachweisSchliesszeiten = null
var _schritt: Schritt = Schritt.RUHE
# Zeit des ersten Bildes, in dem der Nachweis Gesehen ist; -1 vorher.
var _gesehen_ab_ms: int = -1


## [param schliesszeiten] kommen vom Host (ADR-0013 Entscheidung 4); `null`, solange er sie nicht übergeben hat.
func _init(schliesszeiten: NachweisSchliesszeiten = null) -> void:
	_schliesszeiten = schliesszeiten


## Setzt die Schließzeiten des Nachweises (Übergabe des Hosts beim Aufbau); die Folge verändert das Objekt nie.
func schliesszeiten_setzen(schliesszeiten: NachweisSchliesszeiten) -> void:
	_schliesszeiten = schliesszeiten


## Wartezeit nach dem Wechsel nach Gesehen in ms: `halten_ms + max_zwei_fenster_ms`, bei [param reduziert] 0. Ohne
## Schließzeiten meldet sie einen Fehler und gibt 0 zurück, damit die Folge nicht hängt.
func wartezeit_ms(reduziert: bool) -> int:
	if reduziert:
		return 0
	if _schliesszeiten == null:
		push_error("Folge: NachweisSchliesszeiten fehlen; der Host übergibt sie beim Aufbau.")
		return 0
	return _schliesszeiten.halten_ms() + _schliesszeiten.max_zwei_fenster_ms()


## Der aktuelle Schritt.
func schritt() -> Schritt:
	return _schritt


## Wahr, solange die Folge läuft (nicht Ruhe).
func laeuft() -> bool:
	return _schritt != Schritt.RUHE


## „Ende der Rückkehr“ von 16: beginnt die Folge. [param nachweis] ist der Zustand des Nachweises, [param stichtag] ob seit
## `neu_ab_s` ein Stichtag lag, [param offene] die Zahl offener Brennpunkte. Gibt die zu öffnende Oberfläche zurück;
## [constant Oberflaeche.KEINE], wenn die Folge auf den Nachweis wartet oder in Ruhe endet.
func ende_der_rueckkehr(nachweis: NachweisStand, stichtag: bool, offene: int) -> StringName:
	_gesehen_ab_ms = -1
	if nachweis == NachweisStand.BEREIT or nachweis == NachweisStand.GESEHEN:
		_schritt = Schritt.NACHWEIS
		return Oberflaeche.KEINE
	return _nach_nachweis(stichtag, offene)


## Je Bild im Schritt Nachweis: [param nachweis] aus der Lesesicht, [param jetzt_ms] aus der injizierten Zeitquelle. Ist
## die Wartezeit ab Gesehen um (oder der Nachweis weg), geht die Folge weiter und gibt die Oberfläche zurück; sonst
## [constant Oberflaeche.KEINE]. In anderen Schritten ohne Wirkung.
func aktualisieren(nachweis: NachweisStand, jetzt_ms: int, reduziert: bool, stichtag: bool, offene: int) -> StringName:
	if _schritt != Schritt.NACHWEIS:
		return Oberflaeche.KEINE
	if nachweis == NachweisStand.BEREIT:
		return Oberflaeche.KEINE
	if nachweis == NachweisStand.GESEHEN:
		if _gesehen_ab_ms < 0:
			_gesehen_ab_ms = jetzt_ms
		if jetzt_ms - _gesehen_ab_ms < wartezeit_ms(reduziert):
			return Oberflaeche.KEINE
	return _nach_nachweis(stichtag, offene)


## Tipp auf die Karte im Schritt Nachweis: Die Karte zeigt das Schlussbild, die Folge geht sofort weiter. Sonst ohne
## Wirkung ([constant Oberflaeche.KEINE]).
func abkuerzen(stichtag: bool, offene: int) -> StringName:
	if _schritt != Schritt.NACHWEIS:
		return Oberflaeche.KEINE
	return _nach_nachweis(stichtag, offene)


## „Weiter“ im Abrechnungsbogen der Folge, auch Griff und Systemgeste (Regel 18, KZ4): die Brennpunktliste bei
## [param offene] > 0, sonst Ruhe. Außerhalb des Bogens ohne Wirkung.
func weiter(offene: int) -> StringName:
	if _schritt != Schritt.BOGEN:
		return Oberflaeche.KEINE
	var art: StringName = Bestaetigungsstreifen.nach_bogen(offene)
	_schritt = Schritt.LISTE if art == Oberflaeche.BRENNPUNKTLISTE else Schritt.RUHE
	return art


## Beendet die Folge (Schließen eines Schritts, neuer Besuch, Beginn des Laufs).
func beenden() -> void:
	_schritt = Schritt.RUHE
	_gesehen_ab_ms = -1


func _nach_nachweis(stichtag: bool, offene: int) -> StringName:
	_gesehen_ab_ms = -1
	if stichtag:
		_schritt = Schritt.BOGEN
		return Oberflaeche.ABRECHNUNGSBOGEN
	if offene > 0:
		_schritt = Schritt.LISTE
		return Oberflaeche.BRENNPUNKTLISTE
	_schritt = Schritt.RUHE
	return Oberflaeche.KEINE
