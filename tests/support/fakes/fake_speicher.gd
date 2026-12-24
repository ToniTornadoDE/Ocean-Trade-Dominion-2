## Fake-Speicher für Tests (ADR-0008 §3, Story 010).
##
## Erbt von [SpeicherPort] und führt Generation, Plätze, Journal und den Store
## klein wie der echte Speicher (ADR-0002 §2, §4, §6), aber nur im Arbeitsspeicher:
## kein Dateisystem, kein Netzwerk, keine Datenbank, keine Zeit.
##
## Rückmeldungen löst der Test aus. Im Modus NORMAL wirkt ein Aufruf und meldet
## noch innerhalb des Aufrufs (das Signal kommt also vor dem Rückgabewert an;
## [method naechste_id] nennt die ID vorab). Fehlerfälle stellt der Test je Aufrufart
## ein ([method modus_setzen], [method modus_einmal]); VERSPAETET hält Aufträge, bis
## der Test [method ausliefern] ruft.
##
## Zwei Kern-Instanzen teilen sich den Speicher über [method teilen]: Jede Sicht hat
## eigene Signale und eigene Generation, alle Sichten teilen Plätze, Journal, klein und
## die gespeicherte Generation. Eine höhere Generation einer Sicht macht jeden
## weiteren Schreibversuch der anderen zu &"woanders_geoeffnet" (Wächter, ADR-0002 §4).
class_name FakeSpeicher
extends SpeicherPort

## Aufrufart, für die ein Modus gilt.
enum Aufruf { LADEN, PLATZ, JOURNAL, KUERZEN, KLEIN, ANLEGEN, ZWISCHENSTAND, ZWISCHENSTAND_LOESCHEN, MARKE }

## Verhalten eines Aufrufs.
enum Modus {
	## Wirkt und bestätigt sofort.
	NORMAL,
	## Wirkt nicht und meldet &"gescheitert" (beim Laden: L10, Beanspruchen gescheitert).
	SCHEITERN,
	## Wirkt nicht und meldet nie; ein Platzauftrag bleibt für [method schreibt] offen.
	NIE_ANTWORTEN,
	## Wirkt und meldet erst bei [method ausliefern].
	VERSPAETET,
	## Bestätigt &"ok", aber Platz bzw. Journal-Eintrag ist beschädigt (Prüfsumme passt nicht).
	BESCHAEDIGEN,
	## Wirkt nicht und meldet &"woanders_geoeffnet".
	WOANDERS_GEOEFFNET,
	## Wirkt nicht und meldet &"nicht_verfuegbar" (beim Laden: L10, keine Datenbank).
	NICHT_VERFUEGBAR,
	## Wirkt nicht und meldet &"speicher_voll" (Quota-Fehler, ADR-0002 §1). Gilt für Schreibaufrufe
	## außer ANLEGEN: [signal welt_angelegt] kennt den Wert nicht, dort meldet der Fake &"gescheitert".
	## Beim Laden ist der Modus nicht sinnvoll und bricht den Test ab.
	SPEICHER_VOLL,
}

const _ID_GRENZE: int = 2147483648 # 2^31
const _PLAETZE: Array[StringName] = [&"A", &"B"]


## Zustand, den alle Sichten eines geteilten Fakes gemeinsam haben.
class Geteilt extends RefCounted:
	var generation: int = 0
	var naechste_nummer: int = 1
	## Je Platz: {bytes, summe, nummer, generation}.
	var plaetze: Dictionary = {
		&"A": {&"bytes": PackedByteArray(), &"summe": 0, &"nummer": 0, &"generation": 0},
		&"B": {&"bytes": PackedByteArray(), &"summe": 0, &"nummer": 0, &"generation": 0},
	}
	## Nach (log_index, generation) sortiert; je Eintrag {log_index, generation, bytes, summe, kommando}.
	var journal: Array[Dictionary] = []
	var klein: Dictionary = {}
	## Zwischenstand-Datensätze (ADR-0015): t_z -> {bytes, summe}.
	var zwischenstaende: Dictionary = {}
	## Versuchsmarken, je Auftrag [t_z, eingriff_id, versuche]; leer ohne Marke.
	var marken: Array[PackedInt64Array] = []


