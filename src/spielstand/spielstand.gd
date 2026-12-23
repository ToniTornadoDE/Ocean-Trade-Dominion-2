## Spielstand: setzt den SpeicherPort um (ADR-0002). Diese Datei trägt bisher die
## Anmeldung der Eigenabschnitt-Quellen (Story 009); Platzbau und Laden folgen in
## späteren Stories und rufen `eigenabschnitte_ziehen` und `eigenabschnitte_uebernehmen`.
class_name Spielstand
extends RefCounted

## Die drei reservierten Schlüssel, die nie über den Kern gehen (ADR-0002 §15).
const EIGENE_SCHLUESSEL: Array[StringName] = [&"einstieg", &"logbuch", &"messung"]

## Alle reservierten Schlüssel; kein Fachsystem darf einen davon anmelden (Spielstand AC-13).
const RESERVIERTE_SCHLUESSEL: Array[StringName] = [
	&"log", &"verwaltung", &"messung", &"einstieg", &"logbuch",
]

var _quellen: Dictionary = {}  # StringName -> EigenabschnittQuelle
var _reihenfolge: Array[StringName] = []
var _anmeldefehler: PackedStringArray = PackedStringArray()
var _schreiber: PlatzSchreiber = null
var _zwischenstand_schreiber: ZwischenstandSchreiber = null
var _sichtbare_zeit_ms: int = 0
var _frist_bild_max_ms: int = -1
# `zwischenstand_max` der Regeldaten für jede Ladepipeline; 0 lässt ihren Vorschlagswert.
var _zwischenstand_max: int = 0
# Verläufe je Fenster nach den Regeldaten; 0 lässt den Vorschlagswert der Ladepipeline.
var _verlaeufe_je_fenster: int = 0
var _zaehler: AuftragsZaehler = AuftragsZaehler.new()
var _journal: Journal = null
var _ohne_speicher: bool = false
var _gesperrt: bool = false
var _laden_gescheitert: bool = false
var _speicher_voll: bool = false
var _ersetzen_sperre: bool = false


## Meldet eine Quelle an; der Host tut das vor `laden_starten`. Ein anderer Schlüssel als
## die drei eigenen oder eine zweite Quelle für denselben Schlüssel ist ein Programmfehler:
## Sie wird nicht angenommen und der Fehler in `anmeldefehler()` vermerkt.
func eigenabschnitt_anmelden(quelle: EigenabschnittQuelle) -> void:
	var schluessel: StringName = quelle.schluessel()
	if not EIGENE_SCHLUESSEL.has(schluessel):
		_anmeldefehler.append("Schlüssel '%s' ist kein Eigenabschnitt" % schluessel)
		return
	if _quellen.has(schluessel):
		_anmeldefehler.append("Zweite Quelle für Schlüssel '%s'" % schluessel)
		return
	_quellen[schluessel] = quelle
	_reihenfolge.append(schluessel)


## Baut die Ladepipeline für Schritte 1 bis 3 (Story 010) über [param adapter] und dem Port
## zur Regeldaten-Prüfung. Der Aufrufer verbindet [signal LadePipeline.fertig] und ruft `starten()`.
func lade_pipeline_bauen(adapter: SpeicherAdapter, pruefer: RegeldatenPruefer) -> LadePipeline:
	var pipeline: LadePipeline = LadePipeline.new(adapter, pruefer)
	if _zwischenstand_max > 0:
		pipeline.zwischenstand_max_setzen(_zwischenstand_max)
	if _verlaeufe_je_fenster > 0:
		pipeline.verlaeufe_je_fenster_setzen(_verlaeufe_je_fenster)
	return pipeline


## Setzt `zwischenstand_max` (Regeldaten, ADR-0015 Regel 7) für jede später gebaute Ladepipeline.
func zwischenstand_max_setzen(wert: int) -> void:
	_zwischenstand_max = wert


## Setzt die Höchstzahl der Kontrollverläufe eines Fensters (Regeldaten) für jede später gebaute Ladepipeline.
func verlaeufe_je_fenster_setzen(wert: int) -> void:
	_verlaeufe_je_fenster = wert


