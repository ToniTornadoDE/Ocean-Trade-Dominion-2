## Ladeweg des Produktionsstarts (einstieg/002, ADR-0002 §9, §15, ADR-0003 §2): verbindet [SpeicherBruecke],
## [LadePipeline] und [Spielstand]. [method SpeicherBruecke.laden_starten] ruft [method laden_starten]; die Pipeline
## liest die Plätze über den Adapter, der Spielstand wertet sie aus, und die Brücke meldet [signal SpeicherPort.geladen].
## Nur bei L1 erhalten die Eigenabschnitt-Quellen ihren Wert, unmittelbar vor dem Signal. Bei jedem anderen Code
## erhält keine Quelle etwas. Nicht Teil dieser Stelle: Gründung der neuen Welt und Schreiben (andere Stories).
class_name HostLaden
extends RefCounted

## Modul-Sicht auf ein Fachsystem für Schritt 5 der Pipeline; die Migration ist die Identität (die Systeme
## führen heute keine Migrationen, ihre Version ist 1 bis zur ersten Änderung).
class ModulAbschnitt extends AbschnittMigration.Fachabschnitt:
	var _modul: Fachsystem
	var _alle: Array[Fachsystem]

	## [param alle] sind die Module des Kerns; die Startzustand-Migration der KI liest daraus das Konto.
	func _init(modul: Fachsystem, alle: Array[Fachsystem] = []) -> void:
		_modul = modul
		_alle = alle

	## Schlüssel des Fachsystems.
	func schluessel() -> StringName:
		return _modul.schluessel()

	## Abschnittsversion des Fachsystems im Build.
	func version() -> int:
		return _modul.version()

	## Identität: Die Systeme führen heute keine Migrationen.
	func migrieren(_von_version: int, wert: Variant) -> Variant:
		return wert

	## Nur die KI-Reederei sieht für einen fehlenden Abschnitt eine Migration vor (ADR-0002 §8); alle anderen Systeme
	## scheitern ohne ihren Abschnitt.
	func startzustand_vorgesehen(schema_version: int) -> bool:
		var ki: KiReederei = _modul as KiReederei
		return ki != null and ki.startzustand_vorgesehen(schema_version)

	## Gilt für die KI nicht: Ihr Startzustand hängt am Abschnitt `wirtschaft`, es gilt nur [method startzustand_mit].
	func startzustand() -> Variant:
		return null

	## Startzustand der KI: nur Besitzer, deren Konto der migrierte Abschnitt `wirtschaft` hält. Fehlt dieser Abschnitt, ist
	## er unlesbar oder gibt es kein Wirtschaftsmodul, liefert die Methode `null` (die Migration scheitert); nur ein
	## fehlendes Konto ergibt "kein Eintrag".
	func startzustand_mit(abschnitte: Dictionary) -> Variant:
		var ki: KiReederei = _modul as KiReederei
		if ki == null:
			return null
		var wirtschaft: Wirtschaft = null
		for modul: Fachsystem in _alle:
			if modul is Wirtschaft:
				wirtschaft = modul as Wirtschaft
		var wert: Variant = abschnitte.get(Wirtschaft.SCHLUESSEL)
		if wirtschaft == null or not wert is Array:
			return null
		var besitzer: Variant = Wirtschaft.besitzer_aus_abschnitt(wert as Array, wirtschaft.version())
		if besitzer == null:
			return null
		return ki.startzustand_werte(besitzer)


var _spielstand: Spielstand
var _adapter: SpeicherAdapter
# Schwach, damit Brücke und Lader (die Brücke hält den Lader) keinen Referenzzyklus bilden.
var _bruecke: WeakRef
# Gehalten, bis `fertig` kam: Der Web-Adapter antwortet asynchron und hält die Pipeline sonst nicht am Leben.
var _pipeline: LadePipeline = null
var _module: Callable
var _quellen: Dictionary
var _fachabschnitte: Array[AbschnittMigration.Fachabschnitt] = []
var _pipeline_ergebnis: LadePipeline.Ergebnis = null
var _uhr: UhrPort = null
var _platz_frist_ms: int = 0
## Wie oft die Pipeline für diesen Start lief (Diagnose).
var laden_aufrufe: int = 0


## [param module] (`func() -> Array[Fachsystem]`) liefert die Module des Kerns beim Laden; [param quellen] bildet
## den Schlüssel (StringName) auf die [EigenabschnittQuelle] ab. Bindet sich an [param bruecke].
## [param uhr] und [param platz_frist_ms] braucht der Platzschreiber, den der Lader nach L1 baut (ADR-0003 §2: dieselbe
## Uhr wie der Kern); ohne Uhr baut er keinen.
func _init(spielstand: Spielstand, adapter: SpeicherAdapter, bruecke: SpeicherBruecke, module: Callable,
		quellen: Dictionary, uhr: UhrPort = null, platz_frist_ms: int = 0) -> void:
	_spielstand = spielstand
	_adapter = adapter
	_uhr = uhr
	_platz_frist_ms = platz_frist_ms
	_bruecke = weakref(bruecke)
	_module = module
	_quellen = quellen
	bruecke.lader_setzen(laden_starten)


## Die Fachabschnitte aus den Modulen des Kerns, wie sie die Ladereihenfolge in Schritt 5 nutzt (spielstand/050: Prüfen
## eines Importblocks).
func fachabschnitte() -> Array:
	var liste: Array[AbschnittMigration.Fachabschnitt] = []
	if _module.is_valid():
		var module: Array[Fachsystem] = _module.call()
		for modul: Fachsystem in module:
			liste.append(ModulAbschnitt.new(modul, module))
	return liste


