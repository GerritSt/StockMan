// The 17 common jobs of docs/design/common-activities.md in one shape.
import 'farm.dart';

List<Change> slaughter(List<String> about, Data d) => [
  if (d['until'] != null)
    for (final a in about) Change(a, 'noSlaughterUntil', d['until']),
];
List<Change> joins(List<String> about, Data d) => [
  for (final a in about) ...[
    Change(a, 'joined', d['how']),
    Change(a, 'tag', (d['tags'] as Map)[a]),
    Change(a, 'group', d['group']),
  ],
];
List<Change> leaves(List<String> about, Data d) => [for (final a in about) Change(a, 'left', d['how'])];
List<Change> remind(List<String> about, Data d) => [
  if (d['again'] != null)
    for (final a in about) Change(a, 'due', d['again']),
];

const jobs = [
  Job('weigh', ['kg']),
  Job('vaccinate', ['bottle', 'until'], changes: slaughter, ownStep: true),
  Job('ear-tags', ['state']),
  Job('condition', ['score']),
  Job('pregnancy', ['result', 'month'], changes: _calf),
  Job('inspect', ['part', 'result', 'note', 'again'], changes: remind),
  Job('deworm', ['bottle', 'ml', 'until'], changes: slaughter, ownStep: true),
  Job('treat', ['problem', 'bottle', 'ml', 'until', 'again'], changes: _treat, ownStep: true),
  Job('dip', ['product', 'until'], changes: slaughter, ownStep: true),
  Job('birth', ['mother', 'tags', 'group', 'how'], changes: joins),
  Job('death', ['cause', 'how'], changes: leaves),
  Job('buy', ['seller', 'tags', 'group', 'how'], changes: joins),
  Job('sell', ['buyer', 'price', 'how'], changes: leaves),
  Job('move', ['camp', 'group'], changes: _move),
  Job('count', ['seen']),
  Job('new-tag', ['tag'], changes: _tag),
  Job('missing', ['last-seen', 'case'], changes: _missing),
];
List<Change> _calf(List<String> about, Data d) => [for (final a in about) Change(a, 'inCalf', d['result'] == 'yes')];
List<Change> _treat(List<String> about, Data d) => [...slaughter(about, d), ...remind(about, d)];
List<Change> _move(List<String> about, Data d) => [
  for (final a in about) d['camp'] != null ? Change(a, 'camp', d['camp']) : Change(a, 'group', d['group']),
];
List<Change> _tag(List<String> about, Data d) => [Change(about.single, 'tag', d['tag'])];
List<Change> _missing(List<String> about, Data d) => [for (final a in about) Change(a, 'missing', true)];
