import 'package:flutter/material.dart';

// 排序题谜题组件
class SequencePuzzleWidget extends StatefulWidget {
  final List<String> correctSequence; // 正确的顺序
  final Function(bool) onSubmit;

  const SequencePuzzleWidget({
    super.key,
    required this.correctSequence,
    required this.onSubmit,
  });

  @override
  State<SequencePuzzleWidget> createState() => _SequencePuzzleWidgetState();
}

class _SequencePuzzleWidgetState extends State<SequencePuzzleWidget> {
  late List<String> _currentSequence;

  @override
  void initState() {
    super.initState();
    _currentSequence = List.from(widget.correctSequence)..shuffle();
  }

  void _swapItems(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final item = _currentSequence.removeAt(oldIndex);
      _currentSequence.insert(newIndex, item);
    });
  }

  void _checkAnswer() {
    bool isCorrect = true;
    for (int i = 0; i < widget.correctSequence.length; i++) {
      if (_currentSequence[i] != widget.correctSequence[i]) {
        isCorrect = false;
        break;
      }
    }

    widget.onSubmit(isCorrect);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF16213E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFD700)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.reorder,
            size: 48,
            color: Color(0xFFFFD700),
          ),
          const SizedBox(height: 16),
          const Text(
            '排序题',
            style: TextStyle(
              color: Color(0xFFFFD700),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '长按拖动项目调整顺序',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 24),
          Container(
            constraints: const BoxConstraints(maxHeight: 400),
            child: ReorderableListView(
              shrinkWrap: true,
              onReorder: _swapItems,
              proxyDecorator: (child, index, animation) {
                return AnimatedBuilder(
                  animation: animation,
                  builder: (context, child) {
                    return Material(
                      elevation: 8,
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      child: child,
                    );
                  },
                  child: child,
                );
              },
              children: List.generate(
                _currentSequence.length,
                (index) {
                  final item = _currentSequence[index];
                  return Container(
                    key: ValueKey(item),
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A2E),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFFD700)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFD700).withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(
                                color: Color(0xFFFFD700),
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            item,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const Icon(
                          Icons.drag_handle,
                          color: Color(0xFFFFD700),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _checkAnswer,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFD700),
                foregroundColor: const Color(0xFF1A1A2E),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                '提交答案',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
