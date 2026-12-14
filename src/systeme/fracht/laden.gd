## Laden von Ladung auf ein Schiff (Fracht Story 018, GDD Regel 9, TR-fracht-007, ADR-0005 §8).
##
## Wählt aus den wartenden Ladungen eines Hafens die Kandidaten des Besitzers, ordnet sie nach `aelteste`
## (früheste `warten_seit`, dann kleinere Kennung) und füllt bis `frei`. Passt die letzte Ladung nicht ganz,
## fährt ein Teil mit neuer Kennung (Zähler des Ursprungshafens), der Rest behält Kennung und `warten_seit`.
## Reine Zustandsrechnung: kein Zufall, keine Zeit, keine Ereignisse. `lade_regeln` (Engpass, Höchstmenge,
## Wahl „Beim Laden“) folgt in Story 019; hier gilt der Standard.
class_name FrachtLaden
extends RefCounted


## Kennung eines Postens aus der Kennung der Ladung: Ursprungshafen in den oberen, Zähler in den unteren
## 32 Bit. Der Posten trägt nur eine Ganzzahl (Schiffe und Reisen Regel 17).
static func posten_kennung(quelle: int, zaehler: int) -> int:
	return (quelle << 32) | (zaehler & 0xFFFFFFFF)


## Lädt am [param hafen] für [param besitzer] auf [param linie] in [param richtung] höchstens [param frei] TEU.
## [param plan] ist der aktuelle Wegplan von [param besitzer]. Gibt die Posten in Ladereihenfolge zurück;
## leer bei [param frei] unter 1.
static func holen(zustand: FrachtZustand, plan: Wegplan, besitzer: int, hafen: int, linie: int,
		richtung: Linie.Richtung, frei: int) -> Array[Posten]:
	var posten: Array[Posten] = []
	if frei < 1:
		return posten
	var kandidaten: Array[Ladung] = _kandidaten(zustand, plan, besitzer, hafen, linie, richtung)
	kandidaten.sort_custom(_aelter)
	var rest: int = frei
	for l: Ladung in kandidaten:
		if rest < 1:
			break
		var teu: int = mini(l.menge, rest)
		var fahrend: Ladung = l if teu == l.menge else _teilen(zustand, l, teu)
		fahrend.besitzer = besitzer
		fahrend.hafen = 0
		fahrend.lade_hafen = hafen
		var eintrag: Wegplan.Eintrag = plan.erste_linie(hafen, fahrend.ziel)
		posten.append(Posten.neu(posten_kennung(fahrend.kennung_quelle, fahrend.kennung_zaehler),
				teu, eintrag.ausstieg))
		rest -= teu
	return posten


# Wartende Ladung am Hafen von Welt oder Besitzer, deren erste Etappe genau diese Linie und Richtung ist.
static func _kandidaten(zustand: FrachtZustand, plan: Wegplan, besitzer: int, hafen: int, linie: int,
		richtung: Linie.Richtung) -> Array[Ladung]:
	var liste: Array[Ladung] = []
	for l: Ladung in zustand.wartende():
		if l.hafen != hafen or (l.besitzer != 0 and l.besitzer != besitzer):
			continue
		var eintrag: Wegplan.Eintrag = plan.erste_linie(hafen, l.ziel)
		if eintrag != null and eintrag.linie == linie and eintrag.richtung == richtung:
			liste.append(l)
	return liste


# `aelteste`: früheste `warten_seit`, dann kleinere Kennung.
static func _aelter(a: Ladung, b: Ladung) -> bool:
	if a.warten_seit != b.warten_seit:
		return a.warten_seit < b.warten_seit
	return Ladung.kennung_kleiner(a, b)


# Spaltet [param teu] als fahrenden Teil mit neuer Kennung ab; der Rest behält Kennung und `warten_seit`.
static func _teilen(zustand: FrachtZustand, rest: Ladung, teu: int) -> Ladung:
	var zaehler: int = zustand.naechster_kennungszaehler(rest.kennung_quelle)
	zustand.kennungszaehler_setzen(rest.kennung_quelle, zaehler + 1)
	var teil: Ladung = Ladung.neu(rest.kennung_quelle, zaehler, rest.herkunft, rest.ziel, teu, rest.besitzer,
			rest.hafen, rest.warten_seit)
	rest.menge -= teu
	zustand.ladung_einfuegen(teil)
	return teil
