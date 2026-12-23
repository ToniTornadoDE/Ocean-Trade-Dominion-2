## Werte der Eingabe im Lauf (Zeitraffer-Story 012): Tasten, die den Lauf beenden, Schwellen der Dauer im Lauf-Satz und
## die Textschlüssel `zr.*` des Lauf-Satzes. Quelle `assets/data/darstellung/zeitraffer_eingabe.json` (eigene Datei,
## damit `zeitraffer_bild.json` den Halbblatt-Werten von Story 014 bleibt).
class_name LaufEingabeWerte
extends RefCounted

## Standardpfad der Werte-Datei.
const PFAD: String = "res://assets/data/darstellung/zeitraffer_eingabe.json"
## Textschlüssel, die die Datei liefern muss.
const SCHLUESSEL: Array[StringName] = [&"zr.lauf_satz", &"zr.dauer_minute", &"zr.dauer_minuten", &"zr.dauer_stunde",
		&"zr.dauer_stunden", &"zr.dauer_tag", &"zr.dauer_tage"]

## Tasten (Keycodes ohne Modifikatoren), die im Lauf wie ein Tipp wirken (UX-Spec Interaction Map: Leertaste, Escape).
var tasten: Array[Key] = []
## Ab dieser Dauer in s nennt der Lauf-Satz Stunden statt Minuten.
var stunde_ab_s: int = 0
## Ab dieser Dauer in s nennt der Lauf-Satz Tage statt Stunden.
var tag_ab_s: int = 0
## Texte nach Schlüssel.
var texte: Dictionary = {}
## Ein Tipp außerhalb der Kartenfläche bewegt sich weniger als `tipp_weg` dp (wie `tipp_weg` der Karte).
var tipp_weg: float = 0.0


## Liest die Datei unter [param pfad]; `null`, wenn sie fehlt oder ungültig ist.
static func laden(pfad: String = PFAD) -> LaufEingabeWerte:
	if not FileAccess.file_exists(pfad):
		return null
	return aus_text(FileAccess.get_file_as_string(pfad))


## Liest [param roh]; `null` bei ungültigem JSON, unbekannter Taste, fehlendem Text oder Werten mit `tipp_weg` ≤ 0,
## `stunde_ab_s` ≤ 0 oder `tag_ab_s` ≤ `stunde_ab_s`.
static func aus_text(roh: String) -> LaufEingabeWerte:
	var daten: Variant = JSON.parse_string(roh)
	if not (daten is Dictionary):
		return null
	var d: Dictionary = daten
	var w: LaufEingabeWerte = LaufEingabeWerte.new()
	var tasten_roh: Variant = d.get("tasten")
	if not (tasten_roh is Array) or (tasten_roh as Array).is_empty():
		return null
	for name: Variant in tasten_roh:
		if not (name is String):
			return null
		var code: Key = OS.find_keycode_from_string(name)
		if code == KEY_NONE:
			return null
		w.tasten.append(code)
	for feld: String in ["stunde_ab_s", "tag_ab_s"]:
		var wert: Variant = d.get(feld)
		if not (wert is float or wert is int) or not is_equal_approx(float(wert), roundf(float(wert))):
			return null
		w.set(feld, int(roundf(float(wert))))
	if w.stunde_ab_s <= 0 or w.tag_ab_s <= w.stunde_ab_s:
		return null
	var weg: Variant = d.get("tipp_weg")
	if not (weg is float or weg is int) or float(weg) <= 0.0:
		return null
	w.tipp_weg = float(weg)
	var t: Variant = d.get("texte")
	if not (t is Dictionary):
		return null
	for schluessel: StringName in SCHLUESSEL:
		var text: Variant = (t as Dictionary).get(String(schluessel))
		if not (text is String) or (text as String).is_empty():
			return null
		w.texte[schluessel] = text
	return w


## Text zum [param schluessel]; leer, wenn er fehlt.
func text(schluessel: StringName) -> String:
	return texte.get(schluessel, "")


## Lauf-Satz für die Abwesenheit [param abw_s] (s), z. B. „Zeitraffer, 14 Stunden. Tippen zum Beenden.“ Die Dauer wird
## abgerundet: unter [member stunde_ab_s] in Minuten, unter [member tag_ab_s] in Stunden, sonst in Tagen.
func lauf_satz(abw_s: int) -> String:
	var s: int = maxi(0, abw_s)
	var n: int
	var eins: StringName
	var viele: StringName
	if s >= tag_ab_s:
		n = s / tag_ab_s
		eins = &"zr.dauer_tag"
		viele = &"zr.dauer_tage"
	elif s >= stunde_ab_s:
		n = s / stunde_ab_s
		eins = &"zr.dauer_stunde"
		viele = &"zr.dauer_stunden"
	else:
		n = s / 60
		eins = &"zr.dauer_minute"
		viele = &"zr.dauer_minuten"
	var dauer: String = text(eins if n == 1 else viele).format({"n": n})
	return text(&"zr.lauf_satz").format({"dauer": dauer})
