## Lesesicht des Spielstands für die Darstellung (Spielstand-Story 037, GDD Regel 18, ADR-0007 §1, TR-spielstand-014).
##
## Die Darstellung liest hier, welches Hinweisband der Spielstand meldet, und nie den Adapter oder die
## Browser-Brücke. Bänder und Sperre der Sicherung (Story 037, 038): „Speichern nicht möglich“, „Speicher voll“,
## „Nicht gesichert“ und „Probe im Browser“ in dieser Rangfolge (GDD UI Requirements, Meldungen), dazu die Sperre
## „Sichern hängt“ über der Karte, der Grund des Menüs und die gesperrten Einträge ohne Speicher. Die übrigen
## Meldungen (Story 039) kommen mit ihrer Story dazu. Die Sicht hält Referenzen auf [SpeicherUmgebung],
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


## Kennung der Sperre über der Karte oder [constant SPERRE_KEINE]. Heute nur „Sichern hängt“ (Story 038); „Woanders
## geöffnet“ folgt mit Story 039.
func sperre() -> StringName:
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


## Die Reihenfolge der Einträge im Menü: Exportieren oben (GDD Meldungen „Speicher voll“: dort liegt Exportieren).
func eintraege_reihenfolge() -> Array[StringName]:
	return [EINTRAG_EXPORTIEREN, EINTRAG_IMPORTIEREN, EINTRAG_NEUE_WELT]


## Der Grund, den ein gesperrter Eintrag trägt (AC-34, UR15): [constant GRUND_OHNE_SPEICHER]; leer, wenn der Eintrag
## nicht gesperrt ist.
func eintrag_grund(eintrag: StringName) -> StringName:
	return GRUND_OHNE_SPEICHER if eintrag_gesperrt(eintrag) else &""


## Öffnet ein Tipp auf den Eintrag etwas? Nur ein Eintrag aus [constant EINTRAEGE], und nur wenn er nicht gesperrt
## ist.
func eintrag_oeffnet(eintrag: StringName) -> bool:
	return EINTRAEGE.has(eintrag) and not eintrag_gesperrt(eintrag)


## Darf ein Download entstehen? Ohne Speicher nie (UR15, AC-34).
func download_moeglich() -> bool:
	return _status() != SpeicherStatus.Wert.OHNE_SPEICHER


func _status() -> SpeicherStatus.Wert:
	return _spielstand.status()
