## Zeichen-Zeiten des Logstreifens aus Einträgen des Ereignisstroms (GDD `zeitraffer-rueckkehr-logbuch.md`, Regel 6,
## Edge Case „mehr als zwei Ereignisse gleichzeitig aktiv“, AC-16; ADR-0007 §3).
##
## Rein und ohne Zustand: [method teilen] liest die Einträge, die [method ZeitrafferAbnehmer.bild] je Bild liefert
## (6 Werte je Eintrag: Sekunde, Art, Quelle, Besitzer, Wert 4, Wert 5), und sortiert sie in die vier Zeichenarten:
## - Ankunftspunkte: Art `ankunft`, nur Besitzer 1 (eigene Schiffe).
## - Stichtags-Marken: Art `stichtag`, nur Besitzer 1.
## - Ereignis-Klammern: Arten `ereignis_beginn` und `ereignis_ende` jedes Besitzers (Ereignisse gehören der Welt,
##   Besitzer 0; ADR-0007 §3, Nachtrag 2026-12-22: Besitzer je Zeichenart); Wert 4 ist die Planungsnummer k
##   (Ereignisse (klein), Regel 14) und paart Beginn und Ende.
## Die IDs der Arten kommen aus der Tabelle der Regeldaten ([method Regeldaten.ereignisart_ids]); hier steht keine
## Nummer. Fehlt eine Art in der Tabelle, entsteht für sie kein Zeichen. Kommandos (Art ab 65 536) werden keine Zeichen.
class_name StreifenZeichenQuelle
extends RefCounted

## Name der Ereignisart einer Ankunft (Schiffe).
const ART_ANKUNFT: StringName = &"ankunft"
## Name der Ereignisart eines Stichtags (Wirtschaft).
const ART_STICHTAG: StringName = &"stichtag"
## Name der Ereignisart eines Ereignis-Beginns (Ereignisse (klein)).
const ART_EREIGNIS_BEGINN: StringName = &"ereignis_beginn"
## Name der Ereignisart eines Ereignis-Endes (Ereignisse (klein)).
const ART_EREIGNIS_ENDE: StringName = &"ereignis_ende"
## Index des Werts „Sekunde“ in einem Eintrag.
const WERT_ZEIT: int = 0
## Index des Werts „Art“ in einem Eintrag.
const WERT_ART: int = 1
## Index des Werts 4 (bei Ereignis-Beginn und -Ende die Planungsnummer k).
const WERT_KENNUNG: int = 4


## Zeichen-Zeiten eines Bilds in Laufreihenfolge (s Weltzeit).
class Teil extends RefCounted:
	## Ankünfte eigener Schiffe.
	var ankuenfte: PackedInt64Array = PackedInt64Array()
	## Stichtage des Spielers.
	var stichtage: PackedInt64Array = PackedInt64Array()
	## Beginne von Ereignissen, gleich lang wie [member beginn_kennungen].
	var beginne: PackedInt64Array = PackedInt64Array()
	## Planungsnummer k je Beginn.
	var beginn_kennungen: PackedInt64Array = PackedInt64Array()
	## Enden von Ereignissen, gleich lang wie [member ende_kennungen].
	var enden: PackedInt64Array = PackedInt64Array()
	## Planungsnummer k je Ende.
	var ende_kennungen: PackedInt64Array = PackedInt64Array()

	## true, wenn der Teil kein Zeichen trägt.
	func leer() -> bool:
		return ankuenfte.is_empty() and stichtage.is_empty() and beginne.is_empty() and enden.is_empty()


## Sortiert [param eintraege] (6 Werte je Eintrag) mit der Tabelle [param ereignisart_ids] (Art als [StringName] auf
## ID) in einen [StreifenZeichenQuelle.Teil]. Ein unvollständiger Rest am Ende wird ignoriert.
static func teilen(eintraege: PackedInt64Array, ereignisart_ids: Dictionary) -> Teil:
	var teil: Teil = Teil.new()
	if ereignisart_ids.is_empty():
		return teil
	var id_ankunft: int = _id(ereignisart_ids, ART_ANKUNFT)
	var id_stichtag: int = _id(ereignisart_ids, ART_STICHTAG)
	var id_beginn: int = _id(ereignisart_ids, ART_EREIGNIS_BEGINN)
	var id_ende: int = _id(ereignisart_ids, ART_EREIGNIS_ENDE)
	var w: int = ZeitrafferAbnehmer.WERTE_JE_EINTRAG
	for i: int in range(0, eintraege.size() - w + 1, w):
		var t: int = eintraege[i + WERT_ZEIT]
		var art: int = eintraege[i + WERT_ART]
		var eigen: bool = eintraege[i + ZeitrafferAbnehmer.WERT_BESITZER] == ZeitrafferAbnehmer.BESITZER_ZEICHEN
		if art == id_ankunft:
			if eigen:
				teil.ankuenfte.append(t)
		elif art == id_stichtag:
			if eigen:
				teil.stichtage.append(t)
		elif art == id_beginn:
			teil.beginne.append(t)
			teil.beginn_kennungen.append(eintraege[i + WERT_KENNUNG])
		elif art == id_ende:
			teil.enden.append(t)
			teil.ende_kennungen.append(eintraege[i + WERT_KENNUNG])
	return teil


## Klammern der Ereignisse, die beim geladenen Stand [param t0] schon aktiv sind (ADR-0007 §3, Nachtrag 2026-12-22):
## Ihr `ereignis_beginn` liegt vor dem Lauf und steht nicht im Strom. Jedes Ereignis aus [param ereignisse] (Lesesicht
## von Ereignisse (klein) zum Snapshot des geladenen Stands) im Zustand [constant EreignisEintrag.AKTIV] gibt einen
## Beginn bei [param t0] mit seiner Planungsnummer k; ein späteres `ereignis_ende` im Strom schließt die Klammer über
## dieselbe k ([method Logstreifen.zeichen_anhaengen]). Angekündigte Ereignisse kommen mit ihrem Beginn aus dem Strom.
static func offene_klammern(ereignisse: Array[EreignisseLesesicht.EreignisSicht], t0: int) -> Teil:
	var teil: Teil = Teil.new()
	for e: EreignisseLesesicht.EreignisSicht in ereignisse:
		if e.zustand == EreignisEintrag.AKTIV:
			teil.beginne.append(t0)
			teil.beginn_kennungen.append(e.kennung)
	return teil


# ID der Art [param art] aus [param ids]; −1 (trifft keinen Eintrag), wenn sie fehlt.
static func _id(ids: Dictionary, art: StringName) -> int:
	return int(ids[art]) if ids.has(art) else -1