var _g: Geteilt = Geteilt.new()
var _generation: int = 0
var _letzte_id: int = 0
var _dauer: Dictionary = {}
var _einmal: Dictionary = {}
var _aufrufe: Dictionary = {}
var _offen: Array[Dictionary] = []
var _haengende_platzauftraege: int = 0
var _gruendung_offen: bool = false
var _gruendung_gescheitert: bool = false
var _gewaehlter_platz: StringName = &""


## Liefert eine zweite Sicht auf denselben Speicher (für die zweite Kern-Instanz).
func teilen() -> FakeSpeicher:
	var sicht: FakeSpeicher = FakeSpeicher.new()
	sicht._g = _g
	return sicht


# --- Einstellen ---

## Stellt [param modus] für alle weiteren Aufrufe der Art [param aufruf] ein.
func modus_setzen(aufruf: Aufruf, modus: Modus) -> void:
	_dauer[aufruf] = modus


## Stellt [param modus] nur für den nächsten Aufruf der Art [param aufruf] ein;
## mehrere Aufrufe reihen sich hintereinander.
func modus_einmal(aufruf: Aufruf, modus: Modus) -> void:
	if not _einmal.has(aufruf):
		_einmal[aufruf] = []
	(_einmal[aufruf] as Array).append(modus)


## Setzt alle dauerhaften und einmaligen Modi auf NORMAL zurück.
func modus_zuruecksetzen() -> void:
	_dauer.clear()
	_einmal.clear()


## Liefert die ID, die der nächste Schreibaufruf bekommt.
func naechste_id() -> int:
	return (_letzte_id % (_ID_GRENZE - 1)) + 1


## Liefert die angehaltenen Aufträge im Modus VERSPAETET aus: Sie wirken und melden
## in der Reihenfolge der Aufrufe. [param anzahl] -1 liefert alle. Liefert, wie viele
## ausgeliefert wurden.
func ausliefern(anzahl: int = -1) -> int:
	var geliefert: int = 0
	while not _offen.is_empty() and (anzahl < 0 or geliefert < anzahl):
		var auftrag: Dictionary = _offen.pop_front()
		var aufruf: Aufruf = auftrag[&"aufruf"]
		var anwenden: Callable = auftrag[&"anwenden"]
		if aufruf == Aufruf.LADEN:
			geladen.emit(anwenden.call(false))
		else:
			if aufruf == Aufruf.PLATZ or aufruf == Aufruf.ANLEGEN:
				_haengende_platzauftraege -= 1
			_melden(aufruf, auftrag[&"id"], anwenden.call(false))
		geliefert += 1
	return geliefert


## Liefert angehaltene Aufträge im Modus VERSPAETET mit einem Fehler aus: Sie wirken nicht und melden
## [param ergebnis] (zum Beispiel &"gescheitert"). Sonst wie [method ausliefern]; liefert die Zahl der ausgelieferten.
func ausliefern_mit_fehler(ergebnis: StringName, anzahl: int = -1) -> int:
	var geliefert: int = 0
	while not _offen.is_empty() and (anzahl < 0 or geliefert < anzahl):
		var auftrag: Dictionary = _offen.pop_front()
		var aufruf: Aufruf = auftrag[&"aufruf"]
		if aufruf == Aufruf.PLATZ or aufruf == Aufruf.ANLEGEN:
			_haengende_platzauftraege -= 1
		_melden(aufruf, auftrag[&"id"], ergebnis)
		geliefert += 1
	return geliefert


## Liefert die Zahl der noch nicht ausgelieferten Aufträge im Modus VERSPAETET.
func offene_auftraege() -> int:
	return _offen.size()


# --- Einsehen (nur für Tests) ---

## Liefert, wie oft die Aufrufart gerufen wurde (gültige Aufrufe, auch die mit Fehlermodus).
func aufrufe(aufruf: Aufruf) -> int:
	return _aufrufe.get(aufruf, 0)


## Liefert die im Speicher beanspruchte Generation (von allen Sichten geteilt).
func gespeicherte_generation() -> int:
	return _g.generation


## Liefert eine Kopie der Bytes des Platzes [param name] (&"A" oder &"B"); leer, wenn nie beschrieben.
func platz_bytes(name: StringName) -> PackedByteArray:
	return (_g.plaetze[name][&"bytes"] as PackedByteArray).duplicate()


