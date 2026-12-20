## Feste Texte des Gründungsblatts (Reederei-Identität Story 008; GDD UI Requirements „Texte“, Weltdaten Regel 7).
## Die Datei `assets/data/darstellung/gruendungsblatt_texte.json` trägt sie als flache Tabelle Textschlüssel -> Text,
## darunter die Farbnamen (`identitaet.farbe.<schluessel>`) und die Hafennamen (`hafen.<name>`). Fehlt einer der
## Pflichtschlüssel oder ist er leer, bleibt [method aus_text] bei `null`; es gibt keinen stillen Ersatzwert.
class_name GruendungsblattTexte
extends RefCounted

## Pfad der Textdatei.
const DATEI: String = "res://assets/data/darstellung/gruendungsblatt_texte.json"
const TITEL: StringName = &"identitaet.titel"
const PLATZHALTER: StringName = &"identitaet.platzhalter"
const ZAEHLER: StringName = &"identitaet.zaehler"
const HINWEIS_LEER: StringName = &"identitaet.hinweis_leer"
const HINWEIS_OHNE_BUCHSTABE: StringName = &"identitaet.hinweis_ohne_buchstabe"
const HINWEIS_GLEICH_KI: StringName = &"identitaet.hinweis_gleich_ki"
const HAUSFARBE_ZEILE: StringName = &"identitaet.hausfarbe_zeile"
const HEIMATHAFEN_ZEILE: StringName = &"identitaet.heimathafen_zeile"
const KEIN_HAFEN: StringName = &"identitaet.kein_hafen"
const ENDGUELTIG: StringName = &"identitaet.endgueltig"
const KNOPF_GRUENDEN: StringName = &"identitaet.knopf_gruenden"
const KNOPF_WIRD_GEGRUENDET: StringName = &"identitaet.knopf_wird_gegruendet"
const KNOPF_ABBRECHEN: StringName = &"identitaet.knopf_abbrechen"
## Vorsatz der Farbnamen; dahinter steht der Schlüssel der Hausfarbe.
const FARBE_VORSATZ: String = "identitaet.farbe."

const _PFLICHT: Array[StringName] = [
	TITEL, PLATZHALTER, ZAEHLER, HINWEIS_LEER, HINWEIS_OHNE_BUCHSTABE, HINWEIS_GLEICH_KI, HAUSFARBE_ZEILE,
	HEIMATHAFEN_ZEILE, KEIN_HAFEN, ENDGUELTIG, KNOPF_GRUENDEN, KNOPF_WIRD_GEGRUENDET, KNOPF_ABBRECHEN,
]

var _texte: Dictionary = {}


## Ergebnis der Prüfung: [member texte] bei Erfolg, sonst `null` und der Grund in [member fehler].
class Pruefung extends RefCounted:
	## Die geprüften Texte; `null` bei einem Fehler.
	var texte: GruendungsblattTexte = null
	## Grund des Fehlers: `kein_json`, `kein_text` (Eintrag ist kein Text) oder `fehlt:<schluessel>` (Pflichtschlüssel fehlt
	## oder ist leer); leer ohne Fehler.
	var fehler: String = ""


## Prüft [param roh] und nennt bei einem Fehler den Grund (für den Befund des Hosts).
static func pruefen(roh: String) -> Pruefung:
	var p: Pruefung = Pruefung.new()
	var json: JSON = JSON.new()
	if json.parse(roh) != OK or not (json.data is Dictionary):
		p.fehler = "kein_json"
		return p
	var t: GruendungsblattTexte = GruendungsblattTexte.new()
	for k: Variant in (json.data as Dictionary):
		var wert: Variant = (json.data as Dictionary)[k]
		if not (k is String) or not (wert is String):
			p.fehler = "kein_text"
			return p
		t._texte[k] = wert
	for k: StringName in _PFLICHT:
		if t.text(k).strip_edges().is_empty():
			p.fehler = "fehlt:" + String(k)
			return p
	p.texte = t
	return p


## Liest [param roh]; `null` bei einem Fehler (den Grund nennt [method pruefen]).
static func aus_text(roh: String) -> GruendungsblattTexte:
	return pruefen(roh).texte


## Liest [constant DATEI]; `null`, wenn sie fehlt oder ungültig ist.
static func laden() -> GruendungsblattTexte:
	return aus_text(FileAccess.get_file_as_string(DATEI))


## Text zum [param schluessel]; leer, wenn die Tabelle ihn nicht kennt.
func text(schluessel: StringName) -> String:
	return _texte.get(String(schluessel), "")
