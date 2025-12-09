import 'package:flutter/material.dart';
import '../widgets/puzzle_widgets/number_lock_widget.dart';
import '../widgets/puzzle_widgets/slide_verification_widget.dart';
import '../widgets/puzzle_widgets/line_connection_widget.dart';
import '../widgets/puzzle_widgets/sequence_puzzle_widget.dart';

// 谜题演示界面
class PuzzleDemoScreen extends StatefulWidget {
  const PuzzleDemoScreen({super.key});

  @override
  State<PuzzleDemoScreen> createState() => _PuzzleDemoScreenState();
}

class _PuzzleDemoScreenState extends State<PuzzleDemoScreen> {
  int _selectedPuzzleIndex = 0;

  final List<PuzzleDemo> _puzzles = [
    PuzzleDemo(
      title: '数字密码锁',
      description: '滚动数字转轮找到正确的4位密码',
      icon: Icons.lock,
      color: const Color(0xFFFFD700),
    ),
    PuzzleDemo(
      title: '滑动验证',
      description: '向右滑动滑块完成验证',
      icon: Icons.swipe_right,
      color: const Color(0xFF4ECDC4),
    ),
    PuzzleDemo(
      title: '连线题',
      description: '连接左右两侧正确的配对',
      icon: Icons.timeline,
      color: const Color(0xFFFF6B6B),
    ),
    PuzzleDemo(
      title: '排序题',
      description: '拖动调整项目到正确的顺序',
      icon: Icons.reorder,
      color: const Color(0xFF9B59B6),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        title: const Text('谜题类型演示', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF16213E),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Row(
        children: [
          _buildSidebar(),
          Expanded(child: _buildPuzzleContent()),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 250,
      decoration: const BoxDecoration(
        color: Color(0xFF16213E),
        border: Border(right: BorderSide(color: Colors.white12)),
      ),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _puzzles.length,
        itemBuilder: (context, index) {
          final puzzle = _puzzles[index];
          final isSelected = _selectedPuzzleIndex == index;

          return Card(
            color: isSelected ? const Color(0xFF1A1A2E) : const Color(0xFF16213E),
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: isSelected ? puzzle.color : Colors.white12,
                width: 2,
              ),
            ),
            child: InkWell(
              onTap: () => setState(() => _selectedPuzzleIndex = index),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          puzzle.icon,
                          color: puzzle.color,
                          size: 32,
                        ),
                        const Spacer(),
                        if (isSelected)
                          Icon(
                            Icons.check_circle,
                            color: puzzle.color,
                            size: 20,
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      puzzle.title,
                      style: TextStyle(
                        color: isSelected ? puzzle.color : Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      puzzle.description,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPuzzleContent() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: _buildSelectedPuzzle(),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedPuzzle() {
    switch (_selectedPuzzleIndex) {
      case 0:
        return NumberLockWidget(
          correctAnswer: '1234',
          onSubmit: _handlePuzzleResult,
        );
      case 1:
        return SlideVerificationWidget(
          onSubmit: _handlePuzzleResult,
        );
      case 2:
        return LineConnectionWidget(
          correctPairs: {
            '太阳': '白天',
            '月亮': '夜晚',
            '春天': '开花',
            '冬天': '下雪',
          },
          onSubmit: _handlePuzzleResult,
        );
      case 3:
        return SequencePuzzleWidget(
          correctSequence: [
            '第一步: 打开密室大门',
            '第二步: 寻找隐藏线索',
            '第三步: 破解机关密码',
            '第四步: 获得宝藏钥匙',
            '第五步: 成功逃脱密室',
          ],
          onSubmit: _handlePuzzleResult,
        );
      default:
        return const SizedBox();
    }
  }

  void _handlePuzzleResult(bool isCorrect) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF16213E),
        title: Row(
          children: [
            Icon(
              isCorrect ? Icons.check_circle : Icons.cancel,
              color: isCorrect ? const Color(0xFF4ECDC4) : const Color(0xFFFF6B6B),
              size: 32,
            ),
            const SizedBox(width: 12),
            Text(
              isCorrect ? '回答正确!' : '回答错误',
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
        content: Text(
          isCorrect 
              ? '恭喜你完成了这个谜题!' 
              : '再试一次吧!',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              if (isCorrect && _selectedPuzzleIndex < _puzzles.length - 1) {
                setState(() => _selectedPuzzleIndex++);
              } else if (isCorrect) {
                // 回到第一个
                setState(() => _selectedPuzzleIndex = 0);
              }
            },
            child: Text(
              isCorrect ? '下一题' : '再试一次',
              style: const TextStyle(color: Color(0xFFFFD700)),
            ),
          ),
        ],
      ),
    );
  }
}

class PuzzleDemo {
  final String title;
  final String description;
  final IconData icon;
  final Color color;

  PuzzleDemo({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });
}
