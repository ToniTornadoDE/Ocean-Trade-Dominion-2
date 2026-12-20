## Prüft die Quittung `Host.nachweis_folge_begonnen` und die Bindung von `gesehen` an `Teil2Bedingung.nachweis_gesehen`
## (Host-Story 028; ADR-0015 Lücke 3c, ADR-0007 §2). Der Nachweis ist ein Double; kein echter Kern-Ablauf.
## Der Host leitet nur weiter und bindet. "Genau einmal" je Wechsel nach Gesehen und die Unterdrückung einer zweiten
## oder unbekannten Meldung liegen beim Nachweis (nachweis/019); das Double sendet nur, wenn der Test es will.
extends GdUnitTestSuite

const FIXTURE: String = "res://tests/fixtures/host/scheiben_werte.json"
const ANZEIGE: String = "res://src/anzeige"
const NACHWEIS_PFAD: String = "res://src/systeme/nachweis"


## Nachweis-Double mit `folge_begonnen` und Signal `gesehen`; sendet nur, wenn der Test es will.
class NachweisDouble extends NachweisPort:
	signal gesehen(t_z: int)
	var aufrufe: Array[int] = []
	var senden: bool = false

	func folge_begonnen(t_z: int) -> bool:
		aufrufe.append(t_z)
		if senden:
			gesehen.emit(t_z)
		senden = false
		return true

	func naechste_grenze_s() -> int: return -1
	func fensterende_erreicht(_t_ende: int, _vor_log_index: int, _sichten: LesesichtRegister) -> void: pass
	func zielzeit_bestaetigt(_t_ziel: int) -> void: pass
	func zwischenstand_angelegt(_t_z: int, _eingriff_log_index: int, _sichten: LesesichtRegister) -> void: pass
	func kommando_angenommen(_kommando: Kommando, _log_index: int, _zeit: int, _wirkung: Wirkung, _sichten: LesesichtRegister) -> Array[KontrollAuftrag]:
		return []
	func kontrolle_gestartet(_t_z: int, _ohne_eingriff: int, _versuch: int) -> void: pass
	func besuch_begonnen(_spielzeit_s: int) -> void: pass
	func kontrolle_am_halt(_t_z: int, _ohne_eingriff: int, _t_ende: int, _sichten: LesesichtRegister) -> void: pass
	func kontrolle_nicht_ermittelt(_t_z: int, _ohne_eingriff: int, _grund: StringName) -> void: pass
	func zuruecksetzen(_fensterdaten: Variant) -> void: pass
	func fensterdaten_lesen() -> Variant: return null


## Kern, der jeden Aufruf seiner Einstiege (Bild, Gründung, Sichtbarkeit, Anmeldung, Laden, Fehler, Start) zählt.
class ZaehlKern extends FakeHostKern:
	var aufrufe: int = 0

	func bild() -> void:
		aufrufe += 1

	func welt_gruenden(_gruendung: Gruendung) -> int:
		aufrufe += 1
		return 0

	func sichtbarkeit_setzen(_sichtbar: bool) -> void:
		aufrufe += 1

	func nachweis_anmelden(_port: NachweisPort) -> void:
		aufrufe += 1

	func laden_starten(_stand_quelle: Callable) -> bool:
		aufrufe += 1
		return false

	func fehler_melden(_art: StringName, _schluessel: int) -> void:
		aufrufe += 1

	func starten() -> bool:
		aufrufe += 1
		return false


## Bedingung, die nur die Aufrufe von `nachweis_gesehen` zählt.
class ZaehlBedingung extends Teil2Bedingung:
	var gesehen_aufrufe: int = 0

	func _init() -> void:
		super._init(null, null, null, Callable())

	func nachweis_gesehen() -> void:
		gesehen_aufrufe += 1


var _host: Host
var _kern: ZaehlKern
var _meldungen: Array[StringName] = []
var _uhr_us: int = 0


func _zaehl_uhr() -> int:
	_uhr_us += 16667
	return _uhr_us


