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

	func _init(modul: Fachsystem) -> void:
		_modul = modul

	## Schlüssel des Fachsystems.
	func schluessel() -> StringName:
		return _modul.schluessel()

	## Abschnittsversion des Fachsystems im Build.
	func version() -> int:
		return _modul.version()

	## Identität: Die Systeme führen heute keine Migrationen.
	func migrieren(_von_version: int, wert: Variant) -> Variant:
		return wert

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
## Wie oft die Pipeline für diesen Start lief (Diagnose).
var laden_aufrufe: int = 0


## [param module] (`func() -> Array[Fachsystem]`) liefert die Module des Kerns beim Laden; [param quellen] bildet
## den Schlüssel (StringName) auf die [EigenabschnittQuelle] ab. Bindet sich an [param bruecke].
func _init(spielstand: Spielstand, adapter: SpeicherAdapter, bruecke: SpeicherBruecke, module: Callable,
		quellen: Dictionary) -> void:
	_spielstand = spielstand
	_adapter = adapter
	_bruecke = weakref(bruecke)
	_module = module
	_quellen = quellen
	bruecke.lader_setzen(laden_starten)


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
			fachabschnitte.append(ModulAbschnitt.new(modul))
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


func _pipeline_freigeben() -> void:
	_pipeline = null
