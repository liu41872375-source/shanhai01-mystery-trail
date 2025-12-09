import 'package:flutter/material.dart';
import '../models/script_model.dart';
import '../services/database_service.dart';

class AdminScriptEditScreen extends StatefulWidget {
  final ScriptModel? script;

  const AdminScriptEditScreen({super.key, this.script});

  @override
  State<AdminScriptEditScreen> createState() => _AdminScriptEditScreenState();
}

class _AdminScriptEditScreenState extends State<AdminScriptEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _locationController;
  late TextEditingController _imageUrlController;
  late TextEditingController _qrCodeController;
  late TextEditingController _requiredPointsController;
  late TextEditingController _rewardPointsController;
  
  String _difficulty = '简单';
  bool _isLocked = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.script?.title ?? '');
    _descriptionController = TextEditingController(text: widget.script?.description ?? '');
    _locationController = TextEditingController(text: widget.script?.location ?? '');
    _imageUrlController = TextEditingController(text: widget.script?.imageUrl ?? 'https://picsum.photos/seed/${DateTime.now().millisecondsSinceEpoch}/400/300');
    _qrCodeController = TextEditingController(text: widget.script?.qrCode ?? '');
    _requiredPointsController = TextEditingController(text: (widget.script?.requiredPoints ?? 0).toString());
    _rewardPointsController = TextEditingController(text: (widget.script?.rewardPoints ?? 100).toString());
    
    if (widget.script != null) {
      _difficulty = widget.script!.difficulty;
      _isLocked = widget.script!.isLocked;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _imageUrlController.dispose();
    _qrCodeController.dispose();
    _requiredPointsController.dispose();
    _rewardPointsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.script != null;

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
                      isEdit ? '编辑剧本' : '新建剧本',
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
                          label: '剧本名称',
                          hint: '输入剧本名称',
                          icon: Icons.title,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return '请输入剧本名称';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        
                        _buildTextField(
                          controller: _descriptionController,
                          label: '剧本简介',
                          hint: '输入剧本简介',
                          icon: Icons.description,
                          maxLines: 3,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return '请输入剧本简介';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        
                        _buildTextField(
                          controller: _locationController,
                          label: '实景位置',
                          hint: '输入实景位置',
                          icon: Icons.location_on,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return '请输入实景位置';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        
                        _buildTextField(
                          controller: _imageUrlController,
                          label: '封面图片URL',
                          hint: '输入图片URL',
                          icon: Icons.image,
                        ),
                        const SizedBox(height: 16),
                        
                        _buildTextField(
                          controller: _qrCodeController,
                          label: '打卡二维码',
                          hint: '输入二维码内容',
                          icon: Icons.qr_code,
                        ),
                        const SizedBox(height: 16),
                        
                        // 难度选择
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
                                  Icon(Icons.speed, color: Color(0xFF2196F3)),
                                  SizedBox(width: 8),
                                  Text(
                                    '难度等级',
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
                                spacing: 12,
                                children: ['简单', '中等', '困难'].map((difficulty) {
                                  final isSelected = _difficulty == difficulty;
                                  return ChoiceChip(
                                    label: Text(difficulty),
                                    selected: isSelected,
                                    onSelected: (selected) {
                                      setState(() {
                                        _difficulty = difficulty;
                                      });
                                    },
                                    backgroundColor: const Color(0xFF16213E),
                                    selectedColor: const Color(0xFF9C27B0),
                                    labelStyle: TextStyle(
                                      color: isSelected ? Colors.white : Colors.white70,
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                controller: _requiredPointsController,
                                label: '解锁所需积分',
                                hint: '0',
                                icon: Icons.lock_open,
                                keyboardType: TextInputType.number,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildTextField(
                                controller: _rewardPointsController,
                                label: '通关奖励积分',
                                hint: '100',
                                icon: Icons.emoji_events,
                                keyboardType: TextInputType.number,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        
                        // 是否锁定
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1A1A2E),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF9C27B0).withValues(alpha: 0.3),
                            ),
                          ),
                          child: SwitchListTile(
                            title: const Text(
                              '初始锁定状态',
                              style: TextStyle(color: Colors.white),
                            ),
                            subtitle: const Text(
                              '启用后需要积分解锁',
                              style: TextStyle(color: Colors.white54, fontSize: 12),
                            ),
                            value: _isLocked,
                            onChanged: (value) {
                              setState(() {
                                _isLocked = value;
                              });
                            },
                            activeThumbColor: const Color(0xFF9C27B0),
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        
                        const SizedBox(height: 32),
                        
                        // 保存按钮
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: _saveScript,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF9C27B0),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              isEdit ? '保存修改' : '创建剧本',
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

  void _saveScript() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final isEdit = widget.script != null;
    final scriptId = widget.script?.id ?? 'script_${DateTime.now().millisecondsSinceEpoch}';

    final script = ScriptModel(
      id: scriptId,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      difficulty: _difficulty,
      totalLevels: widget.script?.totalLevels ?? 0,
      imageUrl: _imageUrlController.text.trim(),
      location: _locationController.text.trim(),
      requiredPoints: int.tryParse(_requiredPointsController.text) ?? 0,
      rewardPoints: int.tryParse(_rewardPointsController.text) ?? 100,
      isLocked: _isLocked,
      qrCode: _qrCodeController.text.trim().isNotEmpty 
          ? _qrCodeController.text.trim() 
          : null,
    );

    DatabaseService.saveScript(script);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isEdit ? '剧本已更新' : '剧本已创建'),
        backgroundColor: const Color(0xFF4CAF50),
      ),
    );

    Navigator.pop(context);
  }
}
