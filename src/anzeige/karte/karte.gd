## Darstellungsknoten der Karte (Karte und Netzdarstellung, Story karte/001; ADR-0007 §1 und §2).
##
## Der Host hängt die Karte im Produktionsstart ein und übergibt ihr über [method einrichten] nur lesende Eingaben:
## den [LesesichtPort], die Lage der Plattform, die [NachweisSchliesszeiten], die Quelle von „Bewegung reduzieren“, die
## [KarteSeams], die schmale Schnittstelle [KarteHostPort] und die [KarteWerte]. Die Karte hält nie einen `KommandoPort`, nie
## einen `PrognosePort`, nie den Nachweis und nie das `LesesichtRegister` (Architektur-Scan der Story).
##
## Lesen: Der Host läuft zuerst ([constant Host.HOST_PRIORITAET], die Karte hat die Standardpriorität 0). In jedem
## [method _process] holt die Karte genau einmal [method LesesichtPort.snapshot] und baut daraus ein [KarteBild]; in diesem
## Bild liest sie nur daraus. Die Karte hält nur Darstellungszustand und schreibt nie in den Simulationszustand.
##
## Rufe von EO (17), Zeitraffer (16) und Einstieg (19) sind hier als Methoden angelegt, Meldungen nach außen als Signale
## (TR-karte-008). Die Rümpfe sind leer; die Wirkung kommt in den Stories 010 bis 015, die Parameter legt die Story der
## jeweiligen Wirkung endgültig fest.
class_name Karte
extends Control

## Schlüssel der Lesesicht der Reederei-Identität im Snapshot (ADR-0005 §3).
const SICHT_IDENTITAET: StringName = &"identitaet"

## Arten des Treffers (Karte Regel 15, Vorrang von oben nach unten). `kerbe`: Kerbe des Nachweises; `brennpunkt`: Hafen oder
## Linie mit Brennpunkt; `hafen`; `eigene_linie`; `fremde_linie`; `leer`: nichts getroffen (System 17 schließt Panel oder Fokus).
const TREFFER_KERBE: StringName = &"kerbe"
const TREFFER_BRENNPUNKT: StringName = &"brennpunkt"
const TREFFER_HAFEN: StringName = &"hafen"
const TREFFER_EIGENE_LINIE: StringName = &"eigene_linie"
const TREFFER_FREMDE_LINIE: StringName = &"fremde_linie"
const TREFFER_LEER: StringName = &"leer"

## Ein Tipp wurde einem Ziel zugeordnet (Story 007): [param art] ist eine der Konstanten `TREFFER_*`. [param kennungen] ist bei
## `leer` leer, bei `kerbe` enthält sie alle getroffenen Einträge (Regel 15), sonst genau ein Element. [param bildpunkt] in dp.
@warning_ignore("unused_signal")
signal treffer(art: StringName, kennungen: PackedInt64Array, bildpunkt: Vector2)
## Zustand des Ausschnitts hat sich geändert: Nahsicht an oder aus und Versatz in dp (Story 010).
@warning_ignore("unused_signal")
signal ausschnitt_zustand(nah: bool, versatz: Vector2)
## Rechtecke der Elemente in Bildschirm-dp, auch für Rumpf und Frachtpunkte (Story 016 und folgende).
@warning_ignore("unused_signal")
signal element_rechtecke(rechtecke: Dictionary)
## Ein Tipp fiel in einen laufenden Zeitraffer (Story 014).
@warning_ignore("unused_signal")
signal tipp_im_lauf()
## Die Einsetz-Folge ist zu Ende (Story 015).
@warning_ignore("unused_signal")
signal einsetz_folge_beendet()

