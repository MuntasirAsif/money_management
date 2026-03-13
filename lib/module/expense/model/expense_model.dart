class ExpenseModel {
  final String id;
  final String category;
  final double amount;
  final String? note;
  final DateTime date;

  ExpenseModel({
    required this.id,
    required this.category,
    required this.amount,
    this.note,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category,
        'amount': amount,
        'note': note,
        'date': date.toIso8601String(),
      };

  factory ExpenseModel.fromJson(Map<String, dynamic> json) => ExpenseModel(
        id: json['id'],
        category: json['category'],
        amount: json['amount'].toDouble(),
        note: json['note'],
        date: DateTime.parse(json['date']),
      );

  ExpenseModel copyWith({
    String? id,
    String? category,
    double? amount,
    String? note,
    DateTime? date,
  }) {
    return ExpenseModel(
      id: id ?? this.id,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      note: note ?? this.note,
      date: date ?? this.date,
    );
  }
}
