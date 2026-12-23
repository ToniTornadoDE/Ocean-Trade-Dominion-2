## Lesesicht des Spielstands für die Darstellung (Spielstand-Story 037, GDD Regel 18, ADR-0007 §1, TR-spielstand-014).
##
## Die Darstellung liest hier, welches Hinweisband der Spielstand meldet, und nie den Adapter oder die
## Browser-Brücke. Bänder und Sperre der Sicherung (Story 037, 038): „Speichern nicht möglich“, „Speicher voll“,
## „Nicht gesichert“ und „Probe im Browser“ in dieser Rangfolge (GDD UI Requirements, Meldungen), dazu die Sperre
## „Sichern hängt“ über der Karte, der Grund des Menüs und die gesperrten Einträge ohne Speicher. Die Meldungen
## zu Import und Sperre (Story 039) stehen weiter unten. Die Sicht hält Referenzen auf [SpeicherUmgebung],
## [Spielstand] und [KernStatus] und schreibt nie; [method Spielstand.status] und [method PlatzSchreiber.nicht_gesichert]
## sind reine Abfragen (geprüft in Story 038). Alle drei sind Pflicht: Eine Sicht ohne Spielstand würde ohne Speicher
## einen Download und offene Einträge melden (AC-34).
class_name SpielstandLesesicht
extends RefCounted

## Kennung des Bands „Probe im Browser“; den Text trägt `assets/data/darstellung/hinweisband.json`.
const BAND_PROBE_IM_BROWSER: StringName = &"probe_im_browser"
## Kennung des Bands „Nicht gesichert“ (Regel 10).
const BAND_NICHT_GESICHERT: StringName = &"nicht_gesichert"
## Kennung des Bands „Speicher voll“ (Quota-Fehler).
const BAND_SPEICHER_VOLL: StringName = &"speicher_voll"
## Kennung des Bands „Speichern nicht möglich“ (ohne Speicher, ADR-0002 §17).
const BAND_SPEICHERN_NICHT_MOEGLICH: StringName = &"speichern_nicht_moeglich"
## Kein Band.
const BAND_KEINS: StringName = &""
## Grund des Menüs ohne Speicher, wenn kein Band es geöffnet hat oder auch das Band ihn nennt (UR15).
const GRUND_OHNE_SPEICHER: StringName = &"ohne_speicher"
## Sperre über der Karte: die Bestätigung eines Schreibens blieb aus (Kern, Grund `sichern_haengt`).
const SPERRE_SICHERN_HAENGT: StringName = &"sichern_haengt"
## Sperre über der Karte: ein anderes Fenster hält die Datenbank (Story 039, Spielstand-Status Gesperrt).
const SPERRE_WOANDERS_GEOEFFNET: StringName = &"woanders_geoeffnet"
## Keine Sperre.
const SPERRE_KEINE: StringName = &""
## Aktionen der Sperre über der Karte in der Reihenfolge der GDD-Tabelle Meldungen („Neu laden; Exportieren“). Die
## UX-Spec `spielstand.md` nennt sie umgekehrt; der Widerspruch steht in der Story 038.
const SPERRE_AKTIONEN: Array[StringName] = [&"neu_laden", &"exportieren"]
## Einträge des Menüs und des Gründungsblatts, die ohne Speicher gesperrt sind (UR15).
const EINTRAG_EXPORTIEREN: StringName = &"exportieren"
const EINTRAG_IMPORTIEREN: StringName = &"importieren"
const EINTRAG_NEUE_WELT: StringName = &"neue_welt"
const EINTRAG_IMPORT_LINK: StringName = &"import_link"
## Alle vier Einträge, die ohne Speicher gesperrt sind.
const EINTRAEGE: Array[StringName] = [EINTRAG_EXPORTIEREN, EINTRAG_IMPORTIEREN, EINTRAG_NEUE_WELT, EINTRAG_IMPORT_LINK]
## Eintrag „Messung teilen“ (Test-Messung Regel 12). Er steht nur bei [member messung_aktiv] im Menü und ist auch ohne
## Speicher offen: Die Messung liegt im Speicher des Spiels, UR15 sperrt nur [constant EINTRAEGE].
const EINTRAG_MESSUNG_TEILEN: StringName = &"messung_teilen"

