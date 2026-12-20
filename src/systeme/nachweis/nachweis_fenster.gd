## Lebenslauf eines Fensters im Nachweis (Story nachweis/008, ADR-0006 §3, GDD Regel 1 mit Kern Regel 17): hält die
## Messwerte am Zwischenstand, das festgeschriebene `fenster_max_s`, das Ende und den gesicherten Hauptwert. Reiner Wertträger
## mit der Regel „ein gesicherter Hauptwert wird nie überschrieben“. Er hält nur [Messwerte] (Zahlen), nie eine Lesesicht.
class_name NachweisFenster
extends RefCounted

## Rückgabe von [method grenze_s], wenn das Fenster kein Ende kennt.
const KEINE_GRENZE: int = -1

## Spielzeit des Zwischenstands.
var t_z: int = 0
## Log-Index des ersten Eingriffs, dessen Annahme das Fenster öffnet (Index des Zwischenstands).
var log_index: int = -1
## Beim Anlegen des Zwischenstands festgeschriebenes `fenster_max_s`; -1 ohne bekannte Quelle.
var max_s: int = -1
## Messwerte am Zwischenstand (gelten für alle Verläufe des Fensters).
var zwischen: Messwerte = null
## Gesicherter Hauptwert am Fensterende; null, solange er nicht gesichert ist.
var haupt: Messwerte = null
## Festes Ende (Zielzeit, Form (b) oder gesichert); -1, solange keines feststeht.
var ende_s: int = -1
## Eingriffs-IDs der Kontrollaufträge des Fensters (0 = Verlauf ohne alle), in Annahmereihenfolge (Story 009).
var auftraege: Array[int] = []
## Werte am Halt je Eingriffs-ID des Auftrags; der erste Wert bleibt.
var kontrollwerte: Dictionary[int, Messwerte] = {}
## Endgültiger Grund „nicht ermittelt“ je Eingriffs-ID des Auftrags; der erste Grund bleibt.
var kontrollgruende: Dictionary[int, StringName] = {}
## Wahr, wenn das Fenster endgültig ohne Hauptwert bleibt (verdrängt, Zwischenstand fehlt, Regeldaten gewechselt); gesetzt über
## [method Nachweis.haupt_entfaellt]. Nur dann darf die Freigabe ohne gesicherten Hauptwert kommen.
var haupt_entfallen: bool = false
## Wahr, sobald alle Aufträge fertig oder endgültig „nicht ermittelt“ sind und die Ergebnisse sichtbar sind.
var freigegeben: bool = false
## Wahr, sobald die Ergebnisse gerechnet und festgeschrieben sind (Story 015); ein zweites Fertigstellen ändert nichts.
var fertig: bool = false
## Rest-Zeile „Zusammenspiel/Markt“ (nur bei k ≥ 2, sonst null); `grund` ≠ leer heißt „nicht ermittelt“.
var rest: NachweisEintrag = null
## Zeile „zusammen“ (`wert_haupt − wert_ohne_alle`, nur bei k ≥ 2, sonst null).
var zusammen: NachweisEintrag = null
## Zustand aller Einträge des Fensters (Story 018, [enum NachweisZustand.Wert]). Invariante: Alle Einträge eines Fensters teilen
## ihn, weil jeder Übergang das ganze Fenster trifft (ADR-0015 Lücke 2a: `kontrolle_gestartet` meldet je Fenster). Doku-Abweichung zu
## TR-nachweis-006 („Zustandsautomat je Eintrag“): Der Automat läuft je Fenster, der Eintrag liest ihn nur. Er läuft nur vorwärts.
var zustand: int = NachweisZustand.Wert.OFFEN
## Alle Zustände, die das Fenster durchlaufen hat, in Reihenfolge (beginnt mit Offen); belegt, dass keiner ausgelassen wurde.
var zustandsfolge: Array[int] = [NachweisZustand.Wert.OFFEN]


## Legt das Fenster an; [param p_zwischen] sind die am Zwischenstand gelesenen Werte.
func _init(p_t_z: int, p_log_index: int, p_max_s: int, p_zwischen: Messwerte) -> void:
	t_z = p_t_z
	log_index = p_log_index
	max_s = p_max_s
	zwischen = p_zwischen


## Rückt den Zustand bis [param ziel] vor, Schritt für Schritt: Jeder Zwischenzustand wird durchlaufen und steht in
## [member zustandsfolge]. Ein Ziel auf oder vor dem aktuellen Zustand ändert nichts (kein Rücksprung). Liefert wahr bei Wirkung.
func zustand_anheben(ziel: int) -> bool:
	var bis: int = NachweisZustand.vorruecken_bis(zustand, ziel)
	if bis == zustand:
		return false
	while zustand < bis:
		zustand = NachweisZustand.naechster(zustand)
		zustandsfolge.append(zustand)
	return true


