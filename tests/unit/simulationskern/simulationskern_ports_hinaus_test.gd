## Prüft KommandoPort, PrognosePort, LesesichtPort, EreignisstromPort, NachweisPort und
## die Datentypen (Story 006; ADR-0001 Key Interfaces, ADR-0005, ADR-0006 §2, ADR-0007 §3).
## Fakes sind konkrete Ableitungen; mock() und new() auf einer @abstract-Basis kommen nie vor.
extends GdUnitTestSuite

const PORT_VERZEICHNIS: String = "res://src/kern/ports/"
const VERBOTENE_BEZUEGE: Array[String] = ["Node", "Time", "OS", "Engine", "JavaScriptBridge"]


class FakeKommando extends KommandoPort:
	func kommando_pruefen(_kommando: Kommando) -> PruefErgebnis:
		var e: PruefErgebnis = PruefErgebnis.new()
		e.angenommen = true
		return e

	func kommando_senden(_kommando: Kommando) -> PruefErgebnis:
		var e: PruefErgebnis = PruefErgebnis.new()
		e.angenommen = true
		e.log_index = 11
		e.eingriff_id = 3
		return e


class FakePrognose extends PrognosePort:
	var verworfen: StringName = &""

	func lauf_anfordern(_quelle: StringName, kandidaten: Array[Kommando], _anlass: StringName) -> int:
		return 100 + kandidaten.size()

	func lauf_verwerfen(anlass: StringName) -> void:
		verworfen = anlass


class FakeLesesicht extends LesesichtPort:
	func snapshot() -> Snapshot:
		var s: Snapshot = Snapshot.new()
		s.snapshot_id = 5
		return s

	func kern_status() -> KernStatus:
		return KernStatus.new()

	func log_lesen(ab_index: int, max_n: int) -> Array[LogEintrag]:
		var liste: Array[LogEintrag] = []
		for i: int in max_n:
			var eintrag: LogEintrag = LogEintrag.new()
			eintrag.log_index = ab_index + i
			liste.append(eintrag)
		return liste

	func zusammenfassungen_lesen(_ab_folge: int, _max_n: int) -> PackedInt64Array:
		return PackedInt64Array()

	func zusammenfassungen_ende() -> int:
		return 0

	func zusammenfassungen_verworfen() -> int:
		return 0


class FakeStrom extends EreignisstromPort:
	var letztes_t_lauf: int = -1

	func abonnieren(zeitraffer_us: int) -> bool:
		return zeitraffer_us >= 0

	func t_lauf_melden(t_lauf: int) -> void:
		letztes_t_lauf = t_lauf

	func entnehmen(_max_n: int) -> PackedInt64Array:
		return PackedInt64Array([1, 65537, 0, 1, 0, 0])

	func abmelden() -> void:
		return


class FakeNachweis extends NachweisPort:
	var aufrufe: Array[StringName] = []

	func naechste_grenze_s() -> int:
		return -1

	func fensterende_erreicht(_t_ende: int, _vor_log_index: int, _sichten: LesesichtRegister) -> void:
		aufrufe.append(&"fensterende_erreicht")

	func zielzeit_bestaetigt(_t_ziel: int) -> void:
		aufrufe.append(&"zielzeit_bestaetigt")

	func zwischenstand_angelegt(_t_z: int, _eingriff_log_index: int, _sichten: LesesichtRegister) -> void:
		aufrufe.append(&"zwischenstand_angelegt")

	func kommando_angenommen(_kommando: Kommando, _log_index: int, _zeit: int, _wirkung: Wirkung, _sichten: LesesichtRegister) -> Array[KontrollAuftrag]:
		var liste: Array[KontrollAuftrag] = []
		liste.append(KontrollAuftrag.new())
		return liste

	func kontrolle_gestartet(_t_z: int, _ohne_eingriff: int, _versuch: int) -> void:
		aufrufe.append(&"kontrolle_gestartet")

	func besuch_begonnen(_spielzeit_s: int) -> void:
		aufrufe.append(&"besuch_begonnen")

	func kontrolle_am_halt(_t_z: int, _ohne_eingriff: int, _t_ende: int, _sichten: LesesichtRegister) -> void:
		aufrufe.append(&"kontrolle_am_halt")

	func kontrolle_nicht_ermittelt(_t_z: int, _ohne_eingriff: int, _grund: StringName) -> void:
		aufrufe.append(&"kontrolle_nicht_ermittelt")

	func zuruecksetzen(_fensterdaten: Variant) -> void:
		aufrufe.append(&"zuruecksetzen")

	func fensterdaten_lesen() -> Variant:
		return null


