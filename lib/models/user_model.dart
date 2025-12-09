// 完整的用户模型(包含认证信息)
class UserModel {
  final String id;
  String username;
  String email;
  String? password; // 加密后的密码
  String role; // 'admin' 或 'user'
  int totalPoints;
  int completedScripts;
  Map<String, int> scriptPoints;
  final DateTime createdAt;
  String? avatarUrl;
  List<String> badges; // 勋章ID列表
  String title; // 当前称谓
  int level; // 用户等级
  bool isBanned; // 是否被封禁
  
  UserModel({
    required this.id,
    required this.username,
    required this.email,
    this.password,
    this.role = 'user',
    this.totalPoints = 0,
    this.completedScripts = 0,
    Map<String, int>? scriptPoints,
    required this.createdAt,
    this.avatarUrl,
    List<String>? badges,
    this.title = '新手侦探',
    this.level = 1,
    this.isBanned = false,
  }) : scriptPoints = scriptPoints ?? {},
       badges = badges ?? [];

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'password': password,
      'role': role,
      'totalPoints': totalPoints,
      'completedScripts': completedScripts,
      'scriptPoints': scriptPoints,
      'createdAt': createdAt.toIso8601String(),
      'avatarUrl': avatarUrl,
      'badges': badges,
      'title': title,
      'level': level,
      'isBanned': isBanned,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as String,
      username: map['username'] as String,
      email: map['email'] as String,
      password: map['password'] as String?,
      role: map['role'] as String? ?? 'user',
      totalPoints: map['totalPoints'] as int? ?? 0,
      completedScripts: map['completedScripts'] as int? ?? 0,
      scriptPoints: Map<String, int>.from(map['scriptPoints'] ?? {}),
      createdAt: DateTime.parse(map['createdAt'] as String),
      avatarUrl: map['avatarUrl'] as String?,
      badges: List<String>.from(map['badges'] ?? []),
      title: map['title'] as String? ?? '新手侦探',
      level: map['level'] as int? ?? 1,
      isBanned: map['isBanned'] as bool? ?? false,
    );
  }

  UserModel copyWith({
    String? username,
    String? email,
    String? password,
    String? role,
    int? totalPoints,
    int? completedScripts,
    Map<String, int>? scriptPoints,
    String? avatarUrl,
    List<String>? badges,
    String? title,
    int? level,
    bool? isBanned,
  }) {
    return UserModel(
      id: id,
      username: username ?? this.username,
      email: email ?? this.email,
      password: password ?? this.password,
      role: role ?? this.role,
      totalPoints: totalPoints ?? this.totalPoints,
      completedScripts: completedScripts ?? this.completedScripts,
      scriptPoints: scriptPoints ?? this.scriptPoints,
      createdAt: createdAt,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      badges: badges ?? this.badges,
      title: title ?? this.title,
      level: level ?? this.level,
      isBanned: isBanned ?? this.isBanned,
    );
  }

  // 检查是否为管理员
  bool get isAdmin => role == 'admin';
  
  // 计算等级(基于积分)
  static int calculateLevel(int points) {
    if (points < 100) return 1;
    if (points < 300) return 2;
    if (points < 600) return 3;
    if (points < 1000) return 4;
    if (points < 1500) return 5;
    return 6;
  }
  
  // 获取等级称号
  static String getLevelTitle(int level) {
    switch (level) {
      case 1:
        return '新手侦探';
      case 2:
        return '见习侦探';
      case 3:
        return '职业侦探';
      case 4:
        return '资深侦探';
      case 5:
        return '大师侦探';
      case 6:
        return '传奇侦探';
      default:
        return '神秘侦探';
    }
  }
}