## Liefert true, wenn der Platz beschrieben und seine Prüfsumme stimmt.
func platz_gueltig(name: StringName) -> bool:
	return _platz_gueltig(_g.plaetze[name])


## Liefert die Sicherungsnummer des Platzes; 0, wenn nie beschrieben.
func platz_nummer(name: StringName) -> int:
	return _g.plaetze[name][&"nummer"]


## Liefert den Platz, den das letzte Laden dieser Sicht gewählt hat; &"" bei keinem.
func gewaehlter_platz() -> StringName:
	return _gewaehlter_platz


## Beschädigt den Platz [param name] nachträglich (kippt ein Byte).
func platz_beschaedigen(name: StringName) -> void:
	_kippen(_g.plaetze[name])


## Liefert die Zahl der Journal-Einträge.
func journal_anzahl() -> int:
	return _g.journal.size()


## Liefert die Log-Indizes der Journal-Einträge in Reihenfolge.
func journal_log_indizes() -> Array[int]:
	var indizes: Array[int] = []
	for eintrag: Dictionary in _g.journal:
		indizes.append(eintrag[&"log_index"])
	return indizes


## Liefert die Generationen der Journal-Einträge in Reihenfolge.
func journal_generationen() -> Array[int]:
	var generationen: Array[int] = []
	for eintrag: Dictionary in _g.journal:
		generationen.append(eintrag[&"generation"])
	return generationen


## Liefert eine Kopie des Kommandos des Eintrags an Stelle [param position].
func journal_kommando(position: int) -> Kommando:
	return _kommando_kopie(_g.journal[position][&"kommando"])


## Beschädigt den Journal-Eintrag an Stelle [param position] nachträglich.
func eintrag_beschaedigen(position: int) -> void:
	_kippen(_g.journal[position])


## Liefert den Wert aus dem Store klein; [param fehlt] wenn nicht vorhanden.
func klein_wert(schluessel: StringName, fehlt: int = -1) -> int:
	return _g.klein.get(schluessel, fehlt)


## Anzahl der abgelegten Zwischenstand-Datensätze.
func zwischenstand_anzahl() -> int:
	return _g.zwischenstaende.size()


## Liegt ein Datensatz für [param t_z] vor?
func hat_zwischenstand(t_z: int) -> bool:
	return _g.zwischenstaende.has(t_z)


## Die Bytes des Datensatzes für [param t_z]; leer, wenn keiner da ist.
func zwischenstand_bytes(t_z: int) -> PackedByteArray:
	if not _g.zwischenstaende.has(t_z):
		return PackedByteArray()
	return (_g.zwischenstaende[t_z] as Dictionary)[&"bytes"]


## Der einzige Satz der Versuchsmarken [t_z, eingriff_id, versuche]; leer ohne Marke und bei mehreren Sätzen.
func kontroll_marke() -> Array[int]:
	var aus: Array[int] = []
	if _g.marken.size() == 1:
		aus.assign(Array(_g.marken[0]))
	return aus


## Alle Versuchsmarken in der geschriebenen Reihenfolge, je Auftrag [t_z, eingriff_id, versuche].
func kontroll_marken() -> Array[PackedInt64Array]:
	return _g.marken.duplicate()


# --- SpeicherPort ---

## Beansprucht die nächsthöhere Generation, wählt den Platz und kürzt das Journal
## an der ersten beschädigten Stelle. Meldet über [signal geladen]. Eine neue
## Ladung hebt die Sperre der Gründung auf (Neuladen).
func laden_starten(_regeln: Regeldaten) -> void:
	_zaehlen(Aufruf.LADEN)
	_gruendung_offen = false
	_gruendung_gescheitert = false
	var modus: Modus = _modus_holen(Aufruf.LADEN)
	match modus:
		Modus.NIE_ANTWORTEN:
			return
		Modus.NICHT_VERFUEGBAR:
			geladen.emit(_laden_l10(&"keine_datenbank"))
		Modus.SCHEITERN:
			geladen.emit(_laden_l10(&"beanspruchen_gescheitert"))
		Modus.VERSPAETET:
			_offen.append({&"aufruf": Aufruf.LADEN, &"anwenden": _laden_ausfuehren})
		Modus.NORMAL:
			geladen.emit(_laden_ausfuehren(false))
		_:
			assert(false, "Modus %d gilt nicht für den Aufruf LADEN" % modus)