func _methode(skript: Script, name: StringName) -> Dictionary:
	for eintrag: Dictionary in skript.get_script_method_list():
		if eintrag["name"] == name:
			return eintrag
	return {}


## Prüft Name, Parameternamen und -typen und den Rückgabetyp; liefert Fehlertexte.
func _signatur_fehler(skript: Script, name: StringName, args: Array, rueck: int) -> Array[String]:
	var fehler: Array[String] = []
	var m: Dictionary = _methode(skript, name)
	if m.is_empty():
		fehler.append("Methode fehlt: %s" % name)
		return fehler
	var ist: Array = m["args"]
	if ist.size() != args.size():
		fehler.append("%s: %d statt %d Parameter" % [name, ist.size(), args.size()])
		return fehler
	for i: int in args.size():
		var soll: Array = args[i]
		if ist[i]["name"] != soll[0] or ist[i]["type"] != soll[1]:
			fehler.append("%s: Parameter %d weicht ab" % [name, i])
	if (m["return"] as Dictionary)["type"] != rueck:
		fehler.append("%s: Rückgabetyp weicht ab" % name)
	return fehler


func _eigenschaften(skript: Script) -> Dictionary:
	var d: Dictionary = {}
	for p: Dictionary in skript.get_script_property_list():
		if (p["usage"] as int) & PROPERTY_USAGE_SCRIPT_VARIABLE:
			d[p["name"]] = p
	return d


func _ist_abstrakt_refcounted(skript: Script) -> bool:
	return skript.is_abstract() and String(skript.get_instance_base_type()) == "RefCounted"


# --- AC-4: abstrakt ---

func test_alle_fuenf_ports_sind_abstrakt_und_erben_von_refcounted() -> void:
	assert_bool(_ist_abstrakt_refcounted(KommandoPort)).is_true()
	assert_bool(_ist_abstrakt_refcounted(PrognosePort)).is_true()
	assert_bool(_ist_abstrakt_refcounted(LesesichtPort)).is_true()
	assert_bool(_ist_abstrakt_refcounted(EreignisstromPort)).is_true()
	assert_bool(_ist_abstrakt_refcounted(NachweisPort)).is_true()


func test_ports_verzeichnis_enthaelt_keinen_bezug_auf_verbotene_klassen() -> void:
	# Arrange
	var regex: RegEx = RegEx.new()
	regex.compile("\\b(" + "|".join(VERBOTENE_BEZUEGE) + ")\\b")
	var treffer: Array[String] = []
	var gescannt: int = 0

	# Act
	for datei: String in DirAccess.get_files_at(PORT_VERZEICHNIS):
		if not datei.ends_with(".gd"):
			continue
		gescannt += 1
		var zeilen: PackedStringArray = FileAccess.get_file_as_string(PORT_VERZEICHNIS + datei).split("\n")
		for nr: int in zeilen.size():
			if regex.search(zeilen[nr]) != null:
				treffer.append("%s:%d" % [datei, nr + 1])

	# Assert: acht Ports aus Story 005 und 006 sind dabei
	assert_int(gescannt).is_greater_equal(8)
	assert_array(treffer).is_empty()


# --- AC-1: KommandoPort, PrognosePort ---

func test_kommando_port_hat_pruefen_und_senden_mit_typen() -> void:
	var args: Array = [["kommando", TYPE_OBJECT]]
	assert_array(_signatur_fehler(KommandoPort, &"kommando_pruefen", args, TYPE_OBJECT)).is_empty()
	assert_array(_signatur_fehler(KommandoPort, &"kommando_senden", args, TYPE_OBJECT)).is_empty()
	assert_str((_methode(KommandoPort, &"kommando_pruefen")["return"] as Dictionary)["class_name"]).is_equal("PruefErgebnis")


func test_kommando_port_fake_liefert_ergebnis_ueber_die_basisklasse() -> void:
	var port: KommandoPort = FakeKommando.new()
	var kommando: Kommando = Kommando.new()

	var gesendet: PruefErgebnis = port.kommando_senden(kommando)

	assert_bool(port.kommando_pruefen(kommando).angenommen).is_true()
	assert_int(gesendet.log_index).is_equal(11)
	assert_int(gesendet.eingriff_id).is_equal(3)