## Der Klasse-B-Wert `messung_aktiv` (Test-Messung Regel 2); der Host setzt ihn. Ohne ihn fehlt der Eintrag.
var messung_aktiv: bool = false

var _umgebung: SpeicherUmgebung
var _spielstand: Spielstand
var _kern_status: KernStatus


## [param spielstand] liefert den Sicherungsstatus, [param kern_status] den Grund „Sichern hängt“. Beide sind Pflicht.
func _init(umgebung: SpeicherUmgebung, spielstand: Spielstand, kern_status: KernStatus) -> void:
	_umgebung = umgebung
	_spielstand = spielstand
	_kern_status = kern_status


## Kennung des Bands, das jetzt steht, oder [constant BAND_KEINS]. Rangfolge: Speichern nicht möglich, Speicher voll,
## Nicht gesichert, Probe im Browser. Unter einer Sperre ([method sperre]) und im Zustand „Gesperrt“ steht kein Band.
## „Probe im Browser“ steht dauerhaft im Tab und ohne Browser-Speicher-API, in der App nie (auch nicht bei
## [code]persist()[/code] false). Solange die Anzeigeart nicht beantwortet ist, steht dieses Band nicht.
func band() -> StringName:
	if sperre() != SPERRE_KEINE or _status() == SpeicherStatus.Wert.GESPERRT:
		return BAND_KEINS
	match _status():
		SpeicherStatus.Wert.OHNE_SPEICHER:
			return BAND_SPEICHERN_NICHT_MOEGLICH
		SpeicherStatus.Wert.SPEICHER_VOLL:
			return BAND_SPEICHER_VOLL
		SpeicherStatus.Wert.NICHT_GESICHERT:
			return BAND_NICHT_GESICHERT
	if not _umgebung.anzeigeart_bekannt:
		return BAND_KEINS
	return BAND_PROBE_IM_BROWSER if _umgebung.band_probe_im_browser() else BAND_KEINS


## Die Antwort auf die Frage nach der Anzeigeart ist da.
func anzeigeart_bekannt() -> bool:
	return _umgebung.anzeigeart_bekannt


## Das Spiel läuft als Home-Screen-App.
func ist_app() -> bool:
	return _umgebung.ist_app


## [code]persist()[/code] lieferte in diesem Start true.
func persist_gewaehrt() -> bool:
	return _umgebung.persist_gewaehrt


## Ob ein Tipp auf das Band das Menü Spielstand öffnet. Solange keine Welt angelegt oder geladen ist, bewirkt er
## nichts (GDD Regel 18; UX-Spec `einstieg.md`, EI-UX-OQ-14). [param welt_da] gibt der Aufrufer vor.
func tipp_wirkt(welt_da: bool) -> bool:
	return welt_da and band() != BAND_KEINS


## Kennung der Sperre über der Karte oder [constant SPERRE_KEINE]. „Woanders geöffnet“ (Story 039, Status Gesperrt)
## hat Vorrang vor „Sichern hängt“ (Story 038, Kern-Grund). Den Grund „Woanders geöffnet“ kann auch nur der Kern kennen.
func sperre() -> StringName:
	if _status() == SpeicherStatus.Wert.GESPERRT or _kern_status.grund == SPERRE_WOANDERS_GEOEFFNET:
		return SPERRE_WOANDERS_GEOEFFNET
	if _kern_status.grund == SPERRE_SICHERN_HAENGT:
		return SPERRE_SICHERN_HAENGT
	return SPERRE_KEINE


## Die Aktionen der Sperre in der Reihenfolge der Darstellung; leer ohne Sperre.
func sperre_aktionen() -> Array[StringName]:
	if sperre() == SPERRE_KEINE:
		return []
	return SPERRE_AKTIONEN.duplicate()


