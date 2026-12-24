## Platzhalter der Testgerüst-Szene für das Web-Preset "Testbau" (Host-Story 002,
## ADR-0003 §1). Sie ist dort die Hauptszene, nicht `Host`. Sie meldet nur, dass
## das Gerüst gestartet ist. Kern, Spielstand-Adapter und Fakes baut sie erst, wenn
## die Epics Simulationskern und Spielstand sie liefern; dann setzt sie auch
## `KernEinstellungen.testbau = true` und `messbau = false`.
extends Node

## Die Zeile, die beim Start ausgegeben und angezeigt wird.
const MELDUNG: String = "Testgerüst bereit"
## Szene des Rollback-Spikes (Spielstand-Story 001), erreichbar über `?szene=rollback`.
const ROLLBACK_SZENE: String = "res://tests/web/testgeruest_rollback.tscn"
## Startparameter, der die Rollback-Szene wählt.
const PARAMETER_ROLLBACK: String = "szene=rollback"
## Szene des Prüftests Brücke A (Spielstand-Story 023), erreichbar über `?szene=puffer`.
const PUFFER_SZENE: String = "res://tests/web/pruefbruecke_puffer.tscn"
## Startparameter, der die Puffer-Szene wählt.
const PARAMETER_PUFFER: String = "szene=puffer"
## Szene des Prüftests Brücke B (Spielstand-Story 024), erreichbar über `?szene=schluessel`.
const SCHLUESSEL_SZENE: String = "res://tests/web/pruefbruecke_schluessel.tscn"
## Startparameter, der die Schlüssel-Szene wählt.
const PARAMETER_SCHLUESSEL: String = "szene=schluessel"
## Szene des Smoke-Laufs der Brücke `idb_bruecke.js` (Spielstand-Story 025), erreichbar über `?szene=bruecke`.
const BRUECKE_SZENE: String = "res://tests/web/bruecke_smoke.tscn"
## Startparameter, der die Brücken-Szene wählt.
const PARAMETER_BRUECKE: String = "szene=bruecke"
## Szene des Smoke-Laufs des IdbAdapter (Spielstand-Story 027), erreichbar über `?szene=idb_adapter`.
const IDB_ADAPTER_SZENE: String = "res://tests/web/idb_adapter_smoke.tscn"
## Startparameter, der die Szene des IdbAdapter wählt.
const PARAMETER_IDB_ADAPTER: String = "szene=idb_adapter"
## Szene der Web-Verifikation der Datenschicht (Weltdaten-Story 005), erreichbar über `?szene=weltdaten`.
const WELTDATEN_SZENE: String = "res://tests/web/weltdaten_verifikation.tscn"
## Startparameter, der die Weltdaten-Szene wählt.
const PARAMETER_WELTDATEN: String = "szene=weltdaten"
## Szene des Web-Testbaus des Spielstands (Spielstand-Story 029), erreichbar über `?szene=spielstand`.
const SPIELSTAND_SZENE: String = "res://tests/web/spielstand_web_test.tscn"
## Startparameter, der die Spielstand-Szene wählt.
const PARAMETER_SPIELSTAND: String = "szene=spielstand"
## Szene des Web-Testbaus des Spielstands mit Kern (Spielstand-Story 036), erreichbar über `?szene=spielstand_kern`.
const SPIELSTAND_KERN_SZENE: String = "res://tests/web/spielstand_web_kern_test.tscn"
## Startparameter, der die Szene mit Kern wählt.
const PARAMETER_SPIELSTAND_KERN: String = "szene=spielstand_kern"
## Szene des Bands „Probe im Browser“ (Spielstand-Story 037), erreichbar über `?szene=spielstand_band`.
const SPIELSTAND_BAND_SZENE: String = "res://tests/web/spielstand_band_test.tscn"
## Startparameter, der die Band-Szene wählt.
const PARAMETER_SPIELSTAND_BAND: String = "szene=spielstand_band"
## Szene der Meldungen zur Sicherung (Spielstand-Story 038), erreichbar über
## `?szene=spielstand_meldungen_sicherung&meldung=<Kennung>`.
const SPIELSTAND_MELDUNGEN_SICHERUNG_SZENE: String = "res://tests/web/spielstand_meldungen_sicherung_test.tscn"
## Startparameter, der die Szene der Meldungen zur Sicherung wählt.
const PARAMETER_SPIELSTAND_MELDUNGEN_SICHERUNG: String = "szene=spielstand_meldungen_sicherung"
## Szene der Meldungen zu Import und Sperre (Spielstand-Story 039), erreichbar über
## `?szene=spielstand_meldungen_import&meldung=<Kennung>`.
const SPIELSTAND_MELDUNGEN_IMPORT_SZENE: String = "res://tests/web/spielstand_meldungen_import_test.tscn"
## Startparameter, der die Szene der Meldungen zu Import und Sperre wählt.
const PARAMETER_SPIELSTAND_MELDUNGEN_IMPORT: String = "szene=spielstand_meldungen_import"
## Szene der Speicherbedarf-Messung (Spielstand-Story 042), erreichbar über `?szene=spielstand_speicher`.
const SPIELSTAND_SPEICHER_SZENE: String = "res://tests/web/spielstand_web_speicher_test.tscn"
## Startparameter, der die Speicher-Messung wählt.
const PARAMETER_SPIELSTAND_SPEICHER: String = "szene=spielstand_speicher"
## Szene des Golden-Runs (Simulationskern-Story 043), erreichbar über `?szene=golden`.
const GOLDEN_SZENE: String = "res://tests/web/golden_run_szene.tscn"
## Startparameter, der die Golden-Run-Szene wählt.
const PARAMETER_GOLDEN: String = "szene=golden"
## Szene der Messung fracht/029, erreichbar über `?szene=fracht30`.
const FRACHT30_SZENE: String = "res://tests/web/fracht30_szene.tscn"
## Startparameter, der die Fracht-Szene wählt.
const PARAMETER_FRACHT30: String = "szene=fracht30"
## Szene der `_process`-Takt-Messung (Host-Story 020), erreichbar über `?szene=takt`.
const TAKT_SZENE: String = "res://tests/web/process_takt_szene.tscn"
## Startparameter, der die Takt-Szene wählt.
const PARAMETER_TAKT: String = "szene=takt"
## Szene des Gerätebudgets für 7000 Ereignisse (Schiffe-Story 033), erreichbar über `?szene=budget`.
const BUDGET_SZENE: String = "res://tests/web/geraetebudget_szene.tscn"
## Startparameter, der die Budget-Szene wählt.
const PARAMETER_BUDGET: String = "szene=budget"
## Szene des Determinismus von Brennpunkte (Brennpunkte-Story 018), erreichbar über `?szene=brennpunkte`.
const BRENNPUNKTE_SZENE: String = "res://tests/web/brennpunkte_szene.tscn"
## Startparameter, der die Brennpunkte-Szene wählt.
const PARAMETER_BRENNPUNKTE: String = "szene=brennpunkte"

