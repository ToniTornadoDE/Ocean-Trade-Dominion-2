## Speicher-Adapter im Arbeitsspeicher für headless, CI, Golden-Run und Tests
## (ADR-0002 §14). Läuft ohne Szenenbaum.
##
## Hält die drei Stores [code]klein[/code], [code]journal[/code], [code]plaetze[/code], bildet
## Wächter (§4) und die Marke ersetzen_offen (§18) nach und führt ein
## [method protokoll] aller Transaktionen. Hier läuft jede Transaktion sofort, gelingt
## und meldet [signal fertig] noch innerhalb des Aufrufs. Einreihung und
## Fehlerinjektion folgen in Story 005.
##
## Dies ist der IndexedDB-Fake unter dem [SpeicherAdapter]. Er ist nicht der
## [FakeSpeicher], der den SpeicherPort für Kern-Tests ersetzt.
class_name FakeAdapter
extends SpeicherAdapter

## Ergebnis eines Auftrags, der gelungen ist.
const OK: StringName = &"ok"
## Ergebnis, wenn der Wächter höher ist als die eigene Generation.
const WOANDERS_GEOEFFNET: StringName = &"woanders_geoeffnet"
## Ergebnis bei unbekanntem Store, unzulässiger Art für den Store, [code]onerror[/code],
## [code]onabort[/code], Halbschreiben oder fehlender Datenbank.
const GESCHEITERT: StringName = &"gescheitert"
## Ergebnis bei Quota-Fehler: nichts wurde geschrieben.
const SPEICHER_VOLL: StringName = &"speicher_voll"

## Store-Name im Protokoll des Beanspruchens, das alle drei Stores umfasst.
const STORE_ALLE: StringName = &"alle"

const ART_BEANSPRUCHEN: StringName = &"beanspruchen"
const ART_SCHREIBEN: StringName = &"schreiben"
const ART_LOESCHEN_BIS: StringName = &"loeschen_bis"
const ART_LOESCHEN: StringName = &"loeschen"
const ART_LESEN_ALLE: StringName = &"lesen_alle"
const ART_JOURNAL_ERSETZEN: StringName = &"journal_ersetzen"

## Ausgang im Protokoll, solange die Transaktion läuft und noch nicht geendet hat.
const AUSGANG_OFFEN: StringName = &"offen"
## Ausgänge im Protokoll, wenn der Plan die Transaktion scheitern lässt.
const AUSGANG_ONERROR: StringName = &"onerror"
const AUSGANG_ONABORT: StringName = &"onabort"
const AUSGANG_HALB: StringName = &"halb_geschrieben"


## Was ein Auftrag erleidet.
enum Modus {
	## Gelingt.
	NORMAL,
	## Endet mit [code]onerror[/code]; nichts wird geschrieben.
	ONERROR,
	## Endet mit [code]onabort[/code]; nichts wird geschrieben.
	ONABORT,
	## Beantwortet nie ([method schweigen_beenden] löst es).
	SCHWEIGEN,
	## Nur [method schreiben]: die erste Hälfte der Bytes landet im Store, die
	## Transaktion meldet [constant GESCHEITERT]. Bei anderen Arten wie [constant ONABORT].
	HALB,
	## Quota-Fehler: nichts wird geschrieben, Ergebnis [constant SPEICHER_VOLL]. Lesen
	## ignoriert ihn.
	SPEICHER_VOLL,
}


## Einstellung eines einzelnen Auftrags. Eine Struktur je Auftrag, kein globaler Zustand.
class Fehlerplan:
	extends RefCounted
	## Was der Auftrag erleidet.
	var modus: FakeAdapter.Modus = FakeAdapter.Modus.NORMAL
	## Fake-Millisekunden zwischen Start der Transaktion und ihrem Ende.
	var verzoegerung_ms: int = 0

	## Plan mit [param modus_] und [param verzoegerung_ms_].
	static func neu(modus_: FakeAdapter.Modus,
			verzoegerung_ms_: int = 0) -> FakeAdapter.Fehlerplan:
		var plan: FakeAdapter.Fehlerplan = FakeAdapter.Fehlerplan.new()
		plan.modus = modus_
		plan.verzoegerung_ms = verzoegerung_ms_
		return plan


