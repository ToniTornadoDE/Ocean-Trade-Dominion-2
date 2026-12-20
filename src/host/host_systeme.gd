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
				# Heimathäfen und Ersatzhafen der KI kommen aus dem Abschnitt `ki` (ki/003); fehlt er, gibt es keine KI-Startlinie.
				var heimat: Dictionary = {}
				var ersatz: int = 0
				if befund.ki_regeldaten != null:
					heimat = befund.ki_regeldaten.heimathaefen()
					ersatz = befund.ki_regeldaten.heimathafen_ersatz()
				return Investitionen.new(BESITZER, befund.investitionen_regeldaten, welt, heimat, ersatz)
		&"ki":
			var ki: KiReederei = KiReederei.new(KI_BESITZER, befund.ki_regeldaten, welt)
			# `linien_max` gehört dem Liniennetz, `start_takt_stufe` Investitionen; der Host reicht beide für S6 weiter (ki/008).
			if befund.liniennetz_regeldaten != null and befund.investitionen_regeldaten != null:
				ki.linienregeln_setzen(befund.liniennetz_regeldaten.linien_max(),
						befund.investitionen_regeldaten.start_takt_stufe())
			if befund.investitionen_regeldaten != null:
				ki.kaisregel_setzen(befund.investitionen_regeldaten.kais_max())
			return ki
		&"ereignisse":
			if befund.ereignis_regeln != null:
				return Ereignisse.new(einstellungen, befund.ereignis_regeln)
	return null
