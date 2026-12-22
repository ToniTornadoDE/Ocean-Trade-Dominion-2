## Eintrag des Nachweises zu einem angenommenen Eingriff (Nachweis Story 006, GDD nachweis.md Regel 6, ADR-0006 §3).
## Reiner Wertträger ohne Logik (Story 012: er trägt auch die festgeschriebenen Werte nach dem Fertigstellen); der [Nachweis] legt ihn bei [method NachweisPort.kommando_angenommen] an. Er trägt keine
## Kopie der Prognose (die hält die Prognose je Eingriffs-ID). Story 007 ergänzt den alten Wert und `erl_ti`; der Eintrag
## gehört nicht zur Prüfsumme. Nur Ganzzahlen und Namen, damit er später als Wertbaum abgelegt werden kann.
class_name NachweisEintrag
extends RefCounted

## Grund „Grenze erreicht“: Der Eingriff hat in seinem Kontingent (Maßnahmen oder Investitionen) keinen Platz.
const GRUND_GRENZE_ERREICHT: StringName = &"grenze_erreicht"
## Grund „Zwischenstand fehlt“ (Story 009): Der Zwischenstand fehlt oder wurde verdrängt; kommt vom Kern.
const GRUND_ZWISCHENSTAND_FEHLT: StringName = &"zwischenstand_fehlt"
## Grund „Versuche erschöpft“ (Story 009): `kontroll_versuche_max` Versuche brachen ab; kommt vom Kern.
const GRUND_VERSUCHE_ERSCHOEPFT: StringName = &"versuche_erschoepft"
## Grund „Regeldaten geändert“ (Story 009): Die Regeldaten wechselten vor dem Halt; kommt vom Kern.
const GRUND_REGELDATEN_GEAENDERT: StringName = &"regeldaten_geaendert"
## Grund „Wert ungültig“: Die Messung ist ungültig (Story 014 setzt ihn; er entsteht im Nachweis, nie im Kern).
const GRUND_WERT_UNGUELTIG: StringName = &"wert_ungueltig"
## Die fünf Gründe für „nicht ermittelt“ (GDD Regel 12).
const GRUENDE: Array[StringName] = [
	GRUND_GRENZE_ERREICHT, GRUND_ZWISCHENSTAND_FEHLT, GRUND_VERSUCHE_ERSCHOEPFT, GRUND_REGELDATEN_GEAENDERT, GRUND_WERT_UNGUELTIG,
]
## Die drei Gründe, die der Kern über `kontrolle_nicht_ermittelt` melden darf.
const GRUENDE_KERN: Array[StringName] = [GRUND_ZWISCHENSTAND_FEHLT, GRUND_VERSUCHE_ERSCHOEPFT, GRUND_REGELDATEN_GEAENDERT]
## Kein Grund: Der Eingriff hat einen Platz und damit einen Kontrollverlauf.
const GRUND_KEIN: StringName = &""

## Eingriffs-ID des Kerns (≠ 0).
var eingriff_id: int = 0
## Kommandoart als Name.
var kommando_art: StringName = &""
## Ziel je Art: Linie (`takt_setzen`, `schiffszahl_setzen`, `linie_kaufen`, `linie_aufloesen`), Fach-Code
## (`grundsatz_setzen`) oder Hafen (`kai_kaufen`).
var ziel: int = 0
## Wert des Ziels vor der Wirkung aus [member Wirkung.alter_wert] (Story 007, ADR-0015 Lücke 1a); 0 ohne Wirkung.
var alter_wert: int = 0
## Neuer Wert aus dem Kommando: Takt in Sekunden, Schiffszahl, Wahl-Code des Grundsatzes oder Kaizahl; 0 bei
## `linie_kaufen` und `linie_aufloesen`.
var neuer_wert: int = 0
## Gezahlter Betrag aus [member Wirkung.betrag] bei der Annahme (nie aus dem Hauptbuch); 0 ohne Kauf.
var betrag: int = 0
## Spielzeit der Annahme in Sekunden.
var t_i: int = 0
## Log-Index des Kommandos.
var log_index: int = 0
## Spielzeit des Zwischenstands des Fensters, zu dem der Eingriff gehört; -1, wenn der Nachweis keinen kennt.
var t_z: int = -1
## Wahr, wenn der Eingriff einen Platz im Kontingent seiner Art hat (also einen Kontrollverlauf).
var platz: bool = true
## [constant GRUND_KEIN] oder einer der Gründe in [constant GRUENDE]; bei Gründen des Kerns erst mit der Freigabe des Fensters.
var grund: StringName = GRUND_KEIN
## Kumulierte Erlöse des Spielers in der Sekunde [member t_i] (`erl_ti`, GDD Regel 6), gelesen aus dem Register des
## Hauptverlaufs nach der Wirkung (Story 007; kein Eingriff bucht in seiner eigenen Wirkung Erlös). Rohzahl Geld.
var erl_ti: int = 0
## Wahr, wenn [member erl_ti] belastbar gelesen wurde. Falsch ohne Register oder bei ungültiger Messung (gesättigter Summand,
## fehlende Sicht); [member erl_ti] ist dann 0 und wird nie geschätzt.
var erl_ti_gueltig: bool = false

