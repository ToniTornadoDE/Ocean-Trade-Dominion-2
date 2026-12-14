## Testhilfe (Story spielstand/047, AC-B6): schreibt Abschnitt `log` und die Log-Grenzen im Abschnitt `kern`
## in die Migrationsergebnisse, damit [method Spielstand.lade_stand_bauen] den Stand wie im Betrieb baut,
## statt dass ein Test `LadeStand.log` von Hand setzt.
class_name LogAbschnittHilfe
extends RefCounted


## Setzt in [param ergebnis] den Abschnitt `log` mit den ersten [param log_ende] Kommandos aus
## [param kommandos] und die Grenzen `log_ende` und `log_beginn` 0 im Abschnitt `kern`.
static func einsetzen(ergebnis: LadePipeline.Ergebnis, kommandos: Array[Kommando], log_ende: int) -> void:
	var log: KommandoLog = KommandoLog.new()
	for i: int in log_ende:
		log.anhaengen(KommandoLog.kopiere_kommando(kommandos[i]))
	ergebnis.migration.abschnitte[Kern.LOG_SCHLUESSEL] = log.als_wertbaum()
	grenzen_setzen(ergebnis, log_ende, 0)


## Schreibt `log_ende` und `log_beginn` in den Abschnitt `kern` von [param ergebnis].
static func grenzen_setzen(ergebnis: LadePipeline.Ergebnis, log_ende: int, log_beginn: int) -> void:
	var kern: KernAbschnitt = KernAbschnitt.lesen(ergebnis.migration.abschnitte[KernAbschnitt.SCHLUESSEL] as Array)
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	KernAbschnitt.schreiben(schreiber, kern.fehler_wert, kern.besitz, kern.schlange, log_ende, log_beginn)
	ergebnis.migration.abschnitte[KernAbschnitt.SCHLUESSEL] = schreiber.werte()
