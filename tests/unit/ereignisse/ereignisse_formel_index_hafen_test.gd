## Prüft die Formeln `ereignis_index` und `hafen_wahl` (Ereignisse Story 004; GDD AC-1, AC-2).
extends GdUnitTestSuite

const W: int = 12582912
const ART_PLANEN: int = 7
const K_MAX: int = 536870911


func _freie(von: int, bis: int) -> Array[int]:
	var r: Array[int] = []
	for h: int in range(von, bis + 1):
		r.append(h)
	return r


# AC-1: Beispiele des Index.
func test_ac1_index_beispiele() -> void:
	assert_int(EreignisFormeln.index(0, 0)).is_equal(0)
	assert_int(EreignisFormeln.index(0, 4)).is_equal(4)
	assert_int(EreignisFormeln.index(1, 0)).is_equal(8)
	assert_int(EreignisFormeln.index(5, 3)).is_equal(43)
	assert_int(EreignisFormeln.index(K_MAX, 4)).is_equal(4294967292)


# AC-1: Eine Planung ruft den Stub genau fünfmal mit 8k bis 8k + 4 in Reihenfolge, nie mit 8k + 5 bis 8k + 7.
func test_ac1_fuenf_ziehungen_mit_den_indizes_8k_bis_8k_plus_4() -> void:
	var stub: ZwStub = ZwStub.new()
	for k: int in [0, 5, 99]:
		stub.protokoll.clear()
		for i: int in EreignisFormeln.ZIEHUNGEN:
			stub.zufall_wert(W, ART_PLANEN, EreignisFormeln.index(k, i))
		var erwartet: Array[int] = [8 * k, 8 * k + 1, 8 * k + 2, 8 * k + 3, 8 * k + 4]
		assert_array(stub.indizes(W, ART_PLANEN)).is_equal(erwartet)
	assert_int(EreignisFormeln.ZIEHUNGEN).is_equal(5)


# AC-1: Über die Planungen 0 bis 99 steigt der Index streng.
func test_ac1_index_steigt_streng_ueber_100_planungen() -> void:
	var vorher: int = -1
	for k: int in 100:
		for i: int in EreignisFormeln.ZIEHUNGEN:
			var n: int = EreignisFormeln.index(k, i)
			assert_bool(n > vorher).is_true()
			vorher = n


# AC-2: Tabelle der Hafenwahl.
func test_ac2_hafenwahl_tabelle() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(EreignisFormeln.hafen_wahl(2555591991, _freie(4, 12), fehler)).is_equal(9)
	assert_int(EreignisFormeln.hafen_wahl(0, _freie(4, 12), fehler)).is_equal(4)
	assert_int(EreignisFormeln.hafen_wahl(4294967295, _freie(4, 12), fehler)).is_equal(12)
	assert_int(EreignisFormeln.hafen_wahl(2147483648, _freie(1, 12), fehler)).is_equal(7)
	for w: int in [0, 1, 2147483648, 4294967295]:
		assert_int(EreignisFormeln.hafen_wahl(w, [4] as Array[int], fehler)).is_equal(4)
	assert_int(fehler.wert).is_equal(0)


# Index innerhalb der Liste, gerechnet als (w_h * n_f) >> 32.
func test_ac2_indexformel() -> void:
	assert_int(EreignisFormeln.hafen_index(2555591991, 9)).is_equal(5)
	assert_int(EreignisFormeln.hafen_index(4294967295, 9)).is_equal(8)
	assert_int(EreignisFormeln.hafen_index(2147483648, 12)).is_equal(6)


# Leere Liste: kein Hafen, `zufall_bereich` wird nicht gerufen, der Fehlerzähler bleibt.
func test_leere_liste_liefert_keinen_hafen_ohne_fehler() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(EreignisFormeln.hafen_wahl(123, [] as Array[int], fehler)).is_equal(EreignisFormeln.KEIN_HAFEN)
	assert_int(fehler.wert).is_equal(0)


# Die Wahl hängt nur von der Menge ab: die Eingabereihenfolge ändert nichts.
func test_wahl_ordnet_nach_hafenkennung() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var durcheinander: Array[int] = [12, 4, 9, 5, 6, 7, 8, 10, 11]
	assert_int(EreignisFormeln.hafen_wahl(2555591991, durcheinander, fehler)).is_equal(9)
	assert_array(durcheinander).is_equal([12, 4, 9, 5, 6, 7, 8, 10, 11])