## Eine Zeile des Protokolls: eine Transaktion mit Store, Art und Ausgang.
class ProtokollEintrag:
	extends RefCounted
	var auftrag_id: int = 0
	var store: StringName = &""
	var art: StringName = &""
	var ausgang: StringName = &""
	## Ob die Transaktion Bytes in einen Store gelegt hat (auch halb) oder gelöscht hat.
	var geschrieben: bool = false


## Eine eingereihte oder laufende Transaktion.
class Transaktion:
	extends RefCounted
	var auftrag_id: int = 0
	var art: StringName = &""
	var store: StringName = &""
	var umfang: Array[StringName] = []
	var nur_lesen: bool = false
	var schluessel: PackedByteArray = PackedByteArray()
	var daten: PackedByteArray = PackedByteArray()
	var generation: int = 0
	var schluessel_liste: Array[PackedByteArray] = []
	var werte_liste: Array[PackedByteArray] = []
	var ersetzen_marke: bool = false
	var plan: FakeAdapter.Fehlerplan = null
	var eintrag: FakeAdapter.ProtokollEintrag = null
	var gestartet: bool = false
	## Fake-Zeit des Endes; -1, solange die Transaktion schweigt oder wartet.
	var faellig_ms: int = -1


# Store-Name -> Dictionary (Hex-Schlüssel -> [schluessel: PackedByteArray, wert: PackedByteArray]).
var _stores: Dictionary = {
	AdapterFormat.STORE_KLEIN: {},
	AdapterFormat.STORE_JOURNAL: {},
	AdapterFormat.STORE_PLAETZE: {},
}
var _protokoll: Array[ProtokollEintrag] = []
# Offene Transaktionen in Reihenfolge des Aufrufs (wartende und laufende).
var _warteschlange: Array[Transaktion] = []
# Auftrags-ID -> Fehlerplan, gilt für den nächsten Auftrag mit dieser ID.
var _plaene: Dictionary = {}
var _jetzt_ms: int = 0
var _datenbank_vorhanden: bool = true
var _in_anlaufen: bool = false

## Plan für jeden Auftrag ohne eigenen Plan; null heißt: gelingt sofort.
var standard_plan: Fehlerplan = null

## Schalter für [method anzeigeart_abfragen]: true gibt die Home-Screen-App vor (Story 028).
var ist_app: bool = false
## Schalter für [method persist_anfragen]: die Antwort von [code]persist()[/code].
var persist_antwort: bool = false
## Schalter: false lässt die Browser-Speicher-API fehlen (Tab, kein persist, kein estimate).
var speicher_api_vorhanden: bool = true
## Antwort von [method speicher_schaetzen]: Quota und belegte Bytes.
var quota_bytes: int = 0
var belegt_bytes: int = 0

var _persist_anfragen: int = 0
var _schliessen_zahl: int = 0


## FakeAdapter, bei dem schon das Öffnen scheitert (Spielstand AC-34).
static func ohne_datenbank() -> FakeAdapter:
	var adapter: FakeAdapter = FakeAdapter.new()
	adapter._datenbank_vorhanden = false
	return adapter


## Öffnet die Datenbank und meldet [signal SpeicherAdapter.fertig] noch innerhalb des Aufrufs:
## [constant OK], oder [constant GESCHEITERT], wenn sie fehlt; dann scheitert jeder Auftrag mit
## [constant GESCHEITERT], ohne Transaktion und ohne Protokollzeile (ADR-0002 V8).
func oeffnen(auftrag_id: int) -> void:
	fertig.emit(auftrag_id, OK if _datenbank_vorhanden else GESCHEITERT, PackedByteArray())


