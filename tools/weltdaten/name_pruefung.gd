## Prüfung der Namensschlüssel im Bauwerkzeug (Weltdaten Story 020, GDD Regel 7,
## ADR-0004). Läuft nie auf dem Gerät.
##
## Namen stehen nur als `name_key` nach dem Muster `[a-z][a-z0-9_.]*`. Der
## Schlüssel zählt zu den Regeldaten, der Text nicht. Das Format der Texttabelle
## ist offen (Lokalisierungs-ADR); die Prüfung erhält nur den Satz der
## vorhandenen Schlüssel.
class_name NamePruefung
extends RefCounted


## Prüft jeden Eintrag. `eintraege` ist ein Array aus Dictionaries mit `id` und
## `name_key`. `schluessel_menge` ist der Satz der vorhandenen Schlüssel als
## `Array[String]`; `null` heißt: nur das Muster prüfen (Texttabelle noch nicht
## angebunden). Eine leere Menge ist streng: Jeder Schlüssel fehlt dann.
## Liefert alle Fehlermeldungen, jede mit Eintrag und Schlüssel. Leer = bestanden;
## bei einem Fehler muss der Aufrufer den Build abbrechen.
static func name_key_pruefen(eintraege: Array, schluessel_menge: Variant = null) -> Array[String]:
	var fehler: Array[String] = []
	var menge: Dictionary = {}
	var mit_menge: bool = schluessel_menge != null
	if mit_menge:
		for s: Variant in (schluessel_menge as Array):
			menge[s] = true
	for eintrag: Variant in eintraege:
		var d: Dictionary = eintrag as Dictionary if eintrag is Dictionary else {}
		var kennung: String = str(d.get("id", "<ohne id>"))
		var wert: Variant = d.get("name_key")
		if typeof(wert) != TYPE_STRING:
			fehler.append("Eintrag %s: name_key fehlt oder ist kein Text" % kennung)
			continue
		var schluessel: String = wert as String
		if not schluessel_gueltig(schluessel):
			fehler.append("Eintrag %s: name_key \"%s\" folgt nicht dem Muster [a-z][a-z0-9_.]*" % [kennung, schluessel])
		elif mit_menge and not menge.has(schluessel):
			fehler.append("Eintrag %s: name_key \"%s\" fehlt in der Texttabelle" % [kennung, schluessel])
	return fehler


## Wahr, wenn `schluessel` dem Muster `[a-z][a-z0-9_.]*` folgt (Zeichenprüfung).
static func schluessel_gueltig(schluessel: String) -> bool:
	if schluessel.is_empty():
		return false
	for i: int in schluessel.length():
		var c: int = schluessel.unicode_at(i)
		var klein: bool = c >= 97 and c <= 122
		var rest: bool = (c >= 48 and c <= 57) or c == 95 or c == 46
		if i == 0 and not klein:
			return false
		if not klein and not rest:
			return false
	return true


## Zieht den Schlüsselsatz aus einer Tabelle Schlüssel -> Text, sortiert. Die
## Texte fließen nicht ein, daher ändert ein anderer Text nichts.
static func schluessel_aus_tabelle(tabelle: Dictionary) -> Array[String]:
	var ergebnis: Array[String] = []
	for k: Variant in tabelle.keys():
		ergebnis.append(str(k))
	ergebnis.sort()
	return ergebnis
