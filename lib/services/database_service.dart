import 'package:hive_flutter/hive_flutter.dart';
import '../models/script_model.dart';
import '../models/level_model.dart';
import '../models/user_progress.dart';
import '../models/user_profile.dart';
import '../models/leaderboard_entry.dart';
import '../models/user_model.dart';
import '../models/product_model.dart';

class DatabaseService {
  static const String scriptsBox = 'scripts';
  static const String levelsBox = 'levels';
  static const String progressBox = 'progress';
  static const String userBox = 'user';
  static const String leaderboardBox = 'leaderboard';
  static const String usersBox = 'users'; // 新增: 用户列表管理
  static const String productsBox = 'products'; // 新增: 产品管理

  // 初始化数据库
  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(scriptsBox);
    await Hive.openBox(levelsBox);
    await Hive.openBox(progressBox);
    await Hive.openBox(userBox);
    await Hive.openBox(leaderboardBox);
    await Hive.openBox(usersBox); // 新增: 用户列表
    await Hive.openBox(productsBox); // 新增: 产品管理
    
    // 初始化示例数据
    await _initSampleData();
  }

  // 初始化示例数据
  static Future<void> _initSampleData() async {
    final scriptsDb = Hive.box(scriptsBox);
    
    // 如果已有数据,不重复初始化
    if (scriptsDb.isNotEmpty) return;

    // 示例剧本数据
    final sampleScripts = [
      ScriptModel(
        id: 'script_001',
        title: '古宅谜云',
        description: '一座百年老宅隐藏着家族的秘密,层层谜题等待你的解答',
        difficulty: '中等',
        totalLevels: 12,
        imageUrl: 'https://picsum.photos/seed/mystery1/400/300',
        location: '历史街区古宅',
        requiredPoints: 0,
        rewardPoints: 150,
        qrCode: 'SCRIPT_001_QR',
      ),
      ScriptModel(
        id: 'script_002',
        title: '博物馆奇案',
        description: '博物馆的珍贵文物神秘失踪,你能找到真相吗?',
        difficulty: '困难',
        totalLevels: 15,
        imageUrl: 'https://picsum.photos/seed/mystery2/400/300',
        location: '市博物馆',
        requiredPoints: 100,
        rewardPoints: 200,
        isLocked: true,
        qrCode: 'SCRIPT_002_QR',
      ),
      ScriptModel(
        id: 'script_003',
        title: '图书馆密码',
        description: '古老图书馆中的密码本记载着惊人的秘密',
        difficulty: '简单',
        totalLevels: 10,
        imageUrl: 'https://picsum.photos/seed/mystery3/400/300',
        location: '城市图书馆',
        requiredPoints: 0,
        rewardPoints: 100,
        qrCode: 'SCRIPT_003_QR',
      ),
      ScriptModel(
        id: 'script_004',
        title: '咖啡馆疑案',
        description: '一杯咖啡引发的连环谜题,推理出真相',
        difficulty: '简单',
        totalLevels: 8,
        imageUrl: 'https://picsum.photos/seed/mystery4/400/300',
        location: '老城咖啡馆',
        requiredPoints: 0,
        rewardPoints: 80,
        qrCode: 'SCRIPT_004_QR',
      ),
    ];

    // 保存剧本
    for (var script in sampleScripts) {
      await scriptsDb.put(script.id, script.toMap());
    }

    // 示例关卡数据(为第一个剧本创建12个关卡)
    final levelsDb = Hive.box(levelsBox);
    final sampleLevels = _createSampleLevels('script_001', 12);
    
    for (var level in sampleLevels) {
      await levelsDb.put(level.id, level.toMap());
    }

    // 初始化默认用户
    final userDb = Hive.box(userBox);
    final defaultUser = UserProfile(
      id: 'user_001',
      username: '解谜侦探',
      totalPoints: 0,
      completedScripts: 0,
      createdAt: DateTime.now(),
    );
    await userDb.put('current_user', defaultUser.toMap());
  }

  // 创建示例关卡
  static List<LevelModel> _createSampleLevels(String scriptId, int count) {
    final levels = <LevelModel>[];
    
    final questionTypes = ['choice', 'text', 'choice', 'text', 'puzzle'];
    final titles = [
      '神秘的大门',
      '密码锁',
      '书房线索',
      '隐藏的数字',
      '拼图碎片',
      '时钟之谜',
      '镜中密文',
      '光影线索',
      '音乐盒',
      '密室钥匙',
      '最后的真相',
      '逃出古宅',
    ];

    for (int i = 0; i < count; i++) {
      final questionType = questionTypes[i % questionTypes.length];
      levels.add(LevelModel(
        id: '${scriptId}_level_${i + 1}',
        scriptId: scriptId,
        levelNumber: i + 1,
        title: titles[i],
        description: '关卡 ${i + 1}: ${titles[i]}的谜题等待你解开',
        questionType: questionType,
        imageUrl: 'https://picsum.photos/seed/level$i/600/400',
        clueText: _getClueText(i + 1, questionType),
        options: questionType == 'choice'
            ? _getChoiceOptions(i + 1)
            : [],
        correctAnswer: _getCorrectAnswer(i + 1, questionType),
        timeLimit: (i + 1) > 8 ? 300 : 0, // 后几关有时间限制
        points: 10 + (i * 2),
      ));
    }

    return levels;
  }

  static String _getClueText(int level, String type) {
    switch (type) {
      case 'choice':
        return '仔细观察图片中的细节,选择正确的答案';
      case 'text':
        return '根据线索输入正确的密码';
      case 'puzzle':
        return '将碎片拼成完整的图案';
      default:
        return '解开这个谜题';
    }
  }

  static List<String> _getChoiceOptions(int level) {
    return [
      '选项A',
      '选项B',
      '选项C',
      '选项D',
    ];
  }

  static String _getCorrectAnswer(int level, String type) {
    switch (type) {
      case 'choice':
        return ['选项A', '选项B', '选项C', '选项D'][level % 4];
      case 'text':
        return '${1000 + level * 111}'; // 简单的数字密码
      case 'puzzle':
        return 'COMPLETE';
      default:
        return 'ANSWER';
    }
  }

  // 获取所有剧本
  static List<ScriptModel> getAllScripts() {
    final box = Hive.box(scriptsBox);
    return box.values
        .map((data) => ScriptModel.fromMap(Map<String, dynamic>.from(data as Map)))
        .toList();
  }

  // 获取剧本的所有关卡
  static List<LevelModel> getScriptLevels(String scriptId) {
    final box = Hive.box(levelsBox);
    return box.values
        .map((data) => LevelModel.fromMap(Map<String, dynamic>.from(data as Map)))
        .where((level) => level.scriptId == scriptId)
        .toList()
      ..sort((a, b) => a.levelNumber.compareTo(b.levelNumber));
  }

  // 获取用户进度
  static UserProgress? getUserProgress(String scriptId) {
    final box = Hive.box(progressBox);
    final data = box.get(scriptId);
    if (data == null) return null;
    return UserProgress.fromMap(Map<String, dynamic>.from(data as Map));
  }

  // 保存用户进度
  static Future<void> saveUserProgress(UserProgress progress) async {
    final box = Hive.box(progressBox);
    await box.put(progress.scriptId, progress.toMap());
  }

  // 获取当前用户
  static UserProfile getCurrentUser() {
    final box = Hive.box(userBox);
    final data = box.get('current_user');
    if (data == null) {
      final defaultUser = UserProfile(
        id: 'user_001',
        username: '解谜侦探',
        totalPoints: 0,
        completedScripts: 0,
        createdAt: DateTime.now(),
      );
      return defaultUser;
    }
    return UserProfile.fromMap(Map<String, dynamic>.from(data as Map));
  }

  // 更新用户资料
  static Future<void> updateUserProfile(UserProfile profile) async {
    final box = Hive.box(userBox);
    await box.put('current_user', profile.toMap());
  }

  // 添加排行榜记录
  static Future<void> addLeaderboardEntry(LeaderboardEntry entry) async {
    final box = Hive.box(leaderboardBox);
    final key = '${entry.scriptId}_${entry.userId}_${entry.completedAt.millisecondsSinceEpoch}';
    await box.put(key, entry.toMap());
  }

  // 获取剧本排行榜
  static List<LeaderboardEntry> getScriptLeaderboard(String scriptId) {
    final box = Hive.box(leaderboardBox);
    final entries = box.values
        .map((data) => LeaderboardEntry.fromMap(Map<String, dynamic>.from(data as Map)))
        .where((entry) => entry.scriptId == scriptId)
        .toList();
    
    // 按分数和时间排序
    entries.sort((a, b) {
      final scoreCompare = b.score.compareTo(a.score);
      if (scoreCompare != 0) return scoreCompare;
      return a.completionTime.compareTo(b.completionTime);
    });

    // 添加排名
    for (int i = 0; i < entries.length; i++) {
      entries[i] = LeaderboardEntry(
        userId: entries[i].userId,
        username: entries[i].username,
        scriptId: entries[i].scriptId,
        scriptTitle: entries[i].scriptTitle,
        score: entries[i].score,
        completionTime: entries[i].completionTime,
        completedAt: entries[i].completedAt,
        rank: i + 1,
      );
    }

    return entries;
  }

  // 获取总排行榜(按总积分)
  static List<UserProfile> getGlobalLeaderboard() {
    final box = Hive.box(userBox);
    final users = box.values
        .map((data) => UserProfile.fromMap(Map<String, dynamic>.from(data as Map)))
        .toList();
    
    users.sort((a, b) => b.totalPoints.compareTo(a.totalPoints));
    return users;
  }

  // ========== 后台管理 CRUD 方法 ==========
  
  // 保存剧本
  static Future<void> saveScript(ScriptModel script) async {
    final box = Hive.box(scriptsBox);
    await box.put(script.id, script.toMap());
  }

  // 删除剧本
  static Future<void> deleteScript(String scriptId) async {
    final scriptsDb = Hive.box(scriptsBox);
    final levelsDb = Hive.box(levelsBox);
    
    // 删除剧本
    await scriptsDb.delete(scriptId);
    
    // 删除所有关卡
    final levels = getScriptLevels(scriptId);
    for (var level in levels) {
      await levelsDb.delete(level.id);
    }
  }

  // 保存关卡
  static Future<void> saveLevel(LevelModel level) async {
    final box = Hive.box(levelsBox);
    await box.put(level.id, level.toMap());
  }

  // 删除关卡
  static Future<void> deleteLevel(String levelId) async {
    final box = Hive.box(levelsBox);
    await box.delete(levelId);
  }

  // 更新剧本总关卡数
  static Future<void> updateScriptTotalLevels(String scriptId, int totalLevels) async {
    final box = Hive.box(scriptsBox);
    final data = box.get(scriptId);
    if (data != null) {
      final script = ScriptModel.fromMap(Map<String, dynamic>.from(data as Map));
      final updatedScript = ScriptModel(
        id: script.id,
        title: script.title,
        description: script.description,
        difficulty: script.difficulty,
        totalLevels: totalLevels,
        imageUrl: script.imageUrl,
        location: script.location,
        requiredPoints: script.requiredPoints,
        rewardPoints: script.rewardPoints,
        isLocked: script.isLocked,
        qrCode: script.qrCode,
      );
      await box.put(scriptId, updatedScript.toMap());
    }
  }

  // ==================== 用户管理方法 ====================
  
  // 获取所有用户
  static Future<List<UserModel>> getAllUsers() async {
    final box = Hive.box(usersBox);
    final users = <UserModel>[];
    
    for (var key in box.keys) {
      final data = box.get(key);
      if (data is Map) {
        users.add(UserModel.fromMap(Map<String, dynamic>.from(data)));
      }
    }
    
    return users;
  }
  
  // 更新用户信息
  static Future<void> updateUser(UserModel user) async {
    final box = Hive.box(usersBox);
    await box.put(user.id, user.toMap());
  }
  
  // 根据ID获取用户
  static Future<UserModel?> getUserById(String userId) async {
    final box = Hive.box(usersBox);
    final data = box.get(userId);
    if (data is Map) {
      return UserModel.fromMap(Map<String, dynamic>.from(data));
    }
    return null;
  }
  
  // 删除用户
  static Future<void> deleteUser(String userId) async {
    final box = Hive.box(usersBox);
    await box.delete(userId);
  }

  // ==================== 产品管理方法 ====================
  
  // 获取所有产品
  static Future<List<ProductModel>> getAllProducts() async {
    final box = Hive.box(productsBox);
    final products = <ProductModel>[];
    
    for (var key in box.keys) {
      final data = box.get(key);
      if (data is Map) {
        products.add(ProductModel.fromMap(Map<String, dynamic>.from(data)));
      }
    }
    
    // 按创建时间倒序排列
    products.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return products;
  }
  
  // 添加产品
  static Future<void> addProduct(ProductModel product) async {
    final box = Hive.box(productsBox);
    await box.put(product.id, product.toMap());
  }
  
  // 更新产品
  static Future<void> updateProduct(ProductModel product) async {
    final box = Hive.box(productsBox);
    await box.put(product.id, product.toMap());
  }
  
  // 删除产品
  static Future<void> deleteProduct(String productId) async {
    final box = Hive.box(productsBox);
    await box.delete(productId);
  }
  
  // 根据ID获取产品
  static Future<ProductModel?> getProductById(String productId) async {
    final box = Hive.box(productsBox);
    final data = box.get(productId);
    if (data is Map) {
      return ProductModel.fromMap(Map<String, dynamic>.from(data));
    }
    return null;
  }
  
  // 根据分类获取产品
  static Future<List<ProductModel>> getProductsByCategory(String category) async {
    final allProducts = await getAllProducts();
    return allProducts.where((p) => p.category == category && p.isAvailable).toList();
  }
}
