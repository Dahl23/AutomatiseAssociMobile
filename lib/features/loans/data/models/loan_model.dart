import '../../domain/entities/loan.dart';

class LoanModel extends Loan {
  const LoanModel({
    required super.id,
    required super.memberId,
    required super.amount,
    required super.date,
    required super.status,
    super.durationMonths,
    super.comment,
  });

  factory LoanModel.fromEntity(Loan loan) {
    return LoanModel(
      id: loan.id,
      memberId: loan.memberId,
      amount: loan.amount,
      date: loan.date,
      status: loan.status,
      durationMonths: loan.durationMonths,
      comment: loan.comment,
    );
  }

  factory LoanModel.fromMap(Map<String, dynamic> map) {
    return LoanModel(
      id: map['id'] as String,
      memberId: map['memberId'] as String,
      amount: (map['amount'] as num).toDouble(),
      date: DateTime.parse(map['date'] as String),
      status: LoanStatus.fromStorage(map['status']),
      durationMonths: map['durationMonths'] as int?,
      comment: map['comment'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'memberId': memberId,
      'amount': amount,
      'date': date.toIso8601String(),
      'status': status.storageValue,
      'durationMonths': durationMonths,
      'comment': comment,
    };
  }
}
