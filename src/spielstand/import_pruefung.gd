## Ergebnis der Importprüfung und die Prüfung selbst (GDD spielstand.md Regel 16; ADR-0002 §13;
## Story 018).
##
## Reine Byte-Logik auf einer Kopie: Die Prüfung prüft Kennung, Formatversion, Länge und
## Datenprüfsumme des Blocks, zerlegt ihn, lädt den Platz über die Schritte 4 und 5 der
## Ladereihenfolge auf einer Kopie und vergleicht ihn mit dem lokalen Stand. Sie schreibt nie,
## weder in einen Adapter noch in den lokalen Stand. Das Ersetzen gehört zu Story 019, die
## Anzeige der Meldungen zu Story 039; hier sind „Export zuerst anbieten“, „älter“ und
## „Schon geladen“ nur Zustände dieses Rückgabewerts.
class_name ImportPruefung
extends RefCounted

## Versatz der Blocklänge im Kopf von `LWEX` (Kennung 4 Byte, Formatversion 8 Byte; ADR-0002 §13).
const _OFFSET_BLOCKLAENGE: int = 12
## Versatz der Platzlänge im Kopf von `LWEX`.
const _OFFSET_PLATZLAENGE: int = 28
## Versatz der Anzahl der Journal-Einträge im Kopf von `LWEX`.
const _OFFSET_ANZAHL: int = 36

## Warum die Prüfung endete.
enum Grund {
	## Der Block ist gültig und geladen; der Vergleich gilt.
	OK,
	## Kennung, Länge, Datenprüfsumme oder Inhalt stimmen nicht („Datei beschädigt“).
	DATEI_BESCHAEDIGT,
	## Der Block oder ein Abschnitt stammt aus einem neueren Build („Bitte aktualisieren“).
	BITTE_AKTUALISIEREN,
	## Der Block ist ein Rohexport (`LWRO`) und lässt sich nicht importieren.
	ROHEXPORT,
	## Eine Abschnittsmigration auf der Kopie scheiterte.
	MIGRATION_GESCHEITERT,
	## Der Block ist bytegleich zum Export, den das Gerät jetzt erzeugte („Schon geladen“).
	SCHON_GELADEN,
}

## Warum die Prüfung endete.
var grund: Grund = Grund.DATEI_BESCHAEDIGT
## Der geprüfte Block (für Story 019); leer, wenn die Prüfung scheiterte.
var block: PackedByteArray = PackedByteArray()
## Der gelesene Platz des Blocks; null, wenn die Prüfung scheiterte.
var platz: LadePipeline.GelesenerPlatz = null
## Die Journal-Einträge des Blocks, unverändert, in Blockreihenfolge.
var eintraege: Array[PackedByteArray] = []
## Die auf der Kopie migrierten Abschnitte; nur bei Erfolg gefüllt.
var abschnitte: Dictionary = {}
## Gibt es einen lokalen Stand? Falsch heißt: Der Import lädt ohne Rückfrage.
var lokal_vorhanden: bool = false
## Spielzeit des Importstands in Sekunden.
var import_spielzeit: int = 0
## Spielzeit der Gründung des Importstands; 0 heißt „unbekannt“, auch bei einem alten Export vor dem ersten Laden.
var import_gruendungszeit: int = 0
## Sicherungszeit des Importstands; 0 heißt „unbekannt“.
var import_sicherungszeit: int = 0
## Spielzeit des lokalen Stands; nur bei [member lokal_vorhanden].
var lokal_spielzeit: int = 0
## Spielzeit der Gründung des lokalen Stands; 0 heißt „unbekannt“.
var lokal_gruendungszeit: int = 0
## Sicherungszeit des lokalen Stands; 0 heißt „unbekannt“.
var lokal_sicherungszeit: int = 0
## Trägt der Importstand die frühere Sicherungszeit? Bei gleicher Zeit falsch.
var import_aelter: bool = false
## Trägt der lokale Stand die frühere Sicherungszeit? Bei gleicher Zeit falsch.
var lokal_aelter: bool = false


## Hat die Prüfung den Block angenommen (auch als „Schon geladen“ ist er gültig)?
func gueltig() -> bool:
	return grund == Grund.OK or grund == Grund.SCHON_GELADEN


## Bietet der Vergleich zuerst den Export des lokalen Stands an?
func export_zuerst_anbieten() -> bool:
	return grund == Grund.OK and lokal_vorhanden


## Darf der Nutzer den lokalen Stand ersetzen? Beim bytegleichen Block nicht (Story 019).
func ersetzen_erlaubt() -> bool:
	return grund == Grund.OK


## Lädt der Import ohne Rückfrage (kein lokaler Stand)?
func ohne_rueckfrage() -> bool:
	return grund == Grund.OK and not lokal_vorhanden


