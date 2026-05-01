class Contribution {
  const Contribution({
    required this.id,
    required this.memberId,
    required this.amount,
    required this.date,
    this.comment,
  });

  final String id;
  final String memberId;
  final double amount;
  final DateTime date;
  final String? comment;

  Contribution copyWith({
    String? id,
    String? memberId,
    double? amount,
    DateTime? date,
    String? comment,
    bool clearComment = false,
  }) {
    return Contribution(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      comment: clearComment ? null : comment ?? this.comment,
    );
  }
}
