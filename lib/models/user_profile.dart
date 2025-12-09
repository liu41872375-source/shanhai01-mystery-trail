// 用户资料模型
class UserProfile {
  final String id;
  final String username;
  final int totalPoints; // 总积分
  final int completedScripts; // 完成的剧本数
  final Map<String, int> scriptPoints; // 各剧本获得的积分
  final DateTime createdAt;
  
  UserProfile({
    required this.id,
    required this.username,
    this.totalPoints = 0,
    this.completedScripts = 0,
    this.scriptPoints = const {},
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'totalPoints': totalPoints,
      'completedScripts': completedScripts,
      'scriptPoints': scriptPoints,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id'] as String,
      username: map['username'] as String,
      totalPoints: map['totalPoints'] as int? ?? 0,
      completedScripts: map['completedScripts'] as int? ?? 0,
      scriptPoints: Map<String, int>.from(map['scriptPoints'] ?? {}),
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  UserProfile copyWith({
    int? totalPoints,
    int? completedScripts,
    Map<String, int>? scriptPoints,
  }) {
    return UserProfile(
      id: id,
      username: username,
      totalPoints: totalPoints ?? this.totalPoints,
      completedScripts: completedScripts ?? this.completedScripts,
      scriptPoints: scriptPoints ?? this.scriptPoints,
      createdAt: createdAt,
    );
  }
}