func test_prognose_port_hat_lauf_anfordern_und_lauf_verwerfen_mit_typen() -> void:
	var anfordern: Array = [["quelle", TYPE_STRING_NAME], ["kandidaten", TYPE_ARRAY], ["anlass", TYPE_STRING_NAME]]
	assert_array(_signatur_fehler(PrognosePort, &"lauf_anfordern", anfordern, TYPE_INT)).is_empty()
	assert_array(_signatur_fehler(PrognosePort, &"lauf_verwerfen", [["anlass", TYPE_STRING_NAME]], TYPE_NIL)).is_empty()


func test_prognose_port_fake_liefert_nummer_und_merkt_verwerfen() -> void:
	var port: PrognosePort = FakePrognose.new()
	var kandidaten: Array[Kommando] = [Kommando.new(), Kommando.new()]

	var nummer: int = port.lauf_anfordern(&"linie", kandidaten, &"oeffnen")
	port.lauf_verwerfen(&"schliessen")

	assert_int(nummer).is_equal(102)
	assert_str(String((port as FakePrognose).verworfen)).is_equal("schliessen")


# --- AC-2: LesesichtPort, EreignisstromPort ---

func test_lesesicht_port_hat_snapshot_kern_status_und_log_lesen_mit_typen() -> void:
	assert_array(_signatur_fehler(LesesichtPort, &"snapshot", [], TYPE_OBJECT)).is_empty()
	assert_array(_signatur_fehler(LesesichtPort, &"kern_status", [], TYPE_OBJECT)).is_empty()
	var args: Array = [["ab_index", TYPE_INT], ["max_n", TYPE_INT]]
	assert_array(_signatur_fehler(LesesichtPort, &"log_lesen", args, TYPE_ARRAY)).is_empty()


func test_lesesicht_port_fake_liefert_kopien_in_der_angeforderten_menge() -> void:
	var port: LesesichtPort = FakeLesesicht.new()

	var liste: Array[LogEintrag] = port.log_lesen(7, 3)

	assert_int(liste.size()).is_equal(3)
	assert_int(liste[2].log_index).is_equal(9)
	assert_int(port.snapshot().snapshot_id).is_equal(5)
	assert_str(String(port.kern_status().zustand)).is_equal("laden")


func test_ereignisstrom_port_hat_vier_methoden_mit_typen() -> void:
	assert_array(_signatur_fehler(EreignisstromPort, &"abonnieren", [["zeitraffer_us", TYPE_INT]], TYPE_BOOL)).is_empty()
	assert_array(_signatur_fehler(EreignisstromPort, &"t_lauf_melden", [["t_lauf", TYPE_INT]], TYPE_NIL)).is_empty()
	assert_array(_signatur_fehler(EreignisstromPort, &"entnehmen", [["max_n", TYPE_INT]], TYPE_PACKED_INT64_ARRAY)).is_empty()
	assert_array(_signatur_fehler(EreignisstromPort, &"abmelden", [], TYPE_NIL)).is_empty()


func test_ereignisstrom_fake_liefert_sechs_werte_je_eintrag() -> void:
	var port: EreignisstromPort = FakeStrom.new()

	port.t_lauf_melden(77)
	var werte: PackedInt64Array = port.entnehmen(1)

	assert_bool(port.abonnieren(0)).is_true()
	assert_int((port as FakeStrom).letztes_t_lauf).is_equal(77)
	assert_int(werte.size()).is_equal(6)
	assert_int(werte[1]).is_equal(65537)


# --- AC-3: NachweisPort, KontrollAuftrag ---

