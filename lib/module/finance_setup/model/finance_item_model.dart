class FinanceItemModel {
  final String id;
  final String name;
  final double amount;
  final DateTime date;

  FinanceItemModel({
    required this.id,
    required this.name,
    required this.amount,
    required this.date,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'amount': amount,
      'date': date.toIso8601String(),
    };
  }

  factory FinanceItemModel.fromJson(Map<String, dynamic> json) {
    return FinanceItemModel(
      id: json['id'],
      name: json['name'],
      amount: (json['amount'] as num).toDouble(),
      date: json['date'] != null ? DateTime.parse(json['date']) : DateTime.now(),
    );
  }
}
