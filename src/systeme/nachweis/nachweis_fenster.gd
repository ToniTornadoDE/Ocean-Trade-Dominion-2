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
## Wahr, wenn das Fenster endgültig ohne Hauptwert bleibt (Regeldaten gewechselt, Story 028); gesetzt über
## [method Nachweis.haupt_entfaellt]. Nur dann darf die Freigabe ohne gesicherten Hauptwert kommen. Die Verdrängung setzt es nicht:
## Das verdrängte Fenster ist durch den nächsten Eingriff schon geschlossen und gesichert (Story 026).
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
## Wahr, sobald `kontrolle_gestartet` für das Fenster eintraf (ADR-0015 Lücke 2, Story 022); es wird mit den Fensterdaten gesichert.
var gestartet: bool = false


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


## Bits der Wahrheitswerte im Kopf des Fensters in [method zu_wertbaum].
const BIT_HAUPT_ENTFALLEN: int = 1
const BIT_FREIGEGEBEN: int = 2
const BIT_FERTIG: int = 4
const BIT_GESTARTET: int = 8
## Zahl der Felder eines Messwerte-Textes und Bits seiner Wahrheitswerte.
const MESS_FELDER: int = 7
const MESS_GUELTIG: int = 1
const MESS_TEU_GUELTIG: int = 2
const MESS_ZUR_SEKUNDE: int = 4


## Das Fenster als Wertbaum für die Fensterdaten (Story 022): `[kopf, zwischen, haupt, kontrollwerte, rest, zusammen]`, nur Texte
## und Listen von Texten. Der Kopf trägt `t_z,log_index,max_s,ende_s,bits,zustand;auftraege;gruende`; die Zustandsfolge ist aus dem
## Zustand ableitbar (jeder Übergang durchläuft alle Zwischenzustände). Fehlende Werte sind leere Texte. Keine Wahrheitswerte und
## keine Fließkommazahlen, weil der Wertbaum des Spielstands sie nicht kennt.
func zu_wertbaum() -> Array:
	var bits: int = 0
	bits |= BIT_HAUPT_ENTFALLEN if haupt_entfallen else 0
	bits |= BIT_FREIGEGEBEN if freigegeben else 0
	bits |= BIT_FERTIG if fertig else 0
	bits |= BIT_GESTARTET if gestartet else 0
	var ids: PackedStringArray = []
	for id: int in auftraege:
		ids.append(str(id))
	var gruende: PackedStringArray = []
	for id: int in kontrollgruende:
		gruende.append("%d:%s" % [id, String(kontrollgruende[id])])
	var kopf: String = "%d,%d,%d,%d,%d,%d;%s;%s" % [t_z, log_index, max_s, ende_s, bits, zustand, ",".join(ids), ",".join(gruende)]
	var werte: Array = []
	# `wert_ablegen` legt nie null ab (der Nachweis liest immer Messwerte), darum kennt das Format kein null je Kontrollwert.
	for id: int in kontrollwerte:
		werte.append("%d,%s" % [id, messwerte_text(kontrollwerte[id])])
	return [kopf, messwerte_text(zwischen), messwerte_text(haupt), werte,
			rest.zu_text() if rest != null else "", zusammen.zu_text() if zusammen != null else ""]


