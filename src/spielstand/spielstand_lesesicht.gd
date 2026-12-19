## Lesesicht des Spielstands für die Darstellung (Spielstand-Story 037, GDD Regel 18, ADR-0007 §1, TR-spielstand-014).
##
## Die Darstellung liest hier, welches Hinweisband der Spielstand meldet, und nie den Adapter oder die
## Browser-Brücke. Diese Story kennt nur das Band „Probe im Browser“; die übrigen vier (Story 038, 039) kommen mit
## ihren Meldungen dazu, der Vorrang steht im GDD (UI Requirements, Meldungen). Die Sicht ändert nichts am Spielstand
## und hält nur die [SpeicherUmgebung], die der Spielstand beim Start befüllt.
class_name SpielstandLesesicht
extends RefCounted

## Kennung des Bands „Probe im Browser“; den Text trägt `assets/data/darstellung/hinweisband.json`.
const BAND_PROBE_IM_BROWSER: StringName = &"probe_im_browser"
## Kein Band.
const BAND_KEINS: StringName = &""

var _umgebung: SpeicherUmgebung


func _init(umgebung: SpeicherUmgebung) -> void:
	_umgebung = umgebung


## Kennung des Bands, das jetzt steht, oder [constant BAND_KEINS]. „Probe im Browser“ steht dauerhaft im Tab und
## ohne Browser-Speicher-API, in der App nie (auch nicht bei [code]persist()[/code] false). Solange die Anzeigeart
## nicht beantwortet ist, steht kein Band.
func band() -> StringName:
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
