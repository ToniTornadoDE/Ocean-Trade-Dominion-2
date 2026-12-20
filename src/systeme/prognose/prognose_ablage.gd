## Ablage der Prognose (GDD prognose.md, Regel 13 und Formel `ablage_groesse`; ADR-0006 §2): je Eingriffs-ID ein Eintrag mit
## Kommandoart, `delta` und `erl(Basis)` je erreichtem Messpunkt, der Stufe des spätesten Messpunkts, „lohnt ab“ und den Flags
## „eigener Nachweis“, „vollständig“ und „ungültig“. Die Ablage wächst mit jedem Messpunkt und hält höchstens `ablage_max`
## Einträge (Stellschraube der Klasse B). Beim Überlauf fällt zuerst der älteste Eintrag ohne eigenen Nachweis weg, danach der
## älteste überhaupt. Reihenfolge im Speicher: ältester Eintrag zuerst. Sie hält keinen Simulationszustand und gehört nicht zur
## Prüfsumme. Sichern und Laden über den Spielstand ist Story 016, das Flag „ungültig“ setzt Story 018 (hier nur Feld und Kodierung).
## Kein Fließkomma: alle Werte sind Ganzzahlen (in der JSON-Fassung unter 2^53).
class_name PrognoseAblage
extends RefCounted

## Platz für Messpunkte je Eintrag in der binären Fassung (GDD Tuning Knobs: höchstens 5 Messpunkte).
const MESSPUNKT_PLAETZE: int = 5
## Größe eines Eintrags binär: Eingriffs-ID 4, fünf Ein-Byte-Felder (Art, erreicht, Stufe, Index „lohnt ab“, Flags),
## `delta` und `erl(Basis)` je 5 · 8 Byte. Gleich 89.
const EINTRAG_BYTE: int = 4 + 5 * 1 + MESSPUNKT_PLAETZE * 8 + MESSPUNKT_PLAETZE * 8
## Obergrenze der JSON-Zahlen (2^53): Godot-JSON liest Zahlen als Fließkomma, darüber ginge Genauigkeit verloren.
const JSON_GRENZE: int = 1 << 53
const FLAG_EIGENER_NACHWEIS: int = 1
const FLAG_VOLLSTAENDIG: int = 2
const FLAG_UNGUELTIG: int = 4
const STUFE_MIN: int = -3
const STUFE_MAX: int = 3


