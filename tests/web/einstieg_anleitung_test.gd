## Beleg der Installationsanleitung im Tab (Einstieg-Story 008, GDD AC-3, UX-Spec `einstieg.md` Wireframe 2). Erreichbar im
## Preset `Testbau` über `?szene=einstieg_anleitung&ua=ios` (iOS-Text) oder `&ua=allgemein` (allgemeiner Text).
##
## Die Szene ruft keine Brücke: Die Suche (`location.search`) liest `testgeruest_web.gd` beim Start und legt sie in
## `startsuche` ab. Der Parameter `ua` (genau `ios`, sonst allgemein) ersetzt die Erkennung von iOS; die echte Erkennung
## steht in [HostIos], ihren Produktweg zeigt `?szene=einstieg_produkt`. Die Szene baut [Einstieg] und
## [Anleitung] ohne Host (leerer Speicher im Tab: Ergebnis `L2`, im Tab `L3`) und zeigt nach dem Tipp einen Platzhalter
## für das Gründungsblatt (Reederei-Identität fehlt).
##
## Konsolenzeilen: `EINSTIEG_ANLEITUNG: ANLEITUNG text=ios|allgemein knoepfe=1`, nach dem Tipp
## `EINSTIEG_ANLEITUNG: GRUENDUNGSBLATT offen`, am Ende `EINSTIEG_ANLEITUNG: ENDE BESTANDEN` oder `ENDE FEHLER <Grund>`.
## Der Tipp kommt vom Prüfer (Playwright); bleibt er aus, endet die Szene nach [constant WARTE_SEKUNDEN] mit `ENDE FEHLER`.
extends Control

const WebGeruest: GDScript = preload("res://tests/web/testgeruest_web.gd")

## Wartezeit auf den Tipp in Sekunden.
const WARTE_SEKUNDEN: float = 300.0
## Präfix der Konsolenzeilen.
const PRAEFIX: String = "EINSTIEG_ANLEITUNG: "

var _einstieg: Einstieg = null
var _anleitung: Anleitung = null
var _ios: bool = false
var _fertig: bool = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ios = WebGeruest.parameter(WebGeruest.startsuche, "ua") == "ios"
	var texte: EinstiegTexte = EinstiegTexte.laden()
	var werte: AnleitungWerte = AnleitungWerte.laden()
	if texte == null or werte == null:
		_ende("Textdatei oder Werte ungültig")
		return
	_einstieg = Einstieg.new(texte)
	_einstieg.ist_ios_quelle = func() -> bool: return _ios
	_einstieg.auf_ladeergebnis(&"L2")
	if _einstieg.bildschirm() != Verteilung.Bildschirm.ANLEITUNG:
		_ende("Einstieg zeigt nicht die Anleitung")
		return
	_anleitung = load("res://src/anzeige/einstieg/anleitung.tscn").instantiate() as Anleitung
	_anleitung.einrichten(texte, werte, _einstieg.ist_ios())
	_anleitung.probieren_getippt.connect(_auf_tipp)
	add_child(_anleitung)
	print(PRAEFIX + "ANLEITUNG text=%s knoepfe=%d" % [_anleitung.variante(), _anleitung.knoepfe().size()])
	get_tree().create_timer(WARTE_SEKUNDEN).timeout.connect(_auf_zeit)


## Der aufgebaute Einstieg (Tests); `null` vor `_ready`.
func einstieg() -> Einstieg:
	return _einstieg


## Die Anleitung (Tests); `null` vor `_ready` und nach dem Tipp bleibt sie bis zum Löschen am Platz.
func anleitung() -> Anleitung:
	return _anleitung


## `true`, sobald die Szene mit `ENDE` gemeldet hat.
func ist_fertig() -> bool:
	return _fertig


func _auf_zeit() -> void:
	_ende("Kein Tipp")


func _auf_tipp() -> void:
	if _fertig:
		return
	if not _einstieg.anleitung_verlassen() or _einstieg.bildschirm() != Verteilung.Bildschirm.GRUENDUNGSBLATT:
		_ende("Gründungsblatt nicht offen")
		return
	_anleitung.queue_free()
	var blatt: Label = Label.new()
	blatt.text = "Gründungsblatt (Platzhalter)"
	blatt.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	blatt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	blatt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(blatt)
	print(PRAEFIX + "GRUENDUNGSBLATT offen")
	_ende("")


func _ende(grund: String) -> void:
	if _fertig:
		return
	_fertig = true
	print(PRAEFIX + ("ENDE BESTANDEN" if grund == "" else "ENDE FEHLER " + grund))
