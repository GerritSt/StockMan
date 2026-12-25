import '../../farm/record.dart';
import '../../output/farm_file.dart';
import '../../output/file_choice.dart';
import 'day_words.dart';

/// Such as "Sample Farm, 25 Dec 2026". A farm can have a sign in its name that a file can't have.
String fileName(String farm, Day today) =>
    '$farm, ${dayWords(today, today: const Day('0001-01-01'))}'.replaceAll(RegExp(r'[\\/:*?"<>|]'), '-');

/// What is in the file, such as "4 sheets, with everything in it" or "3 sheets, without Medicine, 2 columns
/// left out". So nothing is ever missing without a word.
String fileSays(FileChoice choice, List<FileSheet> sheets) {
  final inIt = sheets.where(choice.hasSheet).toList();
  final gone = [
    for (final sheet in sheets)
      if (!choice.hasSheet(sheet)) sheet.name,
  ];
  final leftOut = [for (final sheet in inIt) ...choice.columnsOf(sheet).where((one) => !one.isIn)].length;
  return [
    inIt.length == 1 ? '1 sheet' : '${inIt.length} sheets',
    if (gone.isNotEmpty) 'without ${gone.join(' and ')}',
    if (leftOut > 0) leftOut == 1 ? '1 column left out' : '$leftOut columns left out',
    if (gone.isEmpty && leftOut == 0) 'with everything in it',
  ].join(', ');
}
