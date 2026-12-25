import '../record.dart';
import 'job.dart';
import 'once.dart';

/// The registered mark of the farm, burnt into the skin or tattooed in the ear. It is typed once for a
/// session, and every animal keeps the mark that it got.
class Brand extends OnceJob {
  const Brand();

  static const mark = 'mark', tattoo = 'tattoo';

  @override
  String get id => 'brand';

  @override
  List<Part> get parts => const [Part(mark, Asks.mark)];

  @override
  Object? result(Data data) => data;
}

/// Such as KB3, as a brand or as a tattoo.
class Mark {
  const Mark._(this.text, {required this.tattoo});

  /// Null when it is empty or has more than three letters or symbols.
  static Mark? typed(String text, {required bool tattoo}) {
    final mark = text.trim().toUpperCase();
    return mark.isEmpty || mark.runes.length > longest ? null : Mark._(mark, tattoo: tattoo);
  }

  Mark.fromData(Data data) : text = data[Brand.mark] as String, tattoo = data[Brand.tattoo] == true;

  /// A mark in South Africa has no more letters or symbols than this.
  static const longest = 3;

  final String text;
  final bool tattoo;

  Data toData() => {Brand.mark: text, if (tattoo) Brand.tattoo: true};

  @override
  bool operator ==(Object other) => other is Mark && other.text == text && other.tattoo == tattoo;

  @override
  int get hashCode => Object.hash(text, tattoo);
}