## Der Host meldet je Iteration den Stand seines Zählers sichtbarer Zeit (ADR-0003 §6,
## Nachtrag V7), vor der Scheibe des Kerns. Der Spielstand merkt sich den Stand, wenn eine
## Platztransaktion beginnt, und vergleicht ihn mit `platz_frist_ms`.
func sichtbare_zeit_setzen(ms: int) -> void:
	_sichtbare_zeit_ms = ms
	if _schreiber != null:
		_schreiber.sichtbare_zeit_setzen(ms)


## Setzt `frist_bild_max_ms` (Klasse B): So viele ms zählt eine Meldung der sichtbaren Zeit höchstens auf
## `platz_frist_ms` (ADR-0003 §6, Nachtrag „Lange Bilder“). Gilt für den jetzigen und jeden späteren Platzschreiber;
## ohne Aufruf zählt jede Meldung voll.
func frist_bild_max_setzen(ms: int) -> void:
	_frist_bild_max_ms = ms
	if _schreiber != null:
		_schreiber.bild_max_setzen(ms)


## Legt den Platzschreiber an (nach dem Laden bekannt: Generation und Sicherungsnummern der
## Plätze, [constant SicherungRegeln.UNGUELTIG] für einen ungültigen Platz). Ersetzt einen
## früheren Schreiber.
func platz_schreiber_bauen(adapter: SpeicherAdapter, uhr: UhrPort, platz_frist_ms: int,
		generation: int, nummer_a: int, nummer_b: int) -> PlatzSchreiber:
	_schreiber = PlatzSchreiber.new(adapter, uhr, platz_frist_ms, generation, nummer_a, nummer_b,
			1, _zaehler)
	_schreiber.bild_max_setzen(_frist_bild_max_ms)
	_schreiber.sichtbare_zeit_setzen(_sichtbare_zeit_ms)
	_schreiber.geschrieben.connect(_on_platz_geschrieben)
	if _zwischenstand_schreiber != null:
		_zwischenstand_schreiber.trennen()
	_zwischenstand_schreiber = ZwischenstandSchreiber.new(adapter, uhr, generation, _zaehler, _schreiber)
	_sperre_anwenden()
	return _schreiber


## Der Platzschreiber; null, bevor [method platz_schreiber_bauen] lief.
func platz_schreiber() -> PlatzSchreiber:
	return _schreiber


## Der Schreiber der Zwischenstand-Datensätze und der Versuchsmarke (ADR-0015); null, bevor [method platz_schreiber_bauen] lief.
func zwischenstand_schreiber() -> ZwischenstandSchreiber:
	return _zwischenstand_schreiber


## Der Zähler der Auftrags-IDs; er lebt so lang wie der Spielstand (Story 013).
func auftraege() -> AuftragsZaehler:
	return _zaehler


## Legt das Journal an (Story 013) und verbindet es mit dem Platzschreiber, falls einer da ist.
## [param ende_a] und [param ende_b] sind die Log-Enden der geladenen Plätze
## ([constant SicherungRegeln.UNGUELTIG] für einen ungültigen Platz). Ersetzt ein früheres Journal.
func journal_bauen(adapter: SpeicherAdapter, generation: int, ende_a: int, ende_b: int,
		eintraege_max: int = Journal.EINTRAEGE_MAX_VORSCHLAG) -> Journal:
	_journal = Journal.new(adapter, _zaehler, generation, _schreiber, ende_a, ende_b, eintraege_max)
	_journal.angehaengt.connect(_on_eintrag_angehaengt)
	_journal.gekuerzt.connect(_on_journal_gekuerzt)
	_sperre_anwenden()
	return _journal


## Das Journal; null, bevor [method journal_bauen] lief.
func journal() -> Journal:
	return _journal