var _lesesicht: LesesichtPort = null
var _lage_quelle: Callable = Callable()
var _bewegung_quelle: Callable = Callable()
var _hausfarbe_quelle: Callable = Callable()
# Wert aus [method bewegung_reduziert_setzen]; `null` bis zum ersten Ruf.
var _bewegung_gesetzt: Variant = null
var _schliesszeiten: NachweisSchliesszeiten = null
var _seams: KarteSeams = null
var _host: KarteHostPort = null
var _werte: KarteWerte = null
var _bild: KarteBild = null
# Gemeldet über [method hinweisband_steht]: Ein Hinweisband von System 17 steht (Regel 14, W3).
var _hinweisband: bool = false
# Höhe der Leiste von System 17 ohne Safe Area in dp, gemeldet über [method leiste_h_setzen]; 0 bis zur Meldung.
var _leiste_h: float = 0.0
# Snapshot und Bildgröße des zuletzt angeforderten Zeichnens; neu gezeichnet wird nur bei Änderung (Render-on-Demand: Story 009).
var _gezeichnet_id: int = -1
var _gezeichnet_groesse: Vector2 = Vector2(-1.0, -1.0)
# Ausschnitt und Gesten (Story 007); angelegt in [method einrichten].
var _ausschnitt: KarteAusschnitt = null
var _eingabe: KarteEingabe = null


## Übergibt die Eingaben des Hosts. [param lesesicht] und [param werte] sind Pflicht.
## [param lage_quelle] ist `func() -> PlattformLage` und liefert die jeweils aktuelle Lage (sie wird bei jeder Änderung ersetzt).
## [param bewegung_quelle] ist `func() -> bool` mit dem wirksamen Wert „Bewegung reduzieren“ (EO Regel 24); ungültig heißt
## der Systemwert aus der Lage, bis eine echte Quelle existiert.
## [param hausfarbe_quelle] ist `func(snapshot: Snapshot) -> String` mit `identitaet_lesen().hausfarbe_hex` zu diesem Snapshot.
## Offen: `Snapshot.sicht(schluessel)` fehlt im Kern (eigene Kern-Story); bis dahin liefert der Host keine Quelle, und es gilt der
## Rückfall Minze. Ohne Quelle liest die Karte `snapshot.sicht` selbst, sobald der Snapshot sie bietet.
func einrichten(lesesicht: LesesichtPort, lage_quelle: Callable, schliesszeiten: NachweisSchliesszeiten,
		bewegung_quelle: Callable, seams: KarteSeams, host: KarteHostPort, werte: KarteWerte,
		hausfarbe_quelle: Callable = Callable()) -> void:
	assert(lesesicht != null and werte != null, "Karte braucht LesesichtPort und KarteWerte")
	_lesesicht = lesesicht
	_lage_quelle = lage_quelle
	_schliesszeiten = schliesszeiten
	_bewegung_quelle = bewegung_quelle
	_seams = seams
	_host = host
	_werte = werte
	_hausfarbe_quelle = hausfarbe_quelle
	_ausschnitt = KarteAusschnitt.new()
	_eingabe = KarteEingabe.new(werte, _ausschnitt, kartenflaeche, _nah_massstab)
	_eingabe.tipp.connect(_tipp)
	_eingabe.versatz_geaendert.connect(func(_v: Vector2) -> void: queue_redraw())


func _process(_delta: float) -> void:
	if _lesesicht == null:
		return
	_bild = _bild_lesen()
	if _bild.snapshot_id != _gezeichnet_id or size != _gezeichnet_groesse:
		_gezeichnet_id = _bild.snapshot_id
		_gezeichnet_groesse = size
		queue_redraw()


## Kartenfläche des letzten Bildes in dp (Regel 3; gesperrte Ränder außerhalb, Story 007); leer vor dem ersten Bild.
func kartenflaeche() -> Rect2:
	return _bild.kartenflaeche if _bild != null else Rect2()


# Zeichnet nur aus der Zeichenliste des letzten Bildes (Regel 8); keine Lesesicht, kein Snapshot.
func _draw() -> void:
	if _bild == null or _bild.zeichenliste == null:
		return
	var schrift: Font = get_theme_default_font()
	for e: Zeichenliste.Eintrag in _bild.zeichenliste.eintraege():
		_eintrag_zeichnen(e, schrift)