func test_nachweis_port_traegt_alle_elf_methoden_mit_adr_signaturen() -> void:
	var fehler: Array[String] = []
	fehler.append_array(_signatur_fehler(NachweisPort, &"naechste_grenze_s", [], TYPE_INT))
	fehler.append_array(_signatur_fehler(NachweisPort, &"fensterende_erreicht",
		[["t_ende", TYPE_INT], ["vor_log_index", TYPE_INT], ["sichten", TYPE_OBJECT]], TYPE_NIL))
	fehler.append_array(_signatur_fehler(NachweisPort, &"zielzeit_bestaetigt", [["t_ziel", TYPE_INT]], TYPE_NIL))
	fehler.append_array(_signatur_fehler(NachweisPort, &"zwischenstand_angelegt",
		[["t_z", TYPE_INT], ["eingriff_log_index", TYPE_INT], ["sichten", TYPE_OBJECT]], TYPE_NIL))
	fehler.append_array(_signatur_fehler(NachweisPort, &"kommando_angenommen",
		[["kommando", TYPE_OBJECT], ["log_index", TYPE_INT], ["zeit", TYPE_INT], ["wirkung", TYPE_OBJECT],
		["sichten", TYPE_OBJECT]], TYPE_ARRAY))
	fehler.append_array(_signatur_fehler(NachweisPort, &"kontrolle_gestartet",
		[["t_z", TYPE_INT], ["ohne_eingriff", TYPE_INT], ["versuch", TYPE_INT]], TYPE_NIL))
	fehler.append_array(_signatur_fehler(NachweisPort, &"besuch_begonnen", [["spielzeit_s", TYPE_INT]], TYPE_NIL))
	fehler.append_array(_signatur_fehler(NachweisPort, &"kontrolle_am_halt",
		[["t_z", TYPE_INT], ["ohne_eingriff", TYPE_INT], ["t_ende", TYPE_INT], ["sichten", TYPE_OBJECT]], TYPE_NIL))
	fehler.append_array(_signatur_fehler(NachweisPort, &"kontrolle_nicht_ermittelt",
		[["t_z", TYPE_INT], ["ohne_eingriff", TYPE_INT], ["grund", TYPE_STRING_NAME]], TYPE_NIL))
	fehler.append_array(_signatur_fehler(NachweisPort, &"zuruecksetzen", [["fensterdaten", TYPE_NIL]], TYPE_NIL))
	fehler.append_array(_signatur_fehler(NachweisPort, &"fensterdaten_lesen", [], TYPE_NIL))

	assert_array(fehler).is_empty()


func test_kommando_angenommen_nimmt_das_lesesichtregister_als_fuenften_parameter() -> void:
	var m: Dictionary = _methode(NachweisPort, &"kommando_angenommen")

	assert_str(((m["args"] as Array)[4] as Dictionary)["class_name"]).is_equal("LesesichtRegister")


func test_nachweis_port_hat_genau_elf_abstrakte_methoden() -> void:
	var skript: Script = NachweisPort
	var zaehler: int = 0
	for m: Dictionary in skript.get_script_method_list():
		if not String(m["name"]).begins_with("@") and m["name"] != &"_init":
			zaehler += 1

	assert_int(zaehler).is_equal(11)


func test_nachweis_fake_nimmt_aufrufe_ueber_die_basisklasse_an() -> void:
	var port: NachweisPort = FakeNachweis.new()
	var sichten: LesesichtRegister = LesesichtRegister.new()

	port.zuruecksetzen(null)
	port.zielzeit_bestaetigt(10)
	port.fensterende_erreicht(10, -1, sichten)
	var auftraege: Array[KontrollAuftrag] = port.kommando_angenommen(Kommando.new(), 1, 5, Wirkung.new(), sichten)

	assert_int(port.naechste_grenze_s()).is_equal(-1)
	assert_int(auftraege.size()).is_equal(1)
	assert_array((port as FakeNachweis).aufrufe).is_equal(
		[&"zuruecksetzen", &"zielzeit_bestaetigt", &"fensterende_erreicht"])
	assert_object(port.fensterdaten_lesen()).is_null()


func test_kontroll_auftrag_hat_die_adr_felder_mit_typen_und_vorgaben() -> void:
	var erwartet: Dictionary = {
		&"t_z": TYPE_INT, &"eingriff_id": TYPE_INT, &"kommando_art": TYPE_STRING_NAME,
		&"ziel": TYPE_INT, &"alter_wert": TYPE_INT, &"neuer_wert": TYPE_INT, &"betrag": TYPE_INT,
		&"versuche": TYPE_INT, &"status": TYPE_STRING_NAME, &"halt": TYPE_OBJECT,
	}
	var felder: Dictionary = _eigenschaften(KontrollAuftrag)
	var fehler: Array[String] = []
	for name: StringName in erwartet:
		if not felder.has(name) or felder[name]["type"] != erwartet[name]:
			fehler.append(String(name))

	var auftrag: KontrollAuftrag = KontrollAuftrag.new()

	assert_array(fehler).is_empty()
	assert_int(felder.size()).is_equal(erwartet.size())
	assert_str(String(auftrag.status)).is_equal("offen")
	assert_object(auftrag.halt).is_null()
	assert_int(auftrag.versuche).is_equal(0)


