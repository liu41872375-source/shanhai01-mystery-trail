// 勋章模型
class BadgeModel {
  final String id;
  final String name;
  final String description;
  final String iconUrl;
  final String type; // 'achievement', 'special', 'level'
  final int requiredValue; // 所需数值(积分、完成数等)
  final String category; // 分类: 'script', 'speed', 'score', 'level'
  final bool isActive; // 是否启用
  
  BadgeModel({
    required this.id,
    required this.name,
    required this.description,
    required this.iconUrl,
    required this.type,
    this.requiredValue = 0,
    required this.category,
    this.isActive = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'iconUrl': iconUrl,
      'type': type,
      'requiredValue': requiredValue,
      'category': category,
      'isActive': isActive,
    };
  }

  factory BadgeModel.fromMap(Map<String, dynamic> map) {
    return BadgeModel(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String,
      iconUrl: map['iconUrl'] as String,
      type: map['type'] as String,
      requiredValue: map['requiredValue'] as int? ?? 0,
      category: map['category'] as String,
      isActive: map['isActive'] as bool? ?? true,
    );
  }
}

// 用户勋章记录
class UserBadge {
  final String badgeId;
  final DateTime earnedAt;
  
  UserBadge({
    required this.badgeId,
    required this.earnedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'badgeId': badgeId,
      'earnedAt': earnedAt.toIso8601String(),
    };
  }

  factory UserBadge.fromMap(Map<String, dynamic> map) {
    return UserBadge(
      badgeId: map['badgeId'] as String,
      earnedAt: DateTime.parse(map['earnedAt'] as String),
    );
  }
}
