/// Reads the text files inside an Excel file, one part at a time and without building a tree.
///
/// Only what Excel writes is needed: tags, attributes and text. A prefix such as `x:` is taken off.
Iterable<XmlPart> xmlParts(String xml) sync* {
  for (var at = 0; at < xml.length;) {
    final open = xml.indexOf('<', at);
    if (open < 0) break;
    if (open > at) yield XmlText(_decoded(xml.substring(at, open)));
    if (xml.startsWith('<![CDATA[', open)) {
      final end = _after(xml, ']]>', open);
      yield XmlText(xml.substring(open + 9, end - 3));
      at = end;
    } else if (xml.startsWith('<!--', open)) {
      at = _after(xml, '-->', open);
    } else {
      final end = _after(xml, '>', open);
      final inside = xml.substring(open + 1, end - 1);
      at = end;
      if (inside.startsWith('?') || inside.startsWith('!')) continue;
      if (inside.startsWith('/')) {
        yield XmlEnd(_name(inside.substring(1).trim()));
        continue;
      }
      final closed = inside.endsWith('/');
      final body = closed ? inside.substring(0, inside.length - 1) : inside;
      final space = body.indexOf(_space), name = _name(space < 0 ? body : body.substring(0, space));
      yield XmlStart(name, space < 0 ? '' : body.substring(space));
      if (closed) yield XmlEnd(name);
    }
  }
}

sealed class XmlPart {
  const XmlPart();
}

class XmlStart extends XmlPart {
  const XmlStart(this.name, this._attributes);

  final String name, _attributes;

  /// The value of an attribute, also when it is written with a prefix. Null when it isn't there.
  String? operator [](String attribute) {
    for (final match in _attribute.allMatches(_attributes)) {
      if (_name(match[1]!) == attribute) return _decoded(match[2] ?? match[3]!);
    }
    return null;
  }
}

class XmlEnd extends XmlPart {
  const XmlEnd(this.name);

  final String name;
}

class XmlText extends XmlPart {
  const XmlText(this.text);

  final String text;
}

final _space = RegExp(r'\s');
final _attribute = RegExp(r'''([\w:.-]+)\s*=\s*(?:"([^"]*)"|'([^']*)')''');
final _entity = RegExp(r'&(#x[0-9a-fA-F]+|#\d+|\w+);');

String _name(String name) => name.substring(name.indexOf(':') + 1);

int _after(String xml, String what, int from) {
  final at = xml.indexOf(what, from);
  if (at < 0) throw const FormatException('A tag is not closed.');
  return at + what.length;
}

String _decoded(String text) => !text.contains('&')
    ? text
    : text.replaceAllMapped(_entity, (match) {
        final name = match[1]!;
        if (name.startsWith('#x')) return String.fromCharCode(int.parse(name.substring(2), radix: 16));
        if (name.startsWith('#')) return String.fromCharCode(int.parse(name.substring(1)));
        return const {'amp': '&', 'lt': '<', 'gt': '>', 'quot': '"', 'apos': "'"}[name] ?? match[0]!;
      });