## Schreibt einen Platz in den ungültigen oder, sonst, den mit der niedrigeren Sicherungsnummer.
func platz_schreiben(abschnitte: Dictionary, kopf: PlatzKopf) -> int:
	var daten: PackedByteArray = var_to_bytes([abschnitte, _kopf_werte(kopf)])
	return _auftrag(Aufruf.PLATZ, func(beschaedigen: bool) -> StringName:
		if _woanders():
			return &"woanders_geoeffnet"
		_platz_ablegen(_platz_zum_ueberschreiben(), daten, beschaedigen)
		return &"ok")


## Hängt einen Journal-Eintrag mit der Generation dieser Sicht an; gleicher Schlüssel ersetzt.
func journal_anhaengen(log_index: int, kommando: Kommando) -> int:
	var kopie: Kommando = _kommando_kopie(kommando)
	return _auftrag(Aufruf.JOURNAL, func(beschaedigen: bool) -> StringName:
		if _woanders():
			return &"woanders_geoeffnet"
		_eintrag_ablegen(log_index, kopie, beschaedigen)
		return &"ok")


## Entfernt alle Einträge mit einem Log-Index unter [param log_ende].
## Die Prüfung "beide Plätze enthalten sie" ist Sache des Spielstands, nicht des Fakes.
func journal_kuerzen(log_ende: int) -> int:
	return _auftrag(Aufruf.KUERZEN, func(_beschaedigen: bool) -> StringName:
		if _woanders():
			return &"woanders_geoeffnet"
		var rest: Array[Dictionary] = []
		for eintrag: Dictionary in _g.journal:
			if eintrag[&"log_index"] >= log_ende:
				rest.append(eintrag)
		_g.journal = rest
		return &"ok")


## Schreibt einen Wert in den Store klein.
func klein_schreiben(schluessel: StringName, wert: int) -> int:
	return _auftrag(Aufruf.KLEIN, func(_beschaedigen: bool) -> StringName:
		if _woanders():
			return &"woanders_geoeffnet"
		_g.klein[schluessel] = wert
		return &"ok")


## Legt den Zwischenstand-Datensatz für [param t_z] ab (ersetzt einen gleichnamigen); die Plätze bleiben unberührt. Das
## Kodieren in Scheiben gibt es hier nicht: [param c_max_us] wird ignoriert.
func zwischenstand_schreiben_in_scheiben(t_z: int, abschnitte: Dictionary, kopf: PlatzKopf, _c_max_us: int) -> int:
	var daten: PackedByteArray = var_to_bytes([abschnitte, _kopf_werte(kopf)])
	return _auftrag(Aufruf.ZWISCHENSTAND, func(beschaedigen: bool) -> StringName:
		if _woanders():
			return &"woanders_geoeffnet"
		var satz: Dictionary = {&"bytes": daten.duplicate(), &"summe": hash(daten)}
		if beschaedigen:
			_kippen(satz)
		_g.zwischenstaende[t_z] = satz
		return &"ok")


## Entfernt den Datensatz für [param t_z]; ohne Datensatz ist das Ergebnis &"ok".
func zwischenstand_loeschen(t_z: int) -> int:
	return _auftrag(Aufruf.ZWISCHENSTAND_LOESCHEN, func(_beschaedigen: bool) -> StringName:
		if _woanders():
			return &"woanders_geoeffnet"
		_g.zwischenstaende.erase(t_z)
		return &"ok")


## Setzt die Liste der Versuchsmarken; eine zweite ersetzt die erste ganz.
func kontroll_versuche_schreiben(marken: Array[PackedInt64Array]) -> int:
	var kopie: Array[PackedInt64Array] = marken.duplicate()
	return _auftrag(Aufruf.MARKE, func(_beschaedigen: bool) -> StringName:
		if _woanders():
			return &"woanders_geoeffnet"
		_g.marken = kopie
		return &"ok")


## Liefert true, solange eine Platz- oder Gründungstransaktion offen ist
## (Modus NIE_ANTWORTEN oder noch nicht ausgelieferte VERSPAETET-Aufträge).
func schreibt() -> bool:
	return _haengende_platzauftraege > 0


