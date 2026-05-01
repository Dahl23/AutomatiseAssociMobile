enum LoanStatus {
  inProgress,
  paid;

  String get label {
    return switch (this) {
      LoanStatus.inProgress => 'En cours',
      LoanStatus.paid => 'Rembourse',
    };
  }

  String get storageValue {
    return switch (this) {
      LoanStatus.inProgress => 'inProgress',
      LoanStatus.paid => 'paid',
    };
  }

  static LoanStatus fromStorage(Object? value) {
    return value == 'paid' ? LoanStatus.paid : LoanStatus.inProgress;
  }
}

class Loan {
  const Loan({
    required this.id,
    required this.memberId,
    required this.amount,
    required this.date,
    required this.status,
    this.durationMonths,
    this.comment,
  });

  final String id;
  final String memberId;
  final double amount;
  final DateTime date;
  final LoanStatus status;
  final int? durationMonths;
  final String? comment;

  Loan copyWith({
    String? id,
    String? memberId,
    double? amount,
    DateTime? date,
    LoanStatus? status,
    int? durationMonths,
    String? comment,
    bool clearDuration = false,
    bool clearComment = false,
  }) {
    return Loan(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      status: status ?? this.status,
      durationMonths: clearDuration
          ? null
          : durationMonths ?? this.durationMonths,
      comment: clearComment ? null : comment ?? this.comment,
    );
  }
}
