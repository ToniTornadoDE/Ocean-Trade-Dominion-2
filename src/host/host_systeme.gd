## Baut die Fachsysteme des Spielstarts (host/026, ADR-0003 §2, ADR-0005 §1): je eine Produktionsklasse für jede
## Stelle der [constant Kern.SYSTEMORDNUNG], in dieser Reihenfolge. Alle Regeldaten-Objekte stammen aus dem
## [LadeBefund]; fehlt eines (Abschnitt nicht geladen), bleibt die Stelle unbesetzt und [method Kern.starten]
## lehnt den Start ab. Die Besitzerlisten sind Aufbau der Gründung, keine Regeldaten (siehe Konstanten).
class_name HostSysteme
extends RefCounted

## Besitzer mit Konto und Investitionen: 1 ist der Spieler, 2 die KI-Reederei (GDD wirtschaft-und-abrechnung,
## Abschnitt Besitzer; MVP, `besitzer_anz` 2 in schiffe-und-reisen).
const BESITZER: Array[int] = [1, 2]
## KI-Besitzer im MVP (GDD ki-reederei, Regel 1: `besitzer_ki` 1, der Besitzer 2).
const KI_BESITZER: Array[int] = [2]


## Heimathafen je KI-Besitzer für den Startzustand (GDD ki-reederei Regel 2: Besitzer 2 Santos, 5). Die Regeldaten
## `ki_heimathaefen` gibt es noch nicht (kein Abschnitt `ki` in den Regeldaten, kein Lader); bis dahin steht der Wert hier.
## TODO KI-Epic (KI-Reederei Regel 2): aus den Regeldaten lesen; dort gehören auch `ki_heimathafen_ersatz` und die
## Kollisionsprüfung mit `spieler_heimathafen` hin. Der Ersatzhafen gilt nur bei Kollision; sie tritt im MVP nicht auf.
const KI_HEIMATHAEFEN: Dictionary = {2: 5}


## Baut die Systeme in der Reihenfolge der Systemordnung aus [param befund]. Fehlt ein Regeldaten-Objekt
## oder die Welt, lässt die Methode das betroffene System weg. [param unicode] sind die geprüften Unicode-Tabellen
## der Namen; Identität misst damit die Länge beim Laden (identitaet/007, ADR-0011). Ohne Tabellen (`null`) lehnt
## Identität jeden Abschnitt beim Laden ab. [param hausfarben] ist der Leser der Hex-Werte; nur Identität erhält ihn
## (ADR-0004 §4), ohne Leser gilt dort der Rückfall Minze.
static func bauen(befund: LadeBefund, einstellungen: KernEinstellungen, unicode: UnicodeTabellen = null,
		hausfarben: HausfarbenLeser = null) -> Array[Fachsystem]:
	var systeme: Array[Fachsystem] = []
	if befund == null or befund.regeln == null:
		return systeme
	var welt: WeltLeser = befund.regeln.welt
	for schluessel: StringName in Kern.SYSTEMORDNUNG:
		var system: Fachsystem = _bauen(schluessel, befund, einstellungen, welt, unicode, hausfarben)
		if system != null:
			systeme.append(system)
	return systeme


static func _bauen(schluessel: StringName, befund: LadeBefund, einstellungen: KernEinstellungen,
		welt: WeltLeser, unicode: UnicodeTabellen, hausfarben: HausfarbenLeser) -> Fachsystem:
	match schluessel:
		&"identitaet":
			if befund.identitaet_regeldaten != null:
				return Identitaet.new(befund.identitaet_regeldaten, welt, unicode, hausfarben)
		&"liniennetz":
			if befund.liniennetz_regeldaten != null:
				return Liniennetz.new(einstellungen, befund.liniennetz_regeldaten, welt)
		&"schiffe":
			if befund.schiffe_regeldaten != null:
				return SchiffeSystem.new(einstellungen, befund.schiffe_regeldaten, welt)
		&"engpass":
			if befund.engpass_regeldaten != null:
				var engpass: Engpass = Engpass.new(einstellungen, befund.engpass_regeldaten, welt)
				# `kais_max` gehört Investitionen und Netzstile (GDD Regel 13); der Host reicht es weiter (engpass/011).
				if befund.investitionen_regeldaten != null:
					engpass.kais_max_setzen(befund.investitionen_regeldaten.kais_max())
				return engpass
		&"fracht":
			if befund.fracht_regeln != null:
				return Fracht.new(einstellungen, befund.fracht_regeln)
		&"wirtschaft":
			if befund.wirtschaft_regeldaten != null:
				return Wirtschaft.new(einstellungen, befund.wirtschaft_regeldaten, welt, null, BESITZER)
		&"investitionen":
			if befund.investitionen_regeldaten != null:
				return Investitionen.new(BESITZER, befund.investitionen_regeldaten, welt, KI_HEIMATHAEFEN)
		&"ki":
			return KiReederei.new(KI_BESITZER)
		&"ereignisse":
			if befund.ereignis_regeln != null:
				return Ereignisse.new(einstellungen, befund.ereignis_regeln)
	return null