## Wertet das Ergebnis der Ladepipeline für die Zustände aus (Story 022, ADR-0002 §4, §17):
## Beanspruchen gescheitert (zweimal, [member LadePipeline.Ergebnis.ursache]) ergibt „Ohne
## Speicher“, `woanders_geoeffnet` ergibt „Gesperrt“, jedes andere Scheitern „Laden gescheitert“;
## in allen drei Fällen schreibt der Spielstand weder Plätze noch Journal-Einträge. [constant
## LadePipeline.Status.GEWAEHLT] und [constant LadePipeline.Status.LEER] ändern nichts. Ohne
## Speicher und Gesperrt verlässt nur ein Neuladen.
func laden_auswerten(ergebnis: LadePipeline.Ergebnis) -> void:
	match ergebnis.status:
		LadePipeline.Status.GEWAEHLT, LadePipeline.Status.LEER:
			return
		LadePipeline.Status.BEANSPRUCHEN_GESCHEITERT:
			if ergebnis.adapter_ergebnis == &"woanders_geoeffnet":
				_gesperrt = true
			else:
				_ohne_speicher = true
		_:
			_laden_gescheitert = true
	_sperre_anwenden()


## Nach einer bestätigten neuen Welt verlässt „Laden gescheitert“ seinen Zustand (GDD: → Bereit).
## „Ohne Speicher“ und „Gesperrt“ bleiben bis zum Neuladen.
func welt_bestaetigt() -> void:
	_laden_gescheitert = false
	_sperre_anwenden()


## Der Sicherungsstatus für die Darstellung ([SpeicherStatus]). „Laden gescheitert“ hat keinen
## eigenen Wert; die Anzeige liest dafür [method schreiben_gesperrt] und das Ladeergebnis.
func status() -> SpeicherStatus.Wert:
	var nicht_gesichert: bool = _schreiber != null and _schreiber.nicht_gesichert()
	return SpeicherStatus.auswerten(_ohne_speicher, _gesperrt, _speicher_voll, nicht_gesichert)


## Das Ersetzen nach Import hat begonnen (Regel 17, AC-33): Platz und Journal nehmen nichts mehr an, bis der Host
## neu lädt; der Kern lehnt dann jedes Spielerkommando mit `nicht_gesichert` ab. Die Sperre ändert
## [method schreiben_gesperrt] und den Status nicht, damit das Ersetzen selbst weiterschreiben kann.
func ersetzen_sperren() -> void:
	_ersetzen_sperre = true
	_sperre_anwenden()


## Hebt die Sperre des Ersetzens auf, wenn es ohne Neuladen endet (der erste Platz scheiterte, die alte Welt gilt weiter).
func ersetzen_freigeben() -> void:
	_ersetzen_sperre = false
	_sperre_anwenden()


## Gilt die Sperre des Ersetzens ([method ersetzen_sperren])?
func ersetzen_gesperrt() -> bool:
	return _ersetzen_sperre


## Schreibt der Spielstand gerade weder Plätze noch Journal-Einträge (Ohne Speicher, Gesperrt,
## Laden gescheitert)? Der Export bleibt davon unberührt.
func schreiben_gesperrt() -> bool:
	return _ohne_speicher or _gesperrt or _laden_gescheitert


## Programmfehler der Anmeldung; nicht leer heißt: der Start muss scheitern.
func anmeldefehler() -> PackedStringArray:
	return _anmeldefehler


## Zieht `wert_lesen()` jeder angemeldeten Quelle und liefert tiefe Kopien unter ihren
## Schlüsseln, in Reihenfolge der Anmeldung. Ändert keinen Zustand der Quellen.
func eigenabschnitte_ziehen() -> Dictionary:
	var werte: Dictionary = {}
	for schluessel: StringName in _reihenfolge:
		var quelle: EigenabschnittQuelle = _quellen[schluessel]
		werte[schluessel] = _tief_kopieren(quelle.wert_lesen())
	return werte


