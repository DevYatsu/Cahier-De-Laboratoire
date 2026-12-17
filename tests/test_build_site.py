import re
import unittest
from html.parser import HTMLParser
from pathlib import Path
from unittest.mock import patch

from scripts import build_site, export_figures


class CollectHeadingsTest(unittest.TestCase):
    def test_excludes_every_activity_subpart_from_summary(self) -> None:
        fragment = "\n".join(
            [
                '<h1 id="session" data-seance="seance-01"><span class="num">2.</span> Séance <a class="ancre"></a></h1>',
                '<h2 id="activity" data-seance="seance-01"><span class="num">2.1.</span> Activité <a class="ancre"></a></h2>',
                '<h3 id="deroulement" data-seance="seance-01"><span class="num">2.1.1.</span> Déroulement <a class="ancre"></a></h3>',
                '<h3 id="references" data-seance="seance-01"><span class="num">2.1.2.</span> Références <a class="ancre"></a></h3>',
                '<h4 id="detail" data-seance="seance-01"><span class="num">2.1.2.1.</span> Détail <a class="ancre"></a></h4>',
            ]
        )

        self.assertEqual(
            build_site.collect_headings(fragment),
            [
                (1, "session", "2.", "Séance", "seance-01"),
                (2, "activity", "2.1.", "Activité", "seance-01"),
            ],
        )


class SectionAuditParser(HTMLParser):
    def __init__(self) -> None:
        super().__init__()
        self.sections: dict[str, list[tuple[str, str]]] = {}
        self.current: str | None = None
        self.div_depth = 0

    def handle_starttag(
        self, tag: str, attrs: list[tuple[str, str | None]]
    ) -> None:
        values = dict(attrs)
        classes = (values.get("class") or "").split()
        if tag == "div" and "bloc-seance" in classes:
            self.current = values.get("data-seance")
            self.sections[self.current or ""] = []
            self.div_depth = 1
            return
        if self.current is not None and tag == "div":
            self.div_depth += 1
        if self.current is not None and tag in {"h1", "h2", "h3", "h4", "p"}:
            self.sections[self.current].append(
                (tag, values.get("data-seance") or self.current)
            )

    def handle_endtag(self, tag: str) -> None:
        if tag != "div" or self.current is None:
            return
        self.div_depth -= 1
        if self.div_depth == 0:
            self.current = None


class TocAuditParser(HTMLParser):
    def __init__(self) -> None:
        super().__init__()
        self.stack: list[tuple[str, str | None]] = []
        self.current: dict[str, str | dict[str, str] | None] | None = None
        self.entries: list[dict[str, object]] = []

    def handle_starttag(
        self, tag: str, attrs: list[tuple[str, str | None]]
    ) -> None:
        values = dict(attrs)
        parent = self.current
        if tag == "li":
            self.current = {
                "key": values.get("data-seance") or "",
                "href": None,
                "parent": parent,
                "children": [],
            }
            self.entries.append(self.current)
            if parent is not None:
                parent["children"].append(self.current)
        if tag == "a" and self.current:
            self.current["href"] = values.get("href")
        self.stack.append((tag, self.current if tag == "li" else None))

    def handle_startendtag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        self.handle_starttag(tag, attrs)
        self.handle_endtag(tag)

    def handle_endtag(self, tag: str) -> None:
        if not self.stack:
            return
        opened_tag, item = self.stack.pop()
        if tag == "li" and self.current is item:
            self.current = item["parent"] if isinstance(item, dict) else None


