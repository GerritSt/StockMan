/// The legacy server has separate writes. Once an ID is known, a failed
/// child request must not send the operator back through animal creation.
typedef RegistrationResult = ({
  String cattleId,
  bool weightUnconfirmed,
  int documentsUnconfirmed,
});

Future<RegistrationResult> registerAnimal({
  required Future<String> Function() create,
  Future<void> Function(String id)? saveWeight,
  required List<Future<void> Function(String id)> documents,
}) async {
  final id = await create();
  if (id.isEmpty) throw StateError('Missing registration receipt');
  var weightUnconfirmed = false;
  if (saveWeight != null) {
    try {
      await saveWeight(id);
    } catch (_) {
      weightUnconfirmed = true;
    }
  }
  var documentsUnconfirmed = 0;
  for (final save in documents) {
    try {
      await save(id);
    } catch (_) {
      documentsUnconfirmed++;
    }
  }
  return (
    cattleId: id,
    weightUnconfirmed: weightUnconfirmed,
    documentsUnconfirmed: documentsUnconfirmed,
  );
}
