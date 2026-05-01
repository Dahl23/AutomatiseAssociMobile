import 'package:hive/hive.dart';

import '../../domain/entities/attendance.dart';
import '../models/attendance_model.dart';

class AttendanceRepository {
  const AttendanceRepository(this._box);

  final Box _box;

  List<Attendance> getAll() {
    final attendances = _box.values
        .map((value) => AttendanceModel.fromMap(_readMap(value)))
        .toList();
    attendances.sort((a, b) => a.memberId.compareTo(b.memberId));
    return attendances;
  }

  List<Attendance> getByMeeting(String meetingId) {
    return getAll()
        .where((attendance) => attendance.meetingId == meetingId)
        .toList();
  }

  List<Attendance> getByMember(String memberId) {
    return getAll()
        .where((attendance) => attendance.memberId == memberId)
        .toList();
  }

  Future<void> save(Attendance attendance) {
    return _box.put(
      attendance.id,
      AttendanceModel.fromEntity(attendance).toMap(),
    );
  }

  Future<void> saveAll(List<Attendance> attendances) async {
    await _box.putAll({
      for (final attendance in attendances)
        attendance.id: AttendanceModel.fromEntity(attendance).toMap(),
    });
  }

  Future<void> delete(String attendanceId) {
    return _box.delete(attendanceId);
  }

  Future<void> deleteByMeeting(String meetingId) async {
    final ids = getByMeeting(meetingId).map((attendance) => attendance.id);
    await Future.wait(ids.map(_box.delete));
  }

  Future<void> deleteByMember(String memberId) async {
    final ids = getByMember(memberId).map((attendance) => attendance.id);
    await Future.wait(ids.map(_box.delete));
  }

  Map<String, dynamic> _readMap(Object? value) {
    return Map<String, dynamic>.from(value as Map);
  }
}