## Die Eigenabschnitt-Quellen des Ladewegs (spielstand/050).
func quellen() -> Dictionary:
	return _quellen.duplicate()


## Hält die Pipeline bis zum Ergebnis; [code]true[/code], solange das Laden läuft.
func laeuft() -> bool:
	return _pipeline != null


## Der Stand für den Kern (`func() -> LadeStand`): bei L1 der gelesene Platz.
func stand_quelle() -> Callable:
	return stand


## Das Ergebnis der Pipeline (Schritte 1 bis 5); `null`, solange nichts kam. Diagnose und Tests.
func pipeline_ergebnis() -> LadePipeline.Ergebnis:
	return _pipeline_ergebnis


## Der [LadeStand] des letzten Ladens; leer, solange nichts gelesen wurde.
func stand() -> LadeStand:
	if _pipeline_ergebnis == null:
		return LadeStand.new()
	return _spielstand.lade_stand_bauen(_pipeline_ergebnis, _fachabschnitte)


## Läuft die Pipeline (Schritte 1 bis 5) und meldet das Ergebnis über die Brücke.
func laden_starten(_regeln: Regeldaten) -> void:
	laden_aufrufe += 1
	_pipeline_ergebnis = null
	var pipeline: LadePipeline = _spielstand.lade_pipeline_bauen(_adapter, RegeldatenPruefer.new())
	_pipeline = pipeline
	var fachabschnitte: Array[AbschnittMigration.Fachabschnitt] = []
	if _module.is_valid():
		var module: Array[Fachsystem] = _module.call()
		for modul: Fachsystem in module:
			fachabschnitte.append(ModulAbschnitt.new(modul, module))
	_fachabschnitte = fachabschnitte
	pipeline.abschnitte_setzen(fachabschnitte, _quellen)
	pipeline.fertig.connect(_auf_fertig)
	pipeline.starten()


func _auf_fertig(ergebnis: LadePipeline.Ergebnis) -> void:
	_pipeline_ergebnis = ergebnis
	_spielstand.laden_auswerten(ergebnis)
	var le: LadeErgebnis = _spielstand.lade_ergebnis_bauen(ergebnis)
	if le.code == &"L1" and ergebnis.migration != null:
		var werte: Dictionary = {}
		for schluessel: Variant in _quellen.keys():
			if schluessel != AbschnittMigration.SCHLUESSEL_PROGNOSE and ergebnis.migration.abschnitte.has(schluessel):
				werte[schluessel] = ergebnis.migration.abschnitte[schluessel]
		_spielstand.eigenabschnitte_uebernehmen(werte)
		_prognose_uebernehmen(ergebnis)
	if le.code == &"L1":
		_schreiber_bauen(ergebnis)
	var bruecke: SpeicherBruecke = _bruecke.get_ref() as SpeicherBruecke
	if bruecke != null:
		bruecke.geladen.emit(le)
	# Nicht mitten im eigenen Signal freigeben.
	_pipeline_freigeben.call_deferred()


## Die Ablage der Prognose liegt migriert in `verwaltung` (nicht als eigener Abschnitt) und gehört nicht zu den drei
## Eigenabschnitten des Spielstands; die Quelle erhält den Wert deshalb hier, nur bei L1, vor dem Signal.
func _prognose_uebernehmen(ergebnis: LadePipeline.Ergebnis) -> void:
	if not _quellen.has(AbschnittMigration.SCHLUESSEL_PROGNOSE):
		return
	var quelle: EigenabschnittQuelle = _quellen[AbschnittMigration.SCHLUESSEL_PROGNOSE]
	var verwaltung: Variant = ergebnis.migration.abschnitte.get(AbschnittMigration.SCHLUESSEL_VERWALTUNG)
	var inhalt: Variant = PrognoseAblageQuelle.inhalt_aus_verwaltung(verwaltung)
	quelle.laden(inhalt if inhalt != null else quelle.leer())


# Nach L1 baut der Lader Platzschreiber und Journal des Spielstands (ADR-0002 §9 Schritt 6, offen laut host/story-010),
# vor dem Signal `geladen`. Ohne sie lehnte der Kern jedes Spielerkommando mit `nicht_gesichert` ab. Der gewählte Platz
# trägt seine Sicherungsnummer, der andere gilt als ungültig: Die erste Sicherung überschreibt ihn mit der nächsten
# Nummer, der geladene Stand bleibt bis zur Bestätigung stehen. Die Log-Enden bleiben ungültig, gekürzt wird erst nach
# zwei bestätigten Plätzen (Regel 9).
func _schreiber_bauen(ergebnis: LadePipeline.Ergebnis) -> void:
	if _uhr == null or ergebnis.platz == null:
		return
	var nummer_a: int = SicherungRegeln.UNGUELTIG
	var nummer_b: int = SicherungRegeln.UNGUELTIG
	if String(ergebnis.platz.name) == LadePipeline.PLATZ_A:
		nummer_a = ergebnis.platz.sicherungsnummer
	else:
		nummer_b = ergebnis.platz.sicherungsnummer
	_spielstand.platz_schreiber_bauen(_adapter, _uhr, _platz_frist_ms, ergebnis.generation, nummer_a, nummer_b)
	_spielstand.journal_bauen(_adapter, ergebnis.generation, SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG)


func _pipeline_freigeben() -> void:
	_pipeline = null
