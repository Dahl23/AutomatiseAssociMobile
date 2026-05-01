import 'package:hive/hive.dart';

import '../../domain/entities/meeting.dart';
import '../models/meeting_model.dart';

class MeetingRepository {
  const MeetingRepository(this._box);

  final Box _box;

  List<Meeting> getAll() {
    final meetings = _box.values
        .map((value) => MeetingModel.fromMap(_readMap(value)))
        .toList();
    meetings.sort((a, b) => b.date.compareTo(a.date));
    return meetings;
  }

  Future<void> save(Meeting meeting) {
    return _box.put(meeting.id, MeetingModel.fromEntity(meeting).toMap());
  }

  Future<void> delete(String meetingId) {
    return _box.delete(meetingId);
  }

  Map<String, dynamic> _readMap(Object? value) {
    return Map<String, dynamic>.from(value as Map);
  }
}
