import 'package:flutter/material.dart';

// 连线题谜题组件
class LineConnectionWidget extends StatefulWidget {
  final Map<String, String> correctPairs; // 正确的配对关系
  final Function(bool) onSubmit;

  const LineConnectionWidget({
    super.key,
    required this.correctPairs,
    required this.onSubmit,
  });

  @override
  State<LineConnectionWidget> createState() => _LineConnectionWidgetState();
}

class _LineConnectionWidgetState extends State<LineConnectionWidget> {
  Map<String, String> _userPairs = {};
  String? _selectedLeft;
  
  List<String> get _leftItems => widget.correctPairs.keys.toList()..shuffle();
  List<String> get _rightItems => widget.correctPairs.values.toList()..shuffle();

  void _selectLeftItem(String item) {
    setState(() {
      _selectedLeft = item;
    });
  }

  void _selectRightItem(String item) {
    if (_selectedLeft != null) {
      setState(() {
        _userPairs[_selectedLeft!] = item;
        _selectedLeft = null;
      });
    }
  }

  void _clearConnection(String leftItem) {
    setState(() {
      _userPairs.remove(leftItem);
    });
  }

  void _checkAnswer() {
    if (_userPairs.length != widget.correctPairs.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请完成所有连线')),
      );
      return;
    }

    bool isCorrect = true;
    for (var entry in widget.correctPairs.entries) {
      if (_userPairs[entry.key] != entry.value) {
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
            Icons.timeline,
            size: 48,
            color: Color(0xFFFFD700),
          ),
          const SizedBox(height: 16),
          const Text(
            '连线题',
            style: TextStyle(
              color: Color(0xFFFFD700),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '点击左侧项目,再点击右侧对应项目进行连线',
            style: TextStyle(color: Colors.white70, fontSize: 14),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              // 左侧列表
              Expanded(
                child: Column(
                  children: _leftItems.map((item) {
                    final isSelected = _selectedLeft == item;
                    final isConnected = _userPairs.containsKey(item);
                    
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        onTap: () => _selectLeftItem(item),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isSelected 
                                ? const Color(0xFFFFD700).withValues(alpha: 0.2)
                                : const Color(0xFF1A1A2E),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSelected 
                                  ? const Color(0xFFFFD700)
                                  : isConnected
                                      ? const Color(0xFF4ECDC4)
                                      : Colors.white24,
                              width: 2,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item,
                                  style: TextStyle(
                                    color: isSelected 
                                        ? const Color(0xFFFFD700)
                                        : Colors.white,
                                    fontSize: 14,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (isConnected)
                                IconButton(
                                  icon: const Icon(Icons.close, size: 16),
                                  color: Colors.white54,
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  onPressed: () => _clearConnection(item),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              // 连线指示
              Container(
                width: 40,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _leftItems.length,
                    (index) => Container(
                      height: 60,
                      child: CustomPaint(
                        painter: _userPairs.containsKey(_leftItems[index])
                            ? LinePainter()
                            : null,
                      ),
                    ),
                  ),
                ),
              ),
              // 右侧列表
              Expanded(
                child: Column(
                  children: _rightItems.map((item) {
                    final isConnected = _userPairs.values.contains(item);
                    
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        onTap: () => _selectRightItem(item),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1A1A2E),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isConnected
                                  ? const Color(0xFF4ECDC4)
                                  : Colors.white24,
                              width: 2,
                            ),
                          ),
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
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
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

class LinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF4ECDC4)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(0, size.height / 2)
      ..lineTo(size.width, size.height / 2);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
