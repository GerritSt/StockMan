"""Opens the example files with other programs than the app, and checks that all three say the same.

The Dart tests write the files when STOCKMAN_EXAMPLE_FILES names a folder:

    STOCKMAN_EXAMPLE_FILES=build/example-files flutter test test/output
    python3 test/read_files.py build/example-files

It needs openpyxl, python-docx and pypdf. GitHub does both by itself.
"""

import sys
from pathlib import Path

from docx import Document
from openpyxl import load_workbook
from pypdf import PdfReader

HEADINGS = "Tag Animal Group Weight, kg Vaccine"


def same(what, found, wanted):
    if found != wanted:
        sys.exit(f"{what}\n  found:  {found}\n  wanted: {wanted}")


def has(what, text, wanted):
    if wanted not in text:
        sys.exit(f"{what} lacks: {wanted}\n  found: {text}")


def excel_rows(file):
    """A dict for each row, with the headings as keys."""
    first, *rest = load_workbook(file).active.iter_rows(values_only=True)
    return [{key: "" if value is None else value for key, value in zip(first, row)} for row in rest]


def word_rows(file):
    """The table as lists of text. A cell that goes over more than one column counts once."""
    table = Document(file).tables[0]
    return [[cell.text for cell in dict.fromkeys(row.cells)] for row in table.rows]


def pdf_pages(file):
    """The text of each page, with one space between words."""
    reader = PdfReader(file)
    for page in reader.pages:
        same(f"{file.name}, size of the page", [round(size) for size in page.mediabox[2:]], [595, 842])
    return [" ".join(page.extract_text().split()) for page in reader.pages]


def known_answers(folder):
    rows = excel_rows(folder / "known-answers.xlsx")
    keys = ["Tag", "Job", "Result", "Unit", "Status", "Reason", "Product", "Batch", "Expires"]
    same("Excel", [[row[key] for key in keys] for row in rows], [
        ["0017", "Weigh", 348.5, "kg", "Done", "", "", "", ""],
        ["0017", "Vaccinate", "", "", "Done", "", "Sample", "007", "2027-06"],
        ["17", "Weigh", 312, "kg", "Done", "", "", "", ""],
        ["17", "Vaccinate", "", "", "Skipped", "Needs review", "", "", ""],
    ])
    same("Excel, camp and person", {(row["Camp"], row["Recorded by"]) for row in rows}, {("Hoë Kamp", "Zoë")})

    table = [
        ["Tag", "Animal", "Weight, kg", "Vaccine"],
        ["0017", "Bonsmara cow", "348.5", "Given"],
        ["17", "Angus heifer", "312", "Skipped"],
        ["", "Vaccine skipped: Needs review"],
        ["Average of 2", "330", ""],
    ]
    same("Word", word_rows(folder / "known-answers.docx"), table)

    lines = [
        "Môreson, 4 January 2027",
        "Camp Hoë Kamp",
        "Vaccine: Sample, batch 007, expires June 2027",
        "Recorded by Zoë",
    ]
    word = " ".join(line.text for line in Document(folder / "known-answers.docx").paragraphs)
    pages = pdf_pages(folder / "known-answers.pdf")
    same("Print, number of pages", len(pages), 1)
    for line in lines:
        has("Word", word, line)
        has("Print", pages[0], line)
    for row in table:
        has("Print", pages[0], " ".join(row).strip())


def many_cattle(folder):
    """Each of the 100 cattle stands once in every file, with the same weight and dose."""
    rows = excel_rows(folder / "many-cattle.xlsx")
    same("Excel, number of rows", len(rows), 200)
    weighed = {row["Tag"]: row for row in rows if row["Job"] == "Weigh"}
    dosed = {row["Tag"]: row for row in rows if row["Job"] == "Vaccinate"}
    same("Excel, number of cattle", len(weighed), 100)

    wanted = []
    for tag, weight in weighed.items():
        left = weight["Status"] == "Not done"
        same(f"Excel, dose of {tag}", dosed[tag]["Status"], weight["Status"])
        group = "Group 1" if weight["Group"] == "1" else weight["Group"]
        result = ["Not done", "Not done"] if left else [str(weight["Result"]), "Given"]
        wanted.append([tag, "Bonsmara × Angus cow", group, *result])
        if weight["Reason"]:
            wanted.append(["", f"Weight was {weight['Value before']} kg: {weight['Reason']}"])

    word = word_rows(folder / "many-cattle.docx")
    same("Word", word, [["Tag", "Animal", "Group", "Weight, kg", "Vaccine"], *wanted, ["Average of 97", "", "349", ""]])

    pages = pdf_pages(folder / "many-cattle.pdf")
    if len(pages) < 2:
        sys.exit("Print: 100 cattle should take more than one page")
    for number, page in enumerate(pages, 1):
        same(f"Print, headings on page {number}", page.count(HEADINGS), 1)
        has(f"Print, page {number}", page, f"Page {number} of {len(pages)}")
    everything = " ".join(pages)
    for row in wanted:
        text = " ".join(row).strip()
        if row[0]:
            same(f"Print, {text}", everything.count(text), 1)
        else:
            has("Print", everything, text)
    has("Print", pages[0], "Not done: Weight 3, Vaccine 3")


def all_records(folder):
    """The file with everything on a farm has four sheets, and 0017 is still 0017."""
    book = load_workbook(folder / "all-records.xlsx")
    same("All records, sheets", book.sheetnames, ["Cattle", "Weights", "Medicine", "Everything else"])
    first, *cattle = book["Cattle"].iter_rows(values_only=True)
    same("All records, first headings", first[:5], ("Tag", "Tag colour", "Kind", "Breed", "Born"))
    same("All records, tags", [row[0] for row in cattle], ["17", "0017", "031", "032", "180", "204"])
    weights = list(book["Weights"].iter_rows(values_only=True))[1:]
    same("All records, weights", [(row[0], row[2]) for row in weights], [("17", 312.5), ("0017", 351)])


if __name__ == "__main__":
    folder = Path(sys.argv[1])
    known_answers(folder)
    many_cattle(folder)
    all_records(folder)
    print("Excel, Word and print say the same.")
