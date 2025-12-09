import 'dart:async';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../models/script_model.dart';
import '../models/level_model.dart';
import '../models/user_progress.dart';
import '../models/leaderboard_entry.dart';
import '../services/database_service.dart';
import '../widgets/question_widget.dart';

class GameScreen extends StatefulWidget {
  final ScriptModel script;
  final List<LevelModel> levels;
  final UserProgress progress;

  const GameScreen({
    super.key,
    required this.script,
    required this.levels,
    required this.progress,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late LevelModel currentLevel;
  late UserProgress currentProgress;
  Timer? gameTimer;
  int elapsedSeconds = 0;
  bool isAnswering = false;

  @override
  void initState() {
    super.initState();
    currentProgress = widget.progress;
    _loadCurrentLevel();
    _startTimer();
  }

  @override
  void dispose() {
    gameTimer?.cancel();
    super.dispose();
  }

  void _loadCurrentLevel() {
    final levelIndex = currentProgress.currentLevel - 1;
    if (levelIndex < widget.levels.length) {
      setState(() {
        currentLevel = widget.levels[levelIndex];
      });
    }
  }

  void _startTimer() {
    elapsedSeconds = currentProgress.totalTime;
    gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        elapsedSeconds++;
      });
    });
  }

  Future<void> _submitAnswer(String answer) async {
    if (isAnswering) return;
    
    setState(() {
      isAnswering = true;
    });

    // 检查答案
    final isCorrect = answer.trim().toLowerCase() == 
        currentLevel.correctAnswer.trim().toLowerCase();

    if (isCorrect) {
      // 答对了
      _showResultDialog(
        true,
        '回答正确!',
        '恭喜你解开了这个谜题',
        () => _nextLevel(),
      );
    } else {
      // 答错了
      _showResultDialog(
        false,
        '回答错误',
        '再想想看,线索就在眼前...',
        () {
          setState(() {
            isAnswering = false;
          });
        },
      );
    }
  }

  void _showResultDialog(
    bool isCorrect,
    String title,
    String message,
    VoidCallback onConfirm,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isCorrect
                ? const Color(0xFF4CAF50)
                : const Color(0xFFF44336),
            width: 2,
          ),
        ),
        title: Row(
          children: [
            Icon(
              isCorrect ? Icons.check_circle : Icons.cancel,
              color: isCorrect ? const Color(0xFF4CAF50) : const Color(0xFFF44336),
              size: 32,
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
        content: Text(
          message,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 16,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              onConfirm();
            },
            child: Text(
              isCorrect ? '继续' : '重试',
              style: TextStyle(
                color: isCorrect
                    ? const Color(0xFF4CAF50)
                    : const Color(0xFF9C27B0),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _nextLevel() async {
    // 更新进度
    final newCompletedLevels = List<int>.from(currentProgress.completedLevels);
    if (!newCompletedLevels.contains(currentLevel.levelNumber)) {
      newCompletedLevels.add(currentLevel.levelNumber);
    }

    final newScore = currentProgress.score + currentLevel.points;
    final isLastLevel = currentProgress.currentLevel >= widget.levels.length;

    currentProgress = currentProgress.copyWith(
      currentLevel: currentProgress.currentLevel + 1,
      totalTime: elapsedSeconds,
      score: newScore,
      completedLevels: newCompletedLevels,
      isCompleted: isLastLevel,
      completedTime: isLastLevel ? DateTime.now() : null,
    );

    await DatabaseService.saveUserProgress(currentProgress);

    if (isLastLevel) {
      // 游戏完成
      await _completeGame();
    } else {
      // 加载下一关
      setState(() {
        isAnswering = false;
      });
      _loadCurrentLevel();
    }
  }

  Future<void> _completeGame() async {
    gameTimer?.cancel();

    // 更新用户积分
    final user = DatabaseService.getCurrentUser();
    final scriptPoints = Map<String, int>.from(user.scriptPoints);
    scriptPoints[widget.script.id] = currentProgress.score;

    final updatedUser = user.copyWith(
      totalPoints: user.totalPoints + widget.script.rewardPoints,
      completedScripts: user.completedScripts + 1,
      scriptPoints: scriptPoints,
    );

    await DatabaseService.updateUserProfile(updatedUser);

    // 添加到排行榜
    final leaderboardEntry = LeaderboardEntry(
      userId: user.id,
      username: user.username,
      scriptId: widget.script.id,
      scriptTitle: widget.script.title,
      score: currentProgress.score,
      completionTime: elapsedSeconds,
      completedAt: DateTime.now(),
    );

    await DatabaseService.addLeaderboardEntry(leaderboardEntry);

    // 显示完成对话框
    if (mounted) {
      _showCompletionDialog();
    }
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(
            color: Color(0xFFFFD700),
            width: 2,
          ),
        ),
        title: Column(
          children: [
            const Icon(
              Icons.emoji_events,
              color: Color(0xFFFFD700),
              size: 64,
            ),
            const SizedBox(height: 16),
            const Text(
              '恭喜通关!',
              style: TextStyle(
                color: Color(0xFFFFD700),
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildStatRow('完成时间', _formatTime(elapsedSeconds)),
            _buildStatRow('获得积分', '+${widget.script.rewardPoints}'),
            _buildStatRow('总得分', '${currentProgress.score}'),
          ],
        ),
        actions: [
          // 分享按钮
          TextButton.icon(
            onPressed: () {
              _shareAchievement();
            },
            icon: const Icon(Icons.share, color: Color(0xFF2196F3)),
            label: const Text(
              '分享成绩',
              style: TextStyle(
                color: Color(0xFF2196F3),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text(
              '返回首页',
              style: TextStyle(
                color: Color(0xFF9C27B0),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 16,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFFFFD700),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  void _shareAchievement() {
    final shareText = '''
🎉 我在Mystery Trail完成了【${widget.script.title}】!

⏱️ 用时: ${_formatTime(elapsedSeconds)}
⭐ 得分: ${currentProgress.score}分
🏆 获得积分: +${widget.script.rewardPoints}分

快来挑战更多解密剧本吧! #Mystery Trail #解密游戏
    ''';
    
    Share.share(shareText);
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
              // 顶部状态栏
              Container(
                padding: const EdgeInsets.all(16),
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
                      onPressed: () {
                        // 保存进度
                        currentProgress = currentProgress.copyWith(
                          totalTime: elapsedSeconds,
                        );
                        DatabaseService.saveUserProgress(currentProgress);
                        Navigator.of(context).pop();
                      },
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            '关卡 ${currentLevel.levelNumber}/${widget.levels.length}',
                            style: const TextStyle(
                              color: Color(0xFFFFD700),
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          LinearProgressIndicator(
                            value: currentLevel.levelNumber / widget.levels.length,
                            backgroundColor: Colors.white24,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Color(0xFF9C27B0),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2196F3).withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFF2196F3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.timer,
                            color: Color(0xFF2196F3),
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatTime(elapsedSeconds),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              // 问题区域
              Expanded(
                child: QuestionWidget(
                  level: currentLevel,
                  onSubmit: _submitAnswer,
                  isAnswering: isAnswering,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
