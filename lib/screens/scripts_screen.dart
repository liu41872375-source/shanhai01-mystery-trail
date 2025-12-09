import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/script_model.dart';
import '../models/user_profile.dart';
import '../widgets/script_card.dart';
import 'script_detail_screen.dart';

class ScriptsScreen extends StatefulWidget {
  const ScriptsScreen({super.key});

  @override
  State<ScriptsScreen> createState() => _ScriptsScreenState();
}

class _ScriptsScreenState extends State<ScriptsScreen> {
  List<ScriptModel> scripts = [];
  UserProfile? currentUser;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() {
      scripts = DatabaseService.getAllScripts();
      currentUser = DatabaseService.getCurrentUser();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFF0F0F1E),
              const Color(0xFF1A1A2E),
              const Color(0xFF16213E),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              // 顶部标题栏
              SliverAppBar(
                expandedHeight: 160,
                floating: false,
                pinned: true,
                backgroundColor: Colors.transparent,
                flexibleSpace: FlexibleSpaceBar(
                  title: const Text(
                    'Mystery Trail',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFFD700),
                      shadows: [
                        Shadow(
                          color: Color(0xFF9C27B0),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                  ),
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF9C27B0).withValues(alpha: 0.3),
                          const Color(0xFF2196F3).withValues(alpha: 0.3),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.lock_open,
                        size: 60,
                        color: Colors.white.withValues(alpha: 0.2),
                      ),
                    ),
                  ),
                ),
              ),
              
              // 用户积分信息
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF9C27B0).withValues(alpha: 0.2),
                          const Color(0xFF2196F3).withValues(alpha: 0.2),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFFFD700).withValues(alpha: 0.3),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem(
                          Icons.stars,
                          '总积分',
                          '${currentUser?.totalPoints ?? 0}',
                        ),
                        Container(
                          height: 40,
                          width: 1,
                          color: Colors.white24,
                        ),
                        _buildStatItem(
                          Icons.check_circle,
                          '已完成',
                          '${currentUser?.completedScripts ?? 0}',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              
              // 剧本列表
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final script = scripts[index];
                      final canPlay = !script.isLocked || 
                          (currentUser?.totalPoints ?? 0) >= script.requiredPoints;
                      
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: ScriptCard(
                          script: script,
                          canPlay: canPlay,
                          onTap: () {
                            if (canPlay) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ScriptDetailScreen(script: script),
                                ),
                              ).then((_) => _loadData());
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('需要 ${script.requiredPoints} 积分解锁'),
                                  backgroundColor: const Color(0xFF9C27B0),
                                ),
                              );
                            }
                          },
                        ),
                      );
                    },
                    childCount: scripts.length,
                  ),
                ),
              ),
              
              // 底部间距
              const SliverToBoxAdapter(
                child: SizedBox(height: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFFFFD700), size: 28),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFFFFD700),
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