## Liefert die Generation dieser Sicht; 0 vor dem ersten Laden.
func generation() -> int:
	return _generation


## Gründet eine neue Welt: neue Generation, Platz A und B nacheinander mit den
## Sicherungsnummern höchste plus 1 und plus 2. Liefert -1, wenn eine Gründung offen ist
## oder gescheitert war (bis zum nächsten [method laden_starten]).
func welt_anlegen(abschnitte: Dictionary, kopf: PlatzKopf) -> int:
	if _gruendung_offen or _gruendung_gescheitert:
		return -1
	_gruendung_offen = true
	var daten: PackedByteArray = var_to_bytes([abschnitte, _kopf_werte(kopf)])
	return _auftrag(Aufruf.ANLEGEN, func(beschaedigen: bool) -> StringName:
		_g.generation += 1
		_generation = _g.generation
		_platz_ablegen(&"A", daten, beschaedigen)
		_platz_ablegen(&"B", daten, beschaedigen)
		return &"ok")


# --- intern ---

func _zaehlen(aufruf: Aufruf) -> void:
	_aufrufe[aufruf] = _aufrufe.get(aufruf, 0) + 1


func _modus_holen(aufruf: Aufruf) -> Modus:
	if _einmal.has(aufruf) and not (_einmal[aufruf] as Array).is_empty():
		return (_einmal[aufruf] as Array).pop_front()
	return _dauer.get(aufruf, Modus.NORMAL)


func _woanders() -> bool:
	return _generation < _g.generation


## Führt einen Schreibaufruf nach seinem Modus aus; [param anwenden] bekommt, ob zu beschädigen ist.
func _auftrag(aufruf: Aufruf, anwenden: Callable) -> int:
	_zaehlen(aufruf)
	_letzte_id = naechste_id()
	var id: int = _letzte_id
	var ist_platz: bool = aufruf == Aufruf.PLATZ or aufruf == Aufruf.ANLEGEN
	match _modus_holen(aufruf):
		Modus.SCHEITERN:
			_melden(aufruf, id, &"gescheitert")
		Modus.WOANDERS_GEOEFFNET:
			_melden(aufruf, id, &"woanders_geoeffnet")
		Modus.NICHT_VERFUEGBAR:
			_melden(aufruf, id, &"nicht_verfuegbar")
		Modus.NIE_ANTWORTEN:
			if ist_platz:
				_haengende_platzauftraege += 1
		Modus.VERSPAETET:
			if ist_platz:
				_haengende_platzauftraege += 1
			_offen.append({&"aufruf": aufruf, &"id": id, &"anwenden": anwenden})
		Modus.SPEICHER_VOLL:
			_melden(aufruf, id, &"gescheitert" if aufruf == Aufruf.ANLEGEN else &"speicher_voll")
		Modus.BESCHAEDIGEN:
			assert(aufruf in [Aufruf.PLATZ, Aufruf.JOURNAL, Aufruf.ANLEGEN, Aufruf.ZWISCHENSTAND],
				"BESCHAEDIGEN gilt nur für PLATZ, JOURNAL, ANLEGEN und ZWISCHENSTAND")
			_melden(aufruf, id, anwenden.call(true))
		_:
			_melden(aufruf, id, anwenden.call(false))
	return id


func _melden(aufruf: Aufruf, id: int, ergebnis: StringName) -> void:
	if aufruf == Aufruf.ANLEGEN:
		_gruendung_offen = false
		if ergebnis == &"gescheitert":
			_gruendung_gescheitert = true
		welt_angelegt.emit(id, ergebnis)
	else:
		geschrieben.emit(id, ergebnis)


func _laden_l10(ursache: StringName) -> LadeErgebnis:
	var ergebnis: LadeErgebnis = LadeErgebnis.new()
	ergebnis.code = &"L10"
	ergebnis.grund = &"nicht_verfuegbar"
	ergebnis.ursache = ursache
	return ergebnis


