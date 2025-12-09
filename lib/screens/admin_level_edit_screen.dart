import 'package:flutter/material.dart';
import '../models/level_model.dart';
import '../services/database_service.dart';

class AdminLevelEditScreen extends StatefulWidget {
  final String scriptId;
  final LevelModel? level;
  final int? levelNumber;

  const AdminLevelEditScreen({
    super.key,
    required this.scriptId,
    this.level,
    this.levelNumber,
  });

  @override
  State<AdminLevelEditScreen> createState() => _AdminLevelEditScreenState();
}

class _AdminLevelEditScreenState extends State<AdminLevelEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _imageUrlController;
  late TextEditingController _clueTextController;
  late TextEditingController _correctAnswerController;
  late TextEditingController _pointsController;
  late TextEditingController _timeLimitController;
  
  String _questionType = 'choice';
  List<TextEditingController> _optionControllers = [];
  
  final List<String> _questionTypes = [
    'choice',
    'text',
    'puzzle',
    'image_puzzle',
    'password_lock',
    'maze',
  ];
  
  final Map<String, String> _questionTypeNames = {
    'choice': '选择题',
    'text': '填空题',
    'puzzle': '普通拼图',
    'image_puzzle': '图片拼图',
    'password_lock': '密码锁',
    'maze': '迷宫',
  };

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.level?.title ?? '');
    _descriptionController = TextEditingController(text: widget.level?.description ?? '');
    _imageUrlController = TextEditingController(text: widget.level?.imageUrl ?? 'https://picsum.photos/seed/${DateTime.now().millisecondsSinceEpoch}/600/400');
    _clueTextController = TextEditingController(text: widget.level?.clueText ?? '');
    _correctAnswerController = TextEditingController(text: widget.level?.correctAnswer ?? '');
    _pointsController = TextEditingController(text: (widget.level?.points ?? 10).toString());
    _timeLimitController = TextEditingController(text: (widget.level?.timeLimit ?? 0).toString());
    
    if (widget.level != null) {
      _questionType = widget.level!.questionType;
      if (_questionType == 'choice' && widget.level!.options.isNotEmpty) {
        _optionControllers = widget.level!.options
            .map((option) => TextEditingController(text: option))
            .toList();
      } else {
        _initializeOptions();
      }
    } else {
      _initializeOptions();
    }
  }

  void _initializeOptions() {
    if (_questionType == 'choice') {
      _optionControllers = List.generate(
        4,
        (index) => TextEditingController(text: '选项${String.fromCharCode(65 + index)}'),
      );
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _imageUrlController.dispose();
    _clueTextController.dispose();
    _correctAnswerController.dispose();
    _pointsController.dispose();
    _timeLimitController.dispose();
    for (var controller in _optionControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.level != null;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF0F0F1E),
              Color(0xFF1A1A2E),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // 顶部标题栏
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
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text(
                      isEdit ? '编辑关卡' : '新建关卡',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFFFD700),
                      ),
                    ),
                  ],
                ),
              ),

              // 表单内容
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTextField(
                          controller: _titleController,
                          label: '关卡标题',
                          hint: '输入关卡标题',
                          icon: Icons.title,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return '请输入关卡标题';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        
                        _buildTextField(
                          controller: _descriptionController,
                          label: '关卡描述',
                          hint: '输入关卡描述',
                          icon: Icons.description,
                          maxLines: 2,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return '请输入关卡描述';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        
                        _buildTextField(
                          controller: _imageUrlController,
                          label: '图片URL',
                          hint: '输入图片URL(可选)',
                          icon: Icons.image,
                        ),
                        const SizedBox(height: 16),
                        
                        _buildTextField(
                          controller: _clueTextController,
                          label: '线索提示',
                          hint: '输入线索提示(可选)',
                          icon: Icons.lightbulb,
                          maxLines: 2,
                        ),
                        const SizedBox(height: 16),
                        
                        // 谜题类型选择
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1A1A2E),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF9C27B0).withValues(alpha: 0.3),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.category, color: Color(0xFF2196F3)),
                                  SizedBox(width: 8),
                                  Text(
                                    '谜题类型',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: _questionTypes.map((type) {
                                  final isSelected = _questionType == type;
                                  return InkWell(
                                    onTap: () {
                                      setState(() {
                                        _questionType = type;
                                        if (type == 'choice' && _optionControllers.isEmpty) {
                                          _initializeOptions();
                                        }
                                      });
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? const Color(0xFF9C27B0)
                                            : const Color(0xFF16213E),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: isSelected
                                              ? const Color(0xFF9C27B0)
                                              : Colors.white24,
                                        ),
                                      ),
                                      child: Text(
                                        _questionTypeNames[type] ?? type,
                                        style: TextStyle(
                                          color: isSelected ? Colors.white : Colors.white70,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // 根据谜题类型显示不同的输入
                        if (_questionType == 'choice') ..._buildChoiceInputs(),
                        if (_questionType == 'text') ..._buildTextInputs(),
                        if (_questionType == 'puzzle') ..._buildPuzzleInputs(),
                        if (_questionType == 'image_puzzle') ..._buildImagePuzzleInputs(),
                        if (_questionType == 'password_lock') ..._buildPasswordLockInputs(),
                        if (_questionType == 'maze') ..._buildMazeInputs(),
                        
                        const SizedBox(height: 16),
                        
                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                controller: _pointsController,
                                label: '关卡积分',
                                hint: '10',
                                icon: Icons.stars,
                                keyboardType: TextInputType.number,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildTextField(
                                controller: _timeLimitController,
                                label: '时间限制(秒)',
                                hint: '0表示无限制',
                                icon: Icons.timer,
                                keyboardType: TextInputType.number,
                              ),
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: 32),
                        
                        // 保存按钮
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: _saveLevel,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF9C27B0),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              isEdit ? '保存修改' : '创建关卡',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildChoiceInputs() {
    return [
      const Text(
        '选项设置',
        style: TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 12),
      ...List.generate(_optionControllers.length, (index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFF9C27B0).withValues(alpha: 0.3),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    String.fromCharCode(65 + index),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _optionControllers[index],
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: '选项${String.fromCharCode(65 + index)}',
                    hintStyle: const TextStyle(color: Colors.white38),
                    filled: true,
                    fillColor: const Color(0xFF1A1A2E),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: const Color(0xFF9C27B0).withValues(alpha: 0.3),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: const Color(0xFF9C27B0).withValues(alpha: 0.3),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: Color(0xFF9C27B0),
                        width: 2,
                      ),
                    ),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return '请输入选项内容';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
        );
      }),
      const SizedBox(height: 8),
      _buildTextField(
        controller: _correctAnswerController,
        label: '正确答案',
        hint: '输入正确选项(如:选项A)',
        icon: Icons.check_circle,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return '请输入正确答案';
          }
          return null;
        },
      ),
    ];
  }

  List<Widget> _buildTextInputs() {
    return [
      _buildTextField(
        controller: _correctAnswerController,
        label: '正确答案',
        hint: '输入正确答案',
        icon: Icons.check_circle,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return '请输入正确答案';
          }
          return null;
        },
      ),
    ];
  }

  List<Widget> _buildPuzzleInputs() {
    return [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFF9C27B0).withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          children: [
            const Icon(Icons.extension, color: Color(0xFFFFD700), size: 48),
            const SizedBox(height: 12),
            const Text(
              '普通拼图',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '用户点击"完成拼图"按钮完成',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 13,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      _buildTextField(
        controller: _correctAnswerController,
        label: '完成标识',
        hint: 'COMPLETE',
        icon: Icons.check_circle,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return '请输入完成标识';
          }
          return null;
        },
      ),
    ];
  }

  List<Widget> _buildImagePuzzleInputs() {
    return [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFF9C27B0).withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          children: [
            const Icon(Icons.grid_on, color: Color(0xFFFFD700), size: 48),
            const SizedBox(height: 12),
            const Text(
              '图片拼图',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '将图片分割成3x3格子,用户拖动拼图完成',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 13,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      _buildTextField(
        controller: _correctAnswerController,
        label: '完成标识',
        hint: 'COMPLETE',
        icon: Icons.check_circle,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return '请输入完成标识';
          }
          return null;
        },
      ),
    ];
  }

  List<Widget> _buildPasswordLockInputs() {
    return [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFF9C27B0).withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          children: [
            const Icon(Icons.dialpad, color: Color(0xFFFFD700), size: 48),
            const SizedBox(height: 12),
            const Text(
              '密码锁',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '用户输入4位数字密码解锁',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 13,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      _buildTextField(
        controller: _correctAnswerController,
        label: '密码(4位数字)',
        hint: '1234',
        icon: Icons.lock,
        keyboardType: TextInputType.number,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return '请输入密码';
          }
          if (value.length != 4 || int.tryParse(value) == null) {
            return '请输入4位数字密码';
          }
          return null;
        },
      ),
    ];
  }

  List<Widget> _buildMazeInputs() {
    return [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFF9C27B0).withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          children: [
            const Icon(Icons.route, color: Color(0xFFFFD700), size: 48),
            const SizedBox(height: 12),
            const Text(
              '迷宫',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '用户通过迷宫到达终点',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 13,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      _buildTextField(
        controller: _correctAnswerController,
        label: '完成标识',
        hint: 'COMPLETE',
        icon: Icons.check_circle,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return '请输入完成标识';
          }
          return null;
        },
      ),
    ];
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: const Color(0xFF2196F3), size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.white38),
            filled: true,
            fillColor: const Color(0xFF1A1A2E),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: const Color(0xFF9C27B0).withValues(alpha: 0.3),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: const Color(0xFF9C27B0).withValues(alpha: 0.3),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFF9C27B0),
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFFF44336),
              ),
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
          validator: validator,
        ),
      ],
    );
  }

  void _saveLevel() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final isEdit = widget.level != null;
    final levelId = widget.level?.id ?? 
        '${widget.scriptId}_level_${widget.levelNumber ?? DateTime.now().millisecondsSinceEpoch}';
    final levelNumber = widget.level?.levelNumber ?? widget.levelNumber ?? 1;

    // 获取选项
    List<String> options = [];
    if (_questionType == 'choice') {
      options = _optionControllers.map((c) => c.text.trim()).toList();
    }

    final level = LevelModel(
      id: levelId,
      scriptId: widget.scriptId,
      levelNumber: levelNumber,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      questionType: _questionType,
      imageUrl: _imageUrlController.text.trim().isNotEmpty 
          ? _imageUrlController.text.trim() 
          : null,
      clueText: _clueTextController.text.trim().isNotEmpty 
          ? _clueTextController.text.trim() 
          : null,
      options: options,
      correctAnswer: _correctAnswerController.text.trim(),
      points: int.tryParse(_pointsController.text) ?? 10,
      timeLimit: int.tryParse(_timeLimitController.text) ?? 0,
    );

    DatabaseService.saveLevel(level);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isEdit ? '关卡已更新' : '关卡已创建'),
        backgroundColor: const Color(0xFF4CAF50),
      ),
    );

    Navigator.pop(context);
  }
}
