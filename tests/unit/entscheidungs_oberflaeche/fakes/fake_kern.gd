## `FAKE_KERN` (GDD Entscheidungs-Oberfläche, Acceptance Criteria, Fixtures): Double von [KommandoPort] und
## `LesesichtPort.kern_status()` mit einstellbarer Antwort auf `kommando_pruefen` und `kommando_senden` und Schalter Live.
## Protokolliert jede Prüfung und jedes Senden. Verzögerung bis zur Journal-Bestätigung, `kauf_vorpruefen` und
## `nicht_gesichert` ergänzen die Stories des Sendens (009 und folgende).
class_name EoFakeKern
extends KommandoPort

## Schalter Live; aus heißt Nachholen.
var live: bool = true
## Zustand für [method kern_status], der [member live] übersteuert (etwa [constant KernZustand.PAUSIERT]); leer ohne
## (ergänzt von EO Story 006).
var zustand: StringName = &""
## Antwort auf [method kommando_pruefen]; ohne Angabe angenommen.
var antwort_pruefen: PruefErgebnis = null
## Antwort auf [method kommando_senden]; ohne Angabe angenommen.
var antwort_senden: PruefErgebnis = null
## Geprüfte Kommandos in Reihenfolge.
var geprueft: Array[Kommando] = []
## Gesendete Kommandos in Reihenfolge.
var gesendet: Array[Kommando] = []


func kommando_pruefen(kommando: Kommando) -> PruefErgebnis:
	geprueft.append(kommando)
	return antwort_pruefen if antwort_pruefen != null else _angenommen()


func kommando_senden(kommando: Kommando) -> PruefErgebnis:
	gesendet.append(kommando)
	return antwort_senden if antwort_senden != null else _angenommen()


## Status für [method LesesichtPort.kern_status]: Live oder Nachholen nach [member live].
func kern_status() -> KernStatus:
	var status: KernStatus = KernStatus.new()
	status.zustand = KernZustand.LIVE if live else KernZustand.NACHHOLEN
	if zustand != &"":
		status.zustand = zustand
	return status


func _angenommen() -> PruefErgebnis:
	var e: PruefErgebnis = PruefErgebnis.new()
	e.angenommen = true
	return e