## Schließt die Verbindung (ADR-0002 §17). Der Fake hat keine; er zählt nur die Aufrufe.
func schliessen() -> void:
	_schliessen_zahl += 1


## Wie oft [method schliessen] gerufen wurde.
func schliessen_zahl() -> int:
	return _schliessen_zahl


## Meldet [member ist_app] (ohne Speicher-API immer Tab) noch innerhalb des Aufrufs.
func anzeigeart_abfragen(auftrag_id: int) -> void:
	var app: bool = ist_app and speicher_api_vorhanden
	fertig.emit(auftrag_id, OK, PackedByteArray([1 if app else 0]))


## Zählt die Anfrage und meldet [member persist_antwort] (ohne Speicher-API false).
func persist_anfragen(auftrag_id: int) -> void:
	_persist_anfragen += 1
	var gewaehrt: bool = persist_antwort and speicher_api_vorhanden
	fertig.emit(auftrag_id, OK, PackedByteArray([1 if gewaehrt else 0]))


## Meldet Quota und Belegung (je 8 Byte BE), ohne Speicher-API [constant GESCHEITERT].
func speicher_schaetzen(auftrag_id: int) -> void:
	if not speicher_api_vorhanden:
		fertig.emit(auftrag_id, GESCHEITERT, PackedByteArray())
		return
	var daten: PackedByteArray = AdapterFormat.int_zu_bytes(quota_bytes)
	daten.append_array(AdapterFormat.int_zu_bytes(belegt_bytes))
	fertig.emit(auftrag_id, OK, daten)


## Wie oft [method persist_anfragen] gerufen wurde.
func persist_anfragen_zahl() -> int:
	return _persist_anfragen


## Stellt den Plan für den nächsten Auftrag mit [param auftrag_id] ein. Der Plan wird beim
## Aufruf des Auftrags verbraucht.
func plan_setzen(auftrag_id: int, plan: Fehlerplan) -> void:
	_plaene[auftrag_id] = plan


## Aktuelle Fake-Zeit in Millisekunden.
func jetzt_ms() -> int:
	return _jetzt_ms


## Lässt [param ms] Fake-Millisekunden vergehen. Transaktionen, deren Verzögerung abläuft,
## enden in der Reihenfolge ihrer Fälligkeit; danach starten wartende.
func vorruecken(ms: int) -> void:
	var ziel: int = _jetzt_ms + maxi(ms, 0)
	while true:
		var tx: Transaktion = _naechste_faellige(ziel)
		if tx == null:
			break
		_jetzt_ms = maxi(_jetzt_ms, tx.faellig_ms)
		_beenden(tx, tx.plan.modus)
		_anlaufen()
	_jetzt_ms = ziel


## Beendet einen schweigenden Auftrag: [param bestaetigen] true lässt ihn nachträglich
## gelingen ([code]oncomplete[/code]), false mit [code]onabort[/code] enden. false, wenn
## kein schweigender Auftrag mit dieser ID läuft.
func schweigen_beenden(auftrag_id: int, bestaetigen: bool) -> bool:
	for tx: Transaktion in _warteschlange:
		if tx.auftrag_id == auftrag_id and tx.gestartet and tx.plan.modus == Modus.SCHWEIGEN:
			_beenden(tx, Modus.NORMAL if bestaetigen else Modus.ONABORT)
			_anlaufen()
			return true
	return false


## Anzahl der Transaktionen, die auf eine frühere desselben Umfangs warten.
func wartende() -> int:
	var n: int = 0
	for tx: Transaktion in _warteschlange:
		if not tx.gestartet:
			n += 1
	return n


## Anzahl der Transaktionen, die Bytes in einen Store gelegt oder gelöscht haben.
func schreibvorgaenge() -> int:
	var n: int = 0
	for eintrag: ProtokollEintrag in _protokoll:
		if eintrag.geschrieben:
			n += 1
	return n


## Alle bisherigen Transaktionen in Reihenfolge (Kopie der Liste).
func protokoll() -> Array[ProtokollEintrag]:
	return _protokoll.duplicate()


