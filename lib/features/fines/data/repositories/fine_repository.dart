import 'package:hive/hive.dart';

import '../../domain/entities/fine.dart';
import '../models/fine_model.dart';

class FineRepository {
  const FineRepository(this._box);

  final Box _box;

  List<Fine> getAll() {
    final fines = _box.values
        .map((value) => FineModel.fromMap(_readMap(value)))
        .toList();
    fines.sort((a, b) => b.date.compareTo(a.date));
    return fines;
  }

  List<Fine> getByMember(String memberId) {
    return getAll().where((fine) => fine.memberId == memberId).toList();
  }

  List<Fine> getByMeeting(String meetingId) {
    return getAll().where((fine) => fine.meetingId == meetingId).toList();
  }

  Future<void> save(Fine fine) {
    return _box.put(fine.id, FineModel.fromEntity(fine).toMap());
  }

  Future<void> saveAll(List<Fine> fines) async {
    await _box.putAll({
      for (final fine in fines) fine.id: FineModel.fromEntity(fine).toMap(),
    });
  }

  Future<void> delete(String fineId) {
    return _box.delete(fineId);
  }

  Future<void> deleteByMeeting(String meetingId) async {
    final ids = getByMeeting(meetingId).map((fine) => fine.id);
    await Future.wait(ids.map(_box.delete));
  }

  Future<void> deleteByMember(String memberId) async {
    final ids = getByMember(memberId).map((fine) => fine.id);
    await Future.wait(ids.map(_box.delete));
  }

  Map<String, dynamic> _readMap(Object? value) {
    return Map<String, dynamic>.from(value as Map);
  }
}