# Berührungen kommen als `InputEventScreenTouch`/`InputEventScreenDrag` an das `Control` unter dem Finger (ADR-0007 §7);
# die Gesten wertet [KarteEingabe] aus.
func _gui_input(event: InputEvent) -> void:
	if _eingabe != null and _eingabe.verarbeiten(event):
		accept_event()


## Gesten der Karte (Story 007); `null` vor [method einrichten].
func eingabe() -> KarteEingabe:
	return _eingabe


## Ausschnitt der Karte (Übersicht oder Nahsicht, Versatz, laufender Wechsel; Story 007, Wirkung im Bild Story 010);
## `null` vor [method einrichten].
func ausschnitt() -> KarteAusschnitt:
	return _ausschnitt


## Ersetzt die Zeitquelle der Gesten (`func() -> int` in ms, für `tipp_dauer`); Tests laufen ohne Wanduhr.
func zeit_quelle_setzen(quelle: Callable) -> void:
	if _eingabe != null:
		_eingabe.zeit_quelle_setzen(quelle)


# Ein Tipp der Karte an [param _bildpunkt]; ein laufender Wechsel steht schon am Ende. Bewertung und Meldung `treffer`
# baut Story 008, „Tipp im Lauf“ Story 014.
func _tipp(_bildpunkt: Vector2) -> void:
	pass


# Maßstab der Nahsicht `nah_faktor · massstab_ue` des letzten Bildes.
func _nah_massstab() -> float:
	return _werte.nah_faktor * (_bild.massstab if _bild != null else 1.0)


## Das Bild, das der letzte [method _process] gelesen hat; `null` vor dem ersten Bild.
func bild() -> KarteBild:
	return _bild


## Schließzeiten des Nachweises, vom Host übergeben (ADR-0013); die Schließ-Folge der Karte rechnet damit (Story 015).
func schliesszeiten() -> NachweisSchliesszeiten:
	return _schliesszeiten


## Seam für Messungen am Gerät; `null` ohne Übergabe.
func seams() -> KarteSeams:
	return _seams


## Schnittstelle zum Host; `null` ohne Übergabe.
func host_port() -> KarteHostPort:
	return _host


## Ruf von EO oder Host (später aus `GeraeteEinstellungen.bewegung_geaendert`, EO-Story 023): der wirksame Wert „Bewegung
## reduzieren“. Nach dem ersten Ruf gilt immer der zuletzt gesetzte Wert; vorher die injizierte Quelle, sonst der Systemwert der Lage.
func bewegung_reduziert_setzen(an: bool) -> void:
	_bewegung_gesetzt = an


## Ruf von 17: Nahsicht einschalten (Story 010).
func nah() -> void:
	pass


## Ruf von 17: zurück zur Übersicht (Story 010).
func welt() -> void:
	pass


## Ruf von 17: Fokus auf [param elemente] (Story 011). `fokus([])` beendet den Fokus.
func fokus(_elemente: Array) -> void:
	pass


## Ruf von 17: Linienfilter für [param linie] (Story 012). `linienfilter(-1)` beendet den Filter.
func linienfilter(_linie: int) -> void:
	pass


## Ruf von 17: Hafenauswahl für [param hafen] (Story 012). `hafenauswahl(-1)` beendet die Auswahl.
func hafenauswahl(_hafen: int) -> void:
	pass


## Ruf von 17: Hafenwahl für die Hafenfolge [param haefen] (Story 012). [param form] ist `waehlen`, `ein_hafen` oder
## `nur_zeigen`; [param hohl] nennt die Häfen, die hohl gezeichnet werden. `hafenwahl(PackedInt64Array())` beendet die Wahl.
func hafenwahl(_haefen: PackedInt64Array, _form: StringName = &"waehlen", _hohl: PackedInt64Array = PackedInt64Array()) -> void:
	pass


