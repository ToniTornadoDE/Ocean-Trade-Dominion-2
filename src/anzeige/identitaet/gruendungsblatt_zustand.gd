## Zustand des Gründungsblatts ohne Knoten (Reederei-Identität Story 008; GDD Regeln 2 bis 5 und 7, UI Requirements
## „Abbrechen“; ADR-0014 Entscheidungen 1 bis 3 und 5, ADR-0007). Er hält Namensfeld, Zähler, genau einen Hinweis, die
## Tupfenwahl, die Sperre von „Reederei gründen“ und liefert die Gründungsparameter. Alle Werte (Schlüsselliste,
## Vorwahl, Hex, `name_max`, KI-Vergleichsformen, Heimathafen) kommen aus [IdentitaetGruendungsdaten], alle Texte aus
## [GruendungsblattTexte]. Der Zustand rechnet nie selbst Schlüssel in Hex um, hält keinen `HausfarbenLeser`, keine
## `Darstellung`, kein `LadeBefund` und sendet nichts: Die Gründung geht nur über die Parameter, die [method gruenden]
## liefert, und nur der Host reicht sie weiter. [method abbrechen] liefert nie Parameter.
class_name GruendungsblattZustand
extends RefCounted

## Der Fall, in dem das Blatt öffnet (GDD Regel 2). Nur `LEER` hat kein „Abbrechen“.
enum Fall {
	## Spielstand meldet „leer“ (erster Start): kein Abbrechen.
	LEER,
	## Der Spieler wählte bei einer bestehenden Welt „neue Welt“: mit Abbrechen.
	BESTEHENDE_WELT,
	## Spielstand steht in „Laden gescheitert“ und der Spieler wählte „neue Welt“: mit Abbrechen.
	LADEN_GESCHEITERT,
}


## Gründungsparameter, die „Reederei gründen“ einmal liefert (GDD Regel 7). Nur Werte, keine Referenz auf den Zustand.
class Parameter extends RefCounted:
	## `name_normalisiert` des Felds.
	var name: String = ""
	## Schlüssel der gewählten Hausfarbe, nie der Hex-Wert.
	var hausfarbe: StringName = &""
	## Heimathafen aus [IdentitaetGruendungsdaten], unverändert.
	var heimathafen: int = 0


var _daten: IdentitaetGruendungsdaten
var _texte: GruendungsblattTexte
var _tabellen: UnicodeTabellen
var _fall: Fall
var _feld: String = ""
var _gewaehlt: StringName = &""
var _angetippt: bool = false
var _verlassen: bool = false
var _gegruendet: bool = false


## [param daten] und [param texte] sind Pflicht; [param tabellen] sind die geprüften Unicode-Tabellen der Namen (Host
## lädt sie). [param fall] sagt, ob es „Abbrechen“ gibt; das ist eine Angabe beim Öffnen, kein Teil der Daten.
func _init(daten: IdentitaetGruendungsdaten, texte: GruendungsblattTexte, tabellen: UnicodeTabellen,
		fall: Fall) -> void:
	_daten = daten
	_texte = texte
	_tabellen = tabellen
	_fall = fall
	_gewaehlt = daten.vorwahl_schluessel()


## Aktueller Inhalt des Namensfelds, so wie eingegeben.
func feld_text() -> String:
	return _feld


## Der Spieler tippt ein Zeichen ([param zeichen]: ein Codepunkt). Es gilt `name_live`: Was die Formel nicht annimmt,
## bleibt weg. Nach der Gründung nimmt das Feld nichts mehr an.
func zeichen_eingeben(zeichen: int) -> void:
	if _gegruendet:
		return
	_feld = Namensregeln.name_live(_feld, zeichen, _daten.name_max(), _tabellen)


## Ein Einfügen oder eine Eingabe von mehreren Zeichen läuft Zeichen für Zeichen durch `name_live`.
func text_eingeben(eingabe: String) -> void:
	for i: int in eingabe.length():
		zeichen_eingeben(eingabe.unicode_at(i))


## Entfernt das letzte Zeichen des Felds; bei leerem Feld und nach der Gründung ohne Wirkung.
func letztes_zeichen_loeschen() -> void:
	if _gegruendet or _feld.is_empty():
		return
	_feld = _feld.substr(0, _feld.length() - 1)


## Das Namensfeld wurde angetippt.
func feld_angetippt() -> void:
	_angetippt = true


## Der Fokus verließ das Namensfeld. Erst nach dem Antippen und diesem Fokuswechsel zeigt ein leeres Feld den ersten
## Hinweis (GDD Regel 4, AC-1); ohne vorheriges Antippen ändert der Aufruf nichts.
func feld_verlassen() -> void:
	if _angetippt:
		_verlassen = true


## Zähler „n / name_max“; n zählt Codepunkte nach NFC (Formel `laenge`).
func zaehler_text() -> String:
	var n: int = maxi(UnicodeNamen.laenge(_feld, _tabellen), 0)
	return _texte.text(GruendungsblattTexte.ZAEHLER).format({"n": n, "max": _daten.name_max()})


