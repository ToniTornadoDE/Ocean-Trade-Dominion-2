## Prüft Kennungen und Besitz: `quelle`, Bereiche, Eingriffs-ID, Bewegungskennungen
## (Story simulationskern-015, GDD Regeln 15 und 16, AC-22, AC-23, AC-56).
extends GdUnitTestSuite

const ART_ABFAHRT: int = 1
const ART_LADUNG: int = 2
const ART_BUCHUNG: int = 3


## Abfahrt, Ladung und Buchung als Bewegungsobjekte: Kennung = (quelle, zaehler), keine Eingriffs-ID.
class Bewegung:
	extends RefCounted
	var quelle: int = 0
	var zaehler: int = 0


func _bewegung(besitz: Besitz, quelle: int, art: int, fehler: Fehlerzaehler) -> Bewegung:
	var b: Bewegung = Bewegung.new()
	b.quelle = quelle
	b.zaehler = besitz.bewegung_vergeben(quelle, art, fehler)
	return b


func test_quelle_bilden_besitzer_255_letzte_laufnummer_ist_2_hoch_31_minus_1() -> void:
	# AC-56, erster Teil
	assert_int(Kennungen.quelle_bilden(255, 8388607)).is_equal(2147483647)
	assert_int(Kennungen.quelle_bilden(1, 8388607)).is_equal(16777215)
	assert_int(Kennungen.quelle_bilden(2, 8388607)).is_equal(25165823)
	assert_int(Kennungen.konto_quelle(2)).is_equal(25165823)
	assert_int(Kennungen.konto_quelle(0)).is_equal(Kennungen.KEINE_QUELLE)


func test_quelle_bilden_ausserhalb_der_bereiche_ist_keine_quelle() -> void:
	assert_int(Kennungen.quelle_bilden(256, 0)).is_equal(Kennungen.KEINE_QUELLE)
	assert_int(Kennungen.quelle_bilden(-1, 0)).is_equal(Kennungen.KEINE_QUELLE)
	assert_int(Kennungen.quelle_bilden(1, 8388608)).is_equal(Kennungen.KEINE_QUELLE)
	assert_int(Kennungen.quelle_bilden(1, -1)).is_equal(Kennungen.KEINE_QUELLE)


func test_zerlegen_und_bereich_nach_bit_22() -> void:
	var quelle: int = Kennungen.quelle_bilden(2, 4194304 + 5)
	assert_int(Kennungen.besitzer_von(quelle)).is_equal(2)
	assert_int(Kennungen.laufnummer_von(quelle)).is_equal(4194309)
	assert_int(Kennungen.bereich_von(4194309)).is_equal(1)
	assert_int(Kennungen.bereich_von(4194303)).is_equal(0)
	assert_int(Kennungen.besitzer_von(-3)).is_equal(-1)


func test_erste_stammobjekte_je_bereich_und_welt_quelle_0_bleibt_frei() -> void:
	var besitz: Besitz = Besitz.new()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(besitz.stammobjekt_vergeben(1, 0, fehler)).is_equal(8388608)
	assert_int(besitz.stammobjekt_vergeben(1, 0, fehler)).is_equal(8388609)
	assert_int(besitz.stammobjekt_vergeben(2, 1, fehler)).is_equal(2 * 8388608 + 4194304)
	assert_int(besitz.stammobjekt_vergeben(0, 0, fehler)).is_equal(1)
	assert_int(fehler.wert).is_equal(0)


func test_vormerken_aendert_nichts_und_vergeben_liefert_dieselbe_quelle() -> void:
	var besitz: Besitz = Besitz.new()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var vorgemerkt: int = besitz.stammobjekt_vormerken(1, 1)
	assert_int(besitz.stammobjekt_vormerken(1, 1)).is_equal(vorgemerkt)
	assert_int(besitz.stammobjekt_vergeben(1, 1, fehler)).is_equal(vorgemerkt)
	assert_int(besitz.stammobjekt_vormerken(1, 1)).is_equal(vorgemerkt + 1)
	assert_int(besitz.eingriff_vormerken()).is_equal(1)
	assert_int(besitz.eingriff_vormerken()).is_equal(1)


func test_bereiche_zaehlen_je_besitzer_getrennt_und_ohne_wiederverwendung() -> void:
	var besitz: Besitz = Besitz.new()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var gesehen: Dictionary = {}
	for besitzer: int in [1, 2]:
		for bereich: int in [0, 1]:
			for i: int in range(4):
				var q: int = besitz.stammobjekt_vergeben(besitzer, bereich, fehler)
				assert_bool(gesehen.has(q)).is_false()
				gesehen[q] = true
				assert_int(Kennungen.besitzer_von(q)).is_equal(besitzer)
				assert_int(Kennungen.bereich_von(Kennungen.laufnummer_von(q))).is_equal(bereich)
	assert_int(fehler.wert).is_equal(0)


