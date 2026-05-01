enum AttendanceStatus {
  present,
  late,
  absent;

  String get label {
    return switch (this) {
      AttendanceStatus.present => 'Present',
      AttendanceStatus.late => 'Retard',
      AttendanceStatus.absent => 'Absent',
    };
  }

  String get storageValue {
    return switch (this) {
      AttendanceStatus.present => 'present',
      AttendanceStatus.late => 'late',
      AttendanceStatus.absent => 'absent',
    };
  }

  static AttendanceStatus fromStorage(Object? value) {
    return switch (value) {
      'late' => AttendanceStatus.late,
      'absent' => AttendanceStatus.absent,
      _ => AttendanceStatus.present,
    };
  }
}

class Attendance {
  const Attendance({
    required this.id,
    required this.memberId,
    required this.meetingId,
    required this.status,
    required this.contributed,
  });

  final String id;
  final String memberId;
  final String meetingId;
  final AttendanceStatus status;
  final bool contributed;

  Attendance copyWith({
    String? id,
    String? memberId,
    String? meetingId,
    AttendanceStatus? status,
    bool? contributed,
  }) {
    return Attendance(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      meetingId: meetingId ?? this.meetingId,
      status: status ?? this.status,
      contributed: contributed ?? this.contributed,
    );
  }
}
