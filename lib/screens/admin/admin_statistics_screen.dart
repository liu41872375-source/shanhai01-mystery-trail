import 'package:flutter/material.dart';
import '../../services/database_service.dart';
import '../../models/user_model.dart';
import '../../models/script_model.dart';

class AdminStatisticsScreen extends StatefulWidget {
  const AdminStatisticsScreen({super.key});

  @override
  State<AdminStatisticsScreen> createState() => _AdminStatisticsScreenState();
}

class _AdminStatisticsScreenState extends State<AdminStatisticsScreen> {
  List<UserModel> _users = [];
  List<ScriptModel> _scripts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final users = await DatabaseService.getAllUsers();
      final scripts = DatabaseService.getAllScripts();
      setState(() {
        _users = users;
        _scripts = scripts;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        title: const Text('数据统计', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF16213E),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFFD700)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildOverviewCards(),
                  const SizedBox(height: 32),
                  _buildUserGrowthChart(),
                  const SizedBox(height: 32),
                  _buildPointsDistribution(),
                  const SizedBox(height: 32),
                  _buildScriptCompletion(),
                  const SizedBox(height: 32),
                  _buildTopUsers(),
                ],
              ),
            ),
    );
  }

  // 总览卡片
  Widget _buildOverviewCards() {
    final totalUsers = _users.length;
    final activeUsers = _users.where((u) => !u.isBanned).length;
    final totalPoints = _users.fold(0, (sum, user) => sum + user.totalPoints);
    final avgPoints = totalUsers > 0 ? (totalPoints / totalUsers).round() : 0;

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            '总用户数',
            totalUsers.toString(),
            Icons.people,
            const Color(0xFF2196F3),
            '$activeUsers 活跃',
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            '总积分',
            totalPoints.toString(),
            Icons.stars,
            const Color(0xFFFFD700),
            '平均 $avgPoints',
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            '剧本数量',
            _scripts.length.toString(),
            Icons.auto_stories,
            const Color(0xFF4ECDC4),
            '${_scripts.where((s) => !s.isLocked).length} 可用',
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            '完成率',
            '${_calculateCompletionRate()}%',
            Icons.trending_up,
            const Color(0xFFFF6B6B),
            '平均通关',
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF16213E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 32),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '实时',
                  style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(color: color, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // 用户增长图表
  Widget _buildUserGrowthChart() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF16213E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '用户增长趋势',
                style: TextStyle(
                  color: Color(0xFFFFD700),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A2E),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  '近7天',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: _buildBarChart(_getUserGrowthData()),
          ),
        ],
      ),
    );
  }

  // 积分分布
  Widget _buildPointsDistribution() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF16213E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '积分分布',
            style: TextStyle(
              color: Color(0xFFFFD700),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: _buildPointsChart(),
          ),
        ],
      ),
    );
  }

  Widget _buildPointsChart() {
    final distribution = _getPointsDistribution();
    
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: distribution.entries.map((entry) {
        final maxCount = distribution.values.reduce((a, b) => a > b ? a : b);
        final height = maxCount > 0 ? (entry.value / maxCount * 150) : 0.0;
        
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  '${entry.value}',
                  style: const TextStyle(
                    color: Color(0xFFFFD700),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  height: height,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        const Color(0xFFFFD700),
                        const Color(0xFFFFD700).withValues(alpha: 0.5),
                      ],
                    ),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  entry.key,
                  style: const TextStyle(color: Colors.white70, fontSize: 10),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  // 剧本完成情况
  Widget _buildScriptCompletion() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF16213E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '剧本完成统计',
            style: TextStyle(
              color: Color(0xFFFFD700),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          ...(_scripts.take(5).map((script) => _buildScriptProgressBar(script))),
        ],
      ),
    );
  }

  Widget _buildScriptProgressBar(ScriptModel script) {
    final completionCount = _users.where((u) => 
      u.scriptPoints.containsKey(script.id) && u.scriptPoints[script.id]! >= script.rewardPoints
    ).length;
    final percentage = _users.isNotEmpty ? (completionCount / _users.length * 100) : 0.0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  script.title,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '$completionCount/${_users.length} (${percentage.toStringAsFixed(1)}%)',
                style: const TextStyle(color: Color(0xFFFFD700), fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: percentage / 100,
              minHeight: 8,
              backgroundColor: const Color(0xFF1A1A2E),
              valueColor: AlwaysStoppedAnimation<Color>(
                _getProgressColor(percentage),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getProgressColor(double percentage) {
    if (percentage >= 80) return const Color(0xFF4ECDC4);
    if (percentage >= 50) return const Color(0xFFFFD700);
    if (percentage >= 30) return const Color(0xFFFF6B6B);
    return Colors.red;
  }

  // Top用户榜单
  Widget _buildTopUsers() {
    final sortedUsers = List<UserModel>.from(_users)
      ..sort((a, b) => b.totalPoints.compareTo(a.totalPoints));
    final topUsers = sortedUsers.take(10).toList();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF16213E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'TOP 10 用户',
            style: TextStyle(
              color: Color(0xFFFFD700),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ...topUsers.asMap().entries.map((entry) {
            final index = entry.key;
            final user = entry.value;
            return _buildTopUserCard(index + 1, user);
          }),
        ],
      ),
    );
  }

  Widget _buildTopUserCard(int rank, UserModel user) {
    Color rankColor;
    IconData rankIcon;
    
    if (rank == 1) {
      rankColor = const Color(0xFFFFD700);
      rankIcon = Icons.workspace_premium;
    } else if (rank == 2) {
      rankColor = const Color(0xFFC0C0C0);
      rankIcon = Icons.workspace_premium;
    } else if (rank == 3) {
      rankColor = const Color(0xFFCD7F32);
      rankIcon = Icons.workspace_premium;
    } else {
      rankColor = Colors.white54;
      rankIcon = Icons.person;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(8),
        border: rank <= 3 ? Border.all(color: rankColor.withValues(alpha: 0.3)) : null,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: rankColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: rank <= 3
                  ? Icon(rankIcon, color: rankColor, size: 24)
                  : Text(
                      '$rank',
                      style: TextStyle(
                        color: rankColor,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.username,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  user.title,
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  const Icon(Icons.stars, color: Color(0xFFFFD700), size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '${user.totalPoints}',
                    style: const TextStyle(
                      color: Color(0xFFFFD700),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Text(
                '${user.completedScripts}剧本',
                style: const TextStyle(color: Colors.white54, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 柱状图组件
  Widget _buildBarChart(Map<String, int> data) {
    if (data.isEmpty) {
      return const Center(
        child: Text(
          '暂无数据',
          style: TextStyle(color: Colors.white54),
        ),
      );
    }

    final maxValue = data.values.reduce((a, b) => a > b ? a : b);
    
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: data.entries.map((entry) {
        final height = maxValue > 0 ? (entry.value / maxValue * 150) : 0.0;
        
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  '${entry.value}',
                  style: const TextStyle(
                    color: Color(0xFF4ECDC4),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  height: height,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        const Color(0xFF4ECDC4),
                        const Color(0xFF4ECDC4).withValues(alpha: 0.5),
                      ],
                    ),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  entry.key,
                  style: const TextStyle(color: Colors.white70, fontSize: 10),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  // 数据计算方法
  Map<String, int> _getUserGrowthData() {
    // 模拟近7天数据
    final today = DateTime.now();
    final data = <String, int>{};
    
    for (int i = 6; i >= 0; i--) {
      final date = today.subtract(Duration(days: i));
      final dayLabel = '${date.month}/${date.day}';
      
      // 统计该日期之前注册的用户数
      final count = _users.where((user) {
        return user.createdAt.isBefore(date.add(const Duration(days: 1)));
      }).length;
      
      data[dayLabel] = count;
    }
    
    return data;
  }

  Map<String, int> _getPointsDistribution() {
    final ranges = {
      '0-100': 0,
      '101-300': 0,
      '301-600': 0,
      '601-1000': 0,
      '1000+': 0,
    };

    for (var user in _users) {
      if (user.totalPoints <= 100) {
        ranges['0-100'] = ranges['0-100']! + 1;
      } else if (user.totalPoints <= 300) {
        ranges['101-300'] = ranges['101-300']! + 1;
      } else if (user.totalPoints <= 600) {
        ranges['301-600'] = ranges['301-600']! + 1;
      } else if (user.totalPoints <= 1000) {
        ranges['601-1000'] = ranges['601-1000']! + 1;
      } else {
        ranges['1000+'] = ranges['1000+']! + 1;
      }
    }

    return ranges;
  }

  int _calculateCompletionRate() {
    if (_users.isEmpty || _scripts.isEmpty) return 0;
    
    int totalCompletions = 0;
    for (var user in _users) {
      totalCompletions += user.completedScripts;
    }
    
    final possibleCompletions = _users.length * _scripts.length;
    return possibleCompletions > 0 
        ? ((totalCompletions / possibleCompletions) * 100).round() 
        : 0;
  }
}
