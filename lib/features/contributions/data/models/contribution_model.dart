import '../../domain/entities/contribution.dart';

class ContributionModel extends Contribution {
  const ContributionModel({
    required super.id,
    required super.memberId,
    required super.amount,
    required super.date,
    super.comment,
  });

  factory ContributionModel.fromEntity(Contribution contribution) {
    return ContributionModel(
      id: contribution.id,
      memberId: contribution.memberId,
      amount: contribution.amount,
      date: contribution.date,
      comment: contribution.comment,
    );
  }

  factory ContributionModel.fromMap(Map<String, dynamic> map) {
    return ContributionModel(
      id: map['id'] as String,
      memberId: map['memberId'] as String,
      amount: (map['amount'] as num).toDouble(),
      date: DateTime.parse(map['date'] as String),
      comment: map['comment'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'memberId': memberId,
      'amount': amount,
      'date': date.toIso8601String(),
      'comment': comment,
    };
  }
}
