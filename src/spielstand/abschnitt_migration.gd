## Ladepipeline Schritt 5 (ADR-0002 §8, §9; Spielstand Regel 12): prüft und migriert die
## Abschnitte eines gewählten Platzes auf einer Kopie.
##
## Der Platz selbst bleibt unberührt. Das Ergebnis trägt die migrierten Werte nur bei [constant
## Status.OK]; bei jedem Scheitern bleibt [member Ergebnis.abschnitte] leer, damit nichts
## teilweise geladen wird (Kern AC-46). Die Eigenabschnitte `einstieg`, `logbuch` und `messung`
## sowie der Eintrag `prognose` in `verwaltung` laufen über [EigenabschnittQuelle]; Fachsysteme
## laufen über [AbschnittMigration.Fachabschnitt] (der Weg zum Kern folgt in Story 030).
class_name AbschnittMigration
extends RefCounted

## Wie Schritt 5 endete.
enum Status {
	## Alle Abschnitte sind geprüft und migriert.
	OK,
	## Ein Abschnitt ist neuer als der Build oder ein Schlüssel ist unbekannt.
	BITTE_AKTUALISIEREN,
	## Eine Migration scheiterte oder ein Abschnitt fehlt ohne vorgesehenen Startzustand.
	MIGRATION_GESCHEITERT,
	## Der Rumpf des Platzes lässt sich nicht in Abschnitte zerlegen.
	PLATZ_UNLESBAR,
}

## Schlüssel des Abschnitts mit dem Protokoll des Kerns; er wird unverändert durchgereicht.
const SCHLUESSEL_LOG: StringName = &"log"
## Schlüssel des Abschnitts des Kerns (E, Besitz, Warteschlange); [KernAbschnitt] prüft ihn.
const SCHLUESSEL_KERN: StringName = KernAbschnitt.SCHLUESSEL
## Schlüssel des Verwaltungsabschnitts, der den Eintrag `prognose` trägt.
const SCHLUESSEL_VERWALTUNG: StringName = &"verwaltung"
## Schlüssel des Eintrags und der Quelle der Prognose-Ablage.
const SCHLUESSEL_PROGNOSE: StringName = &"prognose"
## Typmarke Text im Wertbaum (Schlüssel eines Abschnitts).
const _TYP_TEXT: int = 1


## Port zu einem Fachsystem für Schritt 5. Die Migration `n → n+1` arbeitet auf einer Kopie
## und ändert keinen Zustand des Systems; null heißt Scheitern.
class Fachabschnitt:
	extends RefCounted

	## Schlüssel des Abschnitts, zum Beispiel `&"alpha"`.
	func schluessel() -> StringName:
		return &""

	## Aktuelle Version des Abschnitts im Build.
	func version() -> int:
		return 1

	## Ein Migrationsschritt [param von_version] auf von_version+1; null bei Scheitern.
	func migrieren(_von_version: int, _wert: Variant) -> Variant:
		return null

	## true, wenn die Migration für die gespeicherte [param schema_version] ausdrücklich
	## vorsieht, den fehlenden Abschnitt mit dem Startzustand anzulegen.
	func startzustand_vorgesehen(_schema_version: int) -> bool:
		return false

	## Startzustand in der aktuellen Version; nur gefragt, wenn er vorgesehen ist.
	func startzustand() -> Variant:
		return null

	## Wie [method startzustand], sieht aber die schon migrierten Abschnitte der anderen Systeme
	## ([param abschnitte]: Schlüssel auf Wertbaum). Standard: [method startzustand]. `null` heißt: kein Startzustand möglich, die Migration scheitert. Ändert nichts.
	func startzustand_mit(_abschnitte: Dictionary) -> Variant:
		return startzustand()


## Ergebnis von Schritt 5.
class Ergebnis:
	extends RefCounted
	## Wie Schritt 5 endete.
	var status: AbschnittMigration.Status = AbschnittMigration.Status.OK
	## Schlüssel des Abschnitts, an dem das Laden scheiterte; sonst "".
	var schluessel: String = ""
	## Migrierte Werte je Abschnittsschlüssel (StringName); nur bei [constant Status.OK] gefüllt.
	var abschnitte: Dictionary = {}


class _Abschnitt:
	extends RefCounted
	var version: int = 0
	var wert: Variant = null


class _Lauf:
	extends RefCounted
	var status: AbschnittMigration.Status = AbschnittMigration.Status.OK
	var wert: Variant = null


