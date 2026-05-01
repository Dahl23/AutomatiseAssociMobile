import 'package:hive/hive.dart';

import '../../domain/entities/contribution.dart';
import '../models/contribution_model.dart';

class ContributionRepository {
  const ContributionRepository(this._box);

  final Box _box;

  List<Contribution> getAll() {
    final contributions = _box.values
        .map((value) => ContributionModel.fromMap(_readMap(value)))
        .toList();
    contributions.sort((a, b) => b.date.compareTo(a.date));
    return contributions;
  }

  List<Contribution> getByMember(String memberId) {
    return getAll()
        .where((contribution) => contribution.memberId == memberId)
        .toList();
  }

  Future<void> save(Contribution contribution) {
    return _box.put(
      contribution.id,
      ContributionModel.fromEntity(contribution).toMap(),
    );
  }

  Future<void> delete(String contributionId) {
    return _box.delete(contributionId);
  }

  Future<void> deleteByMember(String memberId) async {
    final ids = getByMember(memberId).map((contribution) => contribution.id);
    await Future.wait(ids.map(_box.delete));
  }

  Map<String, dynamic> _readMap(Object? value) {
    return Map<String, dynamic>.from(value as Map);
  }
}
