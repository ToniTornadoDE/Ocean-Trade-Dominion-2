## Umschlag um den rohen Speicher-Adapter, der gelesene und bestätigte Bytes merkt (GDD Spielstand Regeln 15 und 16;
## ADR-0002 §13: Der Export arbeitet auf den zuletzt bestätigten oder geladenen Bytes im Speicher des Tabs).
##
## Alle Wege des Spielstands (Laden, Sichern in einem Zug und in Scheiben, Gründung, Journal, Ersetzen) laufen über einen
## [SpeicherAdapter]. Deshalb merkt nur diese Stelle: Plätze und Journal-Einträge erst nach &"ok", gelesene auch dann, wenn
## sie beschädigt sind (Rohexport). Aufträge und Antworten gehen unverändert durch; der Umschlag schreibt nichts selbst.
class_name HostMerkAdapter
extends SpeicherAdapter

var _innen: SpeicherAdapter
# Platzname -> Bytes des zuletzt bestätigten oder gelesenen Platzes.
var _plaetze: Dictionary[String, PackedByteArray] = {}
# Journal-Schlüssel (Hex) -> [Schlüssel, Wert].
var _eintraege: Dictionary[String, Array] = {}
# Auftrags-ID -> Callable, die nach &"ok" mit den Daten der Antwort läuft.
var _offene: Dictionary[int, Callable] = {}


## [param innen] ist der rohe Adapter ([IdbAdapter] im Web, sonst [FakeAdapter]).
func _init(innen_: SpeicherAdapter) -> void:
	_innen = innen_
	_innen.fertig.connect(_on_fertig)


## Der rohe Adapter unter diesem Umschlag.
func innen() -> SpeicherAdapter:
	return _innen


## Wahr, wenn kein Platz gemerkt ist, auch kein beschädigter. Nur dann darf ein Import ohne Rückfrage laden (Regel 16).
func leer() -> bool:
	return _plaetze.is_empty()


## Der gemerkte Stand als [SpielstandExport]: Plätze mit ihrem Log-Ende und alle Einträge. Liest die Plätze dafür einmal;
## gedacht für den Tipp auf Export oder Import, nicht für jedes Bild.
func lokaler_stand() -> SpielstandExport:
	var stand: SpielstandExport = SpielstandExport.new()
	for name: String in _plaetze:
		stand.platz_merken(StringName(name), _plaetze[name], AbschnittMigration.log_ende(_plaetze[name]))
	for paar: Array in _eintraege.values():
		var schluessel: PackedByteArray = paar[0]
		stand.eintrag_merken(AdapterFormat.bytes_zu_int(schluessel, 0), AdapterFormat.bytes_zu_int(schluessel, 8), paar[1])
	return stand


## Siehe [method SpeicherAdapter.oeffnen].
func oeffnen(auftrag_id: int) -> void:
	_innen.oeffnen(auftrag_id)


## Siehe [method SpeicherAdapter.schliessen].
func schliessen() -> void:
	_innen.schliessen()


## Siehe [method SpeicherAdapter.beanspruchen].
func beanspruchen(auftrag_id: int, ersetzen_marke: bool) -> void:
	_innen.beanspruchen(auftrag_id, ersetzen_marke)


## Siehe [method SpeicherAdapter.schreiben]; merkt den Wert nach der Bestätigung.
func schreiben(auftrag_id: int, store: StringName, schluessel: PackedByteArray, daten: PackedByteArray,
		generation: int) -> void:
	# Vor dem Aufruf merken: Der Fake antwortet noch innerhalb des Aufrufs.
	_offene[auftrag_id] = func(_antwort: PackedByteArray) -> void: _wert_merken(store, schluessel, daten)
	_innen.schreiben(auftrag_id, store, schluessel, daten, generation)


## Siehe [method SpeicherAdapter.loeschen].
func loeschen(auftrag_id: int, store: StringName, schluessel: PackedByteArray, generation: int) -> void:
	_innen.loeschen(auftrag_id, store, schluessel, generation)


