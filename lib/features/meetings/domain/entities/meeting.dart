class Meeting {
  const Meeting({
    required this.id,
    required this.date,
    required this.expectedTime,
  });

  final String id;
  final DateTime date;
  final String expectedTime;

  Meeting copyWith({String? id, DateTime? date, String? expectedTime}) {
    return Meeting(
      id: id ?? this.id,
      date: date ?? this.date,
      expectedTime: expectedTime ?? this.expectedTime,
    );
  }
}