## Version jeder angemeldeten Quelle unter ihrem Schlüssel (als Text), für die Versionen der Eigenabschnitte im Platz
## ([method PlatzVersionen.platz_bauen], ADR-0002 §15).
func eigenabschnitt_versionen() -> Dictionary:
	var versionen: Dictionary = {}
	for schluessel: StringName in _reihenfolge:
		versionen[String(schluessel)] = (_quellen[schluessel] as EigenabschnittQuelle).version()
	return versionen


## Gibt jeder angemeldeten Quelle ihren geprüften Wert (`laden(wert)`), in Reihenfolge der
## Anmeldung. Nur nach gelungenem Laden aufrufen; fehlt ein Schlüssel, bleibt die Quelle unberührt.
func eigenabschnitte_uebernehmen(werte: Dictionary) -> void:
	for schluessel: StringName in _reihenfolge:
		if werte.has(schluessel):
			var quelle: EigenabschnittQuelle = _quellen[schluessel]
			quelle.laden(_tief_kopieren(werte[schluessel]))


## Zieht `neue_welt_wert()` jeder angemeldeten Quelle und liefert sie als
## [PlatzFormat.Abschnitt] mit der Version der Quelle, in Reihenfolge der Anmeldung (Story 021,
## ADR-0002 §16). Ändert keinen Zustand der Quellen.
func neue_welt_abschnitte() -> Dictionary:
	var abschnitte: Dictionary = {}
	for schluessel: StringName in _reihenfolge:
		var quelle: EigenabschnittQuelle = _quellen[schluessel]
		abschnitte[schluessel] = PlatzFormat.Abschnitt.new(quelle.version(),
				_tief_kopieren(quelle.neue_welt_wert()))
	return abschnitte


## Wandelt das Ergebnis der Ladepipeline in das [LadeErgebnis] für den Kern (Story 030, ADR-0002 §9, §17).
## L1 gilt bei gewähltem Platz; dort tragen [member LadeErgebnis.eintraege_fehlen],
## [member LadeErgebnis.zuletzt_aktiv] und [member LadeErgebnis.zielzeit] die Werte der Pipeline.
## Leer ergibt L2, neuere Version L4, Migration L5, beide Plätze ungültig L6, ungültige Regeldaten L7,
## fehlender oder nicht beanspruchbarer Speicher L10 mit Grund `nicht_verfuegbar`. Zwei Fälle haben
## keinen Code in Einstieg Regel 2 (Story 045, bis das GDD nachzieht): `woanders_geoeffnet` ergibt L11
## (Gesperrt) und `lesen_gescheitert` L12 (Laden gescheitert), jeweils mit dem Grund gleichen Namens.
func lade_ergebnis_bauen(ergebnis: LadePipeline.Ergebnis) -> LadeErgebnis:
	var le: LadeErgebnis = LadeErgebnis.new()
	le.ursache = ergebnis.ursache
	match ergebnis.status:
		LadePipeline.Status.GEWAEHLT:
			le.code = &"L1"
			le.eintraege_fehlen = ergebnis.eintraege_fehlen()
			le.import_geladen = ergebnis.import_geladen()
			le.zuletzt_aktiv = ergebnis.zuletzt_aktiv
			le.zielzeit = ergebnis.zielzeit
		LadePipeline.Status.LEER:
			le.code = &"L2"
		LadePipeline.Status.BITTE_AKTUALISIEREN:
			le.code = &"L4"
			le.grund = &"bitte_aktualisieren"
		LadePipeline.Status.MIGRATION_GESCHEITERT:
			le.code = &"L5"
			le.grund = &"migration_gescheitert"
		LadePipeline.Status.BESCHAEDIGT:
			le.code = &"L6"
			le.grund = &"beide_plaetze_ungueltig"
		LadePipeline.Status.REGELDATEN_UNGUELTIG:
			le.code = &"L7"
			le.grund = &"spieldaten_beschaedigt"
		LadePipeline.Status.BEANSPRUCHEN_GESCHEITERT:
			if ergebnis.adapter_ergebnis == &"woanders_geoeffnet":
				le.code = &"L11"
				le.grund = &"woanders_geoeffnet"
			else:
				le.code = &"L10"
				le.grund = &"nicht_verfuegbar"
		LadePipeline.Status.LESEN_GESCHEITERT:
			le.code = &"L12"
			le.grund = &"lesen_gescheitert"
	return le