## Inhalt eines Schlüssels, oder ein leeres Feld, wenn er fehlt. Nur für Tests und Prüfung.
func wert_lesen(store: StringName, schluessel: PackedByteArray) -> PackedByteArray:
	var eintrag: Variant = (_stores.get(store, {}) as Dictionary).get(schluessel.hex_encode())
	if eintrag == null:
		return PackedByteArray()
	return (eintrag as Array)[1] as PackedByteArray


## Ob ein Schlüssel im Store liegt. Nur für Tests und Prüfung.
func hat_schluessel(store: StringName, schluessel: PackedByteArray) -> bool:
	return (_stores.get(store, {}) as Dictionary).has(schluessel.hex_encode())


## Beansprucht die nächste Generation über alle drei Stores; liest und löscht die Marke
## ersetzen_offen. Der Umfang umfasst alle Stores.
func beanspruchen(auftrag_id: int, ersetzen_marke: bool) -> void:
	var tx: Transaktion = _neue_transaktion(auftrag_id, ART_BEANSPRUCHEN, STORE_ALLE, false)
	tx.umfang = [AdapterFormat.STORE_KLEIN, AdapterFormat.STORE_JOURNAL, AdapterFormat.STORE_PLAETZE]
	tx.ersetzen_marke = ersetzen_marke
	_einreihen(tx)


## Schreibt einen Wert in einen Store; bricht ab ([constant WOANDERS_GEOEFFNET]), wenn
## [param generation] kleiner ist als der Wächter.
func schreiben(auftrag_id: int, store: StringName, schluessel: PackedByteArray,
		daten: PackedByteArray, generation: int) -> void:
	var tx: Transaktion = _neue_transaktion(auftrag_id, ART_SCHREIBEN, store, false)
	tx.schluessel = schluessel
	tx.daten = daten
	tx.generation = generation
	_einreihen(tx)


## Löscht einen Schlüssel in einem Store; Wächterprüfung wie bei [method schreiben]. Ohne den Schlüssel ohne Wirkung.
func loeschen(auftrag_id: int, store: StringName, schluessel: PackedByteArray,
		generation: int) -> void:
	var tx: Transaktion = _neue_transaktion(auftrag_id, ART_LOESCHEN, store, false)
	tx.schluessel = schluessel
	tx.generation = generation
	_einreihen(tx)


## Entfernt Journal-Einträge bis einschließlich [param schluessel_bis]; Text-Schlüssel
## bleiben. Andere Stores als journal melden [constant GESCHEITERT].
func loeschen_bis(auftrag_id: int, store: StringName, schluessel_bis: PackedByteArray,
		generation: int) -> void:
	var tx: Transaktion = _neue_transaktion(auftrag_id, ART_LOESCHEN_BIS, store, false)
	tx.schluessel = schluessel_bis
	tx.generation = generation
	_einreihen(tx)


## Ersetzt das Journal in einer Transaktion durch die Paare aus [param schluessel] und
## [param werte], löscht die Marke ersetzen_offen (Story 019) und schreibt die Marke import_geladen mit [param generation]
## (§19, Story 050). Wächter wie bei [method schreiben].
func journal_ersetzen(auftrag_id: int, schluessel: Array[PackedByteArray],
		werte: Array[PackedByteArray], generation: int) -> void:
	var tx: Transaktion = _neue_transaktion(auftrag_id, ART_JOURNAL_ERSETZEN,
			AdapterFormat.STORE_JOURNAL, false)
	tx.schluessel_liste = schluessel.duplicate()
	tx.werte_liste = werte.duplicate()
	tx.generation = generation
	_einreihen(tx)


## Liest alle Einträge eines Stores im Format [AdapterFormat]. Lesen ändert nichts und läuft
## neben anderen Lesenden desselben Stores.
func lesen_alle(auftrag_id: int, store: StringName) -> void:
	_einreihen(_neue_transaktion(auftrag_id, ART_LESEN_ALLE, store, true))


