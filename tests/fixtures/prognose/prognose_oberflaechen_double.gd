## `Oberflaechen-Double` der Prognose (GDD prognose.md, Doubles und Fixtures): liefert die Kandidaten, die die
## Entscheidungs-Oberfläche an `PrognosePort.lauf_anfordern` geben würde, geprüft und ungefiltert in Anzeigereihenfolge.
## Der Double prüft nichts und ruft die Prognose nie selbst. Er lässt gesperrte Maßnahmen schon weg; ob die Oberfläche
## das tut oder die Prognose sie verwirft, entscheidet der Katalog von Brennpunkte (Story brennpunkte/013), nicht diese
## Fixture.
extends RefCounted


## Kommando mit [param art] und Besitzer (Vorgabe Spieler, 1); [param ziel] liegt in `nutzdaten[ziel]`.
static func kommando(art: StringName, besitzer: int = 1, ziel: int = 0) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = art
	k.besitzer = besitzer
	k.nutzdaten["ziel"] = ziel
	return k


## Brennpunkt-Sheet: die angebotenen Maßnahmen ohne die gesperrten, in Anzeigereihenfolge.
## [param gesperrt] hat je Eintrag von [param angeboten] einen Wahrheitswert.
static func brennpunkt_sheet(angeboten: Array[Kommando], gesperrt: Array[bool]) -> Array[Kommando]:
	assert(angeboten.size() == gesperrt.size(), "Oberflaechen-Double: je angebotener Maßnahme ein Sperr-Wert")
	var geliefert: Array[Kommando] = []
	for i: int in mini(angeboten.size(), gesperrt.size()):
		if not gesperrt[i]:
			geliefert.append(angeboten[i])
	return geliefert


## Grundsätze-Blatt, Linien-Panel: genau die gewählte Änderung.
static func einzelne_aenderung(gewaehlt: Kommando) -> Array[Kommando]:
	return [gewaehlt]


## „Nach dem Schiffskauf“: zuerst der Kauf selbst (ohne Prognose), danach die anschließende Schiffszahl.
## Liefert zwei Anforderungen in der Reihenfolge, in der die Oberfläche sie stellt.
static func nach_schiffskauf(kauf: Kommando, schiffszahl: Kommando) -> Array[Array]:
	var kauf_liste: Array[Kommando] = [kauf]
	var zahl_liste: Array[Kommando] = [schiffszahl]
	return [kauf_liste, zahl_liste]
