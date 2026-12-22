import 'package:uuid/uuid.dart';

import '../../models/cattle_profile.dart';
import 'journal.dart';

typedef Data = Map<String, dynamic>;
typedef CampOption = ({
  String farmId,
  String campId,
  String label,
  Future<List<Cattle>> Function() load,
});
typedef Camps = Future<List<CampOption>> Function();

enum InputKind { weight, vaccination, confirmation, choice, note }

/// The one way a stored weight is written, on Save and everywhere after it.
String weightText(int grams) {
  final kg = grams / 1000;
  return '${grams % 1000 == 0 ? grams ~/ 1000 : kg} kg';
}

String _required(String value, String message) {
  if (value.trim().isEmpty) throw FormatException(message);
  return value.trim();
}

class Activity {
  Activity(
    this.id,
    this.title,
    this.kind, {
    this.version = 1,
    List<String> choices = const [],
  }) : choices = List.unmodifiable(choices) {
    _required(id, 'Missing activity identity.');
    _required(title, 'Name the activity.');
    if (version < 1 || title.length > 60) {
      throw const FormatException('Check the activity name and version.');
    }
    if (kind == InputKind.choice &&
        (choices.length < 2 ||
            choices.any((c) => c.trim().isEmpty) ||
            choices.map((c) => c.trim().toLowerCase()).toSet().length !=
                choices.length)) {
      throw const FormatException('Enter two or more distinct choices.');
    }
  }

  final String id;
  final String title;
  final InputKind kind;
  final int version;
  final List<String> choices;

  factory Activity.read(Data d) => Activity(
    d['id'],
    d['title'],
    InputKind.values.byName(d['kind']),
    version: d['version'],
    choices: List<String>.from(d['choices']),
  );

  Data get data => {
    'id': id,
    'title': title,
    'version': version,
    'kind': kind.name,
    'choices': choices,
  };

  Object parse(String input) {
    switch (kind) {
      case InputKind.weight:
        final value = input.trim().replaceAll(',', '.');
        if (!RegExp(r'^\d{1,6}(\.\d{1,3})?$').hasMatch(value) ||
            double.parse(value) <= 0) {
          throw const FormatException(
            'Enter positive kg with up to three decimals.',
          );
        }
        return (double.parse(value) * 1000).round();
      case InputKind.vaccination:
      case InputKind.confirmation:
        if (input != 'confirmed') {
          throw const FormatException('Confirm the action.');
        }
        return true;
      case InputKind.choice:
        if (!choices.contains(input)) {
          throw const FormatException('Choose a result.');
        }
        return input;
      case InputKind.note:
        return _required(input, 'Enter an observation.');
    }
  }
}

class ActivityJob {
  ActivityJob(this.definition, {this.product = '', this.batch = ''}) {
    if (definition.kind == InputKind.vaccination) {
      _required(product, 'Enter the vaccine product.');
      _required(batch, 'Enter the batch.');
    }
  }

  final Activity definition;
  final String product, batch;
  String get id => definition.id; // Unique within a session.
  Data get data => {
    'definition': definition.data,
    'product': product,
    'batch': batch,
  };
  factory ActivityJob.read(Data d) => ActivityJob(
    Activity.read(d['definition']),
    product: d['product'],
    batch: d['batch'],
  );
}

class Entry {
  Entry._(
    this.id,
    this.sequence,
    this.animal,
    this.job,
    this.at,
    this.value,
    this.skip,
    this.reason,
    this.previous,
  );
  final String id, animal, job, skip, reason;
  // Position in this device's journal. Corrections keep the original's place
  // in the animal timeline even when two sessions overlap.
  final int sequence;
  final String? previous;
  final DateTime at;
  final Object? value;
  bool get skipped => skip.isNotEmpty;
  String get label {
    if (skipped) return 'Skipped · $skip';
    if (value is int) return weightText(value as int);
    return value == true ? 'Confirmed' : value.toString();
  }
}