func _neue_transaktion(auftrag_id: int, art: StringName, store: StringName,
		nur_lesen: bool) -> Transaktion:
	var tx: Transaktion = Transaktion.new()
	tx.auftrag_id = auftrag_id
	tx.art = art
	tx.store = store
	tx.nur_lesen = nur_lesen
	tx.umfang = [store]
	return tx


func _einreihen(tx: Transaktion) -> void:
	if not _datenbank_vorhanden:
		fertig.emit(tx.auftrag_id, GESCHEITERT, PackedByteArray())
		return
	var plan: Fehlerplan = _plaene.get(tx.auftrag_id, standard_plan) as Fehlerplan
	_plaene.erase(tx.auftrag_id)
	tx.plan = plan if plan != null else Fehlerplan.new()
	_warteschlange.append(tx)
	_anlaufen()


# Startet in Reihenfolge jede Transaktion, die keine frühere mit überlappendem Umfang
# vor sich hat. Ein Aufruf aus einem fertig-Handler kehrt sofort zurück; die laufende
# Schleife erfasst den neuen Auftrag.
func _anlaufen() -> void:
	if _in_anlaufen:
		return
	_in_anlaufen = true
	while true:
		var tx: Transaktion = _naechste_startbare()
		if tx == null:
			break
		_starten(tx)
	_in_anlaufen = false


func _naechste_startbare() -> Transaktion:
	for i: int in _warteschlange.size():
		var tx: Transaktion = _warteschlange[i]
		if tx.gestartet:
			continue
		var blockiert: bool = false
		for j: int in i:
			if _konflikt(_warteschlange[j], tx):
				blockiert = true
				break
		if not blockiert:
			return tx
	return null


# Zwei Transaktionen schließen einander aus, wenn ihr Umfang überlappt und eine schreibt.
func _konflikt(a: Transaktion, b: Transaktion) -> bool:
	if a.nur_lesen and b.nur_lesen:
		return false
	for store: StringName in a.umfang:
		if b.umfang.has(store):
			return true
	return false


func _starten(tx: Transaktion) -> void:
	tx.gestartet = true
	var eintrag: ProtokollEintrag = ProtokollEintrag.new()
	eintrag.auftrag_id = tx.auftrag_id
	eintrag.store = tx.store
	eintrag.art = tx.art
	eintrag.ausgang = AUSGANG_OFFEN
	tx.eintrag = eintrag
	_protokoll.append(eintrag)
	if tx.plan.modus == Modus.SCHWEIGEN:
		return
	if tx.plan.verzoegerung_ms <= 0:
		_beenden(tx, tx.plan.modus)
	else:
		tx.faellig_ms = _jetzt_ms + tx.plan.verzoegerung_ms


func _naechste_faellige(ziel: int) -> Transaktion:
	var beste: Transaktion = null
	for tx: Transaktion in _warteschlange:
		if tx.gestartet and tx.faellig_ms >= 0 and tx.faellig_ms <= ziel \
				and (beste == null or tx.faellig_ms < beste.faellig_ms):
			beste = tx
	return beste


# Beendet die Transaktion nach [param modus]: wendet ihre Wirkung an (oder rollt zurück),
# trägt den Ausgang ein, nimmt sie aus der Schlange und meldet fertig.
func _beenden(tx: Transaktion, modus: Modus) -> void:
	var ergebnis: StringName = GESCHEITERT
	var ausgang: StringName = GESCHEITERT
	if modus == Modus.SPEICHER_VOLL and tx.nur_lesen:
		modus = Modus.NORMAL
	match modus:
		Modus.ONERROR:
			ausgang = AUSGANG_ONERROR
		Modus.ONABORT:
			ausgang = AUSGANG_ONABORT
		Modus.HALB:
			if tx.art == ART_SCHREIBEN:
				ergebnis = _anwenden(tx, true)
				ausgang = AUSGANG_HALB if ergebnis == GESCHEITERT else ergebnis
			else:
				ausgang = AUSGANG_ONABORT
		Modus.SPEICHER_VOLL:
			ergebnis = SPEICHER_VOLL
			ausgang = SPEICHER_VOLL
		_:
			ergebnis = _anwenden(tx, false)
			ausgang = ergebnis
	var daten: PackedByteArray = tx.daten if tx.art in [ART_BEANSPRUCHEN, ART_LESEN_ALLE] \
			and ergebnis == OK else PackedByteArray()
	tx.eintrag.ausgang = ausgang
	_warteschlange.erase(tx)
	fertig.emit(tx.auftrag_id, ergebnis, daten)


