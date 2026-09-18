class Session {
  static const int minPeriod = 1;
  static const int maxPeriod = 15;

  final int day;
  final int periodStart;
  final int periodEnd;

  Session({
    required this.day,
    required this.periodStart,
    required this.periodEnd,
  }) {
    if (periodStart < minPeriod || periodEnd > maxPeriod) {
      throw ArgumentError(
        'tiết phải từ $minPeriod đến $maxPeriod',
      );
    }
    if (periodStart > periodEnd) {
      throw ArgumentError(
        'tiết bắt đầu phải bé hơn tiết kết thúc',
      );
    }
  }

  bool overlaps(Session other) {
    if (day != other.day) return false;
    return periodStart <= other.periodEnd && other.periodStart <= periodEnd;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Session &&
              runtimeType == other.runtimeType &&
              day == other.day &&
              periodStart == other.periodStart &&
              periodEnd == other.periodEnd;

  @override
  int get hashCode => Object.hash(day, periodStart, periodEnd);
}