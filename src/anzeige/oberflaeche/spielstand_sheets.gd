## Ablauf der Spielstand-Sheets im [SheetStapel] (EO Story 032; UX-Spec `spielstand.md`; GDD Regeln 5, 7, 13): Exportieren,
## Importieren, „Text einfügen“, Vergleich mit „Ersetzen“ und Streifen „Neue Welt“.
##
## Die Oberfläche zeigt und meldet, der Host entscheidet: Er ruft die `*_zeigen`-Methoden und hört auf die Signale. Hier wird
## nichts gelesen, geprüft oder geschrieben. „Text einfügen“ öffnet ohne den Host.
##
## Nach „Prüfen“, „Ersetzen“ und „Neue Welt“ und beim Schreiben einer gewählten Datei wartet das Sheet ([method wartet]) und nimmt keine Eingabe an, bis der Host eine
## Methode ruft oder ein neuer Besuch den Stapel schließt. Verlässt der Spieler Vergleich oder Streifen ohne Bestätigung, auch
## über Karte, Griff oder Systemgeste, kommt [signal ersetzen_abgebrochen] beziehungsweise [signal neue_welt_abgebrochen]
## genau einmal. Übergänge, die der Host auslöst, melden keinen Abbruch.
class_name EoSpielstandSheets
extends RefCounted

## „Datei sichern / teilen“ oder „Rohexport sichern / teilen“ getippt.
signal export_datei_getippt()
## „Als Text kopieren“ getippt.
signal export_text_getippt()
## „Datei wählen“ getippt.
signal import_datei_getippt()
## „Prüfen“ getippt mit dem eingefügten [param text].
signal import_text_geprueft(text: String)
## „Ersetzen“ im Vergleich getippt.
signal ersetzen_bestaetigt()
## Der Vergleich ist ohne „Ersetzen“ verlassen.
signal ersetzen_abgebrochen()
## „Neue Welt“ im Streifen getippt.
signal neue_welt_bestaetigt()
## Der Streifen „Neue Welt“ ist ohne Bestätigung verlassen.
signal neue_welt_abgebrochen()
## „Diese Welt zuerst exportieren“ getippt, im Vergleich oder im Streifen „Neue Welt“.
signal zuerst_exportieren_getippt()

## Art des Sheets: Exportieren.
const EXPORT: StringName = &"spielstand_export"
## Art des Sheets: Importieren.
const IMPORT: StringName = &"spielstand_import"
## Art des Sheets: „Text einfügen“.
const TEXT: StringName = &"spielstand_text"
## Art des Sheets: Vergleich vor dem Ersetzen.
const VERGLEICH: StringName = &"spielstand_vergleich"
## Art des Sheets: Streifen „Neue Welt“ nach dem Gründungsblatt.
const NEUE_WELT: StringName = &"spielstand_neue_welt"
## Art des Sheets: „Messung teilen“ (Test-Messung Story 011).
const MESSUNG: StringName = &"messung_teilen"
const ARTEN: Array[StringName] = [EXPORT, IMPORT, TEXT, VERGLEICH, NEUE_WELT, MESSUNG]

## Ergebnis eines Exports: Datei gesichert oder geteilt.
const ERGEBNIS_DATEI: StringName = &"datei"
## Ergebnis eines Exports: Text kopiert.
const ERGEBNIS_TEXT: StringName = &"text"
## Ergebnis eines Exports: vom System abgelehnt.
const ERGEBNIS_GESCHEITERT: StringName = &"gescheitert"


