# Smoke-Check ki/003: Regeldaten-Abschnitt `ki` (AC-7)

Datum: 2026-12-20. Geprüft: `assets/data/regeldaten/regeldaten.json`, Regeldaten-Version 11.

| Prüfung | Ergebnis |
| ---- | ---- |
| Abschnitt `ki` lädt über `RegeldatenLader` ohne Verstoß | bestanden (`ki_regeldaten_laden_test.gd`) |
| `ki_takt_s` 3600, `ki_reserve_tage` 2, `ki_hochsee_sm` 400, `ki_schwelle_teu` 120, `ki_last_pm` 1500, `ki_ruhe_s` 86 400, `ki_heimathafen_ersatz` 1, `ki_heimathaefen` [2 → 5] | bestanden |
| `ki_zug_us` steht nicht in den Regeldaten | bestanden |
| `ki_name` (Klasse B) steht nicht im Klasse-A-Abschnitt | bestanden; die Klasse-B-Gruppe fehlt noch (offener Punkt der Story) |
| `weltdaten_mvp_bestand_test.gd` (Version 11, Abdrücke) | bestanden |
