"""Makes the invented cattle lists that the tests read. Run it with Python and openpyxl.

    python3 make_lists.py

Every animal, breed and farm in them is made up. The lists are messy on purpose, the way a farmer's own
list is: a title above the headings, a tag that is a number shown as 0017, crossed out rows, double tags.
"""
from datetime import date
from pathlib import Path

from openpyxl import Workbook
from openpyxl.styles import Font

here = Path(__file__).parent


def afrikaans():
    """100 cattle on three sheets, and a sheet with cattle that were sold."""
    book = Workbook()
    cows = book.active
    cows.title = 'Koeie'
    cows.append(['Voorbeeldplaas, beeste 2026'])
    cows.append([])
    cows.append(['Oormerk nr', 'Kleur', 'Ras', 'Geslag', 'Gebore', 'Moer', 'Gewig 12/11', 'Status', None])
    colours, breeds = ['Blou', 'Geel', 'Groen'], ['Bonsmara', 'Angus', 'nguni']
    own = [11, 14, '17', 17, 19, 21, 23, 27, 29, 33, 34, 42]
    for i in range(70):
        tag = own[i] if i < 12 else (42 if i == 40 else 100 + i)
        heifer = i > 55 or tag == '17'
        born = date(2024, 1 + i % 8, 3 + i % 20) if heifer else 2016 + i % 6
        status = 'Verkoop' if i in (4, 7, 9) else ('Vrek' if i == 20 else None)
        mother = 11 if i % 5 == 3 else None
        cows.append([tag, colours[i % 3], breeds[i % 3], 'Vers' if heifer else 'koei', born, mother,
                     300 + i * 37 % 180, status, 'D' if i % 4 == 1 else None])
        for cell in (cows.cell(cows.max_row, 1), cows.cell(cows.max_row, 6)):
            cell.number_format = '0000' if cell.value != '17' else '@'
        if heifer and tag != '17':
            cows.cell(cows.max_row, 5).number_format = 'dd/mm/yyyy'
    for column in range(1, 10):
        for row in (30, 31):
            cows.cell(row, column).font = Font(strike=True)
    cows.append([])
    cows.append(['Totaal', None, None, None, None, None, '=SUM(G4:G73)'])

    # The columns stand in another order here, and there is no heading for the kind.
    calves = book.create_sheet('Kalwers 2026')
    calves.append(['Nr', 'Moer', 'Ras', 'Gebore', 'Kleur'])
    for i in range(27):
        tag = None if i in (13, 14) else f'C-{i + 1:02}'
        calves.append([tag, 100 + 12 + i, breeds[i % 3], f'{2 + i}/0{8 + i % 2}/2026', 'groen'])
    calves.cell(8, 4).value = 'einde winter'
    bulls = book.create_sheet('Bulle')
    bulls.append(['Oormerk nr', 'Kleur', 'Ras', 'Geslag', 'Gebore'])
    for tag, breed in [('B-04', 'Bonsmara'), ('B-07', 'Bonsmara x Angus'), ('B-09', 'Drakensberger')]:
        bulls.append([tag, 'Geel', breed, 'Bul', '2020'])
    sold = book.create_sheet('Verkoop 2025')
    sold.append(['Oormerk nr', 'Kleur', 'Ras', 'Geslag'])
    for i in range(11):
        sold.append([60 + i, 'Blou', 'Bonsmara', 'Koei'])
    book.save(here / 'beeste-2026.xlsx')


def english():
    """The same kinds of trouble with English headings, in a CSV with commas and with semicolons."""
    rows = ['Sample farm herd report,,,,,,', 'Made on 20 December 2026,,,,,,', '',
            'Animal ID,Sex,Breed,DOB,Group,Status,Remarks']
    for i in range(40):
        tag = {0: '0017', 1: '17', 5: '', 9: 'A-120'}.get(i, f'A-{110 + i}')
        kind = 'Heifer' if i % 8 == 0 else 'Cow'
        group = 'Group 1' if i < 22 else 'Weaners'
        status = 'Sold' if i % 10 == 7 else 'Active'
        note = '"Lame, left front"' if i == 3 else ''
        rows.append(f'{tag},{kind},Nguni,{1 + i % 27}/05/{2018 + i % 6},{group},{status},{note}')
    rows.append('Total,40,,,,,')
    (here / 'herd-report.csv').write_text('\r\n'.join(rows) + '\r\n', encoding='utf-8')
    small = ['Oormerk;Geslag;Opmerking', '0021;Koei;Sê vir dié eienaar', '0022;Bul;348,5 kg']
    (here / 'puntkomma.csv').write_bytes('\r\n'.join(small).encode('cp1252'))


def weights():
    """24 cattle with old weights in four columns, and a sheet with a row for each weighing. Six things in it
    are not clear: a column with only a month, one without a day, two odd weights, two weights for 17 on one
    day, and a tag that is not in the herd. It is the list of design round 27."""
    tags = ('0011 0014 17 0017 0019 0021 0023 0027 0029 0033 0034 0042 0104 0105 0106 0107 0108 0109 0110 '
            '0111 0112 0113 0114 0115').split()
    book = Workbook()
    herd = book.active
    herd.title = 'Beeste'
    herd.append(['Voorbeeldplaas, beeste 2026'])
    herd.append(['Oormerk nr', 'Speengewig', 'Gewig 12/11/2025', 'Gewig Mrt 2026', 'Gewig 20/06/2026', 'Geslag',
                 'Ras'])
    for i, tag in enumerate(tags):
        cow = i < 14 and tag != '17'
        kg = (395 if cow else 285) + i * 37 % 60 + i % 5
        last = {'0023': 3420, '0034': 43}.get(tag, kg + 31)
        herd.append([tag, None if cow else 176 + i * 13 % 34, kg, 'siek' if tag == '0029' else kg + 14, last,
                     'Koei' if cow else 'Vers', ['Bonsmara', 'Angus', 'Nguni'][i % 3]])
    weighings = book.create_sheet('Weeg 2024')
    weighings.append(['Nr', 'Datum', 'Kg'])
    for day, less in [(date(2024, 8, 14), 62), (date(2024, 12, 3), 40)]:
        for i, tag in enumerate(tags[:10]):
            kg = (395 if i < 14 and tag != '17' else 285) + i * 37 % 60 + i % 5 - less
            weighings.append([tag, day, 268 if tag == '17' and less == 62 else kg])
        if less == 62:
            weighings.append(['17', day, 286])
        weighings.append(['0061', day, 352 if less == 62 else 371])
    for row in weighings.iter_rows(min_row=2, min_col=2, max_col=2):
        row[0].number_format = 'dd/mm/yyyy'
    book.save(here / 'gewigte-2026.xlsx')


afrikaans()
english()
weights()
