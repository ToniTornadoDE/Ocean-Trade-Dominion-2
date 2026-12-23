## Der gelesene Stand, den der Spielstand dem Kern für die Schritte 7 bis 11 der Ladereihenfolge
## übergibt (ADR-0002 §9, Story 049). Reine Werteklasse ohne Verhalten.
##
## Die Form ist die kerneigene Entsprechung zu [code]PlatzFormat.Abschnitt[/code]; der Kern kennt den
## Spielstand nicht (Architekturscan). Die Wandlung aus dem Pipeline-Ergebnis leistet der Spielstand
## ([code]Spielstand.lade_stand_bauen[/code], spielstand/story-030).
class_name LadeStand
extends RefCounted


## Ein gelesener Abschnitt eines Systems: Version und Werte in Schreibreihenfolge.
class Abschnitt:
	extends RefCounted
	## Version, mit der der Abschnitt geschrieben wurde.
	var version: int = 0
	## Die Werte in der Reihenfolge des [AbschnittSchreiber].
	var werte: Array = []


	## Legt einen Abschnitt mit [param version_] und [param werte_] an.
	func _init(version_: int = 0, werte_: Array = []) -> void:
		version = version_
		werte = werte_


## Schlüssel des Systems (Text) auf [LadeStand.Abschnitt].
var abschnitte: Dictionary = {}
## Kopf des gewählten Platzes: Spielzeit, Regeldaten-Version, [code]journal_basis[/code].
var kopf: PlatzKopf = PlatzKopf.new()
## Erster Log-Index, den der Platz nicht mehr enthält.
var log_ende: int = 0
## Erster Log-Index, den das Log des Platzes noch enthält (GDD Regel 14, `log_beginn`); 0 bei vollem Log.
var log_beginn: int = 0
## Das Log des Platzes: genau [code]log_ende - log_beginn[/code] Kommandos, in Log-Index-Reihenfolge.
var log: Array[Kommando] = []
## Journal-Einträge aus Schritt 6; sie wirken erst nach dem Wechsel nach Nachholen.
var eintraege: Array[JournalWiedergabe.Eintrag] = []
## [code]func(log_index: int) -> void[/code]: Löschweg für beschädigte Einträge; darf leer sein.
var loeschen_ab: Callable = Callable()
## [code]func(lauf: EreignisLauf) -> void[/code]: reiht die gespeicherten Termine ein; darf leer sein.
## VORLÄUFIG, bis die Warteschlange im Platz steht.
var termine: Callable = Callable()
## Fehlerzähler E aus dem Abschnitt `kern`; -1 heißt: nicht gesetzt, E bleibt unberührt.
var fehler_wert: int = -1
## Besitz-Zähler aus dem Abschnitt `kern`; null heißt: nicht gesetzt, der Kern beginnt mit frischen Zählern.
var besitz: Besitz = null
## Warteschlange (Termine) aus dem Abschnitt `kern`; null heißt: nicht gesetzt, der Kern beginnt leer.
## Der Kern schreibt den Abschnitt `kern` ([KernAbschnitt], Story spielstand/044); fehlt er in einem älteren
## Platz, bleiben diese drei Felder ungesetzt und der Kern beginnt frisch.
var schlange: EreignisWarteschlange = null
## Welt-Seed aus dem Abschnitt `kern` (ab Version 3); -1 heißt: nicht gesetzt, der Seed des Kerns bleibt.
var welt_seed: int = -1
## Zufallszustand aus dem Abschnitt `kern` (ab Version 3); null heißt: nicht gesetzt, der Zufall beginnt frisch.
var zufall: ZufallZustand = null
## Fensterdaten des Nachweises aus dem Platz (Wertbaum, siehe [method NachweisPort.fensterdaten_lesen]); null
## heißt: nicht gesetzt. Der Kern gibt sie bei unveränderter Regeldaten-Version an
## [method NachweisPort.zuruecksetzen], bei geänderter gibt er null weiter. Der Spielstand füllt das Feld
## ([code]Spielstand.lade_stand_bauen[/code]).
var fensterdaten: Variant = null
## Fensterzustand des Kerns aus dem Abschnitt `fenster` (Version 2, Eintrag `kern`): `[t_z, max_s,
## letzter_eingriff_s, t_ende]`, leer ohne offenes Fenster (siehe [method Fenster.zustand_lesen]).
var fenster_kern: Array = []
## Zwischenstand-Datensätze des geladenen Standes: t_z -> PackedByteArray (Datenprüfsumme geprüft, ADR-0015 Regel 4).
## Ein Datensatz mit falscher Prüfsumme fehlt.
var zwischenstaende: Dictionary = {}
## Versuchsmarken aus klein, je Auftrag [t_z, eingriff_id, versuche]; leer ohne Marke (ADR-0015 Regel 4).
var kontroll_versuche: Array[PackedInt64Array] = []
## Wartende Kommandos eines Zwischenstand-Datensatzes aus dem Abschnitt `kern` (Wertbaum-Zeilen, ADR-0015 Regel 9).
var wartende_kommandos: Array = []
## `besuch_log_beginn` eines Zwischenstand-Datensatzes aus dem Abschnitt `kern`; -1 heißt: nicht gesetzt.
var besuch_log_beginn: int = -1
## Eintrag `kontrolle` des Abschnitts `fenster` (Version 3): Zwischenstände, Aufträge und Fensterenden der
## [KontrollVerwaltung] als Wertbaum (siehe [method KontrollVerwaltung.verwaltung_lesen]); leer bei einem Platz der Version 2.
var fenster_kontrolle: Dictionary = {}
## [code]func(bytes: PackedByteArray) -> LadeStand[/code]: dekodiert einen Zwischenstand-Datensatz aus [member zwischenstaende]
## (null, wenn er nicht lesbar ist). Der Spielstand bindet ihn; der Kern kennt das Platzformat nicht. Darf leer sein.
var zwischenstand_lesen: Callable = Callable()