# Wirkung der Transaktion auf die Stores. Bei Beanspruchen und Lesen steht die Antwort danach
# in tx.daten. [param halb]: nur die erste Hälfte der Bytes eines Schreibens landet.
func _anwenden(tx: Transaktion, halb: bool) -> StringName:
	match tx.art:
		ART_BEANSPRUCHEN:
			_beanspruchen_anwenden(tx)
			return OK
		ART_SCHREIBEN:
			if not _stores.has(tx.store):
				return GESCHEITERT
			if tx.generation < _waechter(tx.store):
				return WOANDERS_GEOEFFNET
			var wert: PackedByteArray = tx.daten
			if halb:
				wert = tx.daten.slice(0, tx.daten.size() / 2)
			_ablegen(tx.store, tx.schluessel, wert)
			tx.eintrag.geschrieben = true
			return GESCHEITERT if halb else OK
		ART_LOESCHEN:
			if not _stores.has(tx.store):
				return GESCHEITERT
			if tx.generation < _waechter(tx.store):
				return WOANDERS_GEOEFFNET
			if hat_schluessel(tx.store, tx.schluessel):
				_entfernen(tx.store, tx.schluessel)
				tx.eintrag.geschrieben = true
			return OK
		ART_LOESCHEN_BIS:
			if tx.store != AdapterFormat.STORE_JOURNAL:
				return GESCHEITERT
			if tx.generation < _waechter(tx.store):
				return WOANDERS_GEOEFFNET
			var grenze: String = tx.schluessel.hex_encode()
			var eintraege: Dictionary = _stores[tx.store] as Dictionary
			for hex: String in eintraege.keys():
				var schluessel: PackedByteArray = (eintraege[hex] as Array)[0] as PackedByteArray
				if _ist_eintrag(tx.store, schluessel) and hex <= grenze:
					eintraege.erase(hex)
					tx.eintrag.geschrieben = true
			return OK
		ART_JOURNAL_ERSETZEN:
			if tx.generation < _waechter(tx.store):
				return WOANDERS_GEOEFFNET
			if tx.schluessel_liste.size() != tx.werte_liste.size():
				return GESCHEITERT
			var alle: Dictionary = _stores[tx.store] as Dictionary
			for hex: String in alle.keys():
				if _ist_eintrag(tx.store, (alle[hex] as Array)[0] as PackedByteArray):
					alle.erase(hex)
			_entfernen(tx.store, _text(AdapterFormat.SCHLUESSEL_ERSETZEN_OFFEN))
			for i: int in tx.schluessel_liste.size():
				_ablegen(tx.store, tx.schluessel_liste[i], tx.werte_liste[i])
			# §19: die Marke des geladenen Imports in derselben Transaktion, Wert = Generation des Ersetzens.
			_ablegen(tx.store, _text(AdapterFormat.SCHLUESSEL_IMPORT_GELADEN), AdapterFormat.int_zu_bytes(tx.generation))
			tx.eintrag.geschrieben = true
			return OK
		ART_LESEN_ALLE:
			return _lesen_anwenden(tx)
	return GESCHEITERT


