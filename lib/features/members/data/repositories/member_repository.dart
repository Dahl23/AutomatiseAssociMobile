import 'package:hive/hive.dart';

import '../../domain/entities/member.dart';
import '../models/member_model.dart';

class MemberRepository {
  const MemberRepository(this._box);

  final Box _box;

  List<Member> getAll() {
    final members = _box.values
        .map((value) => MemberModel.fromMap(_readMap(value)))
        .toList();
    members.sort(
      (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );
    return members;
  }

  Future<void> save(Member member) {
    return _box.put(member.id, MemberModel.fromEntity(member).toMap());
  }

  Future<void> delete(String memberId) {
    return _box.delete(memberId);
  }

  Map<String, dynamic> _readMap(Object? value) {
    return Map<String, dynamic>.from(value as Map);
  }
}
