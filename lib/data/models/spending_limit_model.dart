import '../../domain/entities/spending_limit.dart';

class SpendingLimitModel extends SpendingLimit {
  SpendingLimitModel({
    required super.id,
    required super.category,
    required super.limit,
    required super.spent,
  });

  factory SpendingLimitModel.fromJson(Map<String, dynamic> json) {
    return SpendingLimitModel(
      id: json['id'],
      category: json['category'],
      limit: json['limit'],
      spent: json['spent'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'limit': limit,
      'spent': spent,
    };
  }

  factory SpendingLimitModel.fromEntity(SpendingLimit limit) {
    return SpendingLimitModel(
      id: limit.id,
      category: limit.category,
      limit: limit.limit,
      spent: limit.spent,
    );
  }
}