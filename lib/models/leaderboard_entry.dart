// 排行榜条目模型
class LeaderboardEntry {
  final String userId;
  final String username;
  final String scriptId;
  final String scriptTitle;
  final int score;
  final int completionTime; // 完成时间(秒)
  final DateTime completedAt;
  final int rank;
  
  LeaderboardEntry({
    required this.userId,
    required this.username,
    required this.scriptId,
    required this.scriptTitle,
    required this.score,
    required this.completionTime,
    required this.completedAt,
    this.rank = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'username': username,
      'scriptId': scriptId,
      'scriptTitle': scriptTitle,
      'score': score,
      'completionTime': completionTime,
      'completedAt': completedAt.toIso8601String(),
      'rank': rank,
    };
  }

  factory LeaderboardEntry.fromMap(Map<String, dynamic> map) {
    return LeaderboardEntry(
      userId: map['userId'] as String,
      username: map['username'] as String,
      scriptId: map['scriptId'] as String,
      scriptTitle: map['scriptTitle'] as String,
      score: map['score'] as int,
      completionTime: map['completionTime'] as int,
      completedAt: DateTime.parse(map['completedAt'] as String),
      rank: map['rank'] as int? ?? 0,
    );
  }
}
