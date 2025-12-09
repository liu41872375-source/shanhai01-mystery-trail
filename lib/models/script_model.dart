// 剧本模型
class ScriptModel {
  final String id;
  final String title;
  final String description;
  final String difficulty; // 简单、中等、困难
  final int totalLevels;
  final String imageUrl;
  final String location; // 实景位置
  final int requiredPoints; // 解锁所需积分
  final int rewardPoints; // 通关奖励积分
  final bool isLocked;
  final String? qrCode; // 实景打卡二维码
  
  ScriptModel({
    required this.id,
    required this.title,
    required this.description,
    required this.difficulty,
    required this.totalLevels,
    required this.imageUrl,
    required this.location,
    this.requiredPoints = 0,
    this.rewardPoints = 100,
    this.isLocked = false,
    this.qrCode,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'difficulty': difficulty,
      'totalLevels': totalLevels,
      'imageUrl': imageUrl,
      'location': location,
      'requiredPoints': requiredPoints,
      'rewardPoints': rewardPoints,
      'isLocked': isLocked,
      'qrCode': qrCode,
    };
  }

  factory ScriptModel.fromMap(Map<String, dynamic> map) {
    return ScriptModel(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String,
      difficulty: map['difficulty'] as String,
      totalLevels: map['totalLevels'] as int,
      imageUrl: map['imageUrl'] as String,
      location: map['location'] as String,
      requiredPoints: map['requiredPoints'] as int? ?? 0,
      rewardPoints: map['rewardPoints'] as int? ?? 100,
      isLocked: map['isLocked'] as bool? ?? false,
      qrCode: map['qrCode'] as String?,
    );
  }
}
