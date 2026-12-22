## Baut den Text „Messung teilen“ im Format `LWME` Version 1 (GDD `test-messung.md` Regel 12, UI Requirements, Formel
## `lwme_groesse`; ADR-0004 §2). Reiner Baustein ohne Anzeige und Plattform.
##
## Kompaktes JSON ohne Leerzeichen, UTF-8, Felder in fester Reihenfolge. Die Zahlen schreibt der Baustein selbst als
## Ganzzahl-Text; die JSON-Zahlen der Engine (Fließkomma) bleiben außen vor. Der Text enthält nur Messdaten: keinen
## Zustandsabschnitt, kein Log und keine Quote. Bei Status 1 und 2 stehen `sp`, `se`, `vergleich` und `abstand` als `null`.
class_name LwmeText
extends RefCounted

## Formatversion im Feld `fmt`.
const FMT: int = 1


## Der Text aus [param stand]; [param erzeugt_utc_s] und [param erzeugt_offset_min] sind Wanduhr und Offset beim Teilen,
## [param test_tage] der Klasse-B-Wert.
static func bauen(stand: MessungStand, erzeugt_utc_s: int, erzeugt_offset_min: int, test_tage: int) -> String:
	var t: PackedStringArray = PackedStringArray()
	t.append("{\"fmt\":%d" % FMT)
	t.append(",\"person\":\"%s\"" % MessungStand.person_text(stand.person))
	t.append(",\"erzeugt\":[%d,%d]" % [erzeugt_utc_s, erzeugt_offset_min])
	var builds: PackedStringArray = PackedStringArray()
	for k: String in stand.builds:
		builds.append(_text(k))
	t.append(",\"builds\":[%s]" % ",".join(builds))
	var arten: PackedStringArray = PackedStringArray()
	for a: StringName in MessungStand.ARTEN:
		arten.append(_text(String(a)))
	t.append(",\"arten\":[%s]" % ",".join(arten))
	t.append(",\"test_tage\":%d" % test_tage)
	t.append(",\"start\":[%d,%d]" % [stand.start_utc_s, stand.start_offset_min])
	var welt: PackedStringArray = PackedStringArray()
	for w: MessungStand.Weltwechsel in stand.weltwechsel:
		welt.append("[%d,%d,%d]" % [w.wand_utc_s, w.position_besuche, w.position_eingriffe])
	t.append(",\"weltwechsel\":[%s]" % ",".join(welt))
	var besuche: PackedStringArray = PackedStringArray()
	for i: int in stand.besuche_anzahl():
		var b: MessungStand.BesuchsSatz = stand.besuch(i)
		besuche.append("[%d,%d,%d,%d,%d]" % [b.wand_utc_s, b.offset_min, b.build, b.hub_pm, b.regionen])
	t.append(",\"besuche\":[%s]" % ",".join(besuche))
	var eingriffe: PackedStringArray = PackedStringArray()
	for i: int in stand.eingriffe_anzahl():
		eingriffe.append(_eingriff(stand.eingriff(i)))
	t.append(",\"eingriffe\":[%s]" % ",".join(eingriffe))
	t.append(",\"verworfen\":{\"besuche\":%d,\"eingriffe\":%d,\"builds\":%d,\"weltwechsel\":%d}}" % [
			stand.besuche_verworfen, stand.eingriffe_verworfen, stand.builds_verworfen, stand.weltwechsel_verworfen])
	return "".join(t)


## Dateiname zum Teilen: `otd-messung-JJJJ-MM-TT.json` nach dem lokalen Kalendertag (UTC plus Offset).
## Rein ganzzahlig, ohne Wanduhr-API (Architektur-Scan `wanduhr`): gregorianischer Kalender aus dem
## Tag seit 1970-01-01, abrundend auch für negative Sekunden.
static func dateiname(utc_s: int, offset_min: int) -> String:
	var s: int = utc_s + offset_min * 60
	var tage: int = floori_div(s, 86_400) + 719_468
	var ara: int = floori_div(tage, 146_097)
	var ara_tage: int = tage - ara * 146_097
	var jahr_der_ara: int = (ara_tage - ara_tage / 1_460 + ara_tage / 36_524 - ara_tage / 146_096) / 365
	var jahres_tage: int = ara_tage - (365 * jahr_der_ara + jahr_der_ara / 4 - jahr_der_ara / 100)
	var mp: int = (5 * jahres_tage + 2) / 153
	var monatstag: int = jahres_tage - (153 * mp + 2) / 5 + 1
	var monat: int = mp + 3 if mp < 10 else mp - 9
	var jahr: int = jahr_der_ara + ara * 400 + (1 if monat <= 2 else 0)
	return "otd-messung-%04d-%02d-%02d.json" % [jahr, monat, monatstag]


## Ganzzahlige Division, die zu −∞ abrundet.
static func floori_div(a: int, b: int) -> int:
	var q: int = a / b
	if (a % b != 0) and ((a < 0) != (b < 0)):
		q -= 1
	return q


static func _eingriff(e: MessungStand.EingriffsSatz) -> String:
	var werte: String = "null,null,null,null"
	if e.status == MessungStand.STATUS_BEWERTET or e.status == MessungStand.STATUS_MIT_KAUF:
		werte = "%d,%d,%d,%d" % [e.sp, e.se, e.vergleich, e.abstand]
	return "[%d,%d,%d,%s,%d,%d]" % [e.eingriffs_id, e.art, e.status, werte, e.vollstaendig, e.build]


# JSON-Text mit Anführungszeichen; maskiert `"`, `\` und Steuerzeichen, alles andere bleibt UTF-8.
static func _text(s: String) -> String:
	var aus: String = "\""
	for i: int in s.length():
		var c: int = s.unicode_at(i)
		if c == 0x22:
			aus += "\\\""
		elif c == 0x5C:
			aus += "\\\\"
		elif c < 0x20:
			aus += "\\u%04x" % c
		else:
			aus += String.chr(c)
	return aus + "\""