func test_ac23_ungueltiger_besitzer_legt_nichts_an_und_e_steigt() -> void:
	# AC-23
	var besitz: Besitz = Besitz.new()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var vorher: PackedInt64Array = _abschnitt(besitz)
	assert_int(besitz.stammobjekt_vergeben(256, 0, fehler)).is_equal(Kennungen.KEINE_QUELLE)
	assert_int(fehler.wert).is_equal(1)
	assert_int(besitz.stammobjekt_vergeben(-1, 1, fehler)).is_equal(Kennungen.KEINE_QUELLE)
	assert_int(fehler.wert).is_equal(2)
	assert_int(besitz.stammobjekt_vergeben(1, 2, fehler)).is_equal(Kennungen.KEINE_QUELLE)
	assert_int(fehler.wert).is_equal(3)
	assert_int(besitz.bewegung_vergeben(-5, ART_LADUNG, fehler)).is_equal(-1)
	assert_int(fehler.wert).is_equal(4)
	assert_array(_abschnitt(besitz)).is_equal(vorher)


func test_ac56_letzte_laufnummer_des_besitzers_255_ist_dem_konto_vorbehalten() -> void:
	# AC-56: Bereich 1 endet bei 2^23-2; Ereignis-Stammobjekt danach wird nicht angelegt
	var besitz: Besitz = Besitz.new()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	assert_bool(besitz.zaehler_laden(255, 1, 8388606)).is_true()
	assert_int(besitz.stammobjekt_vergeben(255, 1, fehler)).is_equal(2147483646)
	assert_int(fehler.wert).is_equal(0)
	assert_int(besitz.stammobjekt_vormerken(255, 1)).is_equal(Kennungen.KEINE_QUELLE)
	assert_int(besitz.stammobjekt_vergeben(255, 1, fehler)).is_equal(Kennungen.KEINE_QUELLE)
	assert_int(fehler.wert).is_equal(1)
	assert_int(besitz.stammobjekt_vergeben(255, 1, fehler)).is_not_equal(2147483647)
	assert_int(fehler.wert).is_equal(2)
	# Spielerkommando (Bereich 0) bleibt möglich
	assert_int(besitz.stammobjekt_vergeben(255, 0, fehler)).is_equal(255 * 8388608)
	assert_int(fehler.wert).is_equal(2)
	# Zähler hinter dem Bereichsende ist nicht ladbar
	assert_bool(besitz.zaehler_laden(255, 1, 8388608)).is_false()


func test_bereich_0_erschoepft_sich_bei_bit_22_ohne_in_bereich_1_zu_laufen() -> void:
	var besitz: Besitz = Besitz.new()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	besitz.zaehler_laden(1, 0, 4194303)
	assert_int(besitz.stammobjekt_vergeben(1, 0, fehler)).is_equal(8388608 + 4194303)
	assert_int(besitz.stammobjekt_vergeben(1, 0, fehler)).is_equal(Kennungen.KEINE_QUELLE)
	assert_int(fehler.wert).is_equal(1)
	assert_int(besitz.naechste_laufnummer(1, 1)).is_equal(4194304)


func test_welt_bereich_1_reicht_bis_zur_letzten_laufnummer() -> void:
	assert_int(Kennungen.letzte_laufnummer(0, 1)).is_equal(8388607)
	assert_int(Kennungen.letzte_laufnummer(1, 1)).is_equal(8388606)
	assert_int(Kennungen.erste_laufnummer(0, 0)).is_equal(1)


func test_eingriff_id_laeuft_von_1_bis_2_hoch_32_minus_1_dann_0_und_e() -> void:
	var besitz: Besitz = Besitz.new()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(besitz.eingriff_vergeben(fehler)).is_equal(1)
	assert_int(besitz.eingriff_vergeben(fehler)).is_equal(2)
	assert_bool(besitz.eingriff_laden(4294967295)).is_true()
	assert_int(besitz.eingriff_vergeben(fehler)).is_equal(4294967295)
	assert_int(fehler.wert).is_equal(0)
	assert_int(besitz.eingriff_vergeben(fehler)).is_equal(0)
	assert_int(fehler.wert).is_equal(1)
	assert_bool(Kennungen.eingriff_id_gueltig(0)).is_false()
	assert_bool(Kennungen.eingriff_id_gueltig(4294967295)).is_true()
	assert_bool(Kennungen.eingriff_id_gueltig(4294967296)).is_false()
	assert_bool(besitz.eingriff_laden(4294967297)).is_false()


func test_bewegungszaehler_je_stammobjekt_und_art_erschoepft_nach_2_hoch_32() -> void:
	var besitz: Besitz = Besitz.new()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var q: int = Kennungen.quelle_bilden(1, 3)
	var q2: int = Kennungen.quelle_bilden(1, 4)
	assert_int(besitz.bewegung_vergeben(q, ART_LADUNG, fehler)).is_equal(0)
	assert_int(besitz.bewegung_vergeben(q, ART_LADUNG, fehler)).is_equal(1)
	assert_int(besitz.bewegung_vergeben(q, ART_ABFAHRT, fehler)).is_equal(0)
	assert_int(besitz.bewegung_vergeben(q2, ART_LADUNG, fehler)).is_equal(0)
	assert_bool(besitz.bewegung_laden(q, ART_LADUNG, 4294967295)).is_true()
	assert_int(besitz.bewegung_vergeben(q, ART_LADUNG, fehler)).is_equal(4294967295)
	assert_int(fehler.wert).is_equal(0)
	assert_int(besitz.bewegung_vergeben(q, ART_LADUNG, fehler)).is_equal(-1)
	assert_int(fehler.wert).is_equal(1)
	assert_int(besitz.naechste_bewegung(q, ART_LADUNG)).is_equal(4294967296)
	assert_int(besitz.naechste_bewegung(q2, ART_BUCHUNG)).is_equal(0)


