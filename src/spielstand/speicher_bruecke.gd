## Produktions-Brücke zwischen dem [SpeicherPort] des Kerns und dem Spielstand (Story simulationskern/025, AC-B3,
## Übertrag aus 055 Teil C).
##
## Der Kern reicht Abschnitte als Tabelle Schlüssel auf Wertbaum; der Spielstand schreibt
## [PlatzFormat.Abschnitt]e mit Version. Die Brücke baut die Platz-Abschnitte über [method PlatzVersionen.platz_bauen]
## (Versionen: `kern` aus [constant KernAbschnitt.VERSION], `log`, `fenster`, Fachsysteme aus den Modulen,
## Eigenabschnitte aus [param eigene_versionen]) und reicht sie an [PlatzSchreiber], [Journal] und
## [SpielstandGruendung] weiter. Ergebnisse gehen über die Signale des Ports an den Kern zurück; bestätigt die
## Gründung die Welt, ruft die Brücke [method Spielstand.welt_bestaetigt].
##
## Die Brücke hat keinen FehlerPort: Ohne Schreiber, Journal oder Gründung liefern die Wege -1 und melden an die Senke ([method senke_setzen]).
## Der Kern erkennt das am Rückgabewert.
##
## [method laden_starten] ruft den Lader, den der Host mit [method lader_setzen] anbindet ([HostLaden], einstieg/002);
## ohne Lader meldet es nichts. [method klein_schreiben] schreibt `zuletzt_aktiv` und `zielzeit` über den
## [ZwischenstandSchreiber] nach `klein`.
class_name SpeicherBruecke
extends SpeicherPort

var _spielstand: Spielstand
var _gruendung: SpielstandGruendung
var _module: Callable
var _eigene: Dictionary
var _generation: int
var _zuletzt_gebaut: Dictionary = {}
var _zwischenstand: ZwischenstandSchreiber = null
## Diagnose-Senke `func(weg: StringName) -> void`; Standard `push_warning`. Kein FehlerPort (E steht in der Prüfsumme).
var _senke: Callable = Callable()
## Lader `func(regeln: Regeldaten) -> void`, den der Host anbindet; ungültig heißt: [method laden_starten] tut nichts.
var _lader: Callable = Callable()
## Liefert die Einträge der Verwaltungsdaten `func() -> Dictionary` (Schlüssel auf `{"version", "inhalt"}`, z. B. `prognose`);
## ungültig heißt: kein Abschnitt `verwaltung` aus dieser Quelle (Prognose Story 016, ADR-0002 §8).
var _verwaltung_quelle: Callable = Callable()
# Die zuletzt angebundenen Schreiber ([method _anbinden]); null, solange keiner da war.
var _platz: PlatzSchreiber = null
var _journal: Journal = null


## [param module] ([code]func() -> Array[Fachsystem][/code]) liefert die Module des Kerns beim Schreiben, denn sie
## stehen erst nach dem Start fest. [param gruendung] darf null sein, solange keine Welt gegründet wird.
func _init(spielstand: Spielstand, gruendung: SpielstandGruendung, module: Callable, generation: int = 1,
		eigene_versionen: Dictionary = {}) -> void:
	_spielstand = spielstand
	_gruendung = gruendung
	_module = module
	_generation = generation
	_eigene = eigene_versionen
	if gruendung != null:
		gruendung.welt_angelegt.connect(_auf_welt_angelegt)
	_anbinden()


# Verbindet Platzschreiber, Journal und Zwischenstand-Schreiber des Spielstands mit [signal geschrieben], einmal je
# Instanz. Der Spielstand baut sie erst nach Gründung oder Laden neu; ohne das späte Anbinden käme die Bestätigung
# eines Journal-Eintrags nie beim Kern an.
func _anbinden() -> void:
	var schreiber: PlatzSchreiber = _spielstand.platz_schreiber()
	if schreiber != null and schreiber != _platz:
		_platz = schreiber
		schreiber.geschrieben.connect(func(id: int, ergebnis: StringName) -> void: geschrieben.emit(id, ergebnis))
	var journal: Journal = _spielstand.journal()
	if journal != null and journal != _journal:
		_journal = journal
		journal.angehaengt.connect(func(id: int, _index: int, ergebnis: StringName) -> void:
			geschrieben.emit(id, ergebnis))
		journal.gekuerzt.connect(func(id: int, _ende: int, ergebnis: StringName) -> void:
			geschrieben.emit(id, ergebnis))
	_zwischenstand_anbinden()


