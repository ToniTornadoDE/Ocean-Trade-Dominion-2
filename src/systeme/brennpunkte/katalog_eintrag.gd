## Eine angebotene Maßnahme (Brennpunkte Story 009; GDD Regel 9): ein fertiges Kommando als Kandidat mit
## Besitzer 1, absolutem Zielwert und Eingriffs-ID 0, dazu die Verweise auf Investitionen als Kennungen.
## Den Prüfstatus (angenommen, gesperrt) setzt Story 010.
class_name KatalogEintrag
extends RefCounted

## Der Kandidat. Dieses System sendet ihn nie.
var kommando: Kommando = null
## Kennungen der Verweise auf Investitionen und Netzstile (`kai_bauen`, `schiff_kaufen`, `direkte_linie`,
## `groessere_klasse`); keine Kommandos. Leer, wenn der Brennpunkt keinen Verweis hat.
var verweise: Array[StringName] = []


## Baut einen Eintrag aus Kommando und Verweisen.
static func neu(p_kommando: Kommando, p_verweise: Array[StringName]) -> KatalogEintrag:
	var e: KatalogEintrag = KatalogEintrag.new()
	e.kommando = p_kommando
	e.verweise = p_verweise.duplicate()
	return e