## Meldung von 17: Ein Hinweisband steht ([param steht] `true`) oder nicht; einmal beim Aufbau, danach bei jeder Änderung.
## Solange es steht, gilt `rand_oben_band` statt `rand_oben` für Maßstab und gesperrten Rand oben (Regel 14, W3). Die Karte
## rechnet ab dem nächsten Bild ohne Übergang neu (Formel `massstab_ue`, Example; Story 003). Story 007 liest [method hinweisband].
func hinweisband_steht(steht: bool) -> void:
	if steht == _hinweisband:
		return
	_hinweisband = steht
	queue_redraw()


## `true`, solange nach der letzten Meldung von 17 ein Hinweisband steht.
func hinweisband() -> bool:
	return _hinweisband


## Eingang von 17 (oder Host): Höhe der Leiste `leiste_h` ohne Safe Area in dp (Wert und Besitz bei System 17, Registry).
## Die Karte liest ihn nur als Eingabe der Formel `massstab_ue`; bis zur ersten Meldung gilt 0.
func leiste_h_setzen(dp: float) -> void:
	if is_equal_approx(dp, _leiste_h):
		return
	_leiste_h = maxf(0.0, dp)
	queue_redraw()


## Meldung von 17: Oberkante des Sheets in dp (Story 011).
func sheet_oberkante(_dp: float) -> void:
	pass


## Ruf von 16: Zeitraffer läuft ([param an]) oder nicht (Story 013).
func lauf(_an: bool) -> void:
	pass


## Meldung von 16: gezeigte Zeit des Laufs (Story 013).
func t_lauf(_t_lauf: int) -> void:
	pass


## Meldung von 16: Ende des Laufs (Story 013).
func ende() -> void:
	pass


## Meldung von 16: Oberkante des Rückkehr-Halbblatts in dp (Story 011).
func halbblatt_oberkante(_dp: float) -> void:
	pass


## Ruf von 19: Abdeckung und Führungsring für ein Element, [param auftrag] beschreibt es (Story 016).
func einstieg(_auftrag: Dictionary) -> void:
	pass


# Genau ein Snapshot je Bild; alles Weitere liest nur aus ihm.
func _bild_lesen() -> KarteBild:
	var b: KarteBild = KarteBild.new()
	b.snapshot = _lesesicht.snapshot()
	b.snapshot_id = b.snapshot.snapshot_id
	b.lage = _lage_quelle.call() as PlattformLage if _lage_quelle.is_valid() else null
	b.bewegung_reduziert = _bewegung_reduziert(b.lage)
	b.hausfarbe = _hausfarbe_lesen(b.snapshot)
	b.ebenen_anlegen()
	b.transform = _transform_lesen(b)
	b.zeichenliste = Zeichenliste.bauen(_elemente_lesen(b), b.transform, b.snapshot_id)
	return b


# Transformation Referenz → Bild der Übersicht (Story 003): Kartenfläche aus Bildgröße, Safe Area der Lage, `leiste_h` und den
# gesperrten Rändern (bei stehendem Hinweisband `rand_oben_band`), Maßstab `massstab_ue`, Welt mittig. Ohne Bildgröße
# (Karte nicht im Baum): Maßstab 1, kein Versatz. Nahsicht und Auto-Versatz wenden die Stories 010 und 011 an.
func _transform_lesen(b: KarteBild) -> KarteTransform:
	var safe_o: float = b.lage.safe_o if b.lage != null else 0.0
	var safe_u: float = b.lage.safe_u if b.lage != null else 0.0
	b.kartenflaeche = KarteFormeln.kartenflaeche(size, safe_o, safe_u, _leiste_h, _werte.rand_seite,
			KarteFormeln.rand_o(_werte, _hinweisband))
	if b.kartenflaeche.size.x <= 0.0 or b.kartenflaeche.size.y <= 0.0:
		b.massstab = 1.0
		return KarteTransform.new()
	b.massstab = KarteFormeln.massstab_ue(b.kartenflaeche)
	return KarteTransform.neu(b.massstab, KarteFormeln.uebersicht_versatz(b.kartenflaeche, b.massstab))