func test_zustand_ist_unabhaengig_von_einfuegereihenfolge_und_duplikat_ist_getrennt() -> void:
	var a: Besitz = Besitz.new()
	var b: Besitz = Besitz.new()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	a.bewegung_vergeben(900, 1, fehler)
	a.bewegung_vergeben(100, 2, fehler)
	b.bewegung_vergeben(100, 2, fehler)
	b.bewegung_vergeben(900, 1, fehler)
	assert_array(_abschnitt(a)).is_equal(_abschnitt(b))
	var kopie: Besitz = a.duplizieren()
	kopie.eingriff_vergeben(fehler)
	assert_int(a.naechster_eingriff()).is_equal(1)
	assert_int(kopie.naechster_eingriff()).is_equal(2)


func test_ac22_eingriff_id_nur_in_kommando_und_log_bewegungsobjekte_tragen_keine() -> void:
	# AC-22: Eingriff X löst Abfahrt, Ladung und Buchung aus (Testsysteme: reine Wertträger)
	var besitz: Besitz = Besitz.new()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var eingriff_id: int = besitz.eingriff_vergeben(fehler)
	var schiff: int = besitz.stammobjekt_vergeben(1, Kennungen.BEREICH_SPIELER, fehler)
	var kommando: Kommando = Kommando.new()
	kommando.besitzer = 1
	kommando.art = &"schiff_kaufen"
	kommando.eingriff_id = eingriff_id
	var log_eintrag: LogEintrag = LogEintrag.new()
	log_eintrag.besitzer = kommando.besitzer
	log_eintrag.eingriff_id = kommando.eingriff_id
	var bewegungen: Array[Bewegung] = [
		_bewegung(besitz, schiff, ART_ABFAHRT, fehler),
		_bewegung(besitz, schiff, ART_LADUNG, fehler),
		_bewegung(besitz, schiff, ART_BUCHUNG, fehler),
	]
	var ereignis: Ereignis = Ereignis.new()

	assert_int(kommando.eingriff_id).is_equal(1)
	assert_int(log_eintrag.eingriff_id).is_equal(1)
	for b: Bewegung in bewegungen:
		assert_bool(_hat_eingriff_oder_tag_eigenschaft(b)).is_false()
		assert_int(b.zaehler).is_greater_equal(0)
		assert_int(Kennungen.besitzer_von(b.quelle)).is_equal(1)
	assert_bool(_hat_eingriff_oder_tag_eigenschaft(ereignis)).is_false()
	assert_bool(_hat_eingriff_oder_tag_eigenschaft(besitz)).is_false()
	assert_int(fehler.wert).is_equal(0)


func test_ac22_besitz_und_geteilte_welt_sind_getrennte_zaehler() -> void:
	# Welt (Besitzer 0) und Besitzer 1 zählen getrennt; die Welt beginnt bei Laufnummer 1
	var besitz: Besitz = Besitz.new()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var welt: int = besitz.stammobjekt_vergeben(Kennungen.BESITZER_WELT, 1, fehler)
	var spieler: int = besitz.stammobjekt_vergeben(1, 1, fehler)
	assert_int(Kennungen.besitzer_von(welt)).is_equal(0)
	assert_int(Kennungen.besitzer_von(spieler)).is_equal(1)
	assert_int(besitz.naechste_laufnummer(0, 1)).is_equal(4194305)
	assert_int(besitz.naechste_laufnummer(1, 1)).is_equal(4194305)
	assert_int(besitz.naechste_laufnummer(0, 0)).is_equal(1)
	assert_int(besitz.naechste_laufnummer(1, 0)).is_equal(0)


func _abschnitt(besitz: Besitz) -> PackedInt64Array:
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	besitz.abschnitt_schreiben(schreiber)
	var ergebnis: PackedInt64Array = PackedInt64Array()
	for w: Variant in schreiber.werte():
		ergebnis.append(int(w))
	return ergebnis


func _hat_eingriff_oder_tag_eigenschaft(objekt: Object) -> bool:
	for eigenschaft: Dictionary in objekt.get_property_list():
		var name: String = String(eigenschaft["name"]).to_lower()
		if name.contains("eingriff") or name.contains("tag"):
			# der Zähler im Besitz heißt `_naechster_eingriff` und ist kein Tag am Objekt
			if objekt is Besitz and name == "_naechster_eingriff":
				continue
			return true
	return false
