import 'package:flutter/material.dart';

// 滑动验证谜题组件
class SlideVerificationWidget extends StatefulWidget {
  final Function(bool) onSubmit;

  const SlideVerificationWidget({
    super.key,
    required this.onSubmit,
  });

  @override
  State<SlideVerificationWidget> createState() => _SlideVerificationWidgetState();
}

class _SlideVerificationWidgetState extends State<SlideVerificationWidget> {
  double _slidePosition = 0;
  bool _isCompleted = false;
  final double _threshold = 0.95; // 95%以上算成功

  void _onDragUpdate(DragUpdateDetails details, double maxWidth) {
    setState(() {
      _slidePosition += details.delta.dx;
      _slidePosition = _slidePosition.clamp(0.0, maxWidth - 60);
    });
  }

  void _onDragEnd(double maxWidth) {
    final progress = _slidePosition / (maxWidth - 60);
    
    if (progress >= _threshold) {
      setState(() {
        _isCompleted = true;
        _slidePosition = maxWidth - 60;
      });
      
      Future.delayed(const Duration(milliseconds: 500), () {
        widget.onSubmit(true);
      });
    } else {
      setState(() {
        _slidePosition = 0;
      });
    }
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
            Icons.swipe_right,
            size: 48,
            color: Color(0xFFFFD700),
          ),
          const SizedBox(height: 16),
          const Text(
            '滑动验证',
            style: TextStyle(
              color: Color(0xFFFFD700),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '向右滑动滑块完成验证',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 32),
          LayoutBuilder(
            builder: (context, constraints) {
              final maxWidth = constraints.maxWidth;
              
              return Container(
                height: 60,
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A2E),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _isCompleted 
                        ? const Color(0xFF4ECDC4) 
                        : const Color(0xFFFFD700),
                  ),
                ),
                child: Stack(
                  children: [
                    // 进度背景
                    ClipRRect(
                      borderRadius: BorderRadius.circular(11),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: _slidePosition + 30,
                        height: 60,
                        color: _isCompleted 
                            ? const Color(0xFF4ECDC4).withValues(alpha: 0.2)
                            : const Color(0xFFFFD700).withValues(alpha: 0.2),
                      ),
                    ),
                    // 提示文字
                    Center(
                      child: Text(
                        _isCompleted ? '验证成功' : '向右滑动',
                        style: TextStyle(
                          color: _isCompleted 
                              ? const Color(0xFF4ECDC4)
                              : Colors.white54,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    // 滑块
                    AnimatedPositioned(
                      duration: _isCompleted 
                          ? const Duration(milliseconds: 200) 
                          : Duration.zero,
                      left: _slidePosition,
                      child: GestureDetector(
                        onHorizontalDragUpdate: (details) {
                          if (!_isCompleted) {
                            _onDragUpdate(details, maxWidth);
                          }
                        },
                        onHorizontalDragEnd: (_) {
                          if (!_isCompleted) {
                            _onDragEnd(maxWidth);
                          }
                        },
                        child: Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: _isCompleted 
                                ? const Color(0xFF4ECDC4)
                                : const Color(0xFFFFD700),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: (_isCompleted 
                                    ? const Color(0xFF4ECDC4)
                                    : const Color(0xFFFFD700)).withValues(alpha: 0.5),
                                blurRadius: 8,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Icon(
                            _isCompleted ? Icons.check : Icons.keyboard_double_arrow_right,
                            color: const Color(0xFF1A1A2E),
                            size: 32,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