## Der Grund, den der Kopf des Menüs Spielstand als erste Zeile nennt. Nur ein Menü, das aus einem Band geöffnet
## wurde ([param aus_band]), nennt einen Grund (GDD UI Requirements, „Grund“): die Kennung des Bands. Ohne Speicher
## nennt der Kopf immer [constant GRUND_OHNE_SPEICHER] (UR15), auch aus dem Kontor. Sonst leer.
func menue_grund(aus_band: bool) -> StringName:
	if _status() == SpeicherStatus.Wert.OHNE_SPEICHER:
		return GRUND_OHNE_SPEICHER
	return band() if aus_band else BAND_KEINS


## Steht im Kopf des Menüs eine Stand-Zeile? Ohne Speicher nicht, die Grund-Zeile genügt (UX SP-OQ-9).
func stand_zeile_da() -> bool:
	return _status() != SpeicherStatus.Wert.OHNE_SPEICHER


## Ist der Eintrag gesperrt (UR15)? Nur [constant EINTRAEGE] sind es, und nur ohne Speicher.
func eintrag_gesperrt(eintrag: StringName) -> bool:
	return _status() == SpeicherStatus.Wert.OHNE_SPEICHER and EINTRAEGE.has(eintrag)


## Die Reihenfolge der Einträge im Menü: Exportieren oben (GDD Meldungen „Speicher voll“: dort liegt Exportieren),
## „Messung teilen“ nur bei [member messung_aktiv] vor Neue Welt.
func eintraege_reihenfolge() -> Array[StringName]:
	var liste: Array[StringName] = [EINTRAG_EXPORTIEREN, EINTRAG_IMPORTIEREN]
	if messung_aktiv:
		liste.append(EINTRAG_MESSUNG_TEILEN)
	liste.append(EINTRAG_NEUE_WELT)
	return liste


## Der Grund, den ein gesperrter Eintrag trägt (AC-34, UR15): [constant GRUND_OHNE_SPEICHER]; leer, wenn der Eintrag
## nicht gesperrt ist.
func eintrag_grund(eintrag: StringName) -> StringName:
	return GRUND_OHNE_SPEICHER if eintrag_gesperrt(eintrag) else &""


## Öffnet ein Tipp auf den Eintrag etwas? Nur ein Eintrag aus [constant EINTRAEGE], und nur wenn er nicht gesperrt
## ist; „Messung teilen“ nur bei [member messung_aktiv].
func eintrag_oeffnet(eintrag: StringName) -> bool:
	if eintrag == EINTRAG_MESSUNG_TEILEN:
		return messung_aktiv
	return EINTRAEGE.has(eintrag) and not eintrag_gesperrt(eintrag)


## Darf ein Download entstehen? Ohne Speicher nie (UR15, AC-34).
func download_moeglich() -> bool:
	return _status() != SpeicherStatus.Wert.OHNE_SPEICHER


func _status() -> SpeicherStatus.Wert:
	return _spielstand.status()


## Eine Zeile des Vergleichs im Kopf des Import-Sheets (UX SL3 A): Spielzeit und Sicherungszeit eines Stands.
class VergleichsZeile:
	extends RefCounted
	## [constant STAND_DIESE_WELT] oder [constant STAND_IMPORT].
	var stand: StringName = &""
	## Spielzeit als Dauer seit der Gründung in Sekunden; -1 heißt „unbekannt“.
	var spielzeit_s: int = -1
	## Sicherungszeit in Unix-Sekunden; 0 heißt „unbekannt“.
	var sicherungszeit: int = 0
	## Trägt dieser Stand die frühere Sicherungszeit? Bei gleicher Zeit trägt keiner „älter“.
	var aelter: bool = false

	## Ist die Sicherungszeit bekannt (nicht 0)?
	func sicherung_bekannt() -> bool:
		return sicherungszeit != 0


## Kennung der Vergleichszeile des lokalen Stands.
const STAND_DIESE_WELT: StringName = &"diese_welt"
## Kennung der Vergleichszeile des Importstands.
const STAND_IMPORT: StringName = &"import"


