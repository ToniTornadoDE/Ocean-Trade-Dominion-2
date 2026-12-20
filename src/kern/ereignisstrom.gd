## Ereignisstrom des Hauptverlaufs mit Puffer und Gegendruck (GDD simulationskern Regel 24,
## ADR-0007 §3, ADR-0001 Entscheidung 1).
##
## Der Strom gibt die Ereignisse des Hauptverlaufs in Laufreihenfolge aus, dazu die KI-Kommandos
## [constant KOMMANDOS_IM_STROM]. Andere Kommandos, Spielerkommandos und alles aus Forks stehen
## nicht darin: ein Fork bekommt keinen Strom (siehe [method EreignisLauf.strom_setzen]).
## Der Strom wird nie gespeichert und gehört zu keinem Abschnitt, also auch nicht zur Prüfsumme.
##
## Einträge bestehen aus je [constant WERTE_JE_EINTRAG] Ganzzahlen: Sekunde, Art, Quelle, Besitzer
## und zwei artabhängige Werte. Die Art eines Ereignisses ist seine Ereignisart-ID (0 bis 65 535),
## die einer Kommandoart 65 536 + Kommandoart-Nummer. Beide Tabellen kommen als Klasse-A-Daten
## vom Aufrufer; hier steht keine Nummer.
##
## Puffer: Es gibt nur einen Puffer, solange ein Abnehmer angemeldet ist. [method gegendruck] ist
## wahr, wenn der Puffer voll ist; dann wartet das Rechnen ([method Nachholen.scheibe_rechnen]).
## Ohne Abnehmer, auch beim Überspringen ([code]zeitraffer_us[/code] = 0), schreibt nichts in den
## Puffer und es gibt nie Gegendruck.
##
## Die Rechengrenze [code]t_lauf[/code] (Story 025) gilt nur, solange ein Abnehmer angemeldet ist und
## sie gemeldet hat: [method t_lauf_erreicht] sagt [method Nachholen.scheibe_rechnen], dass keine neue
## Scheibe beginnt. Abmelden und neues Anmelden heben sie auf.
class_name Ereignisstrom
extends EreignisstromPort

## Zahl der Ganzzahlen je Eintrag (6 Werte, 48 Byte).
const WERTE_JE_EINTRAG: int = 6
## Versatz der Kommandoart-Nummer im Wert 1.
const KOMMANDO_VERSATZ: int = 65536
## Kommandoarten, die im Strom stehen (ADR-0007 §3). Alle anderen Kommandos nicht.
const KOMMANDOS_IM_STROM: Array[StringName] = [&"linie_kaufen", &"region_erschliessen"]
## Besitzer des Spielers; seine Kommandos stehen nie im Strom.
const BESITZER_SPIELER: int = 1

var _ereignisart_ids: Dictionary
var _kommandoart_nummern: Dictionary
var _puffer_max: int
var _abonniert: bool = false
var _zeitraffer_us: int = 0
var _kapazitaet: int = 0
var _bemessung_bekannt: bool = false
var _abwesenheit_s: int = 0
var _ereignisse_pro_tag: int = 0
var _werte: PackedInt64Array = PackedInt64Array()
var _lesekopf: int = 0
var _t_lauf: int = 0
var _t_lauf_gemeldet: bool = false
var _unbekannt: int = 0
var _verworfen: int = 0


## [param ereignisart_ids] bildet Ereignisart (StringName) auf die ID ab, [param kommandoart_nummern]
## Kommandoart auf die Nummer; beide aus den Regeldaten (Klasse A). [param puffer_max] ist die
## Obergrenze des Puffers (Klasse B, `puffer_max`).
func _init(ereignisart_ids: Dictionary, kommandoart_nummern: Dictionary, puffer_max: int) -> void:
	_ereignisart_ids = ereignisart_ids
	_kommandoart_nummern = kommandoart_nummern
	_puffer_max = maxi(1, puffer_max)