# Verbindet den Zwischenstand-Schreiber des Spielstands (falls schon gebaut) mit dem Signal des Ports; einmal je Schreiber.
func _zwischenstand_anbinden() -> void:
	var z: ZwischenstandSchreiber = _spielstand.zwischenstand_schreiber()
	if z == null or z == _zwischenstand:
		return
	_zwischenstand = z
	z.geschrieben.connect(func(id: int, ergebnis: StringName) -> void: geschrieben.emit(id, ergebnis))


## Die zuletzt gebauten [PlatzFormat.Abschnitt]e (Schlüssel auf Abschnitt), zur Prüfung.
func zuletzt_gebaut() -> Dictionary:
	return _zuletzt_gebaut


## Bindet den Lader (`func(regeln: Regeldaten) -> void`), der [signal SpeicherPort.geladen] meldet.
func lader_setzen(lader: Callable) -> void:
	_lader = lader


## Bindet die Quelle der Verwaltungsdaten (`func() -> Dictionary`, Einträge wie `prognose` mit Version und Inhalt). Beim Bauen
## jedes Platzes steht sie als Abschnitt `verwaltung` darin; Einträge, die der Kern schon liefert, bleiben unberührt.
func verwaltung_quelle_setzen(quelle: Callable) -> void:
	_verwaltung_quelle = quelle


## Ruft den angebundenen Lader; ohne Lader geschieht nichts (siehe Kopfkommentar).
func laden_starten(regeln: Regeldaten) -> void:
	if _lader.is_valid():
		_lader.call(regeln)


## Setzt die Diagnose-Senke für jeden -1-Pfad (`func(weg: StringName) -> void`); ungültig heißt `push_warning`.
func senke_setzen(senke: Callable) -> void:
	_senke = senke


# Meldet einen -1-Pfad genau einmal je Aufruf an die Senke und liefert -1.
func _abgelehnt(weg: StringName) -> int:
	if _senke.is_valid():
		_senke.call(weg)
	else:
		push_warning("SpeicherBruecke: %s nicht angenommen (-1)" % weg)
	return -1


## Schreibt einen Platz über den [PlatzSchreiber]; -1, wenn nichts beginnt oder kein Schreiber da ist. Wartende
## Zwischenstand-Datensätze gehen vorher hinaus ([method ZwischenstandSchreiber.abschliessen]), denn der Platz nennt sie.
func platz_schreiben(abschnitte: Dictionary, kopf: PlatzKopf) -> int:
	return _in_einem_zug(abschnitte, kopf, SicherungRegeln.UNGUELTIG)


# Schreibt einen Platz in einem Zug; [param log_ende] geht an das Journal, das damit kürzt (Regel 9).
func _in_einem_zug(abschnitte: Dictionary, kopf: PlatzKopf, log_ende: int) -> int:
	_anbinden()
	if _zwischenstand != null:
		_zwischenstand.abschliessen()
	var schreiber: PlatzSchreiber = _spielstand.platz_schreiber()
	if schreiber == null:
		return _abgelehnt(&"platz_schreiben")
	_zuletzt_gebaut = _platz_bauen(abschnitte)
	return schreiber.schreiben(_zuletzt_gebaut, kopf, log_ende)


## Schreibt einen Platz mit dem Kodieren in Scheiben ([method PlatzSchreiber.schreiben_in_scheiben], Story 048); -1, wenn
## nichts beginnt oder kein Schreiber da ist. Die Scheiben laufen über [method kodieren_scheibe]. Mit [param c_max_us] 0
## oder kleiner schreibt er in einem Zug.
func platz_schreiben_in_scheiben(abschnitte: Dictionary, kopf: PlatzKopf, c_max_us: int, log_ende: int) -> int:
	if c_max_us <= 0:
		return _in_einem_zug(abschnitte, kopf, log_ende)
	_anbinden()
	var schreiber: PlatzSchreiber = _spielstand.platz_schreiber()
	if schreiber == null:
		return _abgelehnt(&"platz_schreiben_in_scheiben")
	_zuletzt_gebaut = _platz_bauen(abschnitte)
	return schreiber.schreiben_in_scheiben(_zuletzt_gebaut, kopf, c_max_us, log_ende)