func _senke(art: StringName) -> void:
	_meldungen.append(art)


func before_test() -> void:
	_uhr_us = 0
	_meldungen = []
	var roh: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	var b: Dictionary = roh["klasse_b"]
	var d: Dictionary = {}
	for schluessel: String in b:
		d[StringName(schluessel)] = Ganzzahl.lesen(b[schluessel]).wert
	_kern = ZaehlKern.new()
	_kern.scheiben = HostScheiben.new(HostScheiben.Werte.aus_dictionary(d), _zaehl_uhr)
	_host = auto_free(Host.new())
	_host.verdrahten(_kern, _kern.scheiben)
	_host._fehler_senke = _senke


func test_weiterleitung_ruft_folge_begonnen_im_selben_aufruf_je_meldung() -> void:
	# AC-1
	var nachweis: NachweisDouble = NachweisDouble.new()
	_host.nachweis_quittung_binden(nachweis)

	_host.nachweis_folge_begonnen(7200)

	assert_array(nachweis.aufrufe).is_equal([7200])


func test_anmelden_bindet_die_quittung() -> void:
	# AC-1: der Weg über die Anmeldung beim Kern
	var nachweis: NachweisDouble = NachweisDouble.new()
	var e: Host.Ergebnis = Host.Ergebnis.new()
	e.kern = _kern

	assert_bool(_host.nachweis_anmelden(e, nachweis)).is_true()
	_host.nachweis_folge_begonnen(3600)

	assert_array(nachweis.aufrufe).is_equal([3600])


func test_gesehen_ruft_nachweis_gesehen_je_signal() -> void:
	# AC-2
	var nachweis: NachweisDouble = NachweisDouble.new()
	var bedingung: ZaehlBedingung = ZaehlBedingung.new()
	_host.nachweis_quittung_binden(nachweis)
	_host.teil2_bedingung_setzen(bedingung)
	nachweis.senden = true

	_host.nachweis_folge_begonnen(7200)

	assert_int(bedingung.gesehen_aufrufe).is_equal(1)


func test_ohne_signal_des_nachweises_kein_aufruf_der_bedingung() -> void:
	# AC-2
	var nachweis: NachweisDouble = NachweisDouble.new()
	var bedingung: ZaehlBedingung = ZaehlBedingung.new()
	_host.nachweis_quittung_binden(nachweis)
	_host.teil2_bedingung_setzen(bedingung)
	nachweis.senden = true
	_host.nachweis_folge_begonnen(7200)

	_host.nachweis_folge_begonnen(7200)
	_host.nachweis_folge_begonnen(9999)

	assert_array(nachweis.aufrufe).is_equal([7200, 7200, 9999])
	assert_int(bedingung.gesehen_aufrufe).is_equal(1)


func test_bedingung_darf_nach_dem_nachweis_gesetzt_werden() -> void:
	# AC-2: Reihenfolge der Verdrahtung egal
	var nachweis: NachweisDouble = NachweisDouble.new()
	var bedingung: ZaehlBedingung = ZaehlBedingung.new()
	_host.teil2_bedingung_setzen(bedingung)
	_host.nachweis_quittung_binden(nachweis)
	nachweis.senden = true

	_host.nachweis_folge_begonnen(1)

	assert_int(bedingung.gesehen_aufrufe).is_equal(1)


func test_gesehen_ohne_bedingung_ist_wirkungslos() -> void:
	# AC-2: kein Absturz ohne Bedingung
	var nachweis: NachweisDouble = NachweisDouble.new()
	_host.nachweis_quittung_binden(nachweis)
	nachweis.senden = true

	_host.nachweis_folge_begonnen(1)

	assert_array(_meldungen).is_empty()


func test_ohne_nachweis_ohne_wirkung_und_ohne_fehlerzaehlung() -> void:
	# AC-3
	var fehler_vorher: int = _kern.fehler_wert()

	_host.nachweis_folge_begonnen(7200)

	assert_int(_kern.fehler_wert()).is_equal(fehler_vorher)
	assert_array(_meldungen).is_empty()