## Prüft und migriert die Abschnitte von [param platz] auf einer Kopie.
## [param fachabschnitte] sind die Stub- oder Fachsysteme, [param quellen] bildet
## `einstieg`, `logbuch`, `messung` und `prognose` (StringName) auf ihre [EigenabschnittQuelle] ab.
static func ausfuehren(platz: LadePipeline.GelesenerPlatz,
		fachabschnitte: Array[Fachabschnitt], quellen: Dictionary) -> Ergebnis:
	var ergebnis: Ergebnis = Ergebnis.new()
	var roh: Dictionary = _zerlegen(platz.bytes)
	if roh.is_empty() and not _anzahl_null(platz.bytes):
		ergebnis.status = Status.PLATZ_UNLESBAR
		return ergebnis
	var systeme: Dictionary = {}
	for system: Fachabschnitt in fachabschnitte:
		systeme[system.schluessel()] = system
	var neu: Dictionary = {}

	for schluessel: StringName in roh.keys():
		var abschnitt: _Abschnitt = roh[schluessel]
		var lauf: _Lauf
		if systeme.has(schluessel):
			var system: Fachabschnitt = systeme[schluessel]
			lauf = _hochmigrieren(abschnitt, system.version(), system.migrieren)
		elif schluessel == SCHLUESSEL_KERN:
			lauf = _kern(abschnitt)
		elif schluessel == SCHLUESSEL_LOG:
			lauf = _log(abschnitt)
		elif schluessel == Kern.FENSTER_SCHLUESSEL:
			lauf = _fenster(abschnitt)
		elif schluessel == SCHLUESSEL_VERWALTUNG:
			lauf = _verwaltung(abschnitt, quellen)
		elif quellen.has(schluessel) and schluessel != SCHLUESSEL_PROGNOSE:
			var quelle: EigenabschnittQuelle = quellen[schluessel]
			lauf = _hochmigrieren(abschnitt, quelle.version(), quelle.migrieren)
		else:
			lauf = _Lauf.new()
			lauf.status = Status.BITTE_AKTUALISIEREN
		if lauf.status != Status.OK:
			return _scheitern(ergebnis, lauf.status, schluessel)
		neu[schluessel] = lauf.wert

	# Zustandsabschnitte ohne `kern` sind kein älterer Platz, sondern ein beschädigter: L5 statt Frischstart.
	if not neu.has(SCHLUESSEL_KERN):
		for system: Fachabschnitt in fachabschnitte:
			if neu.has(system.schluessel()):
				return _scheitern(ergebnis, Status.MIGRATION_GESCHEITERT, SCHLUESSEL_KERN)
	for system: Fachabschnitt in fachabschnitte:
		if neu.has(system.schluessel()):
			continue
		if not system.startzustand_vorgesehen(platz.schema_version):
			return _scheitern(ergebnis, Status.MIGRATION_GESCHEITERT, system.schluessel())
		var start: Variant = system.startzustand_mit(neu.duplicate())
		if start == null:
			return _scheitern(ergebnis, Status.MIGRATION_GESCHEITERT, system.schluessel())
		neu[system.schluessel()] = start
	for schluessel: StringName in quellen.keys():
		if schluessel == SCHLUESSEL_PROGNOSE or neu.has(schluessel):
			continue
		neu[schluessel] = (quellen[schluessel] as EigenabschnittQuelle).leer()
	if quellen.has(SCHLUESSEL_PROGNOSE) and not neu.has(SCHLUESSEL_VERWALTUNG):
		var lauf: _Lauf = _verwaltung(null, quellen)
		neu[SCHLUESSEL_VERWALTUNG] = lauf.wert

	ergebnis.abschnitte = neu
	return ergebnis


## Das Log-Ende eines Platzes aus seinen Bytes, ohne Fachsysteme und ohne Regeldaten (Export, GDD Regel 15): aus dem
## Abschnitt `kern`, bei einem älteren Platz ohne die Angabe aus dem Abschnitt `log` ([LogAbschnittLeser]), sonst 0.
## Auch 0 für einen ungültigen Platz.
static func log_ende(platz_bytes: PackedByteArray) -> int:
	var platz: LadePipeline.GelesenerPlatz = LadePipeline.platz_pruefen(&"A", platz_bytes)
	if platz == null:
		return 0
	var roh: Dictionary = _zerlegen(platz.bytes)
	if roh.has(SCHLUESSEL_KERN):
		var lauf: _Lauf = _kern(roh[SCHLUESSEL_KERN])
		if lauf.status == Status.OK:
			var kern: KernAbschnitt = KernAbschnitt.lesen(lauf.wert as Array)
			if kern.log_ende >= 0:
				return kern.log_ende
	if not roh.has(SCHLUESSEL_LOG):
		return 0
	var stand: LadeStand = LadeStand.new()
	LogAbschnittLeser.uebernehmen((roh[SCHLUESSEL_LOG] as _Abschnitt).wert, stand)
	return stand.log_ende