## Ein Eintrag der Ablage; nur lesbar von außen ([method Array] der Listen kommt als Kopie heraus).
class Eintrag extends RefCounted:
	## Eingriffs-ID der Maßnahme (4 Byte, ohne Vorzeichen).
	var eingriffs_id: int:
		get:
			return _eingriffs_id
	## Nummer der Kommandoart (1 Byte), nicht der Name.
	var art: int:
		get:
			return _art
	## Zahl der erreichten Messpunkte, 0 bis [constant PrognoseAblage.MESSPUNKT_PLAETZE].
	var erreicht: int:
		get:
			return _delta.size()
	## `delta` je erreichtem Messpunkt (Kopie).
	var delta: Array[int]:
		get:
			return _delta.duplicate()
	## `erl(Basis)` je erreichtem Messpunkt (Kopie).
	var erl_basis: Array[int]:
		get:
			return _erl_basis.duplicate()
	## Stufe am spätesten erreichten Messpunkt, −3 bis +3; 0, solange nichts erreicht ist.
	var stufe_idx: int:
		get:
			return _stufe_idx
	## 0-basierter Index des Messpunkts von „lohnt ab“; −1 ohne Angabe. Stets kleiner als [member erreicht] (GDD `lohnt_ab`: j* < r).
	var lohnt_ab_idx: int:
		get:
			return _lohnt_ab_idx
	## Wahr, wenn die Maßnahme einen eigenen Nachweis hat (schützt vor dem Verdrängen beim Überlauf).
	var eigener_nachweis: bool:
		get:
			return _eigener_nachweis
	## Wahr, wenn der Abschluss vollständig endete (alle Messpunkte); falsch bei „Abgelegt unvollständig“ und solange er läuft.
	var vollstaendig: bool:
		get:
			return _vollstaendig
	## Wahr, wenn der Eintrag ungültig ist (Bedeutung: Story 018).
	var ungueltig: bool:
		get:
			return _ungueltig

	var _eingriffs_id: int = 0
	var _art: int = 0
	var _delta: Array[int] = []
	var _erl_basis: Array[int] = []
	var _stufe_idx: int = 0
	var _lohnt_ab_idx: int = -1
	var _eigener_nachweis: bool = false
	var _vollstaendig: bool = false
	var _ungueltig: bool = false

	## Tiefe Kopie des Eintrags.
	func kopie() -> Eintrag:
		var e: Eintrag = Eintrag.new()
		e._eingriffs_id = _eingriffs_id
		e._art = _art
		e._delta = _delta.duplicate()
		e._erl_basis = _erl_basis.duplicate()
		e._stufe_idx = _stufe_idx
		e._lohnt_ab_idx = _lohnt_ab_idx
		e._eigener_nachweis = _eigener_nachweis
		e._vollstaendig = _vollstaendig
		e._ungueltig = _ungueltig
		return e

	## Kodiert den Eintrag in genau [constant PrognoseAblage.EINTRAG_BYTE] Byte; unbelegte Messpunkt-Plätze sind 0.
	func zu_bytes() -> PackedByteArray:
		var b: PackedByteArray = PackedByteArray()
		b.resize(EINTRAG_BYTE)
		b.encode_u32(0, _eingriffs_id)
		b.encode_u8(4, _art)
		b.encode_u8(5, _delta.size())
		b.encode_s8(6, _stufe_idx)
		b.encode_s8(7, _lohnt_ab_idx)
		var flags: int = 0
		if _eigener_nachweis:
			flags |= FLAG_EIGENER_NACHWEIS
		if _vollstaendig:
			flags |= FLAG_VOLLSTAENDIG
		if _ungueltig:
			flags |= FLAG_UNGUELTIG
		b.encode_u8(8, flags)
		for i: int in _delta.size():
			b.encode_s64(9 + i * 8, _delta[i])
			b.encode_s64(9 + MESSPUNKT_PLAETZE * 8 + i * 8, _erl_basis[i])
		return b

	## JSON-fähige Fassung (nur Ganzzahlen, Wahrheitswerte und Listen). Nach dem JSON-Rundlauf kommen die Ganzzahlen als
	## Fließkomma zurück; [method PrognoseAblage.eintrag_aus_dictionary] wandelt sie bitgleich zurück.
	func zu_dictionary() -> Dictionary:
		return {
			"eingriffs_id": _eingriffs_id,
			"art": _art,
			"delta": _delta.duplicate(),
			"erl_basis": _erl_basis.duplicate(),
			"stufe_idx": _stufe_idx,
			"lohnt_ab_idx": _lohnt_ab_idx,
			"eigener_nachweis": _eigener_nachweis,
			"vollstaendig": _vollstaendig,
			"ungueltig": _ungueltig,
		}

	## Wahr, wenn alle Zahlen des Eintrags betragsmäßig unter [constant PrognoseAblage.JSON_GRENZE] liegen.
	func json_sicher() -> bool:
		for v: int in _delta:
			if v <= -JSON_GRENZE or v >= JSON_GRENZE:
				return false
		for v: int in _erl_basis:
			if v <= -JSON_GRENZE or v >= JSON_GRENZE:
				return false
		return true


var _ablage_max: int = 0
var _eintraege: Array[Eintrag] = []


## Neue leere Ablage mit der Höchstzahl [param ablage_max] (Stellschraube `ablage_max`). Der Lader prüft den Bereich beim Laden
## (Spanne aus [constant WeltSchema.PROGNOSE_STELLSCHRAUBEN]); hier wird ein Wert außerhalb der Spanne als Schutz darauf begrenzt.
func _init(ablage_max: int) -> void:
	var spanne: Dictionary = WeltSchema.PROGNOSE_STELLSCHRAUBEN[&"ablage_max"]
	_ablage_max = clampi(ablage_max, spanne[WeltSchema.MIN] as int, spanne[WeltSchema.MAX] as int)


