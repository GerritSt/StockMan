import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Each folder in lib may only use these others. The reasons are in docs/plans/stages/2-field-mvp/mvp-code-design.md.
const mayUse = {
  'words': <String>{},
  'farm': <String>{},
  'account': <String>{},
  'storage': {'farm'},
  'output': {'farm', 'words'},
  'input': {'farm'},
  'sharing': {'farm', 'storage'},
  'screens': {'words', 'farm', 'account', 'storage', 'input', 'output', 'sharing'},
};

/// Packages and parts of Dart that only one folder needs.
const packages = {
  'words': <String>{},
  'farm': {'dart:async', 'dart:convert', 'dart:math', 'dart:typed_data'},
  'account': {
    'dart:async',
    'dart:convert',
    'dart:io',
    'package:supabase_flutter/',
    'package:path_provider/',
    // Only for phone_browser.dart, which opens the page of Google.
    'package:app_links/',
    'package:flutter/services.dart',
    'package:flutter/widgets.dart',
    'package:url_launcher/',
  },
  'storage': {'dart:async', 'dart:convert', 'dart:io', 'dart:typed_data'},
  'output': {'dart:convert', 'dart:typed_data', 'package:archive/', 'package:pdf/'},
  'input': {'dart:convert', 'package:archive/'},
  'sharing': {'dart:async', 'dart:convert', 'package:supabase_flutter/'},
  'screens': {
    'dart:async',
    'dart:math',
    'dart:typed_data',
    'package:flutter/',
    // Only for app.dart, which gives the calendar and the clock their Afrikaans.
    'package:flutter_localizations/',
    'package:image_picker/',
    'package:printing/',
  },
};

/// What is wrong with one file, or nothing.
List<String> problemsOf(String path, String code) {
  final folder = path.split('/').first;
  final wrong = <String>[];
  for (final match in RegExp(r'''^(?:import|export) '([^']+)''', multiLine: true).allMatches(code)) {
    final used = match[1]!;
    if (used.startsWith('dart:') || used.startsWith('package:')) {
      if (!packages[folder]!.any(used.startsWith)) wrong.add('$path uses $used');
    } else {
      final other = Uri.parse(path).resolve(used).path.split('/').first;
      if (other != folder && !mayUse[folder]!.contains(other)) wrong.add('$path uses $other/');
    }
  }
  if (folder == 'farm' && RegExp(r'DateTime\.now|Random\(').hasMatch(code)) {
    wrong.add('$path looks at the clock or makes something at random. Get it from the farm book.');
  }
  return wrong;
}

void main() {
  test('no folder uses one that it may not', () {
    final files = Directory('lib').listSync(recursive: true).whereType<File>();
    final wrong = [
      for (final file in files)
        if (!file.path.endsWith('main.dart') && file.path.endsWith('.dart'))
          ...problemsOf(file.path.replaceAll(r'\', '/').substring(4), file.readAsStringSync()),
    ];
    expect(wrong, isEmpty);
  });

  test('the test itself notices a wrong import', () {
    expect(problemsOf('farm/farm.dart', "import 'package:flutter/material.dart';"), hasLength(1));
    expect(problemsOf('farm/jobs/weigh.dart', "import '../../storage/phone_file.dart';"), hasLength(1));
    expect(problemsOf('farm/farm.dart', 'final now = DateTime.now();'), hasLength(1));
    expect(problemsOf('output/excel.dart', "import '../screens/app.dart';"), hasLength(1));
    expect(problemsOf('screens/work/work_page.dart', "import '../../farm/farm.dart';"), isEmpty);
  });
}
