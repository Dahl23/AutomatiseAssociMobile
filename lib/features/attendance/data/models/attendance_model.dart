import '../../domain/entities/attendance.dart';

class AttendanceModel extends Attendance {
  const AttendanceModel({
    required super.id,
    required super.memberId,
    required super.meetingId,
    required super.status,
    required super.contributed,
  });

  factory AttendanceModel.fromEntity(Attendance attendance) {
    return AttendanceModel(
      id: attendance.id,
      memberId: attendance.memberId,
      meetingId: attendance.meetingId,
      status: attendance.status,
      contributed: attendance.contributed,
    );
  }

  factory AttendanceModel.fromMap(Map<String, dynamic> map) {
    return AttendanceModel(
      id: map['id'] as String,
      memberId: map['memberId'] as String,
      meetingId: map['meetingId'] as String,
      status: AttendanceStatus.fromStorage(map['status']),
      contributed: map['contributed'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'memberId': memberId,
      'meetingId': meetingId,
      'status': status.storageValue,
      'contributed': contributed,
    };
  }
}