class SessionMarkupTest(unittest.TestCase):
    def test_key_comes_from_session_directory(self) -> None:
        root = build_site.ROOT
        self.assertEqual(
            build_site.source_seance_key(
                root / "seances" / "seance-01" / "index.typ"
            ),
            "seance-01",
        )
        self.assertEqual(
            build_site.source_seance_key(
                root / "seances" / "seance-01" / "01-auto-evaluation-initiale.typ"
            ),
            "seance-01",
        )
        self.assertEqual(
            build_site.source_seance_key(root / "contexte.typ"), "contexte"
        )

    def test_one_closed_wrapper_per_key_keeps_children_inside(self) -> None:
        toc, fragment = build_site.build_fragment()
        wrapper_keys = re.findall(
            r'<div class="bloc-seance" data-seance="([^"]+)">', fragment
        )
        self.assertEqual(len(wrapper_keys), len(set(wrapper_keys)))
        self.assertEqual(wrapper_keys.count("contexte"), 1)
        self.assertIn("seance-01", wrapper_keys)

        parser = SectionAuditParser()
        parser.feed(fragment)
        self.assertIsNone(parser.current)
        self.assertIn("contexte", parser.sections)
        self.assertIn("seance-01", parser.sections)
        self.assertTrue(parser.sections["seance-01"])
        for tag, child_key in parser.sections["seance-01"]:
            self.assertIn(tag, {"h1", "h2", "h3", "h4", "p"})
            self.assertEqual(child_key, "seance-01")
        self.assertIn('<li data-seance="contexte">', toc)
        self.assertIn('<li data-seance="seance-01">', toc)

    def test_h1_slug_is_not_session_key(self) -> None:
        _, fragment = build_site.build_fragment()
        match = re.search(
            r'<h1 id="([^"]+)" data-seance="seance-01">', fragment
        )
        self.assertIsNotNone(match)
        self.assertNotEqual(match.group(1), "seance-01")

    def test_sommaire_heading_with_extra_attributes_is_removed(self) -> None:
        source = build_site.ROOT / "contexte.typ"
        rendered = '<h1 id="sommaire" class="generated">Sommaire</h1>'
        with patch.object(build_site, "source_files_in_order", return_value=[source]), \
                patch.object(build_site, "render_blocks", return_value=rendered):
            _, fragment = build_site.build_fragment()
        self.assertNotIn('id="sommaire"', fragment)
        self.assertNotIn("Sommaire</h1>", fragment)

    def test_build_output_keeps_session_wrappers_and_keys(self) -> None:
        toc, fragment = build_site.build_fragment()
        self.assertIsNotNone(
            re.search(
                r'<div class="bloc-seance" data-seance="seance-01">.*?'
                r'<h1 id="[^"]+" data-seance="seance-01">',
                fragment,
                flags=re.DOTALL,
            )
        )
        self.assertRegex(fragment, r'<h2 id="[^"]+" data-seance="seance-01">')
        self.assertIn('<li data-seance="seance-01">', toc)

    def test_generated_toc_nests_activity_under_session_parent(self) -> None:
        toc, fragment = build_site.build_fragment()
        h1_id = re.search(
            r'<h1 id="([^"]+)" data-seance="seance-01">', fragment
        ).group(1)
        h2_id = re.search(
            r'<h2 id="([^"]+)" data-seance="seance-01">', fragment
        ).group(1)
        parser = TocAuditParser()
        parser.feed(toc)
        parent = next(entry for entry in parser.entries if entry["href"] == "#" + h1_id)
        activity = next(entry for entry in parser.entries if entry["href"] == "#" + h2_id)
        self.assertIs(activity["parent"], parent)
        self.assertEqual(activity["key"], parent["key"])

        def visible(entry: dict[str, object], matches: set[str]) -> bool:
            return entry["href"] in matches or any(
                visible(child, matches) for child in entry["children"]
            )

        self.assertTrue(
            visible(parent, {"#" + h2_id}),
            "a matching activity must keep its session title visible",
        )


class LayoutContractTest(unittest.TestCase):
    def test_layout_exposes_navigation_search_and_skip_link(self) -> None:
        layout = (build_site.ROOT / "site" / "layout.html").read_text(encoding="utf-8")
        for needle in ('class="saut" href="#contenu"', 'id="sidebar"', 'id="recherche"',
                       'id="recherche-input"', 'data-search-open', 'id="btn-theme"',
                       'id="btn-menu"', '<main id="contenu"', 'href="cahier.pdf"'):
            self.assertIn(needle, layout)


class ReportPageContractTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        root = Path(__file__).resolve().parent.parent
        cls.js = (root / "site" / "rapport.js").read_text(encoding="utf-8")
        cls.body = (root / "site" / "rapport-body.html").read_text(encoding="utf-8")

    def test_runtime_activities_contract(self) -> None:
        self.assertIn("fetch('rapport-data.json')", self.js)
        self.assertIn("nombreEstValide(activity.heures)", self.js)
        self.assertIn("typeof valeur==='number'&&Number.isFinite(valeur)", self.js)
        self.assertIn("textContent=contenu", self.js)
        self.assertNotIn("innerHTML", self.js)
        self.assertIn('id="heures-resultats"', self.body)

    def test_obsolete_modules_section_stays_removed(self) -> None:
        self.assertNotIn("Modules, ECTS et périodes", self.body)
        self.assertNotIn('id="modules"', self.body)