## Prüft [param block] gegen den Stand von [param lokal]. [param fachabschnitte] und
## [param quellen] sind dieselben Ports wie bei [method LadePipeline.abschnitte_setzen]
## (Schritt 5); ohne sie gilt jeder Abschnitt als unbekannt.
static func pruefen(block_: PackedByteArray, lokal: SpielstandExport,
		fachabschnitte: Array[AbschnittMigration.Fachabschnitt], quellen: Dictionary) -> ImportPruefung:
	var ergebnis: ImportPruefung = ImportPruefung.new()
	var zerlegt: _Zerlegt = _zerlegen(block_, ergebnis)
	if zerlegt == null:
		return ergebnis
	if FormatMigration.ist_neuer(zerlegt.platz_bytes):
		ergebnis.grund = Grund.BITTE_AKTUALISIEREN
		return ergebnis
	var platz_: LadePipeline.GelesenerPlatz = LadePipeline.platz_pruefen(&"A", zerlegt.platz_bytes)
	if platz_ == null:
		ergebnis.grund = Grund.DATEI_BESCHAEDIGT
		return ergebnis
	var migration: AbschnittMigration.Ergebnis = AbschnittMigration.ausfuehren(platz_, fachabschnitte, quellen)
	if migration.status == AbschnittMigration.Status.BITTE_AKTUALISIEREN:
		ergebnis.grund = Grund.BITTE_AKTUALISIEREN
		return ergebnis
	if migration.status == AbschnittMigration.Status.MIGRATION_GESCHEITERT:
		ergebnis.grund = Grund.MIGRATION_GESCHEITERT
		return ergebnis
	if migration.status != AbschnittMigration.Status.OK:
		ergebnis.grund = Grund.DATEI_BESCHAEDIGT
		return ergebnis
	ergebnis.block = block_.duplicate()
	ergebnis.platz = platz_
	ergebnis.eintraege = zerlegt.eintraege
	ergebnis.abschnitte = migration.abschnitte
	ergebnis.grund = Grund.OK
	ergebnis.import_spielzeit = platz_.spielzeit
	ergebnis.import_gruendungszeit = platz_.gruendungszeit
	ergebnis.import_sicherungszeit = platz_.sicherungszeit
	var lokaler_platz: LadePipeline.GelesenerPlatz = lokal.gewaehlter_platz()
	if lokaler_platz != null:
		ergebnis.lokal_vorhanden = true
		ergebnis.lokal_spielzeit = lokaler_platz.spielzeit
		ergebnis.lokal_gruendungszeit = lokaler_platz.gruendungszeit
		ergebnis.lokal_sicherungszeit = lokaler_platz.sicherungszeit
		ergebnis.import_aelter = ergebnis.import_sicherungszeit < ergebnis.lokal_sicherungszeit
		ergebnis.lokal_aelter = ergebnis.lokal_sicherungszeit < ergebnis.import_sicherungszeit
		if lokal.exportieren() == block_:
			ergebnis.grund = Grund.SCHON_GELADEN
	return ergebnis


class _Zerlegt:
	extends RefCounted
	var platz_bytes: PackedByteArray = PackedByteArray()
	var eintraege: Array[PackedByteArray] = []


# Prüft Kennung, Formatversion, Länge, Prüfsumme und Aufbau; setzt bei Scheitern den Grund.
static func _zerlegen(block_: PackedByteArray, ergebnis: ImportPruefung) -> _Zerlegt:
	var kennung_bytes: int = SpielstandExport.KENNUNG.size()
	if block_.size() < kennung_bytes:
		return null
	var kennung: PackedByteArray = block_.slice(0, kennung_bytes)
	if kennung == SpielstandExport.KENNUNG_ROH:
		ergebnis.grund = Grund.ROHEXPORT
		return null
	if kennung != SpielstandExport.KENNUNG or block_.size() < kennung_bytes + 8:
		return null
	var version: int = block_.decode_s64(kennung_bytes)
	if version > SpielstandExport.FORMAT_VERSION:
		ergebnis.grund = Grund.BITTE_AKTUALISIEREN
		return null
	if version < 1 or block_.size() < SpielstandExport.KOPF_BYTES:
		return null
	if block_.decode_s64(_OFFSET_BLOCKLAENGE) != block_.size():
		return null
	if block_.decode_s64(SpielstandExport.OFFSET_PRUEFSUMME) != SpielstandExport.pruefsumme_fuer(block_):
		return null
	var platz_laenge: int = block_.decode_s64(_OFFSET_PLATZLAENGE)
	var anzahl: int = block_.decode_s64(_OFFSET_ANZAHL)
	var pos: int = SpielstandExport.KOPF_BYTES
	if platz_laenge < 0 or anzahl < 0 or pos + platz_laenge > block_.size():
		return null
	var zerlegt: _Zerlegt = _Zerlegt.new()
	zerlegt.platz_bytes = block_.slice(pos, pos + platz_laenge)
	pos += platz_laenge
	for i: int in anzahl:
		if pos + 8 > block_.size():
			return null
		var laenge: int = block_.decode_s64(pos)
		pos += 8
		if laenge < 0 or pos + laenge > block_.size():
			return null
		var bytes: PackedByteArray = block_.slice(pos, pos + laenge)
		if not Journal.eintrag_lesen(bytes).ok:
			return null
		zerlegt.eintraege.append(bytes)
		pos += laenge
	if pos != block_.size():
		return null
	return zerlegt