## Größe der vollen Ablage in Byte binär (Formel `ablage_groesse`): `ablage_max · eintrag_byte`.
static func ablage_byte(ablage_max: int) -> int:
	return ablage_max * EINTRAG_BYTE


## Höchstzahl der Einträge.
func ablage_max() -> int:
	return _ablage_max


## Zahl der Einträge.
func groesse() -> int:
	return _eintraege.size()


## Wahr, wenn ein Eintrag mit [param eingriffs_id] vorliegt.
func hat(eingriffs_id: int) -> bool:
	return _index_von(eingriffs_id) >= 0


## Eine Kopie des Eintrags zu [param eingriffs_id] oder `null`. Änderungen an der Kopie wirken nicht auf die Ablage.
func eintrag(eingriffs_id: int) -> Eintrag:
	var i: int = _index_von(eingriffs_id)
	return null if i < 0 else _eintraege[i].kopie()


## Kopien aller Einträge, ältester zuerst.
func eintraege() -> Array[Eintrag]:
	var r: Array[Eintrag] = []
	for e: Eintrag in _eintraege:
		r.append(e.kopie())
	return r


## Legt den Eintrag für [param eingriffs_id] ohne Messpunkt an. [param art] ist die Nummer der Kommandoart (0 bis 255).
## Ist die Ablage voll, fällt vorher ein Eintrag weg: zuerst der älteste ohne eigenen Nachweis, danach der älteste überhaupt.
## Falsch ohne Wirkung bei doppelter oder nicht kodierbarer ID, nicht kodierbarer Art.
func anlegen(eingriffs_id: int, art: int, eigener_nachweis: bool) -> bool:
	if hat(eingriffs_id):
		return false
	if eingriffs_id < 0 or eingriffs_id > 0xFFFFFFFF or art < 0 or art > 255:
		return false
	while _eintraege.size() >= _ablage_max:
		_aeltesten_verwerfen()
	var e: Eintrag = Eintrag.new()
	e._eingriffs_id = eingriffs_id
	e._art = art
	e._eigener_nachweis = eigener_nachweis
	_eintraege.append(e)
	return true


## Hängt den nächsten Messpunkt an Eintrag [param eingriffs_id]: `delta` und `erl(Basis)` des Messpunkts, die Stufe
## ([param stufe_idx], −3 bis +3; sie ersetzt die bisherige) und der Index von „lohnt ab“ (−1 bis 4). Der Eintrag wächst um
## genau 1 Messpunkt. [param lohnt_ab_idx] liegt unter der Zahl der Messpunkte nach dem Anfügen (GDD `lohnt_ab`: j* < r).
## Falsch ohne Wirkung bei unbekannter ID, vollem Eintrag, Wert außerhalb des Bereichs oder einer Zahl ab 2^53.
func messpunkt_anfuegen(eingriffs_id: int, delta: int, erl_basis: int, stufe_idx: int, lohnt_ab_idx: int) -> bool:
	var e: Eintrag = _intern(eingriffs_id)
	if e == null or e._delta.size() >= MESSPUNKT_PLAETZE:
		return false
	# GDD `lohnt_ab`: j* < r, also 0-basierter Index unter der Zahl der Messpunkte nach dem Anfügen.
	if stufe_idx < STUFE_MIN or stufe_idx > STUFE_MAX or lohnt_ab_idx < -1 or lohnt_ab_idx > e._delta.size():
		return false
	if delta <= -JSON_GRENZE or delta >= JSON_GRENZE or erl_basis <= -JSON_GRENZE or erl_basis >= JSON_GRENZE:
		return false
	e._delta.append(delta)
	e._erl_basis.append(erl_basis)
	e._stufe_idx = stufe_idx
	e._lohnt_ab_idx = lohnt_ab_idx
	return true