func _beanspruchen_anwenden(tx: Transaktion) -> void:
	var neu: int = AdapterFormat.bytes_zu_int(
			wert_lesen(AdapterFormat.STORE_KLEIN, _text(AdapterFormat.SCHLUESSEL_GENERATION))) + 1
	var neu_bytes: PackedByteArray = AdapterFormat.int_zu_bytes(neu)
	var marke_schluessel: PackedByteArray = _text(AdapterFormat.SCHLUESSEL_ERSETZEN_OFFEN)
	var import_schluessel: PackedByteArray = _text(AdapterFormat.SCHLUESSEL_IMPORT_GELADEN)
	var daten: PackedByteArray = neu_bytes.duplicate()
	var offen_da: bool = hat_schluessel(AdapterFormat.STORE_JOURNAL, marke_schluessel)
	var import_da: bool = hat_schluessel(AdapterFormat.STORE_JOURNAL, import_schluessel)
	if offen_da:
		daten.append_array(wert_lesen(AdapterFormat.STORE_JOURNAL, marke_schluessel))
		_entfernen(AdapterFormat.STORE_JOURNAL, marke_schluessel)
	elif import_da:
		daten.append_array(AdapterFormat.int_zu_bytes(-1))
	if import_da:
		daten.append_array(wert_lesen(AdapterFormat.STORE_JOURNAL, import_schluessel))
		_entfernen(AdapterFormat.STORE_JOURNAL, import_schluessel)
	_ablegen(AdapterFormat.STORE_KLEIN, _text(AdapterFormat.SCHLUESSEL_GENERATION), neu_bytes)
	_ablegen(AdapterFormat.STORE_JOURNAL, _text(AdapterFormat.SCHLUESSEL_WAECHTER), neu_bytes)
	_ablegen(AdapterFormat.STORE_PLAETZE, _text(AdapterFormat.SCHLUESSEL_WAECHTER), neu_bytes)
	if tx.ersetzen_marke:
		_ablegen(AdapterFormat.STORE_JOURNAL, marke_schluessel, neu_bytes)
	tx.eintrag.geschrieben = true
	tx.daten = daten


func _lesen_anwenden(tx: Transaktion) -> StringName:
	if not _stores.has(tx.store):
		return GESCHEITERT
	var texte: Dictionary = {}
	var eintraege: Array = []
	var hexe: Array = (_stores[tx.store] as Dictionary).keys()
	hexe.sort()
	for hex: String in hexe:
		var paar: Array = (_stores[tx.store] as Dictionary)[hex] as Array
		if _ist_eintrag(tx.store, paar[0] as PackedByteArray):
			eintraege.append(paar)
		else:
			texte[(paar[0] as PackedByteArray).get_string_from_utf8()] = paar[1]
	tx.daten = AdapterFormat.antwort_bauen(texte, eintraege)
	return OK


# Im Store journal sind nur Schlüssel von 16 Byte Einträge; alles andere ist Text.
func _ist_eintrag(store: StringName, schluessel: PackedByteArray) -> bool:
	return store == AdapterFormat.STORE_JOURNAL \
			and schluessel.size() == AdapterFormat.JOURNAL_SCHLUESSEL_LAENGE


# Wächter des Stores: Generationseintrag in klein, Wächterkopie sonst; 0, wenn leer.
func _waechter(store: StringName) -> int:
	var schluessel: String = AdapterFormat.SCHLUESSEL_GENERATION \
			if store == AdapterFormat.STORE_KLEIN else AdapterFormat.SCHLUESSEL_WAECHTER
	return AdapterFormat.bytes_zu_int(wert_lesen(store, _text(schluessel)))


func _ablegen(store: StringName, schluessel: PackedByteArray, wert: PackedByteArray) -> void:
	(_stores[store] as Dictionary)[schluessel.hex_encode()] = [schluessel.duplicate(), wert.duplicate()]


func _entfernen(store: StringName, schluessel: PackedByteArray) -> void:
	(_stores[store] as Dictionary).erase(schluessel.hex_encode())


func _text(name: String) -> PackedByteArray:
	return AdapterFormat.text_schluessel(name)