class SessionDiagramMarkupTest(unittest.TestCase):
    def test_session_02_renders_four_registered_svgs_in_order(self) -> None:
        _, fragment = build_site.build_fragment()
        match = re.search(
            r'<div class="bloc-seance" data-seance="seance-02">'
            r'(?P<body>.*?)(?=<div class="bloc-seance"|\Z)',
            fragment,
            flags=re.DOTALL,
        )
        self.assertIsNotNone(match)
        body = match.group("body") if match is not None else ""
        self.assertEqual(
            re.findall(r'<img src="(assets/figs/[^\"]+\.svg)"', body),
            [
                "assets/figs/menace-evenement.svg",
                "assets/figs/menace-vulnerabilite.svg",
                "assets/figs/menace-risque.svg",
                "assets/figs/traitement-risque.svg",
            ],
        )
        self.assertNotIn('class="typst-only"', body)

    def test_registered_diagrams_render_16_unique_svgs_without_fallbacks(self) -> None:
        _, fragment = build_site.build_fragment()
        svg_sources = re.findall(r'<img src="(assets/figs/[^"]+\.svg)"', fragment)
        self.assertEqual(len(svg_sources), 16)
        self.assertEqual(len(set(svg_sources)), 16)
        self.assertNotIn('class="typst-only"', fragment)



class FigureJobsTest(unittest.TestCase):
    def test_registry_pairs_all_source_occurrences(self) -> None:
        jobs = export_figures.figure_jobs()

        self.assertEqual(len(jobs), 16)
        self.assertEqual(
            {
                source: sum(job.source.name == source for job in jobs)
                for source in {job.source.name for job in jobs}
            },
            {
                "02-criteres-principaux-secondaires.typ": 1,
                "03-triade-cia-cas-concrets.typ": 1,
                "10-role-responsable-securite.typ": 1,
                "12-travail-personnel-iso-27001.typ": 1,
                "04-secteurs-domaines-application.typ": 1,
                "05-facteur-humain-biais-cognitifs.typ": 1,
                "06-competences-devsecops.typ": 1,
                "08-recommandations-organismes.typ": 1,
                "09-vocabulaire-cybersecurite.typ": 1,
                "11-surface-attaque-kernel-linux.typ": 1,
                "13-synthese-seance.typ": 1,
                "02-les-menaces.typ": 3,
                "03-sensibilisation-zones-ombres.typ": 1,
                "01-intervention-fabienne-roth-2.typ": 1,
            },
        )

        menaces = [job for job in jobs if job.source.name == "02-les-menaces.typ"]
        self.assertEqual(
            [job.stem for job in menaces],
            ["menace-evenement", "menace-vulnerabilite", "menace-risque"],
        )
        self.assertIn("Malveillance intentionnelle", menaces[0].diagram)
        self.assertIn("Faiblesse exploitable par une menace", menaces[1].diagram)
        self.assertIn("Probabilité de survenue", menaces[2].diagram)

        traitement = next(
            job
            for job in jobs
            if job.source.name == "03-sensibilisation-zones-ombres.typ"
        )
        self.assertEqual(traitement.stem, "traitement-risque")
        self.assertIn("Réduire / atténuer", traitement.diagram)

    def test_cardinality_mismatch_fails_before_export(self) -> None:
        one_spec = [("only-one", "Alt", None)]
        with patch.dict(
            export_figures.FIGURE_SVGS,
            {"02-les-menaces.typ": one_spec},
            clear=True,
        ):
            with self.assertRaisesRegex(
                SystemExit,
                r"02-les-menaces\.typ.*3.*1",
            ):
                export_figures.figure_jobs()


class RenderListTest(unittest.TestCase):
    def render(self, source: str) -> str:
        return build_site.render_blocks(source.splitlines())

    def test_plus_items_render_as_ordered_list(self) -> None:
        html = self.render("+ Un.\n+ Deux.")

        self.assertEqual(html, "<ol>\n<li>Un.\n</li>\n<li>Deux.\n</li>\n</ol>")

    def test_marker_change_at_same_level_starts_new_list(self) -> None:
        html = self.render("- A\n+ B")

        self.assertEqual(html, "<ul>\n<li>A\n</li>\n</ul>\n<ol>\n<li>B\n</li>\n</ol>")

    def test_numbered_list_nests_inside_bullet(self) -> None:
        html = self.render("- A\n  + B\n  + C\n- D")

        self.assertEqual(
            re.sub(r"\s+", "", html),
            "<ul><li>A<ol><li>B</li><li>C</li></ol></li><li>D</li></ul>",
        )


class HeadingNumberingTest(unittest.TestCase):
    def setUp(self) -> None:
        build_site._HEADING_COUNTERS.clear()
        build_site._SLUG_COUNTS.clear()

    def test_only_levels_one_and_two_are_numbered(self) -> None:
        html = build_site.render_blocks([
            "= Séance",
            "== Activité",
            "=== Déroulement",
            "==== Détail",
        ])

        self.assertIn('<span class="num">1.</span> Séance', html)
        self.assertIn('<span class="num">1.1.</span> Activité', html)
        self.assertNotIn("1.1.1.", html)
        self.assertNotIn("1.1.1.1.", html)
        self.assertIn('>Déroulement <a class="ancre"', html)
        self.assertIn('>Détail <a class="ancre"', html)


if __name__ == "__main__":
    unittest.main()