func _laden_ausfuehren(_beschaedigen: bool) -> LadeErgebnis:
	_g.generation += 1
	_generation = _g.generation
	# Journal: erste beschädigte Stelle samt allen dahinter löschen (Kern Regel 26).
	for i: int in _g.journal.size():
		if not _summe_stimmt(_g.journal[i]):
			_g.journal.resize(i)
			break
	_gewaehlter_platz = &""
	var beste: Dictionary = {}
	for name: StringName in _PLAETZE:
		var platz: Dictionary = _g.plaetze[name]
		if not _platz_gueltig(platz):
			continue
		if beste.is_empty() or platz[&"nummer"] > beste[&"nummer"] \
				or (platz[&"nummer"] == beste[&"nummer"] and platz[&"generation"] > beste[&"generation"]):
			beste = platz
			_gewaehlter_platz = name
	var ergebnis: LadeErgebnis = LadeErgebnis.new()
	if not beste.is_empty():
		ergebnis.code = &"L1"
	elif _g.plaetze[&"A"][&"nummer"] == 0 and _g.plaetze[&"B"][&"nummer"] == 0:
		ergebnis.code = &"L2"
	else:
		ergebnis.code = &"L6"
	ergebnis.zuletzt_aktiv = _g.klein.get(&"zuletzt_aktiv", -1)
	ergebnis.zielzeit = _g.klein.get(&"zielzeit", -1)
	return ergebnis


func _platz_gueltig(platz: Dictionary) -> bool:
	return platz[&"nummer"] > 0 and _summe_stimmt(platz)


func _summe_stimmt(ding: Dictionary) -> bool:
	return hash(ding[&"bytes"]) == ding[&"summe"]


func _kippen(ding: Dictionary) -> void:
	var bytes: PackedByteArray = ding[&"bytes"]
	bytes[0] = bytes[0] ^ 0xFF
	ding[&"bytes"] = bytes


func _platz_zum_ueberschreiben() -> StringName:
	var a: Dictionary = _g.plaetze[&"A"]
	var b: Dictionary = _g.plaetze[&"B"]
	if not _platz_gueltig(a):
		return &"A"
	if not _platz_gueltig(b):
		return &"B"
	return &"A" if a[&"nummer"] <= b[&"nummer"] else &"B"


func _platz_ablegen(name: StringName, daten: PackedByteArray, beschaedigen: bool) -> void:
	var platz: Dictionary = {
		&"bytes": daten.duplicate(),
		&"summe": hash(daten),
		&"nummer": _g.naechste_nummer,
		&"generation": _generation,
	}
	_g.naechste_nummer += 1
	if beschaedigen:
		_kippen(platz)
	_g.plaetze[name] = platz


func _eintrag_ablegen(log_index: int, kommando: Kommando, beschaedigen: bool) -> void:
	var bytes: PackedByteArray = var_to_bytes([
		log_index, _generation, kommando.art, kommando.besitzer,
		kommando.zeitstempel, kommando.eingriff_id, kommando.nutzdaten])
	var eintrag: Dictionary = {
		&"log_index": log_index,
		&"generation": _generation,
		&"bytes": bytes,
		&"summe": hash(bytes),
		&"kommando": kommando,
	}
	if beschaedigen:
		_kippen(eintrag)
	var position: int = 0
	while position < _g.journal.size():
		var vorhanden: Dictionary = _g.journal[position]
		var gleich: bool = vorhanden[&"log_index"] == log_index and vorhanden[&"generation"] == _generation
		if gleich:
			_g.journal[position] = eintrag
			return
		if vorhanden[&"log_index"] > log_index \
				or (vorhanden[&"log_index"] == log_index and vorhanden[&"generation"] > _generation):
			break
		position += 1
	_g.journal.insert(position, eintrag)


func _kopf_werte(kopf: PlatzKopf) -> Dictionary:
	return {
		&"spielzeit_s": kopf.spielzeit_s,
		&"gruendungszeit_s": kopf.gruendungszeit_s,
		&"schema_version": kopf.schema_version,
		&"regeldaten_version": kopf.regeldaten_version,
		&"journal_basis": kopf.journal_basis,
	}


func _kommando_kopie(quelle: Kommando) -> Kommando:
	var kopie: Kommando = Kommando.new()
	kopie.zeitstempel = quelle.zeitstempel
	kopie.besitzer = quelle.besitzer
	kopie.art = quelle.art
	kopie.nutzdaten = quelle.nutzdaten.duplicate(true)
	kopie.eingriff_id = quelle.eingriff_id
	return kopie
