## Laden von Ladung auf ein Schiff (Fracht Story 018, GDD Regel 9, TR-fracht-007, ADR-0005 §8).
##
## Wählt aus den wartenden Ladungen eines Hafens die Kandidaten des Besitzers, ordnet sie nach `aelteste`
## (früheste `warten_seit`, dann kleinere Kennung) und füllt bis `frei`. Passt die letzte Ladung nicht ganz,
## fährt ein Teil mit neuer Kennung (Zähler des Ursprungshafens), der Rest behält Kennung und `warten_seit`.
## Reine Zustandsrechnung: kein Zufall, keine Zeit, keine Ereignisse. Die [LadeRegeln] (Story 019, GDD Regel 9,
## Engpass Regel 12) streichen gebremste Welt-Ladung, wählen die Ordnung und begrenzen die Menge auf
## `min(frei, Höchstmenge)`. Ohne [LadeRegeln] gilt der Standard: keine Bremse, `aelteste`, `frei`.
class_name FrachtLaden
extends RefCounted


## Kennung eines Postens aus der Kennung der Ladung: Ursprungshafen in den oberen, Zähler in den unteren
## 32 Bit. Der Posten trägt nur eine Ganzzahl (Schiffe und Reisen Regel 17).
static func posten_kennung(quelle: int, zaehler: int) -> int:
	return (quelle << 32) | (zaehler & 0xFFFFFFFF)


## Lädt am [param hafen] für [param besitzer] auf [param linie] in [param richtung] höchstens [param frei] TEU.
## [param plan] ist der aktuelle Wegplan von [param besitzer]. Gibt die Posten in Ladereihenfolge zurück;
## leer bei [param frei] unter 1. [param regeln] kommt von `lade_regeln` der Engpass-API; `null` heißt Standard.
## [param engpass] liefert `wert_ersatz` für `wertvoll` (Engpass Story 018); ohne ihn fällt `wertvoll` auf `aelteste` zurück.
static func holen(zustand: FrachtZustand, plan: Wegplan, besitzer: int, hafen: int, linie: int,
		richtung: LiniennetzApi.Richtung, frei: int, regeln: LadeRegeln = null, engpass: EngpassApi = null) -> Array[Posten]:
	var posten: Array[Posten] = []
	var r: LadeRegeln = regeln if regeln != null else LadeRegeln.new()
	var grenze: int = frei if r.hoechstmenge_teu == LadeRegeln.KEINE else mini(frei, r.hoechstmenge_teu)
	if grenze < 1:
		return posten
	var kandidaten: Array[Ladung] = _kandidaten(zustand, plan, besitzer, hafen, linie, richtung)
	kandidaten = _ungebremst(zustand, plan, besitzer, hafen, kandidaten, r.umstieg_grenze_teu)
	_ordnen(kandidaten, plan, hafen, r.wahl, engpass)
	var rest: int = grenze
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
		richtung: LiniennetzApi.Richtung) -> Array[Ladung]:
	var liste: Array[Ladung] = []
	for l: Ladung in zustand.wartende():
		if l.hafen != hafen or (l.besitzer != 0 and l.besitzer != besitzer):
			continue
		var eintrag: Wegplan.Eintrag = plan.erste_linie(hafen, l.ziel)
		if eintrag != null and eintrag.linie == linie and eintrag.richtung == richtung:
			liste.append(l)
	return liste


# Umsteige-Bremse (Engpass Regel 10 und 11): Welt-Ladung bleibt liegen, wenn an einem Umsteigehafen ihres
# Weges (Ausstiegshäfen ohne das Ziel) schon `grenze` TEU oder mehr Ladung des Besitzers warten.
# Eigene Ladung bremst nie. Eine Grenze unter 1 heißt: keine Bremse.
static func _ungebremst(zustand: FrachtZustand, plan: Wegplan, besitzer: int, hafen: int,
		kandidaten: Array[Ladung], grenze: int) -> Array[Ladung]:
	if grenze < 1:
		return kandidaten
	var eigene: Dictionary[int, int] = {}
	for l: Ladung in zustand.wartende():
		if l.besitzer == besitzer:
			eigene[l.hafen] = eigene.get(l.hafen, 0) + l.menge
	var frei: Array[Ladung] = []
	for l: Ladung in kandidaten:
		if l.besitzer == 0 and _gebremst(plan, hafen, l.ziel, eigene, grenze):
			continue
		frei.append(l)
	return frei


# true, wenn ein Umsteigehafen auf dem Weg von [param hafen] nach [param ziel] voll ist.
static func _gebremst(plan: Wegplan, hafen: int, ziel: int, eigene: Dictionary[int, int], grenze: int) -> bool:
	var aktuell: int = hafen
	var schritte: int = 0
	while schritte <= plan.anzahl():
		var eintrag: Wegplan.Eintrag = plan.erste_linie(aktuell, ziel)
		if eintrag == null or eintrag.ausstieg == ziel:
			return false
		aktuell = eintrag.ausstieg
		if eigene.get(aktuell, 0) >= grenze:
			return true
		schritte += 1
	return false


# Ordnung nach der Wahl Beim Laden (Engpass Regel 7); `wertvoll` ohne [EngpassApi] wie `aelteste`.
static func _ordnen(kandidaten: Array[Ladung], plan: Wegplan, hafen: int, wahl: LadeRegeln.Wahl,
		engpass: EngpassApi) -> void:
	if wahl == LadeRegeln.Wahl.WERTVOLL and engpass != null:
		kandidaten.sort_custom(func(a: Ladung, b: Ladung) -> bool:
			var wa: int = engpass.wert_ersatz(a.herkunft, a.ziel)
			var wb: int = engpass.wert_ersatz(b.herkunft, b.ziel)
			if wa != wb:
				return wa > wb
			return _aelter(a, b))
		return
	if wahl != LadeRegeln.Wahl.DIREKT:
		kandidaten.sort_custom(_aelter)
		return
	kandidaten.sort_custom(func(a: Ladung, b: Ladung) -> bool:
		var da: bool = plan.erste_linie(hafen, a.ziel).ausstieg == a.ziel
		var db: bool = plan.erste_linie(hafen, b.ziel).ausstieg == b.ziel
		if da != db:
			return da
		return _aelter(a, b))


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
