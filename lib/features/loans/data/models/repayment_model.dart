import '../../domain/entities/repayment.dart';

class RepaymentModel extends Repayment {
  const RepaymentModel({
    required super.id,
    required super.loanId,
    required super.amount,
    required super.date,
  });

  factory RepaymentModel.fromEntity(Repayment repayment) {
    return RepaymentModel(
      id: repayment.id,
      loanId: repayment.loanId,
      amount: repayment.amount,
      date: repayment.date,
    );
  }

  factory RepaymentModel.fromMap(Map<String, dynamic> map) {
    return RepaymentModel(
      id: map['id'] as String,
      loanId: map['loanId'] as String,
      amount: (map['amount'] as num).toDouble(),
      date: DateTime.parse(map['date'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'loanId': loanId,
      'amount': amount,
      'date': date.toIso8601String(),
    };
  }
}
