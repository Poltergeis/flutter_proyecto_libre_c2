class SpendingLimit {
  final String id;
  final String category;
  final double limit;
  final double spent;

  SpendingLimit({
    required this.id,
    required this.category,
    required this.limit,
    required this.spent,
  });

  double get remaining => limit - spent;
  double get percentageUsed => (spent / limit * 100).clamp(0, 100);
}