static func _scheitern(ergebnis: Ergebnis, status: Status, schluessel: StringName) -> Ergebnis:
	ergebnis.status = status
	ergebnis.schluessel = String(schluessel)
	ergebnis.abschnitte = {}
	return ergebnis


## Migriert eine Kopie des Wertes Version für Version bis [param soll].
static func _hochmigrieren(abschnitt: _Abschnitt, soll: int, schritt: Callable) -> _Lauf:
	var lauf: _Lauf = _Lauf.new()
	if abschnitt.version > soll:
		lauf.status = Status.BITTE_AKTUALISIEREN
		return lauf
	if abschnitt.version < 1:
		lauf.status = Status.MIGRATION_GESCHEITERT
		return lauf
	var wert: Variant = _kopie(abschnitt.wert)
	for von: int in range(abschnitt.version, soll):
		wert = schritt.call(von, _kopie(wert))
		if wert == null:
			lauf.status = Status.MIGRATION_GESCHEITERT
			return lauf
	lauf.wert = wert
	return lauf


## `log`: Version 1 und 2 werden gelesen (Migration 1 → 2 ist leer: Version 1 hat nur keine Schlüssel `quelle` und
## `verworfen`); eine neuere Version heißt Aktualisieren, eine Version unter 1 scheitert (Story 055 AC-B9).
static func _log(abschnitt: _Abschnitt) -> _Lauf:
	var lauf: _Lauf = _Lauf.new()
	if abschnitt.version > Kern.LOG_VERSION:
		lauf.status = Status.BITTE_AKTUALISIEREN
	elif abschnitt.version < 1:
		lauf.status = Status.MIGRATION_GESCHEITERT
	else:
		lauf.wert = _kopie(abschnitt.wert)
	return lauf


## `fenster`: Version 3 (Story simulationskern/071) ergänzt `kontrolle` (Verwaltung der Kontrollaufträge, ADR-0015); die
## Migration 2 -> 3 setzt es leer. Version 2 (Story simulationskern/067) trägt `{kern: [t_z, max_s, letzter_eingriff_s, t_ende],
## nachweis: <Fensterdaten>}`. Die Migration 1 -> 2 packt den Wertbaum der Version 1 nur ein (`kern` leer, keine
## Ableitung aus Log oder `klein`). Eine neuere Version heißt Aktualisieren; ein Abschnitt unter Version 1 oder
## ohne Dictionary scheitert, ebenso eine Version 2 ohne Liste `kern`.
static func _fenster(abschnitt: _Abschnitt) -> _Lauf:
	var lauf: _Lauf = _Lauf.new()
	if abschnitt.version > Kern.FENSTER_VERSION:
		lauf.status = Status.BITTE_AKTUALISIEREN
	elif abschnitt.version < 1 or not abschnitt.wert is Dictionary:
		lauf.status = Status.MIGRATION_GESCHEITERT
	elif abschnitt.version == 1:
		lauf.wert = {"kern": [], "nachweis": _kopie(abschnitt.wert), "kontrolle": {}}
	elif not (abschnitt.wert as Dictionary).get("kern") is Array:
		lauf.status = Status.MIGRATION_GESCHEITERT
	elif abschnitt.version >= 3 and not (abschnitt.wert as Dictionary).get("kontrolle") is Dictionary:
		lauf.status = Status.MIGRATION_GESCHEITERT
	else:
		lauf.wert = _kopie(abschnitt.wert)
		# Migration 2 -> 3: Ein älterer Platz trägt keine Verwaltung; `kontrolle` bleibt leer.
		if abschnitt.version < 3:
			(lauf.wert as Dictionary)["kontrolle"] = {}
	return lauf