## Zustand eines Sheets; [EoSpielstandSheetKnoten] zeichnet ihn.
class Stand extends RefCounted:
	## Art des Sheets ([constant EoSpielstandSheets.ARTEN]).
	var art: StringName = &""
	## Nach einer Bestätigung: Knopf im Senden-Zustand, alle Eingaben gesperrt.
	var wartet: bool = false
	## Export und „Messung teilen“: Name der Datei.
	var dateiname: String = ""
	## Export: nur Rohexport möglich.
	var roh: bool = false
	## Export: Länge des Texts.
	var zeichen: int = 0
	## Export: Sicherungszeit des Stands; 0 ist „unbekannt“.
	var sicherungszeit: int = 0
	## Export: Spielzeit des Stands in Sekunden.
	var spielzeit_s: int = 0
	## Export und „Messung teilen“: letztes gemeldetes Ergebnis (`ERGEBNIS_*`), Import: nur `ERGEBNIS_GESCHEITERT`; leer ohne.
	var ergebnis: StringName = &""
	## Import: Kennung der Grund-Zeile; leer ohne.
	var grund: StringName = &""
	## Text einfügen: Inhalt des Felds. „Messung teilen“: der ganze Text, aus dem die Vorschau den Anfang zeigt.
	var text: String = ""
	## Vergleich: Prüfergebnis des Hosts.
	var pruefung: ImportPruefung = null
	## Neue Welt: Name, Hausfarbe und Heimathafen als Anzeigetexte.
	var reederei: PackedStringArray = PackedStringArray()


## Wege in den Stapel der [Oberflaeche].
class Wurzel extends RefCounted:
	## `func() -> SheetStapel`.
	var stapel: Callable
	## `func(sheet: Sheet) -> void`: setzt eine Ebene auf (bei leerem Stapel Ebene 1).
	var auflegen: Callable
	## `func(sheet: Sheet) -> void`: ersetzt die oberste Ebene.
	var ersetzen: Callable
	## `func() -> void`: eine Ebene zurück.
	var zurueck: Callable
	## `func() -> void`: schließt den Stapel.
	var schliessen: Callable
	## `func() -> void`: baut den Inhalt des obersten Sheets neu.
	var neu_zeichnen: Callable
	## Höhe eines Listeneintrags in dp.
	var eintrag_h: float = 0.0


var _wurzel: Wurzel
var _staende: Dictionary[Sheet, Stand] = {}
# Wahr, solange der Host einen Übergang auslöst: verlassene Sheets melden dann keinen Abbruch.
var _vom_host: bool = false


func _init(wurzel: Wurzel) -> void:
	_wurzel = wurzel


## Zustand von [param sheet]; `null`, wenn es kein Spielstand-Sheet ist.
func stand(sheet: Sheet) -> Stand:
	return _staende.get(sheet)


## Wartet ein Sheet auf die Antwort des Hosts?
func wartet() -> bool:
	for s: Stand in _staende.values():
		if s.wartet:
			return true
	return false


## Zeigt „Exportieren“ für die Datei [param dateiname]; [param roh] bietet nur den Rohexport an. [param zeichen] ist die Länge des
## Texts, [param sicherungszeit] (0 ist „unbekannt“) und [param spielzeit_s] (Dauer seit der Gründung, -1 ist „unbekannt“) beschreiben den Stand.
func export_zeigen(dateiname: String, roh: bool, zeichen: int, sicherungszeit: int, spielzeit_s: int) -> void:
	var s: Stand = _neu(EXPORT)
	s.dateiname = dateiname
	s.roh = roh
	s.zeichen = zeichen
	s.sicherungszeit = sicherungszeit
	s.spielzeit_s = spielzeit_s
	_zeigen(s, [])


## Meldet das Ergebnis des letzten Exports (`ERGEBNIS_*`) im offenen Sheet „Exportieren“; ohne es wirkungslos.
func export_melden(ergebnis: StringName) -> void:
	_ergebnis_melden(EXPORT, ergebnis)


## Zeigt „Messung teilen“ mit dem Text [param text] für die Datei [param dateiname].
func messung_zeigen(dateiname: String, text: String) -> void:
	var s: Stand = _neu(MESSUNG)
	s.dateiname = dateiname
	s.text = text
	_zeigen(s, [])


