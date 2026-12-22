## Umrechnung der Strom-Einträge in Zeichen-Zeiten des Logstreifens (GDD `zeitraffer-rueckkehr-logbuch.md`, Regel 6,
## AC-16 Teil Zeichen; ADR-0007 §3). Die IDs kommen aus den Regeldaten, nicht aus dem Test.
extends GdUnitTestSuite

const PFAD_REGELDATEN: String = "res://assets/data/regeldaten/regeldaten.json"
const SPIELER: int = 1
const KI: int = 2
const WELT: int = 0
const T: int = 90000
## Planungsnummer k eines Ereignisses (Wert 4).
const K: int = 17


func _ids() -> Dictionary:
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PFAD_REGELDATEN)) as Dictionary
	var ids: Dictionary = {}
	for art: Dictionary in (daten["ereignisse"] as Dictionary)["ereignisarten"]:
		ids[StringName(art["name"])] = int(art["id"])
	return ids


func _eintrag(t: int, art: StringName, besitzer: int, wert4: int = 0) -> PackedInt64Array:
	return PackedInt64Array([t, _ids()[art], 4242, besitzer, wert4, 0])


func test_ankunft_nur_vom_spieler() -> void:
	var strom: PackedInt64Array = _eintrag(T, &"ankunft", SPIELER)
	strom.append_array(_eintrag(T + 10, &"ankunft", KI))
	strom.append_array(_eintrag(T + 20, &"ankunft", SPIELER))
	var teil: StreifenZeichenQuelle.Teil = StreifenZeichenQuelle.teilen(strom, _ids())
	assert_array(Array(teil.ankuenfte)).is_equal([T, T + 20])
	assert_bool(teil.stichtage.is_empty() and teil.beginne.is_empty() and teil.enden.is_empty()).is_true()


func test_stichtag_nur_vom_spieler() -> void:
	var strom: PackedInt64Array = _eintrag(T, &"stichtag", KI)
	strom.append_array(_eintrag(T + 5, &"stichtag", SPIELER))
	var teil: StreifenZeichenQuelle.Teil = StreifenZeichenQuelle.teilen(strom, _ids())
	assert_array(Array(teil.stichtage)).is_equal([T + 5])
	assert_bool(teil.ankuenfte.is_empty()).is_true()


func test_ereignis_beginn_und_ende_der_welt_mit_kennung() -> void:
	var strom: PackedInt64Array = _eintrag(T, &"ereignis_beginn", WELT, K)
	strom.append_array(_eintrag(T + 600, &"ereignis_ende", WELT, K))
	var teil: StreifenZeichenQuelle.Teil = StreifenZeichenQuelle.teilen(strom, _ids())
	assert_array(Array(teil.beginne)).is_equal([T])
	assert_array(Array(teil.beginn_kennungen)).is_equal([K])
	assert_array(Array(teil.enden)).is_equal([T + 600])
	assert_array(Array(teil.ende_kennungen)).is_equal([K])


func test_andere_arten_und_kommandos_werden_keine_zeichen() -> void:
	var strom: PackedInt64Array = _eintrag(T, &"abfahrt", SPIELER)
	strom.append_array(_eintrag(T, &"ereignis_planen", WELT, K))
	strom.append_array(PackedInt64Array([T, 65536 + 1, 4242, KI, 0, 0]))
	var teil: StreifenZeichenQuelle.Teil = StreifenZeichenQuelle.teilen(strom, _ids())
	assert_bool(teil.leer()).is_true()


func test_ohne_tabelle_keine_zeichen() -> void:
	var teil: StreifenZeichenQuelle.Teil = StreifenZeichenQuelle.teilen(_eintrag(T, &"ankunft", SPIELER), {})
	assert_bool(teil.leer()).is_true()


func test_unvollstaendiger_eintrag_wird_ignoriert() -> void:
	var strom: PackedInt64Array = _eintrag(T, &"ankunft", SPIELER)
	strom.append_array(PackedInt64Array([T + 1, 0, 0]))
	assert_array(Array(StreifenZeichenQuelle.teilen(strom, _ids()).ankuenfte)).is_equal([T])


func _ereignis(k: int, zustand: int, beginn: int, ende: int) -> EreignisseLesesicht.EreignisSicht:
	var e: EreignisseLesesicht.EreignisSicht = EreignisseLesesicht.EreignisSicht.new()
	e.kennung = k
	e.zustand = zustand
	e.beginn = beginn
	e.ende = ende
	return e


# ADR-0007 §3, Nachtrag 2026-12-22: Ein beim Laden schon aktives Ereignis hat keinen Beginn im Strom; seine Klammer
# beginnt bei t0 und trägt die Planungsnummer k, damit ein späteres Ende sie schließt.
func test_offene_klammern_nur_fuer_beim_laden_aktive_ereignisse() -> void:
	var ereignisse: Array[EreignisseLesesicht.EreignisSicht] = [
		_ereignis(K, EreignisEintrag.AKTIV, T - 3600, T + 86400),
		_ereignis(K + 1, EreignisEintrag.ANGEKUENDIGT, T + 600, T + 7200),
		_ereignis(K + 2, EreignisEintrag.BEENDET, T - 9000, T - 1800),
		_ereignis(K + 3, EreignisEintrag.AKTIV, T - 60, T + 60),
	]
	var teil: StreifenZeichenQuelle.Teil = StreifenZeichenQuelle.offene_klammern(ereignisse, T)
	assert_array(Array(teil.beginne)).is_equal([T, T])
	assert_array(Array(teil.beginn_kennungen)).is_equal([K, K + 3])
	assert_bool(teil.enden.is_empty() and teil.ankuenfte.is_empty() and teil.stichtage.is_empty()).is_true()


func test_offene_klammern_ohne_ereignisse_leer() -> void:
	var leer: Array[EreignisseLesesicht.EreignisSicht] = []
	assert_bool(StreifenZeichenQuelle.offene_klammern(leer, T).leer()).is_true()
