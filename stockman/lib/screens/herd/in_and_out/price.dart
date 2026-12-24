/// A price as the farmer types it, such as 14 500, R14500 or 14500,50, in whole cents. Null when it can't be
/// read.
int? centsOf(String typed) {
  final number = typed.replaceAll(RegExp(r'[\sRr]'), '').replaceFirst(',', '.');
  final parts = RegExp(r'^(\d{1,8})(?:\.(\d{1,2}))?$').firstMatch(number);
  if (parts == null) return null;
  final cents = int.parse(parts[1]!) * 100 + int.parse((parts[2] ?? '').padRight(2, '0'));
  return cents == 0 ? null : cents;
}