class FieldSession {
  FieldSession._(
    this.id,
    this.started,
    this.farmId,
    this.campId,
    this.label,
    List<Cattle> list,
    List<ActivityJob> selected,
  ) : animals = Map.unmodifiable({for (final a in list) a.id: a}),
      jobs = Map.unmodifiable({for (final j in selected) j.id: j}) {
    if (farmId.trim().isEmpty ||
        campId.trim().isEmpty ||
        list.isEmpty ||
        list.length != animals.length ||
        selected.isEmpty ||
        jobs.length != selected.length ||
        list.any(
          (a) =>
              a.farmId != farmId ||
              a.campId != campId ||
              a.id.trim().isEmpty ||
              a.tagNumber.trim().isEmpty,
        )) {
      throw const FormatException(
        'Confirm distinct activities and tagged animals in this camp.',
      );
    }
  }

  final String id, farmId, campId, label;
  final DateTime started;
  final Map<String, Cattle> animals;
  final Map<String, ActivityJob> jobs;
  final _entries = <(String, String), Entry>{};
  final _history = <Entry>[];
  DateTime? _finished;
  bool get closed => _finished != null;
  Iterable<Entry> get history => _history.reversed;
  Entry? result(String animal, String job) => _entries[(animal, job)];
  int left(String animal) =>
      jobs.keys.where((j) => result(animal, j) == null).length;
  int get outstanding => animals.keys.where((a) => left(a) > 0).length;
  int get skipped => _entries.values.where((e) => e.skipped).length;

  ({int done, int skipped, int left}) totals(String job) {
    final entries = _entries.values.where((e) => e.job == job);
    final count = entries.length;
    final skips = entries.where((e) => e.skipped).length;
    return (done: count - skips, skipped: skips, left: animals.length - count);
  }

  void Function() _prepare(Data d) {
    if (closed) throw const FormatException('Session already finished.');
    final at = DateTime.parse(d['at']);
    if (d['op'] == 'finish') {
      if (outstanding != 0) {
        throw const FormatException('Check outstanding cattle first.');
      }
      return () => _finished = at;
    }
    final String a = d['animal'], j = d['job'];
    final task = jobs[j];
    if (task == null || !animals.containsKey(a)) {
      throw const FormatException('Outside this session.');
    }
    final prior = result(a, j);
    final String reason = d['reason'], skip = d['skip'], raw = d['raw'];
    if (d['previous'] != prior?.id ||
        (prior != null && reason.trim().isEmpty)) {
      throw const FormatException(
        'Review the latest record and give a correction reason.',
      );
    }
    if (skip.isNotEmpty && (skip.trim().isEmpty || raw.isNotEmpty)) {
      throw const FormatException(
        'Give a reason for the skip instead of a result.',
      );
    }
    final value = skip.isEmpty ? task.definition.parse(raw) : null;
    final e = Entry._(
      d['id'],
      d['seq'],
      a,
      j,
      at,
      value,
      skip,
      reason,
      prior?.id,
    );
    return () {
      _entries[(a, j)] = e;
      _history.add(e);
    };
  }
}

/// One signed-in account and one writer. Validation precedes the durable append.
/// Applying an event uses only the validated objects constructed before the write.
class ActivityBook {
  ActivityBook._(this.owner, this._journal);
  static const _uuid = Uuid();
  final String owner;
  final ActivityJournal _journal;
  bool _writing = false;
  final _templates = {
    'weight': Activity('weight', 'Weigh', InputKind.weight),
    'vaccine': Activity('vaccine', 'Vaccinate', InputKind.vaccination),
    'tag': Activity(
      'tag',
      'Check ear tags',
      InputKind.choice,
      choices: ['Readable', 'Replace tag'],
    ),
  };
  final _sessions = <String, FieldSession>{};
  final _seen = <String>{};
  Iterable<Activity> get templates => _templates.values;
  Iterable<FieldSession> get sessions => _sessions.values.toList().reversed;

  static Future<ActivityBook> open(
    String owner,
    ActivityJournal journal,
  ) async {
    _required(owner, 'Sign in first.');
    final book = ActivityBook._(owner, journal);
    for (final d in await journal.read()) {
      book._prepare(d)();
    }
    return book;
  }