## Meldet das Ergebnis des Kopierens oder Teilens (`ERGEBNIS_*`) im offenen Sheet „Messung teilen“; ohne es wirkungslos.
func messung_melden(ergebnis: StringName) -> void:
	_ergebnis_melden(MESSUNG, ergebnis)


## Zeigt „Importieren“ mit dem Grund [param grund] ([method SpielstandLesesicht.import_meldung]); leer ohne Grund. Schließt
## „Text einfügen“ und den Vergleich darüber.
func import_zeigen(grund: StringName) -> void:
	var s: Stand = _neu(IMPORT)
	s.grund = grund
	_zeigen(s, [TEXT, VERGLEICH])


## „Datei wählen“ hat nicht geklappt: Der Satz steht als erste Kopfzeile im offenen Sheet „Importieren“ und ersetzt einen
## früheren Grund; ohne das Sheet wirkungslos.
func import_gescheitert() -> void:
	var s: Stand = stand(_oben())
	if s == null or s.art != IMPORT:
		return
	s.grund = &""
	s.ergebnis = ERGEBNIS_GESCHEITERT
	_wurzel.neu_zeichnen.call()


## Der gewählte Stand wird ohne Rückfrage geschrieben: „Importieren“ wartet auf den Host. Ohne das Sheet oben wirkungslos;
## „Text einfügen“ wartet schon seit „Prüfen“.
func import_warten() -> void:
	var s: Stand = stand(_oben())
	if s == null or s.art != IMPORT:
		return
	s.grund = &""
	s.ergebnis = &""
	_warten(s)


## Zeigt den Vergleich beider Stände aus [param pruefung]; ersetzt „Text einfügen“.
func vergleich_zeigen(pruefung: ImportPruefung) -> void:
	var s: Stand = _neu(VERGLEICH)
	s.pruefung = pruefung
	_zeigen(s, [TEXT])


## Zeigt den Streifen „Neue Welt“ mit den Anzeigetexten der neuen Reederei, immer als einzige Ebene: „Abbrechen“ führt zum
## Gründungsblatt des Hosts, nicht zu einem Sheet darunter.
func neue_welt_zeigen(name: String, hausfarbe: String, heimathafen: String) -> void:
	var s: Stand = _neu(NEUE_WELT)
	s.reederei = PackedStringArray([name, hausfarbe, heimathafen])
	if _stapel() != null and not _stapel().leer() and (stand(_oben()) == null or stand(_oben()).art != NEUE_WELT):
		_als_host(_wurzel.schliessen)
	_zeigen(s, [])


## Schließt den Stapel, wenn ein Spielstand-Sheet oben liegt; auch während des Wartens.
func schliessen() -> void:
	if stand(_oben()) == null:
		return
	_als_host(_wurzel.schliessen)


## Eintrag „Text einfügen“: öffnet das Sheet mit leerem Feld über „Importieren“.
func text_oeffnen() -> void:
	if wartet():
		return
	_auflegen(_neu(TEXT))


## Text des Felds in „Text einfügen“ hat sich auf [param text] geändert.
func text_setzen(text: String) -> void:
	var s: Stand = stand(_oben())
	if s != null and s.art == TEXT and not s.wartet:
		s.text = text


## „Prüfen“: ohne Text wirkungslos, sonst wartet das Sheet auf den Host.
func pruefen() -> void:
	var s: Stand = stand(_oben())
	if s == null or s.art != TEXT or s.text.strip_edges().is_empty() or not _warten(s):
		return
	import_text_geprueft.emit(s.text)


## „Ersetzen“ beziehungsweise „Neue Welt“ im Streifen: das Sheet wartet auf den Host.
func bestaetigen() -> void:
	var s: Stand = stand(_oben())
	if s == null or (s.art != VERGLEICH and s.art != NEUE_WELT) or not _warten(s):
		return
	if s.art == VERGLEICH:
		ersetzen_bestaetigt.emit()
	else:
		neue_welt_bestaetigt.emit()