## Der eine Hinweis unter dem Feld nach der Reihenfolge von Regel 4; leer, wenn keiner dasteht.
func hinweis() -> String:
	match _grund():
		Namensregeln.GRUND_LEER:
			return _texte.text(GruendungsblattTexte.HINWEIS_LEER) if _verlassen else ""
		Namensregeln.GRUND_OHNE_BUCHSTABE_ODER_ZIFFER:
			return _texte.text(GruendungsblattTexte.HINWEIS_OHNE_BUCHSTABE)
		Namensregeln.GRUND_GLEICH_KI_NAME:
			return _texte.text(GruendungsblattTexte.HINWEIS_GLEICH_KI)
	return ""


## Schlüssel der Tupfen in ihrer Reihenfolge.
func tupfen_schluessel() -> Array[StringName]:
	return _daten.hausfarben_schluessel()


## Fertiger Hex-Wert des Tupfens [param schluessel] (mit Rückfall Minze, aus den Daten).
func tupfen_hex(schluessel: StringName) -> String:
	return _daten.hausfarbe_hex(schluessel)


## Der gewählte Tupfen; immer genau einer, am Anfang die Vorwahl.
func gewaehlter_tupfen() -> StringName:
	return _gewaehlt


## Ein Tipp auf einen Tupfen wählt ihn. Ein Schlüssel außerhalb der Liste und die Zeit nach der Gründung ändern
## nichts; liefert wahr, wenn die Wahl galt.
func tupfen_waehlen(schluessel: StringName) -> bool:
	if _gegruendet or not _daten.hausfarben_schluessel().has(schluessel):
		return false
	_gewaehlt = schluessel
	return true


## Name der gewählten Hausfarbe als Text, etwa für den Streifen „Neue Welt“.
func hausfarbe_name() -> String:
	return _texte.text(StringName(GruendungsblattTexte.FARBE_VORSATZ + String(_gewaehlt)))


## Zeile „Hausfarbe: <Farbname>“; der Farbname steht in den Texten unter dem Schlüssel des Tupfens.
func hausfarbe_zeile() -> String:
	return _texte.text(GruendungsblattTexte.HAUSFARBE_ZEILE).format({"farbe": hausfarbe_name()})


## Heimathafen als Text, nicht wählbar: der Name über den `name_key` des Hafens, bei leerem Schlüssel oder fehlendem
## Text „—“.
func heimathafen_text() -> String:
	var schluessel: StringName = _daten.heimathafen_name_key()
	var gefunden: String = _texte.text(schluessel) if schluessel != &"" else ""
	return gefunden if not gefunden.is_empty() else _texte.text(GruendungsblattTexte.KEIN_HAFEN)


## Wahr, wenn „Reederei gründen“ frei ist: gültiger Name und noch nicht gegründet.
func gruenden_frei() -> bool:
	return not _gegruendet and _grund() == &"" and not _feld.is_empty()


## Beschriftung des Knopfs: nach der Gründung „Wird gegründet …“.
func knopf_text() -> String:
	var schluessel: StringName = GruendungsblattTexte.KNOPF_WIRD_GEGRUENDET if _gegruendet \
			else GruendungsblattTexte.KNOPF_GRUENDEN
	return _texte.text(schluessel)


## Tipp auf „Reederei gründen“: liefert beim freien Knopf genau einmal die Gründungsparameter und sperrt den Knopf;
## sonst `null` (gesperrt, zweiter Tipp).
func gruenden() -> Parameter:
	if not gruenden_frei():
		return null
	_gegruendet = true
	var p: Parameter = Parameter.new()
	p.name = Namensregeln.name_normalisiert(_feld, _tabellen)
	p.hausfarbe = _gewaehlt
	p.heimathafen = _daten.heimathafen()
	return p


## Nimmt [method gruenden] zurück, wenn der Streifen „Neue Welt“ abgebrochen ist (GDD AC-13): Name und Hausfarbe bleiben,
## der Knopf ist wieder frei. Ohne vorherigen Tipp wirkungslos.
func gruenden_zuruecknehmen() -> void:
	_gegruendet = false


## Wahr, wenn es „Abbrechen“ gibt: nur wenn eine Welt besteht oder das Laden scheiterte, und nur vor der Gründung.
func abbrechen_sichtbar() -> bool:
	return _fall != Fall.LEER and not _gegruendet


## Beschriftung von „Abbrechen“.
func abbrechen_text() -> String:
	return _texte.text(GruendungsblattTexte.KNOPF_ABBRECHEN)


## Tipp auf „Abbrechen“: verwirft Name, Hinweisstand und Wahl und liefert nie Parameter. Wahr, wenn es „Abbrechen“
## gab; der Host schließt das Blatt dann, ohne eine Gründung anzustoßen.
func abbrechen() -> bool:
	if not abbrechen_sichtbar():
		return false
	_feld = ""
	_angetippt = false
	_verlassen = false
	_gewaehlt = _daten.vorwahl_schluessel()
	return true


# Grund der Ungültigkeit des normalisierten Namens (Namensregeln); `&""` für einen gültigen Namen.
func _grund() -> StringName:
	var n: String = Namensregeln.name_normalisiert(_feld, _tabellen)
	return Namensregeln.hinweis_grund(n, _daten.name_max(), _daten.ki_vergleichsformen(), _tabellen)
