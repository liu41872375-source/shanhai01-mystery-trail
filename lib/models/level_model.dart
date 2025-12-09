// 关卡模型
class LevelModel {
  final String id;
  final String scriptId;
  final int levelNumber;
  final String title;
  final String description;
  final String questionType; // 'choice', 'text', 'puzzle', 'image_puzzle', 'password_lock', 'maze'
  final String? imageUrl;
  final String? clueText;
  final List<String> options; // 选择题选项
  final String correctAnswer;
  final int timeLimit; // 时间限制(秒),0表示无限制
  final int points; // 完成该关卡获得的积分
  final Map<String, dynamic>? extraData; // 额外数据(拼图碎片、迷宫数据等)
  
  LevelModel({
    required this.id,
    required this.scriptId,
    required this.levelNumber,
    required this.title,
    required this.description,
    required this.questionType,
    this.imageUrl,
    this.clueText,
    this.options = const [],
    required this.correctAnswer,
    this.timeLimit = 0,
    this.points = 10,
    this.extraData,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'scriptId': scriptId,
      'levelNumber': levelNumber,
      'title': title,
      'description': description,
      'questionType': questionType,
      'imageUrl': imageUrl,
      'clueText': clueText,
      'options': options,
      'correctAnswer': correctAnswer,
      'timeLimit': timeLimit,
      'points': points,
      'extraData': extraData,
    };
  }

  factory LevelModel.fromMap(Map<String, dynamic> map) {
    return LevelModel(
      id: map['id'] as String,
      scriptId: map['scriptId'] as String,
      levelNumber: map['levelNumber'] as int,
      title: map['title'] as String,
      description: map['description'] as String,
      questionType: map['questionType'] as String,
      imageUrl: map['imageUrl'] as String?,
      clueText: map['clueText'] as String?,
      options: List<String>.from(map['options'] ?? []),
      correctAnswer: map['correctAnswer'] as String,
      timeLimit: map['timeLimit'] as int? ?? 0,
      points: map['points'] as int? ?? 10,
      extraData: map['extraData'] as Map<String, dynamic>?,
    );
  }
}
