class FocusSession {
  const FocusSession({required this.completedAt, required this.minutes});

  final DateTime completedAt;
  final int minutes;

  Map<String, dynamic> toJson() => {
    'completedAt': completedAt.toIso8601String(),
    'minutes': minutes,
  };

  static FocusSession? tryFromJson(Map<String, dynamic> json) {
    final at = DateTime.tryParse(json['completedAt'] as String? ?? '');
    final minutes = json['minutes'];
    if (at == null || minutes is! int) return null;
    return FocusSession(completedAt: at, minutes: minutes);
  }
}
