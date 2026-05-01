import '../../domain/entities/fine.dart';

class FineModel extends Fine {
  const FineModel({
    required super.id,
    required super.memberId,
    required super.meetingId,
    required super.type,
    required super.amount,
    required super.date,
    required super.isPaid,
  });

  factory FineModel.fromEntity(Fine fine) {
    return FineModel(
      id: fine.id,
      memberId: fine.memberId,
      meetingId: fine.meetingId,
      type: fine.type,
      amount: fine.amount,
      date: fine.date,
      isPaid: fine.isPaid,
    );
  }

  factory FineModel.fromMap(Map<String, dynamic> map) {
    return FineModel(
      id: map['id'] as String,
      memberId: map['memberId'] as String,
      meetingId: map['meetingId'] as String,
      type: FineType.fromStorage(map['type']),
      amount: (map['amount'] as num).toDouble(),
      date: DateTime.parse(map['date'] as String),
      isPaid: map['isPaid'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'memberId': memberId,
      'meetingId': meetingId,
      'type': type.storageValue,
      'amount': amount,
      'date': date.toIso8601String(),
      'isPaid': isPaid,
    };
  }
}