## `kern`: neuere Version heißt Aktualisieren; ein beschädigter Abschnitt scheitert (kein stilles Leeren).
## Fehlt der Abschnitt im Platz, bleibt er auch im Ergebnis weg (älterer Platz, der Kern beginnt frisch).
static func _kern(abschnitt: _Abschnitt) -> _Lauf:
	var lauf: _Lauf = _Lauf.new()
	if abschnitt.version > KernAbschnitt.VERSION:
		lauf.status = Status.BITTE_AKTUALISIEREN
		return lauf
	if abschnitt.version < 1 or not abschnitt.wert is Array \
			or KernAbschnitt.lesen(abschnitt.wert as Array) == null:
		lauf.status = Status.MIGRATION_GESCHEITERT
		return lauf
	lauf.wert = _kopie(abschnitt.wert)
	return lauf


## `verwaltung` ist eine Tabelle; der Eintrag `prognose` darin ist {"version", "inhalt"}.
## Fehlt er (oder die Tabelle), wird er mit [method EigenabschnittQuelle.leer] angelegt.
static func _verwaltung(abschnitt: _Abschnitt, quellen: Dictionary) -> _Lauf:
	var lauf: _Lauf = _Lauf.new()
	var tabelle: Dictionary = {}
	if abschnitt != null:
		if not abschnitt.wert is Dictionary:
			lauf.status = Status.MIGRATION_GESCHEITERT
			return lauf
		tabelle = (abschnitt.wert as Dictionary).duplicate(true)
	if quellen.has(SCHLUESSEL_PROGNOSE):
		var quelle: EigenabschnittQuelle = quellen[SCHLUESSEL_PROGNOSE]
		if not tabelle.has("prognose"):
			tabelle["prognose"] = quelle.leer()
		else:
			var eintrag: Variant = tabelle["prognose"]
			if not eintrag is Dictionary or not (eintrag as Dictionary).get("version") is int \
					or not (eintrag as Dictionary).has("inhalt"):
				lauf.status = Status.MIGRATION_GESCHEITERT
				return lauf
			var teil: _Abschnitt = _Abschnitt.new()
			teil.version = (eintrag as Dictionary)["version"]
			teil.wert = (eintrag as Dictionary)["inhalt"]
			var migriert: _Lauf = _hochmigrieren(teil, quelle.version(), quelle.migrieren)
			if migriert.status != Status.OK:
				return migriert
			tabelle["prognose"] = migriert.wert
	lauf.wert = tabelle
	return lauf


static func _kopie(wert: Variant) -> Variant:
	if wert is Dictionary or wert is Array:
		return wert.duplicate(true)
	return wert


static func _anzahl_null(bytes: PackedByteArray) -> bool:
	return bytes.decode_s64(PlatzFormat.OFFSET_ANZAHL) == 0


## Zerlegt den Rumpf in Abschnitte (StringName → _Abschnitt); leer bei Fehler oder ohne Abschnitte.
static func _zerlegen(bytes: PackedByteArray) -> Dictionary:
	var ergebnis: Dictionary = {}
	var anzahl: int = bytes.decode_s64(PlatzFormat.OFFSET_ANZAHL)
	var pos: int = PlatzFormat.KOPF_BYTES
	if anzahl < 0 or anzahl > bytes.size():
		return {}
	for _i: int in anzahl:
		if pos + 9 > bytes.size() or bytes[pos] != _TYP_TEXT:
			return {}
		var laenge: int = bytes.decode_s64(pos + 1)
		pos += 9
		if laenge < 0 or laenge > bytes.size() - pos:
			return {}
		var name: StringName = StringName(bytes.slice(pos, pos + laenge).get_string_from_utf8())
		pos += laenge
		if pos + 16 > bytes.size() or ergebnis.has(name):
			return {}
		var abschnitt: _Abschnitt = _Abschnitt.new()
		abschnitt.version = bytes.decode_s64(pos)
		var inhalt_laenge: int = bytes.decode_s64(pos + 8)
		pos += 16
		if inhalt_laenge < 0 or inhalt_laenge > bytes.size() - pos:
			return {}
		var dekodiert: WertbaumDekodierer.Ergebnis = WertbaumDekodierer.dekodieren(bytes.slice(pos, pos + inhalt_laenge))
		if not dekodiert.ok:
			return {}
		abschnitt.wert = dekodiert.wert
		ergebnis[name] = abschnitt
		pos += inhalt_laenge
	if pos != bytes.size():
		return {}
	return ergebnis
