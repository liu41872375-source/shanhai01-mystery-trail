import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/script_model.dart';
import '../models/level_model.dart';
import 'admin_script_edit_screen.dart';
import 'admin_level_edit_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  List<ScriptModel> scripts = [];
  String? selectedScriptId;
  List<LevelModel> levels = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() {
      scripts = DatabaseService.getAllScripts();
      if (selectedScriptId != null) {
        levels = DatabaseService.getScriptLevels(selectedScriptId!);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF0F0F1E),
              Color(0xFF1A1A2E),
              Color(0xFF16213E),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // 顶部标题栏
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A2E),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF9C27B0).withValues(alpha: 0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Icon(
                      Icons.admin_panel_settings,
                      color: Color(0xFFFFD700),
                      size: 32,
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        '后台管理',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFFFD700),
                        ),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: _createNewScript,
                      icon: const Icon(Icons.add),
                      label: const Text('新建剧本'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF9C27B0),
                      ),
                    ),
                  ],
                ),
              ),

              // 剧本列表
              Expanded(
                child: Row(
                  children: [
                    // 左侧剧本列表
                    Container(
                      width: 300,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1A2E).withValues(alpha: 0.5),
                        border: Border(
                          right: BorderSide(
                            color: const Color(0xFF9C27B0).withValues(alpha: 0.3),
                            width: 1,
                          ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              '剧本列表 (${scripts.length})',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Expanded(
                            child: ListView.builder(
                              itemCount: scripts.length,
                              itemBuilder: (context, index) {
                                final script = scripts[index];
                                final isSelected = selectedScriptId == script.id;
                                
                                return InkWell(
                                  onTap: () {
                                    setState(() {
                                      selectedScriptId = script.id;
                                      levels = DatabaseService.getScriptLevels(script.id);
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? const Color(0xFF9C27B0).withValues(alpha: 0.3)
                                          : Colors.transparent,
                                      border: Border(
                                        left: BorderSide(
                                          color: isSelected
                                              ? const Color(0xFF9C27B0)
                                              : Colors.transparent,
                                          width: 4,
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                script.title,
                                                style: TextStyle(
                                                  color: isSelected
                                                      ? Colors.white
                                                      : Colors.white70,
                                                  fontWeight: isSelected
                                                      ? FontWeight.bold
                                                      : FontWeight.normal,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                '${script.totalLevels}关 • ${script.difficulty}',
                                                style: const TextStyle(
                                                  color: Colors.white54,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        PopupMenuButton(
                                          icon: const Icon(
                                            Icons.more_vert,
                                            color: Colors.white54,
                                          ),
                                          color: const Color(0xFF1A1A2E),
                                          itemBuilder: (context) => [
                                            PopupMenuItem(
                                              child: const Row(
                                                children: [
                                                  Icon(Icons.edit, color: Color(0xFF2196F3)),
                                                  SizedBox(width: 8),
                                                  Text('编辑', style: TextStyle(color: Colors.white)),
                                                ],
                                              ),
                                              onTap: () {
                                                Future.delayed(Duration.zero, () {
                                                  _editScript(script);
                                                });
                                              },
                                            ),
                                            PopupMenuItem(
                                              child: const Row(
                                                children: [
                                                  Icon(Icons.delete, color: Color(0xFFF44336)),
                                                  SizedBox(width: 8),
                                                  Text('删除', style: TextStyle(color: Colors.white)),
                                                ],
                                              ),
                                              onTap: () {
                                                Future.delayed(Duration.zero, () {
                                                  _deleteScript(script);
                                                });
                                              },
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),

                    // 右侧关卡列表
                    Expanded(
                      child: selectedScriptId == null
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.auto_stories_outlined,
                                    size: 80,
                                    color: Colors.white.withValues(alpha: 0.3),
                                  ),
                                  const SizedBox(height: 16),
                                  const Text(
                                    '请选择一个剧本',
                                    style: TextStyle(
                                      color: Colors.white54,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Row(
                                    children: [
                                      Text(
                                        '关卡列表 (${levels.length})',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const Spacer(),
                                      ElevatedButton.icon(
                                        onPressed: () => _createNewLevel(selectedScriptId!),
                                        icon: const Icon(Icons.add, size: 18),
                                        label: const Text('添加关卡'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(0xFF2196F3),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 8,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: levels.isEmpty
                                      ? Center(
                                          child: Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                Icons.layers_outlined,
                                                size: 60,
                                                color: Colors.white.withValues(alpha: 0.3),
                                              ),
                                              const SizedBox(height: 16),
                                              const Text(
                                                '暂无关卡',
                                                style: TextStyle(
                                                  color: Colors.white54,
                                                  fontSize: 14,
                                                ),
                                              ),
                                            ],
                                          ),
                                        )
                                      : ListView.builder(
                                          padding: const EdgeInsets.symmetric(horizontal: 16),
                                          itemCount: levels.length,
                                          itemBuilder: (context, index) {
                                            final level = levels[index];
                                            return _buildLevelCard(level);
                                          },
                                        ),
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLevelCard(LevelModel level) {
    IconData typeIcon;
    String typeName;
    
    switch (level.questionType) {
      case 'choice':
        typeIcon = Icons.checklist;
        typeName = '选择题';
        break;
      case 'text':
        typeIcon = Icons.text_fields;
        typeName = '填空题';
        break;
      case 'puzzle':
        typeIcon = Icons.extension;
        typeName = '普通拼图';
        break;
      case 'image_puzzle':
        typeIcon = Icons.image;
        typeName = '图片拼图';
        break;
      case 'password_lock':
        typeIcon = Icons.lock;
        typeName = '密码锁';
        break;
      case 'maze':
        typeIcon = Icons.route;
        typeName = '迷宫';
        break;
      default:
        typeIcon = Icons.help;
        typeName = '未知';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF9C27B0).withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFF9C27B0).withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                '${level.levelNumber}',
                style: const TextStyle(
                  color: Color(0xFFFFD700),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  level.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(typeIcon, size: 14, color: const Color(0xFF2196F3)),
                    const SizedBox(width: 4),
                    Text(
                      typeName,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Icon(Icons.stars, size: 14, color: Color(0xFFFFD700)),
                    const SizedBox(width: 4),
                    Text(
                      '${level.points}分',
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit, color: Color(0xFF2196F3)),
            onPressed: () => _editLevel(level),
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Color(0xFFF44336)),
            onPressed: () => _deleteLevel(level),
          ),
        ],
      ),
    );
  }

  void _createNewScript() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AdminScriptEditScreen(),
      ),
    ).then((_) => _loadData());
  }

  void _editScript(ScriptModel script) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AdminScriptEditScreen(script: script),
      ),
    ).then((_) => _loadData());
  }

  void _deleteScript(ScriptModel script) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Text('确认删除', style: TextStyle(color: Colors.white)),
        content: Text(
          '确定要删除剧本"${script.title}"吗?\n这将同时删除所有关卡数据!',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              DatabaseService.deleteScript(script.id);
              Navigator.pop(context);
              setState(() {
                if (selectedScriptId == script.id) {
                  selectedScriptId = null;
                  levels = [];
                }
              });
              _loadData();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('剧本已删除')),
              );
            },
            child: const Text('删除', style: TextStyle(color: Color(0xFFF44336))),
          ),
        ],
      ),
    );
  }

  void _createNewLevel(String scriptId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AdminLevelEditScreen(
          scriptId: scriptId,
          levelNumber: levels.length + 1,
        ),
      ),
    ).then((_) {
      _loadData();
      // 更新剧本的总关卡数
      final updatedLevels = DatabaseService.getScriptLevels(scriptId);
      DatabaseService.updateScriptTotalLevels(scriptId, updatedLevels.length);
    });
  }

  void _editLevel(LevelModel level) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AdminLevelEditScreen(
          scriptId: level.scriptId,
          level: level,
        ),
      ),
    ).then((_) => _loadData());
  }

  void _deleteLevel(LevelModel level) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Text('确认删除', style: TextStyle(color: Colors.white)),
        content: Text(
          '确定要删除关卡"${level.title}"吗?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              DatabaseService.deleteLevel(level.id);
              Navigator.pop(context);
              _loadData();
              // 更新剧本的总关卡数
              final updatedLevels = DatabaseService.getScriptLevels(level.scriptId);
              DatabaseService.updateScriptTotalLevels(level.scriptId, updatedLevels.length);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('关卡已删除')),
              );
            },
            child: const Text('删除', style: TextStyle(color: Color(0xFFF44336))),
          ),
        ],
      ),
    );
  }
}