## Meldet den Abnehmer an. [param zeitraffer_us] = 0 ist Überspringen: kein Abnehmer, kein Puffer.
## Bis [method bemessen] gerufen wurde, gilt [code]puffer_max[/code] als Größe. Kennt der Strom die Bemessung
## schon (der Kern ruft [method bemessen] beim Beginn des Nachholens, auch ohne Abnehmer), bemisst er den Puffer
## für den neuen Abnehmer sofort danach (Story 054, AC-B18).
func abonnieren(zeitraffer_us: int) -> bool:
	_leeren()
	_t_lauf_gemeldet = false
	_abonniert = zeitraffer_us > 0
	_zeitraffer_us = maxi(0, zeitraffer_us)
	_kapazitaet = _puffer_max if _abonniert else 0
	if _abonniert and _bemessung_bekannt:
		_kapazitaet = _bemessen_kapazitaet()
	return true


## Bemisst den Puffer nach der Formel `ereignis_puffer` (GDD Klasse B, [method Planung.ereignis_puffer]).
## Ein angemeldeter Abnehmer erhält mindestens 1 Platz, sonst stünde das Rechnen bei kleiner
## Abwesenheit (N_e = 0) für immer. Abwesenheit und Ereignisse je Tag merkt sich der Strom auch ohne Abnehmer,
## damit ein später angemeldeter Abnehmer richtig bemessen wird ([method abonnieren]); der Zeitraffer ist dann
## der des neuen Abnehmers.
func bemessen(zeitraffer_us: int, abwesenheit_s: int, ereignisse_pro_tag: int) -> void:
	_bemessung_bekannt = true
	_abwesenheit_s = abwesenheit_s
	_ereignisse_pro_tag = ereignisse_pro_tag
	if not _abonniert:
		return
	_kapazitaet = maxi(1, Planung.ereignis_puffer(zeitraffer_us, abwesenheit_s, ereignisse_pro_tag, _puffer_max))


## Speichert die vom Abnehmer gemeldete Rechengrenze (Regel 24, Story 025). Ohne angemeldeten Abnehmer
## bleibt die Meldung ohne Wirkung auf das Rechnen.
func t_lauf_melden(t_lauf: int) -> void:
	_t_lauf = t_lauf
	_t_lauf_gemeldet = true


## true, wenn ein Abnehmer angemeldet ist, er [method t_lauf_melden] gerufen hat und [param spielzeit_s]
## die Grenze erreicht oder überschreitet: Dann beginnt keine neue Scheibe. Eine Scheibe, die darunter
## beginnt, rechnet zu Ende, die Spielzeit liegt also höchstens eine Scheibe über [method t_lauf].
func t_lauf_erreicht(spielzeit_s: int) -> bool:
	return _abonniert and _t_lauf_gemeldet and spielzeit_s >= _t_lauf


## Entnimmt höchstens [param max_n] Einträge in Laufreihenfolge; leer ohne Abnehmer oder bei leerem Puffer.
func entnehmen(max_n: int) -> PackedInt64Array:
	var n: int = mini(maxi(0, max_n), eintraege())
	var ergebnis: PackedInt64Array = _werte.slice(_lesekopf, _lesekopf + n * WERTE_JE_EINTRAG)
	_lesekopf += n * WERTE_JE_EINTRAG
	if _lesekopf >= _werte.size():
		_werte.clear()
		_lesekopf = 0
	return ergebnis


## Meldet den Abnehmer ab, leert den Puffer und hebt den Gegendruck auf (Überspringen).
func abmelden() -> void:
	_leeren()
	_t_lauf_gemeldet = false
	_abonniert = false
	_kapazitaet = 0


## Zeitraffer des Abnehmers in µs ([method abonnieren]); 0 ohne Abnehmer oder beim Überspringen.
func zeitraffer_us() -> int:
	return _zeitraffer_us if _abonniert else 0


## true, wenn ein Abnehmer angemeldet ist.
func abonniert() -> bool:
	return _abonniert


## Zahl der Einträge im Puffer.
func eintraege() -> int:
	return (_werte.size() - _lesekopf) / WERTE_JE_EINTRAG


## Größe des Puffers in Einträgen; 0 ohne Abnehmer.
func kapazitaet() -> int:
	return _kapazitaet


## true, wenn ein Abnehmer angemeldet und der Puffer voll ist: Das Rechnen wartet.
func gegendruck() -> bool:
	return _abonniert and eintraege() >= _kapazitaet