## Wandelt den gewählten, migrierten Platz in den [LadeStand] für die Schritte 7 bis 11 (Story 030).
## Nur Fachabschnitte gehen hinein, mit der Build-Version aus [member LadePipeline.Ergebnis.versionen];
## `verwaltung` und die Eigenabschnitte bleiben beim Spielstand. Der Kopf trägt Spielzeit, Gründungszeit,
## Regeldaten-Version und `journal_basis`. Der Abschnitt `log` füllt `log`, `log_beginn` und `log_ende`
## ([LogAbschnittLeser], Story 046); die Einträge des Journals (Schritt 6)
## wählt [method JournalLeser.auswaehlen]. Ohne Platz oder ohne Migration:
## leerer Stand.
func lade_stand_bauen(ergebnis: LadePipeline.Ergebnis,
		fachabschnitte: Array[AbschnittMigration.Fachabschnitt] = []) -> LadeStand:
	var stand: LadeStand = LadeStand.new()
	if ergebnis.platz == null:
		return stand
	stand.kopf.spielzeit_s = ergebnis.platz.spielzeit
	stand.kopf.gruendungszeit_s = ergebnis.platz.gruendungszeit
	stand.kopf.schema_version = ergebnis.platz.schema_version
	stand.kopf.regeldaten_version = ergebnis.platz.regeldaten_version
	stand.kopf.journal_basis = ergebnis.platz.journal_basis
	if ergebnis.migration == null:
		return stand
	LogAbschnittLeser.uebernehmen(ergebnis.migration.abschnitte.get(Kern.LOG_SCHLUESSEL), stand)
	_kern_uebernehmen(ergebnis, stand)
	# Erst jetzt steht `log_ende` fest (Abschnitt `kern` vor Abschnitt `log`).
	stand.eintraege = JournalLeser.auswaehlen(ergebnis.journal, stand.log_ende, stand.kopf.journal_basis)
	var fenster: Variant = ergebnis.migration.abschnitte.get(Kern.FENSTER_SCHLUESSEL)
	if fenster is Dictionary:
		var kern_zustand: Variant = (fenster as Dictionary).get("kern")
		if kern_zustand is Array:
			stand.fenster_kern = (kern_zustand as Array).duplicate(true)
		var nachweis_daten: Variant = (fenster as Dictionary).get("nachweis")
		if nachweis_daten is Dictionary:
			stand.fensterdaten = _tief_kopieren(nachweis_daten)
		var kontrolle: Variant = (fenster as Dictionary).get("kontrolle")
		if kontrolle is Dictionary:
			stand.fenster_kontrolle = (kontrolle as Dictionary).duplicate(true)
	if not fachabschnitte.is_empty():
		stand.zwischenstand_lesen = zwischenstand_dekodieren.bind(fachabschnitte)
	stand.zwischenstaende = ergebnis.zwischenstaende.duplicate()
	stand.kontroll_versuche = ergebnis.kontroll_versuche.duplicate()
	for schluessel: Variant in ergebnis.versionen.keys():
		if not ergebnis.migration.abschnitte.has(schluessel):
			continue
		var wert: Variant = ergebnis.migration.abschnitte[schluessel]
		var werte: Array = (wert as Array).duplicate(true) if wert is Array else []
		stand.abschnitte[String(schluessel)] = LadeStand.Abschnitt.new(
				ergebnis.versionen[schluessel] as int, werte)
	return stand