## Setzt das Flag „vollständig“ (Abschluss endet „Abgelegt vollständig“ oder „unvollständig“). Falsch bei unbekannter ID.
func vollstaendig_setzen(eingriffs_id: int, vollstaendig: bool) -> bool:
	var e: Eintrag = _intern(eingriffs_id)
	if e == null:
		return false
	e._vollstaendig = vollstaendig
	return true


## Setzt das Flag „ungültig“ (Story 018 gibt ihm die Bedeutung). Falsch bei unbekannter ID.
func ungueltig_setzen(eingriffs_id: int, ungueltig: bool) -> bool:
	var e: Eintrag = _intern(eingriffs_id)
	if e == null:
		return false
	e._ungueltig = ungueltig
	return true


## Entfernt den Eintrag zu [param eingriffs_id] (Rückbau eines halb angelegten Eintrags beim Laden). Falsch bei unbekannter ID.
func entfernen(eingriffs_id: int) -> bool:
	var i: int = _index_von(eingriffs_id)
	if i < 0:
		return false
	_eintraege.remove_at(i)
	return true


## Alle Einträge binär hintereinander, ältester zuerst; Länge `groesse() · EINTRAG_BYTE`.
func zu_bytes() -> PackedByteArray:
	var b: PackedByteArray = PackedByteArray()
	for e: Eintrag in _eintraege:
		b.append_array(e.zu_bytes())
	return b


## JSON-fähige Liste aller Einträge, ältester zuerst.
func zu_liste() -> Array:
	var l: Array = []
	for e: Eintrag in _eintraege:
		l.append(e.zu_dictionary())
	return l


## Baut einen Eintrag aus der Fassung von [method Eintrag.zu_dictionary], auch nach dem JSON-Rundlauf (Zahlen als Fließkomma).
## `null` bei fehlendem Feld, falscher Länge oder Wert außerhalb des Bereichs.
static func eintrag_aus_dictionary(d: Dictionary) -> Eintrag:
	for k: String in ["eingriffs_id", "art", "delta", "erl_basis", "stufe_idx", "lohnt_ab_idx", "eigener_nachweis", "vollstaendig", "ungueltig"]:
		if not d.has(k):
			return null
	var delta_roh: Array = d["delta"]
	var erl_roh: Array = d["erl_basis"]
	if delta_roh.size() != erl_roh.size() or delta_roh.size() > MESSPUNKT_PLAETZE:
		return null
	var e: Eintrag = Eintrag.new()
	e._eingriffs_id = int(d["eingriffs_id"])
	e._art = int(d["art"])
	for i: int in delta_roh.size():
		e._delta.append(int(delta_roh[i]))
		e._erl_basis.append(int(erl_roh[i]))
	e._stufe_idx = int(d["stufe_idx"])
	e._lohnt_ab_idx = int(d["lohnt_ab_idx"])
	e._eigener_nachweis = d["eigener_nachweis"] as bool
	e._vollstaendig = d["vollstaendig"] as bool
	e._ungueltig = d["ungueltig"] as bool
	if e._eingriffs_id < 0 or e._eingriffs_id > 0xFFFFFFFF or e._art < 0 or e._art > 255 or not e.json_sicher():
		return null
	if e._stufe_idx < STUFE_MIN or e._stufe_idx > STUFE_MAX or e._lohnt_ab_idx < -1 or e._lohnt_ab_idx >= e._delta.size():
		return null
	return e


func _intern(eingriffs_id: int) -> Eintrag:
	var i: int = _index_von(eingriffs_id)
	return null if i < 0 else _eintraege[i]


func _index_von(eingriffs_id: int) -> int:
	for i: int in _eintraege.size():
		if _eintraege[i]._eingriffs_id == eingriffs_id:
			return i
	return -1


## Entfernt den ältesten Eintrag ohne eigenen Nachweis, sonst den ältesten überhaupt.
func _aeltesten_verwerfen() -> void:
	for i: int in _eintraege.size():
		if not _eintraege[i]._eigener_nachweis:
			_eintraege.remove_at(i)
			return
	_eintraege.remove_at(0)
