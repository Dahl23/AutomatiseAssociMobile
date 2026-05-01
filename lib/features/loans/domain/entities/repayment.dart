class Repayment {
  const Repayment({
    required this.id,
    required this.loanId,
    required this.amount,
    required this.date,
  });

  final String id;
  final String loanId;
  final double amount;
  final DateTime date;

  Repayment copyWith({
    String? id,
    String? loanId,
    double? amount,
    DateTime? date,
  }) {
    return Repayment(
      id: id ?? this.id,
      loanId: loanId ?? this.loanId,
      amount: amount ?? this.amount,
      date: date ?? this.date,
    );
  }
}
