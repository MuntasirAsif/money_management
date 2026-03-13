import 'package:uuid/uuid.dart';

class SavingGoalModel {
  final String id;
  final String targetName;
  final double targetAmount;
  final DateTime deadline;
  final double currentSavings;

  SavingGoalModel({
    required this.id,
    required this.targetName,
    required this.targetAmount,
    required this.deadline,
    required this.currentSavings,
  });

  factory SavingGoalModel.fromJson(Map<String, dynamic> json) {
    return SavingGoalModel(
      id: (json['id'] ?? json['uuid'])?.toString() ?? const Uuid().v4(),
      targetName: json['targetName']?.toString() ?? 'Unnamed Goal',
      targetAmount: double.tryParse(json['targetAmount']?.toString() ?? '0') ?? 0.0,
      deadline: json['deadline'] != null 
          ? DateTime.tryParse(json['deadline'].toString()) ?? DateTime(DateTime.now().year, 12, 31)
          : DateTime(DateTime.now().year, 12, 31),
      currentSavings: double.tryParse(json['currentSavings']?.toString() ?? '0') ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'targetName': targetName,
      'targetAmount': targetAmount,
      'deadline': deadline.toIso8601String(),
      'currentSavings': currentSavings,
    };
  }

  SavingGoalModel copyWith({
    String? id,
    String? targetName,
    double? targetAmount,
    DateTime? deadline,
    double? currentSavings,
  }) {
    return SavingGoalModel(
      id: id ?? this.id,
      targetName: targetName ?? this.targetName,
      targetAmount: targetAmount ?? this.targetAmount,
      deadline: deadline ?? this.deadline,
      currentSavings: currentSavings ?? this.currentSavings,
    );
  }
}
