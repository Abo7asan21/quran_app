import 'dart:math' as math;

class KhatmaGoal {
  final int targetDays;
  final int completedPages;
  final int totalPages;

  const KhatmaGoal({
    this.targetDays = 30,
    this.completedPages = 0,
    this.totalPages = 604,
  });

  int get dailyQuota => (totalPages / math.max(1, targetDays)).ceil();
  double get progressFraction => (completedPages / totalPages).clamp(0.0, 1.0);
  int get progressPercent => (progressFraction * 100).toInt();
  bool get isCompleted => completedPages >= totalPages;

  KhatmaGoal copyWith({
    int? targetDays,
    int? completedPages,
    int? totalPages,
  }) {
    return KhatmaGoal(
      targetDays: targetDays ?? this.targetDays,
      completedPages: completedPages ?? this.completedPages,
      totalPages: totalPages ?? this.totalPages,
    );
  }
}