## Schreibt einen Zwischenstand-Datensatz über den [ZwischenstandSchreiber] (ADR-0015); -1, wenn nichts beginnt oder kein
## Schreiber da ist. Die Scheiben laufen über [method kodieren_scheibe].
func zwischenstand_schreiben_in_scheiben(t_z: int, abschnitte: Dictionary, kopf: PlatzKopf, c_max_us: int) -> int:
	_zwischenstand_anbinden()
	if _zwischenstand == null:
		return _abgelehnt(&"zwischenstand_schreiben_in_scheiben")
	var id: int = _zwischenstand.schreiben_in_scheiben(t_z, _bauen(abschnitte), kopf, c_max_us)
	return id if id >= 0 else _abgelehnt(&"zwischenstand_schreiben_in_scheiben")


## Löscht den Datensatz `zwischenstand/<t_z>`; -1 ohne Schreiber oder bei gesperrtem Spielstand.
func zwischenstand_loeschen(t_z: int) -> int:
	_zwischenstand_anbinden()
	if _zwischenstand == null:
		return _abgelehnt(&"zwischenstand_loeschen")
	var id: int = _zwischenstand.loeschen(t_z)
	return id if id >= 0 else _abgelehnt(&"zwischenstand_loeschen")


## Schreibt die Versuchsmarke nach `klein`; -1 ohne Schreiber oder bei gesperrtem Spielstand.
func kontroll_versuch_schreiben(t_z: int, eingriff_id: int, versuche: int) -> int:
	_zwischenstand_anbinden()
	if _zwischenstand == null:
		return _abgelehnt(&"kontroll_versuch_schreiben")
	var id: int = _zwischenstand.marke_schreiben(t_z, eingriff_id, versuche)
	return id if id >= 0 else _abgelehnt(&"kontroll_versuch_schreiben")


## true, solange ein Platz oder ein Zwischenstand in Scheiben kodiert wird. Die Kern-Aufrufer (`Kern._planer_hat_arbeit`,
## `KodierRechner.hat_arbeit`) fragen nur nach Arbeit; ein wartender Zwischenstand blockiert den Platz-Pfad nicht, denn
## der [PlatzSchreiber] prüft seinen eigenen Zustand. Ohne diese Erweiterung bekäme er nie eine Scheibe.
func kodieren_offen() -> bool:
	var schreiber: PlatzSchreiber = _spielstand.platz_schreiber()
	if schreiber != null and schreiber.kodiert():
		return true
	return _zwischenstand != null and _zwischenstand.kodiert()


## Verwirft ein laufendes Kodieren ([method PlatzSchreiber.kodieren_verwerfen]); true, wenn eines verworfen wurde.
func kodieren_verwerfen() -> bool:
	var schreiber: PlatzSchreiber = _spielstand.platz_schreiber()
	return schreiber != null and schreiber.kodieren_verwerfen()


## Eine Scheibe des Kodierens aus [param budget_us]; true, wenn das Kodieren damit endete.
func kodieren_scheibe(scheiben: ScheibenPort, budget_us: int) -> bool:
	var schreiber: PlatzSchreiber = _spielstand.platz_schreiber()
	if schreiber != null and schreiber.kodiert():
		return schreiber.scheibe(scheiben, budget_us)
	return _zwischenstand != null and _zwischenstand.scheibe(scheiben, budget_us)


## Hängt einen Journal-Eintrag an; -1 ohne [Journal].
func journal_anhaengen(log_index: int, kommando: Kommando) -> int:
	_anbinden()
	var journal: Journal = _spielstand.journal()
	return journal.anhaengen(log_index, kommando) if journal != null else _abgelehnt(&"journal_anhaengen")


## Das Kürzen läuft im [Journal] selbst nach Regel 9, sobald beide Plätze bestätigt sind; kein eigener Auftrag.
func journal_kuerzen(_log_ende: int) -> int:
	return _abgelehnt(&"journal_kuerzen")