## Dekodiert einen Zwischenstand-Datensatz ([param bytes], Platzformat) in einen [LadeStand] (ADR-0015 Lücke 4, Regel 4):
## Prüfen ([method LadePipeline.platz_pruefen]), Abschnitte zerlegen und migrieren ([method AbschnittMigration.ausfuehren]),
## dann dieselbe Füllung wie [method lade_stand_bauen]. Gibt null zurück, wenn der Datensatz nicht lesbar ist. Der Kern
## ruft ihn über [member LadeStand.zwischenstand_lesen] (`.bind(fachabschnitte)` gesetzt von [method lade_stand_bauen]).
func zwischenstand_dekodieren(bytes: PackedByteArray,
		fachabschnitte: Array[AbschnittMigration.Fachabschnitt]) -> LadeStand:
	var platz: LadePipeline.GelesenerPlatz = LadePipeline.platz_pruefen(&"zwischenstand", bytes)
	if platz == null:
		return null
	var migration: AbschnittMigration.Ergebnis = AbschnittMigration.ausfuehren(platz, fachabschnitte, _quellen)
	if migration.status != AbschnittMigration.Status.OK:
		return null
	var ergebnis: LadePipeline.Ergebnis = LadePipeline.Ergebnis.new()
	ergebnis.platz = platz
	ergebnis.migration = migration
	for fach: AbschnittMigration.Fachabschnitt in fachabschnitte:
		ergebnis.versionen[fach.schluessel()] = fach.version()
	return lade_stand_bauen(ergebnis)


# Füllt `fehler_wert`, `besitz`, `schlange`, `welt_seed` und `zufall` aus dem Abschnitt `kern`. Fehlt er (älterer Platz), bleiben die
# Felder unberührt. Die Migration hat den Abschnitt schon geprüft; ein Fehler hier bleibt trotzdem unberührt.
func _kern_uebernehmen(ergebnis: LadePipeline.Ergebnis, stand: LadeStand) -> void:
	var wert: Variant = ergebnis.migration.abschnitte.get(KernAbschnitt.SCHLUESSEL)
	if not wert is Array:
		return
	var kern: KernAbschnitt = KernAbschnitt.lesen(wert as Array)
	if kern == null:
		return
	stand.fehler_wert = kern.fehler_wert
	if kern.log_ende >= 0:
		stand.log_ende = kern.log_ende
		stand.log_beginn = kern.log_beginn
	stand.besitz = kern.besitz
	stand.schlange = kern.schlange
	stand.welt_seed = kern.welt_seed
	stand.zufall = kern.zufall
	stand.wartende_kommandos = kern.kommandos
	stand.besuch_log_beginn = kern.besuch_log_beginn


## Prüft die Schlüssel, die Fachsysteme anmelden (Build-Prüfung, Spielstand AC-13).
## Liefert die verbotenen Schlüssel; leer heißt: bestanden.
static func reservierte_schluessel_finden(fachsystem_schluessel: Array[StringName]) -> Array[StringName]:
	var treffer: Array[StringName] = []
	for schluessel: StringName in fachsystem_schluessel:
		if RESERVIERTE_SCHLUESSEL.has(schluessel) and not treffer.has(schluessel):
			treffer.append(schluessel)
	return treffer


func _sperre_anwenden() -> void:
	var gesperrt: bool = schreiben_gesperrt() or _ersetzen_sperre
	if _schreiber != null:
		_schreiber.gesperrt = gesperrt
	if _journal != null:
		_journal.gesperrt = gesperrt


func _ergebnis_vermerken(ergebnis: StringName) -> void:
	if ergebnis == &"woanders_geoeffnet":
		_gesperrt = true
		_sperre_anwenden()
	elif ergebnis == &"speicher_voll":
		_speicher_voll = true


func _on_platz_geschrieben(_auftrag_id: int, ergebnis: StringName) -> void:
	if ergebnis == &"ok":
		_speicher_voll = false
	_ergebnis_vermerken(ergebnis)


func _on_eintrag_angehaengt(_auftrag_id: int, _log_index: int, ergebnis: StringName) -> void:
	_ergebnis_vermerken(ergebnis)


func _on_journal_gekuerzt(_auftrag_id: int, _log_ende: int, ergebnis: StringName) -> void:
	_ergebnis_vermerken(ergebnis)


static func _tief_kopieren(wert: Variant) -> Variant:
	if wert is Array or wert is Dictionary:
		return wert.duplicate(true)
	return wert
