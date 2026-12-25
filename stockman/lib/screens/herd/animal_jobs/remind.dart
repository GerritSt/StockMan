import 'package:flutter/material.dart' hide FormField;

import '../../../farm/attention.dart';
import '../../../farm/record.dart';
import '../../../words/words.dart';
import '../../farm_scope.dart';
import '../../look/choices.dart';
import '../../look/form_rows.dart';
import '../../words/day_words.dart';
import 'job_form.dart';

/// Sets a reminder for one animal, in the farmer's own words.
class RemindForm extends StatefulWidget {
  const RemindForm(this.card, {super.key});

  final OnCard card;

  @override
  State<RemindForm> createState() => _RemindFormState();
}

class _RemindFormState extends State<RemindForm> {
  final _words = TextEditingController();
  late final _today = FarmScope.of(context).book.today;
  late Moment? _from = (on: _today, time: null);

  @override
  void dispose() {
    _words.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final card = widget.card, from = _from!;
    final record = await FarmScope.of(
      context,
    ).book.remind(card.animal.id, _words.text, on: from.on, time: from.time);
    if (mounted) {
      card.onSaved(
        record,
        tr('Reminder for {who} {when}', {'who': card.who, 'when': fromWords(from, today: _today)}),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // An animal has one reminder. A new one takes its place, so that must not come as a surprise.
    final old = FarmScope.of(context).farm.waiting(widget.card.animal.id, Waits.reminder);
    return ListenableBuilder(
      listenable: _words,
      builder: (context, _) => JobForm(
        widget.card,
        title: tr('Remind me'),
        filledIn: _words.text.trim().isNotEmpty,
        missing: _words.text.trim().isEmpty
            ? tr('Type what to remember')
            : _from == null
            ? tr('Choose the day')
            : null,
        button: tr('Remind me {when}', {'when': _from == null ? '' : fromWords(_from!, today: _today)}),
        onSave: _save,
        children: [
          FormField(
            tr('Remember'),
            _words,
            hint: tr('What to remember?'),
            most: 50,
            warning: old == null ? null : tr('This takes the place of: {words}', {'words': old.words}),
          ),
          FormLine(
            tr('From'),
            child: PickMoment(today: _today, withToday: true, onPicked: (from) => _set(from)),
          ),
        ],
      ),
    );
  }

  void _set(Moment? from) => setState(() => _from = from);
}

/// The day from which something is asked, and a time such as 14:30 when the farmer gave one.
typedef Moment = ({Day on, String? time});

/// today, tomorrow, or on 29 Dec at 14:30.
String fromWords(Moment from, {required Day today}) {
  final day = dayWords(from.on, today: today);
  final on = from.on.daysUntil(today).abs() <= 1 ? day.toLowerCase() : tr('on {day}', {'day': day});
  return from.time == null ? on : tr('{on} at {time}', {'on': on, 'time': from.time});
}

/// Picks when to be reminded: after some days, or on a day and time of the farmer's own.
class PickMoment extends StatefulWidget {
  const PickMoment({super.key, required this.today, this.withToday = false, required this.onPicked});

  final Day today;

  /// Offers today as well, and starts with it.
  final bool withToday;

  /// Gives null while the day is still to be chosen.
  final ValueChanged<Moment?> onPicked;

  @override
  State<PickMoment> createState() => _PickMomentState();
}

class _PickMomentState extends State<PickMoment> {
  static const _own = -1;

  late int? _days = widget.withToday ? 0 : null;
  Day? _day;
  TimeOfDay? _time;

  void _pick(int days) {
    setState(() => _days = days);
    days == _own ? _tellOwn() : widget.onPicked((on: widget.today.plus(days), time: null));
  }

  void _tellOwn() => widget.onPicked(_day == null ? null : (on: _day!, time: _timeWords));

  /// Always with 24 hours, as everywhere in the app.
  String? get _timeWords => switch (_time) {
    TimeOfDay(:final hour, :final minute) => '${'$hour'.padLeft(2, '0')}:${'$minute'.padLeft(2, '0')}',
    null => null,
  };

  Future<void> _pickDay() async {
    final first = DateTime.parse(widget.today.text);
    final picked = await showDatePicker(
      context: context,
      initialDate: _day == null ? first : DateTime.parse(_day!.text),
      firstDate: first,
      lastDate: DateTime.parse(widget.today.plus(2 * 365).text),
    );
    if (picked == null || !mounted) return;
    setState(() => _day = Day.of(picked));
    _tellOwn();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 8, minute: 0),
      builder: (context, clock) =>
          MediaQuery(data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true), child: clock!),
    );
    if (picked == null || !mounted) return;
    setState(() => _time = picked);
    _tellOwn();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      Choices<int>(
        {
          if (widget.withToday) 0: tr('Today'),
          1: tr('1 day'),
          3: tr('3 days'),
          7: tr('7 days'),
          _own: tr('Custom'),
        },
        inRow: widget.withToday ? 3 : 4,
        picked: _days,
        onPicked: _pick,
      ),
      if (_days == _own)
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _pickDay,
                child: Text(_day == null ? tr('Day') : dayWords(_day!, today: widget.today)),
              ),
            ),
            Expanded(
              child: OutlinedButton(onPressed: _pickTime, child: Text(_timeWords ?? tr('Time'))),
            ),
          ],
        ),
    ],
  );
}