func test_nachweis_ohne_folge_begonnen_wird_still_uebergangen() -> void:
	# AC-3: die Modulhülle hat die Methode erst mit nachweis/019
	_host.nachweis_quittung_binden(Nachweis.new())

	_host.nachweis_folge_begonnen(7200)

	assert_array(_meldungen).is_empty()


func test_weiterleitung_aendert_fehlerzaehler_und_kern_nicht() -> void:
	# AC-4 (Text der Story angepasst): `zustand_pruefsumme` gibt es nur am KernFork. Belegt wird: Die Weiterleitung löst
	# keinen Aufruf am Kern aus (Zähler `aufrufe`) und ändert den Fehlerzähler E nicht, der in der Prüfsumme steht.
	var nachweis: NachweisDouble = NachweisDouble.new()
	_host.nachweis_quittung_binden(nachweis)
	_host.teil2_bedingung_setzen(ZaehlBedingung.new())
	var fehler: int = _kern.fehler_wert()
	nachweis.senden = true

	_host.nachweis_folge_begonnen(7200)

	assert_int(_kern.fehler_wert()).is_equal(fehler)
	assert_array(_meldungen).is_empty()
	assert_int(_kern.aufrufe).is_equal(0)
	assert_array(_kern.budgets_us).is_empty()


func test_darstellung_referenziert_den_nachweis_nicht() -> void:
	# AC-5
	var treffer: Array[String] = []
	assert_array(_dateien(ANZEIGE)).is_not_empty()
	for pfad: String in _dateien(ANZEIGE):
		treffer.append_array(_nachweis_treffer(pfad.get_file(), FileAccess.get_file_as_string(pfad)))
	assert_array(treffer).is_empty()


func test_scan_findet_einen_eingefuegten_verstoss() -> void:
	# AC-5: Gegenprobe je Muster
	assert_array(_nachweis_treffer("k.gd", "var n: Nachweis = null\n")).is_not_empty()
	assert_array(_nachweis_treffer("k.gd", "var n: NachweisPort = null\n")).is_not_empty()
	assert_array(_nachweis_treffer("k.gd", "const X = preload(\"%s/nachweis.gd\")\n" % NACHWEIS_PFAD)).is_not_empty()
	assert_array(_nachweis_treffer("k.gd", "## Nachweis im Kommentar\nvar s: NachweisSchliesszeiten = null\n")).is_empty()


## Treffer je Zeile, die `Nachweis`, `NachweisPort` oder einen Pfad unter `src/systeme/nachweis` im Code nennt.
func _nachweis_treffer(name: String, text: String) -> Array[String]:
	var treffer: Array[String] = []
	var wort: RegEx = RegEx.create_from_string("(?<![\\w.])(?:Nachweis|NachweisPort)\\b")
	var zeichenkette: RegEx = RegEx.create_from_string("&?\"(?:[^\"\\\\]|\\\\.)*\"")
	var zeilen: PackedStringArray = text.split("\n")
	for i: int in zeilen.size():
		var roh: String = zeilen[i]
		if roh.strip_edges().begins_with("#"):
			continue
		if roh.contains(NACHWEIS_PFAD):
			treffer.append("%s:%d:pfad" % [name, i + 1])
		var code: String = zeichenkette.sub(roh, "\"\"", true)
		var stelle: int = code.find("#")
		if stelle >= 0:
			code = code.substr(0, stelle)
		if wort.search(code) != null:
			treffer.append("%s:%d:bezeichner" % [name, i + 1])
	return treffer


## Alle .gd-Dateien unter [param pfad], rekursiv.
func _dateien(pfad: String) -> Array[String]:
	var ergebnis: Array[String] = []
	for datei: String in DirAccess.get_files_at(pfad):
		if datei.ends_with(".gd"):
			ergebnis.append(pfad.path_join(datei))
	for ordner: String in DirAccess.get_directories_at(pfad):
		ergebnis.append_array(_dateien(pfad.path_join(ordner)))
	return ergebnis
