// 用户进度模型
class UserProgress {
  final String scriptId;
  final int currentLevel;
  final int totalTime; // 总用时(秒)
  final int score; // 得分
  final bool isCompleted;
  final DateTime startTime;
  final DateTime? completedTime;
  final List<int> completedLevels; // 已完成的关卡编号
  
  UserProgress({
    required this.scriptId,
    this.currentLevel = 1,
    this.totalTime = 0,
    this.score = 0,
    this.isCompleted = false,
    required this.startTime,
    this.completedTime,
    this.completedLevels = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'scriptId': scriptId,
      'currentLevel': currentLevel,
      'totalTime': totalTime,
      'score': score,
      'isCompleted': isCompleted,
      'startTime': startTime.toIso8601String(),
      'completedTime': completedTime?.toIso8601String(),
      'completedLevels': completedLevels,
    };
  }

  factory UserProgress.fromMap(Map<String, dynamic> map) {
    return UserProgress(
      scriptId: map['scriptId'] as String,
      currentLevel: map['currentLevel'] as int? ?? 1,
      totalTime: map['totalTime'] as int? ?? 0,
      score: map['score'] as int? ?? 0,
      isCompleted: map['isCompleted'] as bool? ?? false,
      startTime: DateTime.parse(map['startTime'] as String),
      completedTime: map['completedTime'] != null
          ? DateTime.parse(map['completedTime'] as String)
          : null,
      completedLevels: List<int>.from(map['completedLevels'] ?? []),
    );
  }

  UserProgress copyWith({
    int? currentLevel,
    int? totalTime,
    int? score,
    bool? isCompleted,
    DateTime? completedTime,
    List<int>? completedLevels,
  }) {
    return UserProgress(
      scriptId: scriptId,
      currentLevel: currentLevel ?? this.currentLevel,
      totalTime: totalTime ?? this.totalTime,
      score: score ?? this.score,
      isCompleted: isCompleted ?? this.isCompleted,
      startTime: startTime,
      completedTime: completedTime ?? this.completedTime,
      completedLevels: completedLevels ?? this.completedLevels,
    );
  }
}