  Future<void> saveTemplate(
    String title,
    InputKind kind,
    List<String> choices, {
    Activity? editing,
  }) async {
    final template = Activity(
      editing?.id ?? _uuid.v4(),
      title.trim(),
      kind,
      version: (editing?.version ?? 0) + 1,
      choices: choices,
    );
    await _write({'op': 'template', 'template': template.data});
  }

  Future<FieldSession> start(
    CampOption camp,
    List<Cattle> list,
    List<ActivityJob> jobs,
  ) async {
    final id = _uuid.v4();
    await _write({
      'op': 'start',
      'session': id,
      'label': camp.label,
      'farm': camp.farmId,
      'camp': camp.campId,
      'jobs': jobs.map((j) => j.data).toList(),
      'animals': [
        for (final a in list)
          {
            'id': a.id,
            'tag_number': a.tagNumber,
            'tag_colour': a.tagColour,
            'group_name': a.groupName,
            if (a.sex != null) 'sex': a.sex,
            if (a.breed != null) 'breed': a.breed,
            'farm_id': a.farmId,
            'camp_id': a.campId,
          },
      ],
    });
    return _sessions[id]!;
  }

  Future<void> record(
    String session,
    String animal,
    String job, {
    String raw = '',
    String skip = '',
    String? previous,
    String reason = '',
  }) => _write({
    'op': 'record',
    'session': session,
    'animal': animal,
    'job': job,
    'raw': raw,
    'skip': skip,
    'previous': previous,
    'reason': reason.trim(),
  });

  Future<void> finish(String session) =>
      _write({'op': 'finish', 'session': session});

  Future<void> _write(Data action) async {
    if (_writing) throw StateError('Another record is saving.');
    _writing = true;
    try {
      final d = {
        ...action,
        'schema': 1,
        'owner': owner,
        'id': _uuid.v4(),
        'at': DateTime.now().toUtc().toIso8601String(),
        'seq': _seen.length,
      };
      final apply = _prepare(d);
      await _journal.append(d);
      apply();
    } finally {
      _writing = false;
    }
  }

  void Function() _prepare(Data d) {
    final String id = d['id'];
    if (d['owner'] != owner ||
        d['schema'] != 1 ||
        d['seq'] != _seen.length ||
        _seen.contains(id)) {
      throw const FormatException('Unexpected journal record.');
    }
    late final void Function() apply;
    switch (d['op']) {
      case 'template':
        final t = Activity.read(d['template']);
        final prior = _templates[t.id];
        if ((prior?.version ?? 0) + 1 != t.version ||
            (prior != null && prior.kind != t.kind) ||
            (prior == null &&
                [InputKind.weight, InputKind.vaccination].contains(t.kind)) ||
            templates.any(
              (o) =>
                  o.id != t.id &&
                  o.title.toLowerCase() == t.title.toLowerCase(),
            )) {
          throw const FormatException(
            'Use a unique title and keep the original record type.',
          );
        }
        apply = () => _templates[t.id] = t;
      case 'start':
        final s = FieldSession._(
          d['session'],
          DateTime.parse(d['at']),
          d['farm'],
          d['camp'],
          d['label'],
          (d['animals'] as List).map((a) => Cattle.fromJson(a)).toList(),
          (d['jobs'] as List).map((j) => ActivityJob.read(j)).toList(),
        );
        if (_sessions.containsKey(s.id) ||
            s.jobs.values.any((j) {
              final t = _templates[j.id];
              return t == null ||
                  t.version != j.definition.version ||
                  t.kind != j.definition.kind ||
                  t.title != j.definition.title ||
                  t.choices.length != j.definition.choices.length ||
                  t.choices.asMap().entries.any(
                    (c) => j.definition.choices[c.key] != c.value,
                  );
            })) {
          throw const FormatException('Check the selected template versions.');
        }
        apply = () => _sessions[s.id] = s;
      case 'record':
      case 'finish':
        final s = _sessions[d['session']];
        if (s == null) throw const FormatException('Session not found.');
        apply = s._prepare(d);
      default:
        throw const FormatException('Unsupported activity record.');
    }
    return () {
      apply();
      _seen.add(id);
    };
  }
}
