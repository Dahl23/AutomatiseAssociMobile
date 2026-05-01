enum FineType {
  late,
  absence;

  String get label {
    return switch (this) {
      FineType.late => 'Retard',
      FineType.absence => 'Absence',
    };
  }

  String get storageValue {
    return switch (this) {
      FineType.late => 'late',
      FineType.absence => 'absence',
    };
  }

  static FineType fromStorage(Object? value) {
    return value == 'absence' ? FineType.absence : FineType.late;
  }
}

class Fine {
  const Fine({
    required this.id,
    required this.memberId,
    required this.meetingId,
    required this.type,
    required this.amount,
    required this.date,
    required this.isPaid,
  });

  static const lateAmount = 500.0;
  static const absenceAmount = 1000.0;

  final String id;
  final String memberId;
  final String meetingId;
  final FineType type;
  final double amount;
  final DateTime date;
  final bool isPaid;

  Fine copyWith({
    String? id,
    String? memberId,
    String? meetingId,
    FineType? type,
    double? amount,
    DateTime? date,
    bool? isPaid,
  }) {
    return Fine(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      meetingId: meetingId ?? this.meetingId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      isPaid: isPaid ?? this.isPaid,
    );
  }
}
