"""Check the rendered PDF, including citation placement, fonts, and pagination."""

from pathlib import Path
import re
import subprocess
import tempfile
import unittest
import xml.etree.ElementTree as ET


ROOT = Path(__file__).resolve().parents[1]


def span_text(span):
    return "".join(char.attrib["c"] for char in span)


def coordinates(span):
    return tuple(map(float, span.attrib["bbox"].split()))


def page_text(page):
    return "".join(map(span_text, page))


def footer_text(page):
    return "".join(
        span_text(span) for span in page
        if coordinates(span)[1] > 350 and coordinates(span)[0] < 670
    ).strip()


def slide_number(page):
    return "".join(
        span_text(span) for span in page
        if coordinates(span)[1] > 350 and coordinates(span)[0] >= 670
    ).strip()


class CitationTests(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory(prefix="citations-", dir=ROOT / "tests")
        self.addCleanup(directory.cleanup)
        self.folder = Path(directory.name)
        self.bib = self.folder / "references.bib"
        self.bib.write_text("\n".join(
            f"@online{{{key}, author={{{{Example Organization}}}}, "
            f"title={{{title}}}, url={{https://example.com/{key}}}}}"
            for key, title in (("first", "First source"),
                               ("second", "Second source"),
                               ("unused", "Uncited source"))
        ))

    def compile(self, body, *, bibliography=True, config="", success=True):
        options = [config] if config else []
        if bibliography:
            options.append(f'bibliography: "{self.bib.relative_to(ROOT).as_posix()}"')
        document = self.folder / "deck.typ"
        document.write_text(
            '#import "@preview/touying:0.7.4": pause, config-common\n'
            '#import "/theme.typ": hidden-theme, cover-slide, fixed-content\n'
            f'#show: hidden-theme.with({", ".join(options)})\n' + body
        )
        pdf = self.folder / "deck.pdf"
        result = subprocess.run(
            ["typst", "compile", "--root", str(ROOT), "--font-path", str(ROOT / "fonts"),
             str(document), str(pdf)],
            capture_output=True, text=True,
        )
        if not success:
            self.assertNotEqual(result.returncode, 0)
            return result.stderr
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertNotIn("warning:", result.stderr, result.stderr)
        xml = subprocess.run(
            ["gs", "-q", "-dNOPAUSE", "-dBATCH", "-sDEVICE=txtwrite",
             "-dTextFormat=0", "-sOutputFile=-", str(pdf)],
            capture_output=True, text=True, check=True,
        ).stdout
        return list(ET.fromstring(f"<document>{xml}</document>"))

    def test_slide_citations_reveals_reuse_and_bibliography(self):
        pages = self.compile('''
#cover-slide("Citation checks", author: "Test")
= Reveals
Claim. @second
Repeated source. #cite(<second>)
#pause
#fixed-content(x: 80pt, y: 200pt)[A revealed claim. @first]
= Reuse
Claim. #cite(<second>)
= Clean
No citations here.
''')
        self.assertEqual(len(pages), 6)
        self.assertEqual(footer_text(pages[1]), "[1]")
        self.assertEqual(footer_text(pages[2]), "[1] [2]")
        self.assertEqual(footer_text(pages[3]), "[1]")
        self.assertEqual(footer_text(pages[4]), "")
        self.assertEqual([slide_number(p) for p in pages[1:]], ["1", "1", "2", "3", "4"])
        for page in pages[1:5]:
            body = "".join(span_text(s) for s in page if coordinates(s)[1] < 350)
            self.assertNotRegex(body, r"\[\d+\]")
            for span in page:
                if coordinates(span)[1] > 350:
                    self.assertIn("RobotoMono-Regular", span.attrib["font"])
                    self.assertEqual(float(span.attrib["size"]), 14)
        bibliography = page_text(pages[-1])
        self.assertIn("Bibliography", bibliography)
        self.assertEqual(bibliography.count("First source"), 1)
        self.assertEqual(bibliography.count("Second source"), 1)
        self.assertNotIn("Uncited source", bibliography)
        self.assertLess(bibliography.index("Second source"), bibliography.index("First source"))

    def test_no_citations_add_no_slides(self):
        body = '''
#cover-slide("No citations")
= One
No sources.
= Two
#figure(rect(width: 20pt, height: 10pt), caption: [Example]) <example>
See @example.
'''
        for configured in (False, True):
            with self.subTest(bibliography=configured):
                pages = self.compile(body, bibliography=configured)
                self.assertEqual(len(pages), 3)
                self.assertNotIn("Bibliography", "".join(map(page_text, pages)))
                self.assertIn("Figure", page_text(pages[2]))
                self.assertEqual([slide_number(p) for p in pages[1:]], ["1", "2"])

    def test_bibliography_overflow_and_wrapped_citation_footer(self):
        self.bib.write_text("\n".join(
            f"@online{{source{i}, author={{Doe, Jane}}, "
            f"title={{Reference {i} with a title that occupies a few lines "
            "to exercise bibliography pagination}, "
            f"url={{https://example.com/reference/{i}}}}}"
            for i in range(1, 21)
        ))
        pages = self.compile("= Many sources\nTwenty sources.\n" + "\n".join(
            f"#cite(<source{i}>)" for i in range(1, 21)
        ))
        self.assertGreater(len(pages), 2)
        self.assertEqual(re.findall(r"\[\d+\]", footer_text(pages[0])),
                         [f"[{i}]" for i in range(1, 21)])
        self.assertEqual([slide_number(p) for p in pages],
                         [str(i) for i in range(1, len(pages) + 1)])
        bibliography = "".join(map(page_text, pages[1:]))
        for i in range(1, 21):
            self.assertEqual(bibliography.count(f"Reference {i} with"), 1)
        for page in pages[1:]:
            self.assertIn("Bibliography", page_text(page))
        for page in pages:
            for span in page:
                x1, y1, x2, y2 = coordinates(span)
                self.assertTrue(0 <= x1 <= x2 <= 720, span.attrib)
                self.assertTrue(0 <= y1 <= y2 < 405, span.attrib)

    def test_cover_citations(self):
        pages = self.compile('''
#cover-slide([Cover @first], author: "Test")
= Content
Reuse @first.
''')
        cover = page_text(pages[0])
        self.assertIn("[1]", cover)
        citation = next(s for s in pages[0] if span_text(s) == "[1]")
        self.assertGreater(coordinates(citation)[1], 350)
        self.assertIn("RobotoMono-Regular", citation.attrib["font"])
        self.assertEqual(len(pages), 3)

    def test_handout(self):
        pages = self.compile('''
= Reveals
Claim @second.
#pause
Another claim @first.
''', config="config-common(handout: true)")
        self.assertEqual(len(pages), 2)
        self.assertEqual(footer_text(pages[0]), "[1] [2]")
        self.assertEqual([slide_number(p) for p in pages], ["1", "2"])

    def test_hayagriva(self):
        self.bib = self.folder / "references.yaml"
        self.bib.write_text('''first:
  type: Web
  title: YAML source
  url: https://example.com/yaml
''')
        pages = self.compile("= YAML\nClaim @first.")
        self.assertEqual(len(pages), 2)
        self.assertEqual(footer_text(pages[0]), "[1]")
        self.assertIn("YAML source", page_text(pages[1]))

    def test_missing_citation_key_fails(self):
        error = self.compile("= Missing\nClaim #cite(<missing>).", success=False)
        self.assertIn("missing", error)


if __name__ == "__main__":
    unittest.main(verbosity=2)
