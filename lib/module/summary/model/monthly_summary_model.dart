class MonthlySummaryModel {
  final int year;
  final int month;
  final double totalIncome;
  final double totalExpense;
  final double totalFixedCosts;
  final double savingsTarget;

  const MonthlySummaryModel({
    required this.year,
    required this.month,
    this.totalIncome = 0.0,
    this.totalExpense = 0.0,
    this.totalFixedCosts = 0.0,
    this.savingsTarget = 0.0,
  });

  double get remainingBalance => totalIncome - totalExpense - totalFixedCosts;

  bool get metSavingsTarget => remainingBalance >= savingsTarget;

  MonthlySummaryModel copyWith({
    int? year,
    int? month,
    double? totalIncome,
    double? totalExpense,
    double? totalFixedCosts,
    double? savingsTarget,
  }) {
    return MonthlySummaryModel(
      year: year ?? this.year,
      month: month ?? this.month,
      totalIncome: totalIncome ?? this.totalIncome,
      totalExpense: totalExpense ?? this.totalExpense,
      totalFixedCosts: totalFixedCosts ?? this.totalFixedCosts,
      savingsTarget: savingsTarget ?? this.savingsTarget,
    );
  }
}