## Szene der Installationsanleitung (Einstieg-Story 008), erreichbar über `?szene=einstieg_anleitung&ua=ios|allgemein`.
const EINSTIEG_ANLEITUNG_SZENE: String = "res://tests/web/einstieg_anleitung_test.tscn"
## Startparameter, der die Szene der Installationsanleitung wählt.
const PARAMETER_EINSTIEG_ANLEITUNG: String = "szene=einstieg_anleitung"

## Szene des Gründungsblatts (Identität-Story 009), erreichbar über `?szene=gruendungsblatt[&fall=abbrechen][&bewegung=reduziert]`.
const GRUENDUNGSBLATT_SZENE: String = "res://tests/web/gruendungsblatt_test.tscn"
## Startparameter, der die Szene des Gründungsblatts wählt.
const PARAMETER_GRUENDUNGSBLATT: String = "szene=gruendungsblatt"
## Szene der Tippflächen (Web-Plattform-Story 010), erreichbar über `?szene=tippflaechen`.
const TIPPFLAECHEN_SZENE: String = "res://tests/web/tippflaechen_szene.tscn"
## Startparameter, der die Szene der Tippflächen wählt.
const PARAMETER_TIPPFLAECHEN: String = "szene=tippflaechen"

## Produktweg des Hosts im Testbau-Export (Einstieg-Story 008), erreichbar über `?szene=einstieg_produkt`: startet den echten
## Host mit `produktions_eingaben`, ohne weiteren Parameter. Browser und User-Agent bestimmen Tab, App und iOS.
const EINSTIEG_PRODUKT_SZENE: String = "res://src/host/host.tscn"
## Startparameter, der den Produktweg des Hosts wählt.
const PARAMETER_EINSTIEG_PRODUKT: String = "szene=einstieg_produkt"

