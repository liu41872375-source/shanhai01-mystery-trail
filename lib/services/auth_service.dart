import 'package:hive_flutter/hive_flutter.dart';
import '../models/user_model.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';

class AuthService {
  static const String usersBox = 'users';
  static const String sessionBox = 'session';
  
  // 初始化认证服务
  static Future<void> init() async {
    await Hive.openBox(usersBox);
    await Hive.openBox(sessionBox);
    
    // 创建默认管理员账户
    await _createDefaultAdmin();
  }

  // 创建默认管理员
  static Future<void> _createDefaultAdmin() async {
    final box = Hive.box(usersBox);
    
    // 检查是否已有管理员
    final hasAdmin = box.values.any((data) {
      final user = UserModel.fromMap(Map<String, dynamic>.from(data as Map));
      return user.role == 'admin';
    });

    if (!hasAdmin) {
      // 创建默认管理员账户
      final admin = UserModel(
        id: 'admin_001',
        username: '管理员',
        email: 'admin@mysterytrail.com',
        password: _hashPassword('admin123'), // 默认密码
        role: 'admin',
        totalPoints: 9999,
        createdAt: DateTime.now(),
        title: '系统管理员',
        level: 99,
      );
      
      await box.put(admin.id, admin.toMap());
    }
  }

  // 密码哈希
  static String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  // 注册新用户
  static Future<UserModel?> register({
    required String username,
    required String email,
    required String password,
  }) async {
    final box = Hive.box(usersBox);
    
    // 检查邮箱是否已存在
    final existingUser = box.values.any((data) {
      final user = UserModel.fromMap(Map<String, dynamic>.from(data as Map));
      return user.email == email;
    });

    if (existingUser) {
      return null; // 邮箱已存在
    }

    // 创建新用户
    final userId = 'user_${DateTime.now().millisecondsSinceEpoch}';
    final user = UserModel(
      id: userId,
      username: username,
      email: email,
      password: _hashPassword(password),
      role: 'user',
      createdAt: DateTime.now(),
    );

    await box.put(userId, user.toMap());
    
    // 自动登录
    await _saveSession(user);
    
    return user;
  }

  // 登录
  static Future<UserModel?> login({
    required String email,
    required String password,
  }) async {
    final box = Hive.box(usersBox);
    final hashedPassword = _hashPassword(password);

    // 查找用户
    for (var data in box.values) {
      final user = UserModel.fromMap(Map<String, dynamic>.from(data as Map));
      if (user.email == email && user.password == hashedPassword) {
        // 检查是否被封禁
        if (user.isBanned) {
          return null; // 账号已被封禁
        }
        
        // 保存登录会话
        await _saveSession(user);
        return user;
      }
    }

    return null; // 登录失败
  }

  // 保存登录会话
  static Future<void> _saveSession(UserModel user) async {
    final box = Hive.box(sessionBox);
    await box.put('current_user_id', user.id);
    await box.put('login_time', DateTime.now().toIso8601String());
  }

  // 获取当前登录用户
  static UserModel? getCurrentUser() {
    final sessionBoxData = Hive.box(sessionBox);
    final usersBoxData = Hive.box(usersBox);
    
    final userId = sessionBoxData.get('current_user_id');
    if (userId == null) return null;

    final userData = usersBoxData.get(userId);
    if (userData == null) return null;

    return UserModel.fromMap(Map<String, dynamic>.from(userData as Map));
  }

  // 登出
  static Future<void> logout() async {
    final box = Hive.box(sessionBox);
    await box.clear();
  }

  // 检查是否已登录
  static bool isLoggedIn() {
    final box = Hive.box(sessionBox);
    return box.get('current_user_id') != null;
  }

  // 检查是否为管理员
  static bool isAdmin() {
    final user = getCurrentUser();
    return user?.isAdmin ?? false;
  }

  // 更新用户信息
  static Future<void> updateUser(UserModel user) async {
    final box = Hive.box(usersBox);
    await box.put(user.id, user.toMap());
  }

  // 获取所有用户
  static List<UserModel> getAllUsers() {
    final box = Hive.box(usersBox);
    return box.values
        .map((data) => UserModel.fromMap(Map<String, dynamic>.from(data as Map)))
        .toList();
  }

  // 删除用户
  static Future<void> deleteUser(String userId) async {
    final box = Hive.box(usersBox);
    await box.delete(userId);
  }

  // 封禁/解封用户
  static Future<void> toggleUserBlock(String userId, bool isBanned) async {
    final box = Hive.box(usersBox);
    final userData = box.get(userId);
    if (userData != null) {
      final user = UserModel.fromMap(Map<String, dynamic>.from(userData as Map));
      final updatedUser = user.copyWith(isBanned: isBanned);
      await box.put(userId, updatedUser.toMap());
    }
  }

  // 修改用户积分
  static Future<void> adjustUserPoints(String userId, int pointsDelta) async {
    final box = Hive.box(usersBox);
    final userData = box.get(userId);
    if (userData != null) {
      final user = UserModel.fromMap(Map<String, dynamic>.from(userData as Map));
      final newPoints = (user.totalPoints + pointsDelta).clamp(0, 999999);
      final newLevel = UserModel.calculateLevel(newPoints);
      final newTitle = UserModel.getLevelTitle(newLevel);
      
      final updatedUser = user.copyWith(
        totalPoints: newPoints,
        level: newLevel,
        title: newTitle,
      );
      await box.put(userId, updatedUser.toMap());
    }
  }

  // 授予勋章
  static Future<void> awardBadge(String userId, String badgeId) async {
    final box = Hive.box(usersBox);
    final userData = box.get(userId);
    if (userData != null) {
      final user = UserModel.fromMap(Map<String, dynamic>.from(userData as Map));
      if (!user.badges.contains(badgeId)) {
        final updatedBadges = [...user.badges, badgeId];
        final updatedUser = user.copyWith(badges: updatedBadges);
        await box.put(userId, updatedUser.toMap());
      }
    }
  }
}