# --- Datentypen ---

func test_kommando_fuehrt_die_art_als_namen_und_keinen_zahlencode() -> void:
	# Befund K1: Journal und Log kodieren die Art als Namen.
	var felder: Dictionary = _eigenschaften(Kommando)
	var kommando: Kommando = Kommando.new()
	kommando.art = &"linie_kaufen"

	assert_int(felder["art"]["type"]).is_equal(TYPE_STRING_NAME)
	for name: StringName in felder:
		var n: String = String(name)
		assert_bool(n.contains("nummer") or n.contains("code")).override_failure_message(
			"Zahlencode im Typ: %s" % n).is_false()
	assert_str(String(kommando.art)).is_equal("linie_kaufen")


func test_kommando_traegt_zeitstempel_besitzer_art_nutzdaten_und_eingriff_id_ohne_phase_und_quelle() -> void:
	var felder: Dictionary = _eigenschaften(Kommando)

	assert_int(felder["zeitstempel"]["type"]).is_equal(TYPE_INT)
	assert_int(felder["besitzer"]["type"]).is_equal(TYPE_INT)
	assert_int(felder["nutzdaten"]["type"]).is_equal(TYPE_DICTIONARY)
	assert_int(felder["eingriff_id"]["type"]).is_equal(TYPE_INT)
	# Sechstes Feld: der Marker `platzhalter` (spielstand/047, AC-B8); er wird nie gespeichert.
	assert_int(felder["platzhalter"]["type"]).is_equal(TYPE_BOOL)
	# Siebtes und achtes Feld (simulationskern/054, AC-B14, AC-B16): `quelle` (Journal-Marker, nur im Log, wenn nicht 0)
	# und `verworfen`. Eine Phase trägt das Kommando weiterhin nicht.
	assert_int(felder["quelle"]["type"]).is_equal(TYPE_INT)
	assert_int(felder["verworfen"]["type"]).is_equal(TYPE_BOOL)
	assert_int(felder.size()).is_equal(8)
	assert_bool(felder.has("phase")).is_false()


func test_kommando_neu_hat_eingriff_id_null_und_leere_nutzdaten() -> void:
	var kommando: Kommando = Kommando.new()

	assert_int(kommando.eingriff_id).is_equal(0)
	assert_bool(kommando.nutzdaten.is_empty()).is_true()
	assert_str(String(kommando.art)).is_equal("")


func test_pruef_ergebnis_neu_ist_abgelehnt_ohne_log_index() -> void:
	var e: PruefErgebnis = PruefErgebnis.new()

	assert_bool(e.angenommen).is_false()
	assert_int(e.log_index).is_equal(-1)
	assert_int(e.eingriff_id).is_equal(0)
	assert_str(String(e.grund)).is_equal("")


func test_wirkung_ereignis_und_gruendung_tragen_ihre_felder() -> void:
	var w: Wirkung = Wirkung.new()
	w.betrag = 250
	var ereignis: Ereignis = Ereignis.new()
	ereignis.art = &"ankunft"
	ereignis.werte = PackedInt64Array([4])
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee"
	g.hausfarbe = &"blau"
	g.heimathafen = 2
	g.welt_seed = 4294967295

	assert_int(w.betrag).is_equal(250)
	assert_int(_eigenschaften(Ereignis)["art"]["type"]).is_equal(TYPE_STRING_NAME)
	assert_int(ereignis.werte[0]).is_equal(4)
	assert_str(g.name).is_equal("Nordsee")
	assert_int(g.welt_seed).is_equal(4294967295)
	assert_int(_eigenschaften(Gruendung)["hausfarbe"]["type"]).is_equal(TYPE_STRING_NAME)


# --- Story 069 AC-2: Wirkung.alter_wert ---

func test_wirkung_alter_wert_hat_standard_null() -> void:
	var wirkung: Wirkung = Wirkung.new()

	assert_int(wirkung.alter_wert).is_equal(0)
	assert_int(wirkung.betrag).is_equal(0)