# Zeichenelemente des Bildes im Referenzraum, nur aus [param b] gelesen. Bisher nur das Meer über dem ganzen Bild
# (Ebene 1); Küsten, Routen, Häfen und Rümpfe ergänzen die Stories 004 und folgende. Test-Doubles überschreiben die Methode.
func _elemente_lesen(_b: KarteBild) -> Array[Zeichenliste.Element]:
	var meer: Zeichenliste.Element = Zeichenliste.Element.new()
	meer.ebene = Zeichenliste.EBENE_MEER
	meer.form = Zeichenliste.FORM_FLAECHE
	meer.bildraum = true
	meer.punkte = PackedVector2Array([Vector2.ZERO, size])
	meer.farbe = _werte.petrol
	var elemente: Array[Zeichenliste.Element] = [meer]
	return elemente


func _eintrag_zeichnen(e: Zeichenliste.Eintrag, schrift: Font) -> void:
	if e.punkte.is_empty():
		return
	match e.form:
		Zeichenliste.FORM_FLAECHE:
			if e.punkte.size() > 1:
				draw_rect(Rect2(e.punkte[0], e.punkte[1]), e.farbe)
		Zeichenliste.FORM_LINIE:
			if e.punkte.size() > 1:
				draw_polyline(e.punkte, e.farbe, e.strich)
		Zeichenliste.FORM_KREIS:
			draw_circle(e.punkte[0], e.groesse * 0.5, e.farbe)
		Zeichenliste.FORM_RING:
			draw_arc(e.punkte[0], e.groesse * 0.5, 0.0, TAU, 48, e.farbe, e.strich)
		Zeichenliste.FORM_RUMPF:
			var richtung: Vector2 = e.punkte[1].normalized() if e.punkte.size() > 1 else Vector2.RIGHT
			var halb: Vector2 = richtung * e.groesse * 0.5
			draw_line(e.punkte[0] - halb, e.punkte[0] + halb, e.farbe, e.strich)
		Zeichenliste.FORM_TEXT:
			draw_string(schrift, e.punkte[0], e.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, int(roundf(e.groesse)), e.farbe)


# Hausfarbe nur über `identitaet_lesen().hausfarbe_hex` der Lesesicht des Snapshots; ohne Sicht oder mit leerem oder
# ungültigem Wert gilt der Rückfall Minze aus den Darstellungswerten (ADR-0007 Implementation Guidelines).
func _hausfarbe_lesen(snapshot: Snapshot) -> Color:
	if _hausfarbe_quelle.is_valid():
		var hex: String = _hausfarbe_quelle.call(snapshot) as String
		return Color.html(hex) if Color.html_is_valid(hex) else _werte.hausfarbe_rueckfall
	if snapshot.has_method(&"sicht"):
		var sicht: IdentitaetLesesicht = snapshot.call(&"sicht", SICHT_IDENTITAET) as IdentitaetLesesicht
		if sicht != null and Color.html_is_valid(sicht.hausfarbe_hex):
			return Color.html(sicht.hausfarbe_hex)
	return _werte.hausfarbe_rueckfall


# Wirksamer Wert „Bewegung reduzieren“: der gesetzte Wert, sonst die injizierte Quelle, sonst der Systemwert der Lage.
func _bewegung_reduziert(lage: PlattformLage) -> bool:
	if _bewegung_gesetzt != null:
		return _bewegung_gesetzt as bool
	if _bewegung_quelle.is_valid():
		return _bewegung_quelle.call() as bool
	return lage != null and lage.reduzierte_bewegung_system