## Die Suche (`location.search`) beim Start der Seite; Testszenen lesen Parameter daraus, ohne selbst die Brücke zu rufen.
## Belegszene der Zeichenliste der Karte (Karte-Story 002), erreichbar über `?szene=karte_zeichenliste` (Zusatz `&nah=1`).
const KARTE_ZEICHENLISTE_SZENE: String = "res://tests/web/karte_zeichenliste_szene.tscn"
## Belegszenen der Entscheidungs-Oberfläche (EO-Story 023, Web-Belege), erreichbar über `?szene=eo_ergebniskarten&satz=…`,
## `?szene=eo_hafen_panel&satz=…` und `?szene=eo_grundsaetze&bild=<n>`.
const EO_ERGEBNISKARTEN_SZENE: String = "res://tests/web/ergebniskarten_szene.tscn"
## Startparameter der Ergebniskarten-Szene.
const PARAMETER_EO_ERGEBNISKARTEN: String = "szene=eo_ergebniskarten"
## Szene des Hafen-Panels (EO-Story 016).
const EO_HAFEN_PANEL_SZENE: String = "res://tests/web/hafen_panel_szene.tscn"
## Startparameter der Hafen-Panel-Szene.
const PARAMETER_EO_HAFEN_PANEL: String = "szene=eo_hafen_panel"
## Szene des Grundsätze-Blatts (EO-Story 015).
const EO_GRUNDSAETZE_SZENE: String = "res://tests/web/grundsaetze_blatt_szene.tscn"
## Startparameter der Grundsätze-Szene.
const PARAMETER_EO_GRUNDSAETZE: String = "szene=eo_grundsaetze"
## Belegszenen des Zeitraffers (Zeitraffer-Stories 011, 014, 016, 017), erreichbar über `?szene=zr_lauf`, `zr_rueckkehr`,
## `zr_logbuch` und `zr_beleg_017`, jeweils mit `&satz=<satz>` wie das Nutzer-Argument `--satz=` der Szene.
const ZR_SZENEN: Dictionary = {
	"szene=zr_lauf": "res://tests/web/zeitraffer_lauf_szene.tscn",
	"szene=zr_rueckkehr": "res://tests/web/zeitraffer_rueckkehr_szene.tscn",
	"szene=zr_logbuch": "res://tests/web/zeitraffer_logbuch_szene.tscn",
	"szene=zr_beleg_017": "res://tests/web/zeitraffer_beleg_017_szene.tscn",
}
## Belegszene der echten Oberfläche (EO-Story 023: AC-35, AC-36, AC-39, AC-44), erreichbar über
## `?szene=eo_oberflaeche&fall=ruhe|brennpunkt|klein`.
const EO_OBERFLAECHE_SZENE: String = "res://tests/web/eo_oberflaeche_szene.tscn"
## Startparameter der Oberflächen-Belegszene.
const PARAMETER_EO_OBERFLAECHE: String = "szene=eo_oberflaeche"
## Belegszene der Blätter in Sonderlagen (EO-Stories 013 bis 020), erreichbar über `?szene=eo_blaetter&fall=…`.
const EO_BLAETTER_SZENE: String = "res://tests/web/eo_blaetter_szene.tscn"
## Startparameter der Blätter-Szene.
const PARAMETER_EO_BLAETTER: String = "szene=eo_blaetter"

## Belegszene von Zielkarte und Zielzeile (einstieg/026), erreichbar über `?szene=ziele&fall=…`.
const ZIELE_SZENE: String = "res://tests/web/ziele_szene.tscn"
## Startparameter der Ziele-Szene.
const PARAMETER_ZIELE: String = "szene=ziele"

## Startparameter der Belegszene der Zeichenliste.
const PARAMETER_KARTE_ZEICHENLISTE: String = "szene=karte_zeichenliste"

static var startsuche: String = ""

@onready var _anzeige: Label = %Anzeige