## Wahr, sobald der Eintrag fertiggestellt ist (Story 012): die folgenden Festwerte gelten und ändern sich nicht mehr.
var fertig: bool = false
## Wahr, wenn eine Prognose für den benötigten Messpunkt vorlag (sonst „ohne Prognose“).
var hat_prognose: bool = false
## Stufen-Index der Prognose `sp` am gewählten Messpunkt (−3 bis +3); 0 ohne Prognose. Feldname ohne „stufe“ wegen des
## Architektur-Scans (Story nachweis/004 AC-3).
var sp: int = 0
## Stufen-Index des Ergebnisses `se` (`stufe_idx`, −3 bis +3), mit den Schwellen beim Fertigstellen gerechnet.
var se: int = 0
## `ergebnis` des Eingriffs (Rohzahl), beim Fertigstellen festgeschrieben.
var ergebnis: int = 0
## `basis` des Eingriffs (> 0), beim Fertigstellen festgeschrieben.
var basis: int = 1
## Vergleichscode (`NachweisVergleich`: −1 schwächer, 0 wie, +1 stärker, 2 anders, 9 ohne Prognose).
var vergleich: int = 9
## `abstand = se − sp`; nur gültig, wenn [member hat_prognose] wahr ist.
var abstand: int = 0
## Wahr, wenn der Eintrag für die Trefferquote zählt (nur mit Prognose).
var fuer_trefferquote: bool = false
## Dominanter Erklärwert (`ursache`, 0 bis 3: 0 keine, 1 teu, 2 wartezeit, 3 wartend), beim Fertigstellen festgeschrieben (Story 015).
var ursache: int = 0
## Beiträge `c_v` der drei Erklärwerte in der Reihenfolge teu, wartezeit, wartend; ein ungültiger Erklärwert steht auf 0 (GDD AC-28).
## Leer, solange der Eintrag nicht fertig ist.
var beitraege: Array[int] = []
## Zahl der Eingriffe mit Kontrollverlauf im Fenster (Plätze), gesetzt beim Fertigstellen des Fensters (Story 015, GDD AC-41):
## Bei k = 1 gibt es keinen Rest, und die Wirkung eines Eingriffs ohne Platz bleibt unbenannt. 0, solange nicht gesetzt.
var k: int = 0
## Umlauf der Linie `ziel` in Sekunden (ADR-0015 Nachtrag 2026-12-22): beim Annehmen gelesen und am Fensterende des
## Hauptverlaufs erneuert, solange die Linie dort besteht; nur bei `takt_setzen`, `schiffszahl_setzen` und `linie_kaufen`.
## [constant KEIN_UMLAUF] sonst; dann entfällt der Zusatz „kürzer als ein Umlauf“.
var umlauf_s: int = KEIN_UMLAUF
## Nur bei `linie_kaufen`: Die gekaufte Linie besteht am Fensterende und hat kein Schiff (Lage „ohne Schiffe“).
var ohne_schiff: bool = false
## `ergebnis_v` der Messwertart des dominanten Erklärwerts ([member ursache]), beim Fertigstellen festgeschrieben; gilt nur,
## wenn [member ergebnis_v_gueltig] wahr ist (sonst entfällt das Warum).
var ergebnis_v: int = 0
## Wahr, wenn [member ergebnis_v] gilt: `ursache` ≠ 0 und der Eintrag ist ermittelt.
var ergebnis_v_gueltig: bool = false


## Kein Umlauf (Grundsatz, Kaikauf, Auflösen, Rest, „zusammen“, Einträge der Fensterdaten-Version 1).
const KEIN_UMLAUF: int = -1
## Zahl der Felder vor den Beiträgen in [method zu_text] (Fensterdaten-Version 2).
const TEXT_FELDER: int = 22
## Zahl der Felder vor den Beiträgen in Texten der Fensterdaten-Version 1 (ohne `umlauf_s` und `ergebnis_v`).
const TEXT_FELDER_V1: int = 20
## Bit der Wahrheitswerte in [method zu_text]: [member platz], [member erl_ti_gueltig], [member fertig], [member hat_prognose],
## [member fuer_trefferquote].
const BIT_PLATZ: int = 1
const BIT_ERL_TI_GUELTIG: int = 2
const BIT_FERTIG: int = 4
const BIT_HAT_PROGNOSE: int = 8
const BIT_TREFFERQUOTE: int = 16
## Bits der Version 2: [member ohne_schiff] und [member ergebnis_v_gueltig].
const BIT_OHNE_SCHIFF: int = 32
const BIT_ERGEBNIS_V_GUELTIG: int = 64