## Siehe [method SpeicherAdapter.loeschen_bis]; vergisst die Einträge nach der Bestätigung.
func loeschen_bis(auftrag_id: int, store: StringName, schluessel_bis: PackedByteArray, generation: int) -> void:
	if store == AdapterFormat.STORE_JOURNAL:
		_offene[auftrag_id] = func(_antwort: PackedByteArray) -> void: _bis_vergessen(schluessel_bis)
	_innen.loeschen_bis(auftrag_id, store, schluessel_bis, generation)


## Siehe [method SpeicherAdapter.journal_ersetzen]; merkt nach der Bestätigung nur die neuen Einträge.
func journal_ersetzen(auftrag_id: int, schluessel: Array[PackedByteArray], werte: Array[PackedByteArray],
		generation: int) -> void:
	_offene[auftrag_id] = func(_antwort: PackedByteArray) -> void: _journal_setzen(schluessel, werte)
	_innen.journal_ersetzen(auftrag_id, schluessel, werte, generation)


## Siehe [method SpeicherAdapter.lesen_alle]; merkt gelesene Plätze und Journal-Einträge.
func lesen_alle(auftrag_id: int, store: StringName) -> void:
	_offene[auftrag_id] = func(antwort: PackedByteArray) -> void: _gelesenes_merken(store, antwort)
	_innen.lesen_alle(auftrag_id, store)


## Siehe [method SpeicherAdapter.anzeigeart_abfragen].
func anzeigeart_abfragen(auftrag_id: int) -> void:
	_innen.anzeigeart_abfragen(auftrag_id)


## Siehe [method SpeicherAdapter.persist_anfragen].
func persist_anfragen(auftrag_id: int) -> void:
	_innen.persist_anfragen(auftrag_id)


## Siehe [method SpeicherAdapter.speicher_schaetzen].
func speicher_schaetzen(auftrag_id: int) -> void:
	_innen.speicher_schaetzen(auftrag_id)


func _on_fertig(auftrag_id: int, ergebnis: StringName, daten: PackedByteArray) -> void:
	if _offene.has(auftrag_id):
		var merken: Callable = _offene[auftrag_id]
		_offene.erase(auftrag_id)
		if ergebnis == &"ok":
			merken.call(daten)
	fertig.emit(auftrag_id, ergebnis, daten)


func _wert_merken(store: StringName, schluessel: PackedByteArray, wert: PackedByteArray) -> void:
	if store == AdapterFormat.STORE_PLAETZE:
		var name: String = schluessel.get_string_from_utf8()
		if PlatzSchreiber.PLATZNAMEN.has(name):
			_plaetze[name] = wert
	elif store == AdapterFormat.STORE_JOURNAL and schluessel.size() == AdapterFormat.JOURNAL_SCHLUESSEL_LAENGE:
		_eintraege[schluessel.hex_encode()] = [schluessel, wert]


func _gelesenes_merken(store: StringName, daten: PackedByteArray) -> void:
	var antwort: AdapterFormat.LesenAntwort = AdapterFormat.antwort_lesen(daten)
	if antwort == null:
		return
	if store == AdapterFormat.STORE_PLAETZE:
		for name: String in antwort.texte:
			_wert_merken(store, name.to_utf8_buffer(), antwort.texte[name])
	elif store == AdapterFormat.STORE_JOURNAL:
		_journal_setzen(antwort.schluessel, antwort.werte)


func _journal_setzen(schluessel: Array[PackedByteArray], werte: Array[PackedByteArray]) -> void:
	_eintraege.clear()
	for i: int in schluessel.size():
		_wert_merken(AdapterFormat.STORE_JOURNAL, schluessel[i], werte[i])


# Der Schlüssel ist Big Endian: Die Hex-Ordnung ist die Ordnung der Datenbank.
func _bis_vergessen(schluessel_bis: PackedByteArray) -> void:
	var grenze: String = schluessel_bis.hex_encode()
	for schluessel: String in _eintraege.keys():
		if schluessel <= grenze:
			_eintraege.erase(schluessel)
