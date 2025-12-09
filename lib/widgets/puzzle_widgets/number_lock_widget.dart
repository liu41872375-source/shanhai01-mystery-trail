import 'package:flutter/material.dart';

// 数字锁谜题组件
class NumberLockWidget extends StatefulWidget {
  final String correctAnswer; // 正确答案,如 "1234"
  final Function(bool) onSubmit;

  const NumberLockWidget({
    super.key,
    required this.correctAnswer,
    required this.onSubmit,
  });

  @override
  State<NumberLockWidget> createState() => _NumberLockWidgetState();
}

class _NumberLockWidgetState extends State<NumberLockWidget> {
  final List<int> _numbers = [0, 0, 0, 0];
  
  void _incrementNumber(int index) {
    setState(() {
      _numbers[index] = (_numbers[index] + 1) % 10;
    });
  }

  void _decrementNumber(int index) {
    setState(() {
      _numbers[index] = (_numbers[index] - 1 + 10) % 10;
    });
  }

  void _checkAnswer() {
    final userAnswer = _numbers.join();
    widget.onSubmit(userAnswer == widget.correctAnswer);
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
            Icons.lock,
            size: 48,
            color: Color(0xFFFFD700),
          ),
          const SizedBox(height: 16),
          const Text(
            '数字密码锁',
            style: TextStyle(
              color: Color(0xFFFFD700),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '滚动数字找到正确的密码',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(4, (index) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: _buildNumberWheel(index),
              );
            }),
          ),
          const SizedBox(height: 32),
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
                '解锁',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNumberWheel(int index) {
    return Container(
      width: 60,
      height: 140,
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFD700)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.keyboard_arrow_up, color: Color(0xFFFFD700)),
            onPressed: () => _incrementNumber(index),
          ),
          Text(
            '${_numbers[index]}',
            style: const TextStyle(
              color: Color(0xFFFFD700),
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFFFFD700)),
            onPressed: () => _decrementNumber(index),
          ),
        ],
      ),
    );
  }
}
