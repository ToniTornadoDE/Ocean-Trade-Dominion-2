#!/usr/bin/env python3
"""Tests fuer version_pruefen.py (einstieg/022, ADR-0012 §1). Aufruf: python3 tools/build/version_pruefen_test.py"""
import json
import os
import subprocess
import sys
import tempfile
import unittest

SKRIPT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "version_pruefen.py")
DATEI = "assets/data/darstellung/neuigkeiten.json"


def eintrag(version, **felder):
    e = {"version": version, "datum": "2026-12-23", "neu": [{"titel": "Titel", "text": "Text."}], "behoben": []}
    e.update(felder)
    return e


class VersionPruefen(unittest.TestCase):
    def setUp(self):
        self._ordner = tempfile.TemporaryDirectory()
        self.addCleanup(self._ordner.cleanup)
        self.repo = self._ordner.name
        self.git("init", "-q")
        self.commit()

    def git(self, *args):
        umgebung = dict(os.environ, GIT_CONFIG_GLOBAL=os.devnull, GIT_CONFIG_SYSTEM=os.devnull)
        subprocess.run(["git", "-C", self.repo, "-c", "user.name=Test", "-c", "user.email=test@example.invalid", *args],
                       check=True, capture_output=True, env=umgebung)

    def commit(self):
        self.git("commit", "-q", "--allow-empty", "-m", "Stand")

    def schreiben(self, *versionen, wurzel=None):
        self.roh_schreiben(json.dumps({"v": 1, "versionen": list(versionen)}), wurzel)

    def roh_schreiben(self, text, wurzel=None):
        pfad = os.path.join(wurzel or self.repo, DATEI)
        os.makedirs(os.path.dirname(pfad), exist_ok=True)
        with open(pfad, "w", encoding="utf-8") as f:
            f.write(text)

    def lauf(self, *args):
        return subprocess.run([sys.executable, SKRIPT, "--repo", self.repo, *args], capture_output=True, text=True)

    def erwarte(self, code, *args, stdout=""):
        for zusatz in ([], ["--oeffentlich"]):
            e = self.lauf(*args, *zusatz)
            self.assertEqual((e.returncode, e.stdout.strip()), (code, stdout), e.stderr)

    def test_ohne_tag_liefert_version_und_hinweis(self):
        self.schreiben(eintrag("0.1.0"))
        self.erwarte(0, stdout="0.1.0")
        self.assertIn("kein Vergleich", self.lauf().stderr)

    def test_fehlende_datei_bricht_ab(self):
        self.erwarte(1)

    def test_ungueltiger_inhalt_bricht_ab(self):
        faelle = {
            "kein JSON": "{",
            "keine Liste": '{"v": 1, "versionen": {}}',
            "leer": '{"v": 1, "versionen": []}',
            "andere Schemaversion": json.dumps({"v": 2, "versionen": [eintrag("0.1.0")]}),
            "kein Objekt": "[]",
        }
        for name, text in faelle.items():
            with self.subTest(name):
                self.roh_schreiben(text)
                self.erwarte(1)

    def test_falsch_geschriebene_version_bricht_ab(self):
        for v in ("0.1", "v0.1.0", "0.1.0 ", "0.01.0", "0.1.0-beta", "", 1, None):
            with self.subTest(v):
                self.schreiben(eintrag(v))
                self.erwarte(1)

    def test_leerer_text_oder_falsches_datum_bricht_ab(self):
        faelle = [
            {"neu": [], "behoben": []},
            {"neu": [{"titel": "", "text": "Text."}]},
            {"neu": [{"titel": "Titel", "text": " "}]},
            {"neu": ["Text"]},
            {"behoben": [""]},
            {"behoben": None},
            {"datum": "23.12.2026"},
            {"datum": "2026-02-30"},
        ]
        for f in faelle:
            with self.subTest(f):
                self.schreiben(eintrag("0.1.0", **f))
                self.erwarte(1)

    def test_nur_behoben_genuegt(self):
        self.schreiben(eintrag("0.1.1", neu=[], behoben=["Fehler."]))
        self.erwarte(0, stdout="0.1.1")

    def test_reihenfolge_muss_absteigen(self):
        for paar in (("0.1.0", "0.2.0"), ("0.1.0", "0.1.0"), ("0.9.0", "0.10.0")):
            with self.subTest(paar):
                self.schreiben(*(eintrag(v) for v in paar))
                self.erwarte(1)

    def test_vergleicht_als_zahl(self):
        self.git("tag", "otd-v0.9.0")
        self.commit()
        self.schreiben(eintrag("0.10.0"), eintrag("0.9.0"))
        self.erwarte(0, stdout="0.10.0")

    def test_hoechstes_tag_zaehlt_als_zahl(self):
        self.git("tag", "otd-v0.10.0")
        self.git("tag", "otd-v0.9.0")
        self.commit()
        self.schreiben(eintrag("0.9.5"))
        self.assertEqual(self.lauf("--oeffentlich").returncode, 1)

    def test_schon_ausgeliefert_bricht_nur_oeffentlich_ab(self):
        self.git("tag", "otd-v0.1.0")
        self.commit()
        self.schreiben(eintrag("0.1.0"))
        oeffentlich, sonst = self.lauf("--oeffentlich"), self.lauf()
        self.assertEqual((oeffentlich.returncode, oeffentlich.stdout), (1, ""))
        self.assertIn("Version 0.1.0 ist schon ausgeliefert", oeffentlich.stderr)
        self.assertEqual((sonst.returncode, sonst.stdout.strip()), (0, "0.1.0"))
        self.assertIn("WARNUNG", sonst.stderr)

    def test_derselbe_stand_noch_einmal_ist_erlaubt(self):
        self.schreiben(eintrag("0.1.0"))
        for tag in (["tag", "otd-v0.1.0"], ["tag", "-f", "-a", "-m", "Tag", "otd-v0.1.0"]):
            with self.subTest(tag):
                self.git(*tag)
                self.erwarte(0, stdout="0.1.0")

    def test_tag_auf_head_mit_anderer_version_erlaubt_nichts(self):
        self.git("tag", "otd-v0.2.0")
        self.schreiben(eintrag("0.1.0"))
        self.assertEqual(self.lauf("--oeffentlich").returncode, 1)

    def test_fremde_tags_zaehlen_nicht(self):
        self.git("tag", "v1.3.0")
        self.git("tag", "otd-vtest")
        self.schreiben(eintrag("0.1.0"))
        self.erwarte(0, stdout="0.1.0")

    def test_quelle_liest_datei_aus_dem_auszug(self):
        self.schreiben(eintrag("0.2.0"))
        with tempfile.TemporaryDirectory() as auszug:
            self.schreiben(eintrag("0.1.0"), wurzel=auszug)
            self.erwarte(0, "--quelle", auszug, stdout="0.1.0")


if __name__ == "__main__":
    unittest.main()