## Kennung der Grund-Zeile im Kopf des Import-Sheets zu [param pruefung], oder leer. „Datei beschädigt“ gilt auch für
## Rohexport und gescheiterte Migration (Entscheidung Story 039). Es ist keine eigene Meldung (GDD Meldungen).
func import_meldung(pruefung: ImportPruefung) -> StringName:
	if pruefung == null:
		return &""
	match pruefung.grund:
		ImportPruefung.Grund.BITTE_AKTUALISIEREN:
			return &"bitte_aktualisieren"
		ImportPruefung.Grund.DATEI_BESCHAEDIGT, ImportPruefung.Grund.ROHEXPORT, \
				ImportPruefung.Grund.MIGRATION_GESCHEITERT:
			return &"datei_beschaedigt"
		ImportPruefung.Grund.SCHON_GELADEN:
			return &"schon_geladen"
		ImportPruefung.Grund.OK:
			return &""
	# Unerreichbar, solange alle Gründe oben stehen; ein neuer Grund scheitert sichtbar statt still.
	push_error("Unbekannter Importgrund %d" % pruefung.grund)
	return &"datei_beschaedigt"


## Bleibt das Import-Sheet nach dieser Prüfung offen, weil die Meldung nur als Grund-Zeile erscheint?
func import_sheet_bleibt_offen(pruefung: ImportPruefung) -> bool:
	return import_meldung(pruefung) != &""


## Steht der Vergleich beider Stände? Nur bei bestandener Prüfung mit lokalem Stand (nicht bei „Schon geladen“).
func vergleich_zeigen(pruefung: ImportPruefung) -> bool:
	return pruefung != null and pruefung.export_zuerst_anbieten()


## Die zwei Zeilen des Vergleichs (diese Welt, Import); leer ohne Vergleich.
func vergleichszeilen(pruefung: ImportPruefung) -> Array[VergleichsZeile]:
	var zeilen: Array[VergleichsZeile] = []
	if not vergleich_zeigen(pruefung):
		return zeilen
	# „Älter“ nur bei zwei bekannten Sicherungszeiten: GDD Regel 16 zeigt eine Zeit 0 nur als „unbekannt“. Der Fall
	# „bekannt gegen unbekannt“ ist im GDD nicht geregelt, bis dahin gilt diese konservative Regel (Story 039).
	var beide_bekannt: bool = pruefung.lokal_sicherungszeit != 0 and pruefung.import_sicherungszeit != 0
	var lokal: VergleichsZeile = VergleichsZeile.new()
	lokal.stand = STAND_DIESE_WELT
	lokal.spielzeit_s = PlatzFormat.weltalter_s(pruefung.lokal_spielzeit, pruefung.lokal_gruendungszeit)
	lokal.sicherungszeit = pruefung.lokal_sicherungszeit
	lokal.aelter = pruefung.lokal_aelter and beide_bekannt
	var import_: VergleichsZeile = VergleichsZeile.new()
	import_.stand = STAND_IMPORT
	import_.spielzeit_s = PlatzFormat.weltalter_s(pruefung.import_spielzeit, pruefung.import_gruendungszeit)
	import_.sicherungszeit = pruefung.import_sicherungszeit
	import_.aelter = pruefung.import_aelter and beide_bekannt
	zeilen.append(lokal)
	zeilen.append(import_)
	return zeilen


## Steht unter dem Vergleich der Eintrag „Diese Welt zuerst exportieren“?
func export_zuerst_anbieten(pruefung: ImportPruefung) -> bool:
	return vergleich_zeigen(pruefung)


## Darf „Ersetzen“ wirken? Nicht bei „Schon geladen“, bei Fehlern und ohne Prüfung.
func ersetzen_erlaubt(pruefung: ImportPruefung) -> bool:
	return pruefung != null and pruefung.ersetzen_erlaubt()


## Erscheint nach dem Neuladen das Sheet „Einträge fehlen“ über der Karte (AC-32)? Nur wenn das Ladeergebnis es
## meldet; [method Spielstand.lade_ergebnis_bauen] setzt [member LadeErgebnis.eintraege_fehlen] nur bei L1 (gewählter
## Platz, Marke `ersetzen_offen` mit der Generation des Platzes, ADR-0002 §18).
func sheet_eintraege_fehlen(lade_ergebnis: LadeErgebnis) -> bool:
	return lade_ergebnis != null and lade_ergebnis.eintraege_fehlen
