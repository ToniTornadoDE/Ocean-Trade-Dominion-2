# PROTOTYPE - NOT FOR PRODUCTION

# Spike P6: Texteingabe im Web-Build (identitaet/013, ADR-0009 §9, Prüfpunkt P6; P10 für die Tasten nach dem Schließen)

**Status:** Testbau bereit, Browser- und Gerätelauf offen.

**Hypothese:** Ein echtes HTML-Feld (`<input>` mit `autocapitalize="words"`, `autocorrect="off"`, `spellcheck="false"`) über dem Godot-Canvas
liefert auf iPhone und Android Umlaute, das automatische `’`, Einfügen und Diktat; `window.innerHeight − visualViewport.height −
visualViewport.offsetTop` ergibt die Tastaturhöhe; ein Tipp aufs Canvas schließt das Feld nicht ungewollt; nach dem Schließen kommen
Tasten wieder bei Godot an. Gegenprobe: `LineEdit` mit `html/experimental_virtual_keyboard=true`.

**Aufbau:** Ein eigenes Godot-Projekt unter `godot/` (nicht Teil des Spielprojekts). `spike.gd` baut die Oberfläche, `spike13.js` legt das
HTML-Feld an und misst die Tastaturhöhe. Zwei Export-Presets (`godot/export_presets.beispiel.cfg`), weil `experimental_virtual_keyboard` für den
ganzen Export gilt: `HtmlFeld` (false) und `LineEdit` (true). Anleitung und Konsolenzeilen: `ANLEITUNG.md`. Ergebnisse: `ergebnisse/p6-ergebnis.md`.

**Befunde:** noch keine gemessenen Werte.