## Wahr, wenn ein festes Ende feststeht (aus Zielzeit oder Form (b)); `t_z + max_s` gilt nicht als fest.
func ende_fest() -> bool:
	return ende_s >= 0


## Wahr, wenn der Hauptwert gesichert ist.
func ist_gesichert() -> bool:
	return haupt != null


## Spielzeit, an der das Fenster endet: das feste Ende, sonst `t_z + max_s`; [constant KEINE_GRENZE] ohne beides.
func grenze_s() -> int:
	if ende_fest():
		return ende_s
	if max_s >= 0:
		return t_z + max_s
	return KEINE_GRENZE


## Setzt das feste Ende, wenn noch keines feststeht und das Fenster nicht gesichert ist. Liefert wahr bei Wirkung.
func ende_setzen(t_ende: int) -> bool:
	if ende_fest() or ist_gesichert():
		return false
	ende_s = t_ende
	return true


## Sichert den Hauptwert genau einmal; liefert wahr bei Wirkung, falsch, wenn er schon gesichert war. Das Ende wird immer
## die Messsekunde: Hauptwert-Sekunde und Fensterende fallen nie auseinander (auch nicht bei Form (b) vor einer Zielzeit).
func sichern(werte: Messwerte) -> bool:
	if ist_gesichert():
		return false
	haupt = werte
	ende_s = werte.t_s
	return true


## Nimmt einen Kontrollauftrag ([param ohne_eingriff]: Eingriffs-ID, 0 für den Verlauf ohne alle) in die Liste auf; eine
## bekannte ID oder ein schon freigegebenes Fenster ändert nichts. Liefert wahr bei Wirkung.
func auftrag_aufnehmen(ohne_eingriff: int) -> bool:
	if freigegeben or auftraege.has(ohne_eingriff):
		return false
	auftraege.append(ohne_eingriff)
	return true


## Wahr, wenn der Auftrag zum Fenster gehört und noch weder Wert noch Grund hat.
func auftrag_offen(ohne_eingriff: int) -> bool:
	return auftraege.has(ohne_eingriff) and not kontrollwerte.has(ohne_eingriff) and not kontrollgruende.has(ohne_eingriff)


## Legt den Wert am Halt ab, genau einmal je Auftrag. Wahr bei Wirkung; falsch bei unbekanntem, schon fertigem oder
## endgültig „nicht ermittelt“ lautendem Auftrag.
func wert_ablegen(ohne_eingriff: int, werte: Messwerte) -> bool:
	if not auftrag_offen(ohne_eingriff):
		return false
	kontrollwerte[ohne_eingriff] = werte
	return true


## Legt den endgültigen Grund ab, genau einmal je Auftrag. Wahr bei Wirkung; die Prüfung des Grundes liegt beim Aufrufer.
func grund_ablegen(ohne_eingriff: int, grund: StringName) -> bool:
	if not auftrag_offen(ohne_eingriff):
		return false
	kontrollgruende[ohne_eingriff] = grund
	return true


## Wahr, wenn das Fenster mindestens einen Auftrag hat und jeder einen Wert oder einen Grund trägt.
func alle_auftraege_erledigt() -> bool:
	if auftraege.is_empty():
		return false
	for id: int in auftraege:
		if auftrag_offen(id):
			return false
	return true


## Wahr, wenn das Fenster am Ende ist: Hauptwert gesichert oder endgültig ohne Hauptwert.
func ende_erreicht() -> bool:
	return ist_gesichert() or haupt_entfallen


## Formel `wert_gueltig` (GDD nachweis.md, Regel 12, Story 014): falsch, wenn eine Messung des Fensters ungültig ist, also der
## Zwischenstand (`t_z`), der gesicherte Hauptwert oder der Wert am Halt irgendeines Verlaufs (`t_ende`). Jede Messung trägt
## ihre Gültigkeit ([member Messwerte.gueltig]: gesättigter Summand von `erloes` oder `betrieb`); die Gültigkeit von `teu` zählt
## nicht ([member Messwerte.teu_gueltig]). Fehlende Messungen (kein Hauptwert, kein Wert am Halt) zählen nicht; der Nachweis
## schätzt nie.
func wert_gueltig() -> bool:
	if zwischen != null and not zwischen.gueltig:
		return false
	if haupt != null and not haupt.gueltig:
		return false
	for wert: Messwerte in kontrollwerte.values():
		if wert != null and not wert.gueltig:
			return false
	return true
