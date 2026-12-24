---
title: Excel, Word and print
summary: One session comes out as an Excel file, a Word file or a printed A4 page, and all three say the same.
updated: 2026-12-24
---

# Excel, Word and print

## What it does

A finished session has three buttons at the bottom. While you are still busy, they are behind the three dots of the session.

![The three buttons](pictures/session-files-buttons.png)

- **Print** opens the phone's own print window, which shows the page first.
- **Word** makes a file with the same page, which can still be changed.
- **Excel** makes a list with one row for each animal and job, so that you can sort and add up.

The phone asks where to save a file. Afterwards the app says above the buttons what came of it: saved, not saved, or that something went wrong.

Here is the sample you approved on the left, then the page from the app, then its Word file.

![The approved sample, the printed page and the Word file](pictures/session-files-beside-samples.png)

With many cattle the headings stand again on every page. These are 100 cattle in two groups.

![100 cattle on four pages](pictures/session-files-100-cattle.png)

**Nothing is hidden.** Work that is left says "Not done" at the animal and also at the top. A skip, a correction or a dose that was taken back stands below the animal with its reason.

## Where to look

- `stockman/lib/output/report_table.dart` decides what stands on the page. Word and print both draw this, so to change a word on paper, change it here once.
- `session_pdf.dart`, `session_word.dart` and `session_excel.dart`, in the same folder, draw the three files.
- `stockman/lib/screens/work/session_files.dart` has the buttons.

## How it was tested

All tests of the app pass on the computer. 22 of them are new. One more test needs the online service and is skipped here. Among those:

- The rehearsal with 0017 and 17 from the design brief, with the same weights, dose, skip and reason in all three files. 0017 keeps its zeros in Excel.
- 100 cattle over several pages, and 1,000 cattle.
- Names such as Môreson, Hoë Kamp and Zoë.
- Saving and printing that work, are cancelled, or fail.

GitHub also opens the files with three other programs after every change and compares them with each other. Six faults were put in on purpose, and the tests caught all six.

**Not tried yet:** a real phone, a real printer, and Microsoft Word and Excel themselves. The Word file was opened in LibreOffice, a free program like it.

## What I decided

- **"Not done" stands where the sample had a dash.** A dash is easy to miss.
- **A group column comes in when a session has more than one group.** The sample had one group, so it didn't show this.
- **The batch stands behind a dose when more than one bottle was used.** With one bottle, the line on top already says it.
- **A reason stands exactly as it was saved.** The sample made the first letter small, but a reason can start with a name.
- **The app has no page of its own to look at first.** The design has one with a Send button. The phone's print window already shows the page, and sending is not part of this task.
- **A file is named after the group and the day,** such as "Group 1, 4 January 2027.docx".
- **The page uses the letters that every PDF reader has.** They know é, ê, ë and ô. A sign they lack, such as a small picture in a reason, prints as a question mark. Word and Excel keep it.

## Still open

- Print on a real printer, and open the files in Word and Excel on a phone.
- When a printer takes longer than ten minutes, the app says "Not printed", although it may still come out. That limit is in the package that prints.
- Two sessions of the same group on one day get the same file name. The phone should then ask or add a number. A phone must show that.