func _ready() -> void:
	_anzeige.text = MELDUNG
	print(MELDUNG)
	startsuche = _startparameter()
	var ziel: String = waehle_szene(_startparameter())
	if ziel != "":
		get_tree().change_scene_to_file.call_deferred(ziel)


## Liefert die Szene, zu der der Startparameter (`location.search`, etwa
## `?szene=rollback`) umleitet, oder "" für "beim Platzhalter bleiben".
static func waehle_szene(suche: String) -> String:
	for teil: String in suche.trim_prefix("?").split("&", false):
		if teil == PARAMETER_ROLLBACK:
			return ROLLBACK_SZENE
		if teil == PARAMETER_PUFFER:
			return PUFFER_SZENE
		if teil == PARAMETER_SCHLUESSEL:
			return SCHLUESSEL_SZENE
		if teil == PARAMETER_BRUECKE:
			return BRUECKE_SZENE
		if teil == PARAMETER_IDB_ADAPTER:
			return IDB_ADAPTER_SZENE
		if teil == PARAMETER_WELTDATEN:
			return WELTDATEN_SZENE
		if teil == PARAMETER_SPIELSTAND:
			return SPIELSTAND_SZENE
		if teil == PARAMETER_SPIELSTAND_KERN:
			return SPIELSTAND_KERN_SZENE
		if teil == PARAMETER_SPIELSTAND_BAND:
			return SPIELSTAND_BAND_SZENE
		if teil == PARAMETER_SPIELSTAND_MELDUNGEN_SICHERUNG:
			return SPIELSTAND_MELDUNGEN_SICHERUNG_SZENE
		if teil == PARAMETER_SPIELSTAND_MELDUNGEN_IMPORT:
			return SPIELSTAND_MELDUNGEN_IMPORT_SZENE
		if teil == PARAMETER_SPIELSTAND_SPEICHER:
			return SPIELSTAND_SPEICHER_SZENE
		if teil == PARAMETER_GOLDEN:
			return GOLDEN_SZENE
		if teil == PARAMETER_FRACHT30:
			return FRACHT30_SZENE
		if teil == PARAMETER_TAKT:
			return TAKT_SZENE
		if teil == PARAMETER_BUDGET:
			return BUDGET_SZENE
		if teil == PARAMETER_BRENNPUNKTE:
			return BRENNPUNKTE_SZENE
		if teil == PARAMETER_EINSTIEG_ANLEITUNG:
			return EINSTIEG_ANLEITUNG_SZENE
		if teil == PARAMETER_GRUENDUNGSBLATT:
			return GRUENDUNGSBLATT_SZENE
		if teil == PARAMETER_TIPPFLAECHEN:
			return TIPPFLAECHEN_SZENE
		if teil == PARAMETER_EINSTIEG_PRODUKT:
			return EINSTIEG_PRODUKT_SZENE
		if teil == PARAMETER_KARTE_ZEICHENLISTE:
			return KARTE_ZEICHENLISTE_SZENE
		if teil == PARAMETER_EO_ERGEBNISKARTEN:
			return EO_ERGEBNISKARTEN_SZENE
		if teil == PARAMETER_EO_HAFEN_PANEL:
			return EO_HAFEN_PANEL_SZENE
		if teil == PARAMETER_EO_GRUNDSAETZE:
			return EO_GRUNDSAETZE_SZENE
		if teil == PARAMETER_EO_OBERFLAECHE:
			return EO_OBERFLAECHE_SZENE
		if teil == PARAMETER_EO_BLAETTER:
			return EO_BLAETTER_SZENE
		if teil == PARAMETER_ZIELE:
			return ZIELE_SZENE
		if ZR_SZENEN.has(teil):
			return ZR_SZENEN[teil]
	return ""


## Wert des Parameters [param name] in [param suche] (etwa `?szene=a&ua=ios`); "" wenn er fehlt. Der Name muss exakt passen.
static func parameter(suche: String, name: String) -> String:
	for teil: String in suche.trim_prefix("?").split("&", false):
		var paar: PackedStringArray = teil.split("=", true, 1)
		if paar[0] == name:
			return paar[1] if paar.size() > 1 else ""
	return ""


## Der Startparameter der Seite; außerhalb des Web-Builds leer.
func _startparameter() -> String:
	if not OS.has_feature("web"):
		return ""
	return str(JavaScriptBridge.eval("location.search", true))
