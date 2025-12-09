# SHANHAI01 - Mystery Trail Game

## 项目概述
SHANHAI01是一款沉浸式实景解密游戏应用，提供多种谜题类型和完整的游戏管理系统。

## 技术栈
- **框架**: Flutter 3.35.4 + Dart 3.9.2
- **状态管理**: Provider
- **本地存储**: Hive + hive_flutter
- **UI设计**: Material Design 3
- **平台**: Android + Web

## 核心功能

### 🎮 游戏系统
- ✅ 10种谜题类型
  - 选择题、填空题、文本输入
  - 图片拼图、密码锁、迷宫
  - 数字密码锁、滑动验证
  - 连线题、排序题
- ✅ 4个示例剧本（神秘花园、古堡探秘、夜巡者、时间之谜）
- ✅ 用户认证系统（注册/登录）
- ✅ 积分等级系统
- ✅ 实时排行榜
- ✅ 社交分享功能

### 👨‍💼 管理员系统（7大模块）
1. **数据统计仪表板**
   - 用户增长趋势图
   - 积分分布图表
   - 剧本完成率统计
   - TOP 10用户排行

2. **会员管理**
   - 用户列表与搜索
   - 积分调整
   - 角色管理
   - 账号封禁

3. **界面管理可视化编辑器**
   - 轮播图配置
   - 视频Banner
   - 可点击区域设置
   - 实时预览

4. **剧本管理**
   - CRUD操作
   - 关卡编辑
   - 富文本支持

5. **产品管理**
   - 商品兑换系统
   - 库存管理
   - 分类管理

6. **勋章管理**
   - 勋章系统配置

7. **谜题演示**
   - 所有谜题类型演示

## 项目结构
```
lib/
├── models/          # 数据模型
├── screens/         # 页面
│   ├── admin/      # 管理员页面
│   ├── auth/       # 认证页面
│   └── ...         # 游戏页面
├── services/        # 业务逻辑
├── widgets/         # 自定义组件
│   └── puzzle_widgets/  # 谜题组件
└── main.dart       # 入口文件

android/            # Android配置
assets/             # 资源文件
web/               # Web配置
```

## 构建信息
- **App名称**: SHANHAI01
- **Package ID**: com.mysterytrail.game
- **版本**: 1.0.0
- **APK大小**: 48.0 MB

## 测试账号
- **管理员**: admin@mysterytrail.com / admin123
- **普通用户**: 可注册新账号

## 运行项目

### 环境要求
- Flutter 3.35.4
- Dart 3.9.2
- Android SDK (API 21+)

### 安装依赖
```bash
flutter pub get
```

### 运行Web预览
```bash
flutter run -d chrome
# 或构建生产版本
flutter build web --release
```

### 构建Android APK
```bash
flutter build apk --release
```

## 许可证
待定

## 联系方式
待定
