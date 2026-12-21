## Headless-Aufruf der Auswertung: `godot --headless --path . -s res://tools/test-messung/auswerten.gd -- <datei>...`
## Gibt je Person die Rückkehr-Tage und je Build Rückkehr-Tage, Quote und Nebenwerte aus.
extends SceneTree


func _init() -> void:
	var texte: Array[String] = []
	for pfad: String in OS.get_cmdline_user_args():
		texte.append(FileAccess.get_file_as_string(pfad))
	var gruppen: Dictionary = {}
	for t: String in texte:
		var m: LwmeAuswertung.Messung = LwmeAuswertung.lesen(t)
		if m == null:
			print("ungültiger Text übersprungen")
			continue
		if not gruppen.has(m.person):
			gruppen[m.person] = []
		(gruppen[m.person] as Array).append(m)
	for person: String in gruppen:
		var liste: Array = gruppen[person]
		var n: int = (liste[0] as LwmeAuswertung.Messung).test_tage
		print("person %s: rueckkehr_tage %d (N %d)" % [person, LwmeAuswertung.rueckkehr_tage(liste, n), n])
		var runden: Dictionary = LwmeAuswertung.runden(liste, n)
		for k: String in runden:
			var r: LwmeAuswertung.Runde = runden[k]
			var q: LwmeAuswertung.Quote = r.quote
			print("  build %s: rueckkehr_tage %d, quote %s, bewertet %d, gegenrichtung %d, stufe_genau %d, "
					% [k, r.rueckkehr_tage, q.als_text(), q.bewertet_n, q.gegenrichtung_n, q.stufe_genau_n]
					+ "unvollstaendig %d, mit_kauf %d (davon treffer %d)" % [q.unvollstaendig_n, q.mit_kauf_n,
					q.mit_kauf_treffer_n])
	quit()
