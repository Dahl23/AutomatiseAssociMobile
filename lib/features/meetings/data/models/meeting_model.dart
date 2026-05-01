import '../../domain/entities/meeting.dart';

class MeetingModel extends Meeting {
  const MeetingModel({
    required super.id,
    required super.date,
    required super.expectedTime,
  });

  factory MeetingModel.fromEntity(Meeting meeting) {
    return MeetingModel(
      id: meeting.id,
      date: meeting.date,
      expectedTime: meeting.expectedTime,
    );
  }

  factory MeetingModel.fromMap(Map<String, dynamic> map) {
    return MeetingModel(
      id: map['id'] as String,
      date: DateTime.parse(map['date'] as String),
      expectedTime: map['expectedTime'] as String? ?? '12:00',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'expectedTime': expectedTime,
    };
  }
}
