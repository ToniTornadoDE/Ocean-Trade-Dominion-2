## `ereignis_beginn` und `ereignis_ende` als reine Rechenlogik (Ereignisse Story 008, GDD Regeln 7 und 8, Edge Case
## "Fracht lehnt ab", TR-ereignisse-006 und -007, ADR-0005 §8 und §13).
##
## Ohne Kern: Die Funktionen ändern den übergebenen [EreignisseZustand] und geben die zu planenden Termine als
## [EreignisPlanung.Termin] zurück; das Einreihen bleibt Sache des Kerns (über `geplante_ereignisse()`).
## Fehlaufrufe zählt [Fehlerzaehler] (Zähler F des Systems), nie der Fehlerzähler des Kerns.
class_name EreignisBeginnEnde
extends RefCounted


## Beginn des Ereignisses mit Kennung [param k]: setzt Aktiv, nimmt [param jetzt] als tatsächlichen Beginn, ruft
## `nachfrage_faktor(hafen, faktor, dauer)` bei [param fracht] und liefert `ereignis_ende` zu `jetzt + dauer`.
## Lehnt Fracht ab oder fehlt sie, steigt F um 1, die Dauer wird 0 und das Ereignis ist sofort Beendet (Ende = Beginn);
## dann gibt es keinen Termin. Ein unbekanntes oder nicht angekündigtes Ereignis ist ein Fehlaufruf: F + 1, nichts ändert sich.
static func beginn(zustand: EreignisseZustand, fracht: FrachtApi, k: int, jetzt: int,
		fehler: Fehlerzaehler) -> Array[EreignisPlanung.Termin]:
	var termine: Array[EreignisPlanung.Termin] = []
	var e: EreignisEintrag = zustand.eintrag(k)
	if e == null or e.zustand != EreignisEintrag.ANGEKUENDIGT:
		fehler.erhoehen()
		return termine
	e.beginn = jetzt
	if fracht != null and fracht.nachfrage_faktor(e.hafen, e.faktor, e.dauer):
		e.zustand = EreignisEintrag.AKTIV
		termine.append(EreignisPlanung.Termin.new(Ereignisse.EREIGNIS_ENDE, jetzt + e.dauer, k, zustand.quelle))
		return termine
	fehler.erhoehen()
	e.dauer = 0
	e.zustand = EreignisEintrag.BEENDET
	return termine


## Ende des Ereignisses mit Kennung [param k]: setzt Beendet und gibt den Hafen frei (die Sperre liest nur
## Angekündigte und Aktive). Fracht wird nicht gerufen. Ein unbekanntes oder nicht aktives Ereignis ist ein
## Fehlaufruf: F + 1, nichts ändert sich.
static func ende(zustand: EreignisseZustand, k: int, fehler: Fehlerzaehler) -> void:
	var e: EreignisEintrag = zustand.eintrag(k)
	if e == null or e.zustand != EreignisEintrag.AKTIV:
		fehler.erhoehen()
		return
	e.zustand = EreignisEintrag.BEENDET