## Schreibt `zuletzt_aktiv` oder `zielzeit` nach `klein` (ADR-0002 Key Interfaces); -1 ohne Schreiber, bei fremdem
## Schlüssel oder gesperrtem Spielstand.
func klein_schreiben(schluessel: StringName, wert: int) -> int:
	_zwischenstand_anbinden()
	if _zwischenstand == null:
		return _abgelehnt(&"klein_schreiben")
	var id: int = _zwischenstand.klein_wert_schreiben(String(schluessel), wert)
	return id if id >= 0 else _abgelehnt(&"klein_schreiben")


## true, solange eine Platztransaktion offen ist.
func schreibt() -> bool:
	var schreiber: PlatzSchreiber = _spielstand.platz_schreiber()
	return schreiber != null and schreiber.schreibt()


## Die Generation, unter der diese Sitzung schreibt: die des Platzschreibers, denn Laden und Gründung beanspruchen je eine
## neue und bauen ihn neu. Ohne Schreiber der Wert aus dem Konstruktor.
func generation() -> int:
	var schreiber: PlatzSchreiber = _spielstand.platz_schreiber()
	return schreiber.generation() if schreiber != null else _generation


## Gründet eine Welt; die Abschnitte tragen ihre Versionen aus [method PlatzVersionen.platz_bauen]. -1 ohne Gründung.
func welt_anlegen(abschnitte: Dictionary, kopf: PlatzKopf) -> int:
	if _gruendung == null:
		return _abgelehnt(&"welt_anlegen")
	_zuletzt_gebaut = _bauen(abschnitte)
	# Auf einer Kopie: Der übergebene Kopf bleibt unverändert.
	var eigener_kopf: PlatzKopf = PlatzKopf.new()
	eigener_kopf.spielzeit_s = kopf.spielzeit_s
	eigener_kopf.gruendungszeit_s = kopf.gruendungszeit_s
	eigener_kopf.schema_version = maxi(1, kopf.schema_version)
	eigener_kopf.regeldaten_version = kopf.regeldaten_version
	eigener_kopf.journal_basis = kopf.journal_basis
	return _gruendung.welt_anlegen(_zuletzt_gebaut, eigener_kopf)


# Ein Platz am Ereignisrand: die Abschnitte des Kerns plus `wert_lesen()` jeder angemeldeten Eigenabschnitt-Quelle unter
# ihrem Schlüssel und mit ihrer Version (ADR-0002 §15, „Ziehen statt Schieben“). Zwischenstände tragen keine Eigenabschnitte
# (ADR-0015 Lücke 4a, Regel 1) und laufen weiter direkt über [method _bauen].
func _platz_bauen(abschnitte: Dictionary) -> Dictionary:
	var eigene: Dictionary = _spielstand.eigenabschnitte_ziehen()
	if eigene.is_empty():
		return _bauen(abschnitte)
	var eingabe: Dictionary = abschnitte.duplicate()
	for schluessel: StringName in eigene:
		eingabe.erase(schluessel)
		eingabe[String(schluessel)] = eigene[schluessel]
	var versionen: Dictionary = _eigene.duplicate()
	versionen.merge(_spielstand.eigenabschnitt_versionen(), true)
	return _bauen(eingabe, versionen)


func _bauen(abschnitte: Dictionary, eigene_versionen: Variant = null) -> Dictionary:
	var module: Array[Fachsystem] = []
	if _module.is_valid():
		module = _module.call()
	var eingabe: Dictionary = abschnitte
	if _verwaltung_quelle.is_valid():
		eingabe = abschnitte.duplicate()
		var tabelle: Dictionary = {}
		for k: Variant in ["verwaltung", &"verwaltung"]:
			if eingabe.get(k) is Dictionary:
				tabelle = (eingabe[k] as Dictionary).duplicate(true)
				eingabe.erase(k)
		var eintraege: Dictionary = _verwaltung_quelle.call()
		for k: Variant in eintraege.keys():
			if not tabelle.has(k):
				tabelle[k] = eintraege[k]
		eingabe["verwaltung"] = tabelle
	return PlatzVersionen.platz_bauen(eingabe, module, _eigene if eigene_versionen == null else eigene_versionen as Dictionary)


func _auf_welt_angelegt(auftrag_id: int, ergebnis: StringName) -> void:
	if ergebnis == &"ok":
		_anbinden()
		_spielstand.welt_bestaetigt()
	welt_angelegt.emit(auftrag_id, ergebnis)