## Zuletzt gemeldete Rechengrenze (nur gespeichert).
func t_lauf() -> int:
	return _t_lauf


## Zahl der Einträge, die fehlen: [method unbekannte] plus [method verworfene].
func fehlende() -> int:
	return _unbekannt + _verworfen


## Zahl der Ereignisse ohne ID in der Tabelle.
func unbekannte() -> int:
	return _unbekannt


## Zahl der Einträge, die bei vollem Puffer nicht mehr hineinpassten.
func verworfene() -> int:
	return _verworfen


## Nimmt ein gelaufenes Ereignis des Hauptverlaufs auf. Wert 2 ist die [code]quelle[/code], Wert 3
## ihr Besitzer (0 für die Welt), Wert 4 und 5 sind [code]werte[/code][0] und [code]werte[/code][1]
## des Ereignisses (0, wenn es sie nicht trägt). Gibt true zurück, wenn ein Eintrag entstand.
func ereignis_aufnehmen(ereignis: Ereignis) -> bool:
	if not _abonniert:
		return false
	if not _ereignisart_ids.has(ereignis.art):
		_unbekannt += 1
		return false
	var besitzer: int = maxi(0, Kennungen.besitzer_von(ereignis.quelle))
	return _anhaengen(ereignis.zeit, _ereignisart_ids[ereignis.art] as int, ereignis.quelle, besitzer,
			_wert(ereignis.werte, 0), _wert(ereignis.werte, 1))


## Nimmt ein gelaufenes Kommando auf, wenn es ein KI-Kommando aus [constant KOMMANDOS_IM_STROM]
## ist. Wert 1 ist 65 536 + Kommandoart-Nummer. Wert 2 ist die erste neue [code]quelle[/code] unter
## [constant KommandoDienst.NUTZ_NEUE_QUELLEN] (die Linie von [code]linie_kaufen[/code]), sonst eine [code]quelle[/code]
## aus den Nutzdaten, sonst 0. Wert 3 der Besitzer des Kommandos, Wert 4 der erste und Wert 5 der zweite Wert aus
## den Nutzdaten [code]haefen[/code] (bei [code]region_erschliessen[/code] Wert 4 = [code]region[/code]).
## Gibt true zurück, wenn ein Eintrag entstand.
func kommando_aufnehmen(kommando: Kommando) -> bool:
	if not _abonniert or kommando.besitzer == BESITZER_SPIELER or not KOMMANDOS_IM_STROM.has(kommando.art):
		return false
	if not _kommandoart_nummern.has(kommando.art):
		_unbekannt += 1
		return false
	var hafen_liste: Array = kommando.nutzdaten.get(&"haefen", []) as Array
	var wert4: int = int(kommando.nutzdaten.get(&"region", 0))
	var wert5: int = 0
	if not hafen_liste.is_empty():
		wert4 = int(hafen_liste[0])
		wert5 = int(hafen_liste[1]) if hafen_liste.size() > 1 else 0
	var quelle: int = int(kommando.nutzdaten.get(&"quelle", 0))
	var neue: Variant = kommando.nutzdaten.get(KommandoDienst.NUTZ_NEUE_QUELLEN, [])
	if neue is Array and not (neue as Array).is_empty():
		quelle = int((neue as Array)[0])
	return _anhaengen(kommando.zeitstempel, KOMMANDO_VERSATZ + (_kommandoart_nummern[kommando.art] as int),
			quelle, kommando.besitzer, wert4, wert5)


func _bemessen_kapazitaet() -> int:
	return maxi(1, Planung.ereignis_puffer(_zeitraffer_us, _abwesenheit_s, _ereignisse_pro_tag, _puffer_max))


func _anhaengen(t: int, art: int, quelle: int, besitzer: int, wert4: int, wert5: int) -> bool:
	if eintraege() >= _kapazitaet:
		_verworfen += 1
		return false
	_werte.append_array(PackedInt64Array([t, art, quelle, besitzer, wert4, wert5]))
	return true


func _wert(liste: PackedInt64Array, index: int) -> int:
	return liste[index] if index < liste.size() else 0


func _leeren() -> void:
	_werte.clear()
	_lesekopf = 0