## „Abbrechen“: im Vergleich zurück zu „Importieren“, sonst eine Ebene zurück oder Stapel zu.
func abbrechen() -> void:
	var s: Stand = stand(_oben())
	if s == null or wartet():
		return
	if _stapel().tiefe() >= 2:
		_wurzel.zurueck.call()
	elif s.art == VERGLEICH or s.art == TEXT:
		_ersetzen(_neu(IMPORT))
	else:
		_wurzel.schliessen.call()


## Nach jeder Änderung des Stapels: vergisst Sheets, die ihn verlassen haben, und meldet unbestätigte Abbrüche.
func stapel_geaendert() -> void:
	var ebenen: Array[Sheet] = _stapel().ebenen()
	var verlassen: Array[Stand] = []
	for sheet: Sheet in _staende.keys():
		if not ebenen.has(sheet):
			verlassen.append(_staende[sheet])
			_staende.erase(sheet)
	if _vom_host:
		return
	for s: Stand in verlassen:
		if s.wartet:
			continue
		if s.art == VERGLEICH:
			ersetzen_abgebrochen.emit()
		elif s.art == NEUE_WELT:
			neue_welt_abgebrochen.emit()


func _stapel() -> SheetStapel:
	return _wurzel.stapel.call()


func _oben() -> Sheet:
	var st: SheetStapel = _stapel()
	return st.oben() if st != null else null


func _neu(art: StringName) -> Stand:
	var s: Stand = Stand.new()
	s.art = art
	return s


func _ergebnis_melden(art: StringName, ergebnis: StringName) -> void:
	var s: Stand = stand(_oben())
	if s == null or s.art != art:
		return
	s.ergebnis = ergebnis
	_wurzel.neu_zeichnen.call()


# Setzt [param s] in den Wartezustand; falsch, wenn schon eines wartet.
func _warten(s: Stand) -> bool:
	if wartet():
		return false
	s.wartet = true
	_wurzel.neu_zeichnen.call()
	return true


# Ruf des Hosts: steht die Art schon oben, wechselt nur ihr Inhalt; Sheets aus [param weichen] oben machen Platz.
func _zeigen(s: Stand, weichen: Array[StringName]) -> void:
	if _stapel() == null:
		return
	for alt: Stand in _staende.values():
		alt.wartet = false
	_als_host(func() -> void:
		var oben: Sheet = _oben()
		var darunter: Sheet = _stapel().ebenen()[0] if _stapel().tiefe() >= 2 else null
		if stand(oben) != null and weichen.has(stand(oben).art):
			if stand(darunter) == null or stand(darunter).art != s.art:
				_ersetzen(s)
				return
			_wurzel.zurueck.call()
			oben = darunter
		if stand(oben) != null and stand(oben).art == s.art:
			_staende[oben] = s
			_wurzel.neu_zeichnen.call()
		else:
			_auflegen(s))


func _als_host(tat: Callable) -> void:
	_vom_host = true
	tat.call()
	_vom_host = false


func _auflegen(s: Stand) -> void:
	_wurzel.auflegen.call(_huelle(s))


func _ersetzen(s: Stand) -> void:
	_wurzel.ersetzen.call(_huelle(s))


func _huelle(s: Stand) -> Sheet:
	var sheet: Sheet = Sheet.new(s.art)
	if s.art == TEXT or s.art == VERGLEICH or s.art == NEUE_WELT:
		sheet.mit_knopfzeile = true
		sheet.knoepfe = 2
	if s.art != TEXT:
		sheet.liste_eintraege = PackedFloat64Array([_wurzel.eintrag_h])
		if s.art == IMPORT or s.art == MESSUNG or (s.art == EXPORT and not s.roh):
			sheet.liste_eintraege.append(_wurzel.eintrag_h)
	_staende[sheet] = s
	return sheet
