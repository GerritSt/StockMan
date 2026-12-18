import '../models/cattle_profile.dart';
import '../models/farmer_profile.dart';
import '../providers/cattle_db_service.dart';
import '../providers/farmer_db_service.dart';

/// Only identifiers supplied by today's backend. Do not substitute a user ID
/// for a business ID when moving to the membership model.
typedef HerdScope = ({String userId, String farmId, String campId});

typedef HerdLocation = ({HerdScope scope, String label});

/// All herd reads use the same scope. Tests inject functions without a login.
class HerdRepository {
  const HerdRepository({required this.farmsFor, required this.cattleFor});

  factory HerdRepository.legacy() => HerdRepository(
        farmsFor: (userId) => FarmerDbService().getFarms(userId),
        cattleFor: (scope) => CattleDbService().getCattle(
          farmId: scope.farmId,
          campId: scope.campId,
        ),
      );

  final Future<List<Farm>> Function(String) farmsFor;
  final Future<List<Cattle>> Function(HerdScope) cattleFor;

  Future<List<HerdLocation>> locations(String userId) async {
    if (userId.trim().isEmpty) throw ArgumentError('Missing user');
    final seen = <HerdScope>{};
    final result = <HerdLocation>[];
    for (final farm in await farmsFor(userId)) {
      for (final camp in farm.camps) {
        final scope = (userId: userId, farmId: farm.id, campId: camp.id);
        if (farm.id.trim().isEmpty ||
            camp.id.trim().isEmpty ||
            !seen.add(scope)) {
          throw const FormatException('Invalid farm or camp identity');
        }
        result.add((scope: scope, label: '${farm.name} / ${camp.name}'));
      }
    }
    return List.unmodifiable(result);
  }

  Future<Map<String, Cattle>> herd(HerdScope scope) async {
    final result = <String, Cattle>{};
    for (final animal in await cattleFor(scope)) {
      if (animal.farmId != scope.farmId ||
          animal.campId != scope.campId ||
          animal.id.trim().isEmpty ||
          result.containsKey(animal.id)) {
        throw const FormatException('Invalid or ambiguous herd response');
      }
      result[animal.id] = animal;
    }
    return Map.unmodifiable(result);
  }
}
