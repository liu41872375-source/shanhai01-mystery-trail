import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/leaderboard_entry.dart';
import '../models/script_model.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  List<ScriptModel> scripts = [];
  String? selectedScriptId;
  List<LeaderboardEntry> entries = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() {
      scripts = DatabaseService.getAllScripts();
      if (scripts.isNotEmpty && selectedScriptId == null) {
        selectedScriptId = scripts.first.id;
      }
      if (selectedScriptId != null) {
        entries = DatabaseService.getScriptLeaderboard(selectedScriptId!);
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
              // 标题
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    const Icon(
                      Icons.emoji_events,
                      color: Color(0xFFFFD700),
                      size: 32,
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      '排行榜',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFFFD700),
                      ),
                    ),
                  ],
                ),
              ),
              
              // 剧本选择
              Container(
                height: 50,
                margin: const EdgeInsets.symmetric(horizontal: 20),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: scripts.length,
                  itemBuilder: (context, index) {
                    final script = scripts[index];
                    final isSelected = selectedScriptId == script.id;
                    
                    return Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            selectedScriptId = script.id;
                            entries = DatabaseService.getScriptLeaderboard(script.id);
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFF9C27B0)
                                : const Color(0xFF1A1A2E),
                            borderRadius: BorderRadius.circular(25),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFF9C27B0)
                                  : const Color(0xFF9C27B0).withValues(alpha: 0.3),
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              script.title,
                              style: TextStyle(
                                color: isSelected ? Colors.white : Colors.white70,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              
              const SizedBox(height: 20),
              
              // 排行榜列表
              Expanded(
                child: entries.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.emoji_events_outlined,
                              size: 64,
                              color: Colors.white.withValues(alpha: 0.3),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              '暂无排行记录',
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              '完成剧本后即可上榜',
                              style: TextStyle(
                                color: Colors.white38,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: entries.length,
                        itemBuilder: (context, index) {
                          return _buildLeaderboardItem(entries[index]);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLeaderboardItem(LeaderboardEntry entry) {
    Color rankColor;
    IconData? medalIcon;
    
    if (entry.rank == 1) {
      rankColor = const Color(0xFFFFD700); // 金色
      medalIcon = Icons.workspace_premium;
    } else if (entry.rank == 2) {
      rankColor = const Color(0xFFC0C0C0); // 银色
      medalIcon = Icons.workspace_premium;
    } else if (entry.rank == 3) {
      rankColor = const Color(0xFFCD7F32); // 铜色
      medalIcon = Icons.workspace_premium;
    } else {
      rankColor = Colors.white70;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: entry.rank <= 3
              ? [
                  const Color(0xFF1A1A2E),
                  rankColor.withValues(alpha: 0.1),
                ]
              : [
                  const Color(0xFF1A1A2E),
                  const Color(0xFF1A1A2E),
                ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: entry.rank <= 3
              ? rankColor.withValues(alpha: 0.5)
              : const Color(0xFF9C27B0).withValues(alpha: 0.3),
          width: entry.rank <= 3 ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          // 排名
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: entry.rank <= 3
                  ? rankColor.withValues(alpha: 0.2)
                  : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(
                color: rankColor,
                width: 2,
              ),
            ),
            child: Center(
              child: medalIcon != null
                  ? Icon(medalIcon, color: rankColor, size: 28)
                  : Text(
                      '${entry.rank}',
                      style: TextStyle(
                        color: rankColor,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
          
          const SizedBox(width: 16),
          
          // 用户信息
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.username,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.timer,
                      size: 14,
                      color: const Color(0xFF2196F3),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _formatTime(entry.completionTime),
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // 得分
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFF9C27B0).withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFF9C27B0),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.stars,
                  color: Color(0xFFFFD700),
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  '${entry.score}',
                  style: const TextStyle(
                    color: Color(0xFFFFD700),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '$minutes:${secs.toString().padLeft(2, '0')}';
  }
}