## Der Eintrag als ein Text aus Ganzzahlen und zwei Namen, getrennt durch Kommas (Story 022): Der Wertbaum des Spielstands kennt
## weder Wahrheitswerte noch Fließkomma, und je Fenster stehen nur 1 536 Byte zur Verfügung. Wahrheitswerte stehen als Bits in
## einem Feld; die Beiträge folgen am Ende. Namen enthalten nie ein Komma.
func zu_text() -> String:
	var bits: int = 0
	bits |= BIT_PLATZ if platz else 0
	bits |= BIT_ERL_TI_GUELTIG if erl_ti_gueltig else 0
	bits |= BIT_FERTIG if fertig else 0
	bits |= BIT_HAT_PROGNOSE if hat_prognose else 0
	bits |= BIT_TREFFERQUOTE if fuer_trefferquote else 0
	bits |= BIT_OHNE_SCHIFF if ohne_schiff else 0
	bits |= BIT_ERGEBNIS_V_GUELTIG if ergebnis_v_gueltig else 0
	var teile: PackedStringArray = [
		str(eingriff_id), String(kommando_art), str(ziel), str(alter_wert), str(neuer_wert), str(betrag), str(t_i),
		str(log_index), str(t_z), str(bits), String(grund), str(erl_ti), str(sp), str(se), str(ergebnis), str(basis),
		str(vergleich), str(abstand), str(ursache), str(k), str(umlauf_s), str(ergebnis_v),
	]
	for beitrag: int in beitraege:
		teile.append(str(beitrag))
	return ",".join(teile)


## Liest einen Text aus [method zu_text] der Fensterdaten-Version [param version] (1 oder 2); null bei jeder Abweichung
## (unbekannte Version, falsche Zahl der Felder, keine Ganzzahl). Version 1 (ADR-0015 Nachtrag 2026-12-22, Migration) hat
## 20 feste Felder und liest sich mit [constant KEIN_UMLAUF], ohne Merker „ohne Schiff“ und mit ungültigem `ergebnis_v`.
static func aus_text(text: String, version: int = 2) -> NachweisEintrag:
	if version != 1 and version != 2:
		return null
	var felder: int = TEXT_FELDER if version == 2 else TEXT_FELDER_V1
	var teile: PackedStringArray = text.split(",")
	if teile.size() < felder:
		return null
	for index: int in teile.size():
		if index != 1 and index != 10 and not teile[index].is_valid_int():
			return null
	var e: NachweisEintrag = NachweisEintrag.new()
	e.eingriff_id = teile[0].to_int()
	e.kommando_art = StringName(teile[1])
	e.ziel = teile[2].to_int()
	e.alter_wert = teile[3].to_int()
	e.neuer_wert = teile[4].to_int()
	e.betrag = teile[5].to_int()
	e.t_i = teile[6].to_int()
	e.log_index = teile[7].to_int()
	e.t_z = teile[8].to_int()
	var bits: int = teile[9].to_int()
	e.platz = bits & BIT_PLATZ != 0
	e.erl_ti_gueltig = bits & BIT_ERL_TI_GUELTIG != 0
	e.fertig = bits & BIT_FERTIG != 0
	e.hat_prognose = bits & BIT_HAT_PROGNOSE != 0
	e.fuer_trefferquote = bits & BIT_TREFFERQUOTE != 0
	e.grund = StringName(teile[10])
	if e.grund != GRUND_KEIN and not GRUENDE.has(e.grund):
		return null
	e.erl_ti = teile[11].to_int()
	e.sp = teile[12].to_int()
	e.se = teile[13].to_int()
	e.ergebnis = teile[14].to_int()
	e.basis = teile[15].to_int()
	e.vergleich = teile[16].to_int()
	e.abstand = teile[17].to_int()
	e.ursache = teile[18].to_int()
	e.k = teile[19].to_int()
	if version == 2:
		e.ohne_schiff = bits & BIT_OHNE_SCHIFF != 0
		e.ergebnis_v_gueltig = bits & BIT_ERGEBNIS_V_GUELTIG != 0
		e.umlauf_s = teile[20].to_int()
		e.ergebnis_v = teile[21].to_int()
	for index: int in range(felder, teile.size()):
		e.beitraege.append(teile[index].to_int())
	return e