## Liest einen Wertbaum aus [method zu_wertbaum]; null bei jeder Abweichung in Form oder Zahlen.
static func aus_wertbaum(roh: Variant, version: int = 2) -> NachweisFenster:
	if not roh is Array or (roh as Array).size() != 6:
		return null
	var liste: Array = roh as Array
	for index: int in [0, 1, 2, 4, 5]:
		if not liste[index] is String:
			return null
	if not liste[3] is Array:
		return null
	var teile: PackedStringArray = (liste[0] as String).split(";")
	if teile.size() != 3:
		return null
	var kopf: PackedStringArray = teile[0].split(",")
	for feld: String in kopf:
		if not feld.is_valid_int():
			return null
	if kopf.size() != 6 or kopf[5].to_int() < 0 or kopf[5].to_int() > NachweisZustand.LETZTER:
		return null
	var zwischen_neu: Messwerte = null
	if not (liste[1] as String).is_empty():
		zwischen_neu = messwerte_aus_text(liste[1] as String)
		if zwischen_neu == null:
			return null
	var f: NachweisFenster = NachweisFenster.new(kopf[0].to_int(), kopf[1].to_int(), kopf[2].to_int(), zwischen_neu)
	f.ende_s = kopf[3].to_int()
	var bits: int = kopf[4].to_int()
	f.haupt_entfallen = bits & BIT_HAUPT_ENTFALLEN != 0
	f.freigegeben = bits & BIT_FREIGEGEBEN != 0
	f.fertig = bits & BIT_FERTIG != 0
	f.gestartet = bits & BIT_GESTARTET != 0
	f.zustand = kopf[5].to_int()
	f.zustandsfolge = []
	for z: int in range(0, f.zustand + 1):
		f.zustandsfolge.append(z)
	if not (liste[2] as String).is_empty():
		f.haupt = messwerte_aus_text(liste[2] as String)
		if f.haupt == null:
			return null
	if not teile[1].is_empty():
		for feld: String in teile[1].split(","):
			if not feld.is_valid_int():
				return null
			f.auftraege.append(feld.to_int())
	if not teile[2].is_empty():
		for paar: String in teile[2].split(","):
			var halb: PackedStringArray = paar.split(":")
			if halb.size() != 2 or not halb[0].is_valid_int():
				return null
			f.kontrollgruende[halb[0].to_int()] = StringName(halb[1])
	for eintrag: Variant in liste[3] as Array:
		if not eintrag is String:
			return null
		var stuecke: PackedStringArray = (eintrag as String).split(",", true, 1)
		if stuecke.size() != 2 or not stuecke[0].is_valid_int():
			return null
		var wert: Messwerte = messwerte_aus_text(stuecke[1])
		if wert == null:
			return null
		f.kontrollwerte[stuecke[0].to_int()] = wert
	if not (liste[4] as String).is_empty():
		f.rest = NachweisEintrag.aus_text(liste[4] as String, version)
		if f.rest == null:
			return null
	if not (liste[5] as String).is_empty():
		f.zusammen = NachweisEintrag.aus_text(liste[5] as String, version)
		if f.zusammen == null:
			return null
	return f


## Messwerte als Text `t_s,erloes,teu,betrieb,wartezeit,wartend,bits`; leer bei null.
static func messwerte_text(m: Messwerte) -> String:
	if m == null:
		return ""
	var bits: int = 0
	bits |= MESS_GUELTIG if m.gueltig else 0
	bits |= MESS_TEU_GUELTIG if m.teu_gueltig else 0
	bits |= MESS_ZUR_SEKUNDE if m.wartezeit_zur_sekunde else 0
	return "%d,%d,%d,%d,%d,%d,%d" % [m.t_s, m.erloes, m.teu_abgeliefert, m.betriebskosten, m.wartezeit_kai_s, m.fracht_wartend_teu, bits]


## Liest einen Text aus [method messwerte_text]; null bei falscher Form.
static func messwerte_aus_text(text: String) -> Messwerte:
	var teile: PackedStringArray = text.split(",")
	if teile.size() != MESS_FELDER:
		return null
	for feld: String in teile:
		if not feld.is_valid_int():
			return null
	var m: Messwerte = Messwerte.new()
	m.t_s = teile[0].to_int()
	m.erloes = teile[1].to_int()
	m.teu_abgeliefert = teile[2].to_int()
	m.betriebskosten = teile[3].to_int()
	m.wartezeit_kai_s = teile[4].to_int()
	m.fracht_wartend_teu = teile[5].to_int()
	var bits: int = teile[6].to_int()
	m.gueltig = bits & MESS_GUELTIG != 0
	m.teu_gueltig = bits & MESS_TEU_GUELTIG != 0
	m.wartezeit_zur_sekunde = bits & MESS_ZUR_SEKUNDE != 0
	return m
