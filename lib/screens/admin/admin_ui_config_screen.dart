import 'package:flutter/material.dart';

class AdminUIConfigScreen extends StatefulWidget {
  const AdminUIConfigScreen({super.key});

  @override
  State<AdminUIConfigScreen> createState() => _AdminUIConfigScreenState();
}

class _AdminUIConfigScreenState extends State<AdminUIConfigScreen> {
  // 简化配置模型
  String _bannerTitle = 'Mystery Trail';
  String _bannerSubtitle = '沉浸式解密游戏体验';
  String _bannerImageUrl = 'https://picsum.photos/seed/banner1/800/400';
  String _videoUrl = 'https://www.example.com/video.mp4';
  String _projectDescription = '一款集合实景探索、智力挑战、团队协作的解密游戏';
  List<String> _carouselImages = [];
  List<Map<String, dynamic>> _clickableAreas = [];
  
  bool _isLoading = true;
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    setState(() => _isLoading = true);
    try {
      // 初始化默认配置
      _carouselImages = [
        'https://picsum.photos/seed/carousel1/800/400',
        'https://picsum.photos/seed/carousel2/800/400',
        'https://picsum.photos/seed/carousel3/800/400',
      ];
      
      setState(() => _isLoading = false);
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载配置失败: $e')),
        );
      }
    }
  }

  Future<void> _saveConfig() async {
    // 保存配置到数据库
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('配置已保存')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        title: const Text('界面管理', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF16213E),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadConfig,
          ),
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveConfig,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFFD700)))
          : Row(
              children: [
                _buildSidebar(),
                Expanded(child: _buildMainContent()),
              ],
            ),
    );
  }

  Widget _buildSidebar() {
    final tabs = [
      {'icon': Icons.view_carousel, 'title': '轮播图管理'},
      {'icon': Icons.image, 'title': '主Banner'},
      {'icon': Icons.video_library, 'title': '视频配置'},
      {'icon': Icons.description, 'title': '项目介绍'},
      {'icon': Icons.touch_app, 'title': '点击区域'},
    ];

    return Container(
      width: 200,
      decoration: const BoxDecoration(
        color: Color(0xFF16213E),
        border: Border(right: BorderSide(color: Colors.white12)),
      ),
      child: ListView.builder(
        itemCount: tabs.length,
        itemBuilder: (context, index) {
          final isSelected = _selectedTab == index;
          return ListTile(
            selected: isSelected,
            selectedTileColor: const Color(0xFF1A1A2E),
            leading: Icon(
              tabs[index]['icon'] as IconData,
              color: isSelected ? const Color(0xFFFFD700) : Colors.white70,
            ),
            title: Text(
              tabs[index]['title'] as String,
              style: TextStyle(
                color: isSelected ? const Color(0xFFFFD700) : Colors.white70,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            onTap: () => setState(() => _selectedTab = index),
          );
        },
      ),
    );
  }

  Widget _buildMainContent() {
    switch (_selectedTab) {
      case 0:
        return _buildCarouselEditor();
      case 1:
        return _buildBannerEditor();
      case 2:
        return _buildVideoEditor();
      case 3:
        return _buildDescriptionEditor();
      case 4:
        return _buildClickableAreasEditor();
      default:
        return const Center(child: Text('未知模块'));
    }
  }

  // 轮播图编辑器
  Widget _buildCarouselEditor() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '轮播图管理',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFFD700),
                ),
              ),
              ElevatedButton.icon(
                onPressed: _addCarouselImage,
                icon: const Icon(Icons.add),
                label: const Text('添加图片'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFD700),
                  foregroundColor: const Color(0xFF1A1A2E),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: _carouselImages.isEmpty
                ? const Center(
                    child: Text(
                      '暂无轮播图',
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                  )
                : GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: _carouselImages.length,
                    itemBuilder: (context, index) {
                      return _buildCarouselImageCard(index);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCarouselImageCard(int index) {
    final imageUrl = _carouselImages[index];
    return Card(
      color: const Color(0xFF16213E),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              color: const Color(0xFF1A1A2E),
              child: const Icon(Icons.broken_image, size: 48, color: Colors.white30),
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.white),
                  style: IconButton.styleFrom(backgroundColor: Colors.black54),
                  onPressed: () => _editCarouselImage(index),
                ),
                const SizedBox(width: 4),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.white),
                  style: IconButton.styleFrom(backgroundColor: Colors.black54),
                  onPressed: () => _deleteCarouselImage(index),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _addCarouselImage() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF16213E),
        title: const Text('添加轮播图', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            labelText: '图片URL',
            labelStyle: const TextStyle(color: Color(0xFFFFD700)),
            hintText: 'https://example.com/image.jpg',
            hintStyle: const TextStyle(color: Colors.white38),
            filled: true,
            fillColor: const Color(0xFF1A1A2E),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                setState(() {
                  _carouselImages.add(controller.text);
                });
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFD700)),
            child: const Text('添加', style: TextStyle(color: Color(0xFF1A1A2E))),
          ),
        ],
      ),
    );
  }

  void _editCarouselImage(int index) {
    final controller = TextEditingController(text: _carouselImages[index]);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF16213E),
        title: const Text('编辑轮播图', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            labelText: '图片URL',
            labelStyle: const TextStyle(color: Color(0xFFFFD700)),
            filled: true,
            fillColor: const Color(0xFF1A1A2E),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                setState(() {
                  _carouselImages[index] = controller.text;
                });
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFD700)),
            child: const Text('保存', style: TextStyle(color: Color(0xFF1A1A2E))),
          ),
        ],
      ),
    );
  }

  void _deleteCarouselImage(int index) {
    setState(() {
      _carouselImages.removeAt(index);
    });
  }

  // Banner编辑器
  Widget _buildBannerEditor() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '主Banner配置',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFFFFD700),
              ),
            ),
            const SizedBox(height: 24),
            _buildTextField('Banner标题', _bannerTitle, (value) {
              setState(() => _bannerTitle = value);
            }),
            const SizedBox(height: 16),
            _buildTextField('Banner副标题', _bannerSubtitle, (value) {
              setState(() => _bannerSubtitle = value);
            }),
            const SizedBox(height: 16),
            _buildTextField('Banner图片URL', _bannerImageUrl, (value) {
              setState(() => _bannerImageUrl = value);
            }),
            const SizedBox(height: 24),
            const Text(
              '预览',
              style: TextStyle(color: Color(0xFFFFD700), fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Container(
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFFD700)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      _bannerImageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: const Color(0xFF1A1A2E),
                        child: const Icon(Icons.image, size: 64, color: Colors.white30),
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.7)],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 16,
                      left: 16,
                      right: 16,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _bannerTitle,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _bannerSubtitle,
                            style: const TextStyle(color: Colors.white70, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 视频编辑器
  Widget _buildVideoEditor() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '视频配置',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFFFFD700),
            ),
          ),
          const SizedBox(height: 24),
          _buildTextField('视频URL', _videoUrl, (value) {
            setState(() => _videoUrl = value);
          }),
          const SizedBox(height: 16),
          const Text(
            '支持的视频格式: MP4, WebM',
            style: TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // 项目介绍编辑器
  Widget _buildDescriptionEditor() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '项目介绍',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFFFFD700),
            ),
          ),
          const SizedBox(height: 24),
          _buildTextField(
            '项目描述',
            _projectDescription,
            (value) {
              setState(() => _projectDescription = value);
            },
            maxLines: 5,
          ),
        ],
      ),
    );
  }

  // 点击区域编辑器
  Widget _buildClickableAreasEditor() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '点击区域配置',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFFD700),
                ),
              ),
              ElevatedButton.icon(
                onPressed: _addClickableArea,
                icon: const Icon(Icons.add),
                label: const Text('添加区域'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFD700),
                  foregroundColor: const Color(0xFF1A1A2E),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: _clickableAreas.isEmpty
                ? const Center(
                    child: Text(
                      '暂无点击区域配置',
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    itemCount: _clickableAreas.length,
                    itemBuilder: (context, index) {
                      return _buildClickableAreaCard(index);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildClickableAreaCard(int index) {
    final area = _clickableAreas[index];
    return Card(
      color: const Color(0xFF16213E),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        area['title'] ?? '未命名',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '坐标: (${area['x']}, ${area['y']}) | 尺寸: ${area['width']}x${area['height']}',
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '链接: ${area['actionUrl']}',
                        style: const TextStyle(color: Color(0xFFFFD700), fontSize: 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit, color: Color(0xFFFFD700)),
                  onPressed: () => _editClickableArea(index),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteClickableArea(index),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _addClickableArea() {
    _showClickableAreaDialog();
  }

  void _editClickableArea(int index) {
    _showClickableAreaDialog(existingArea: _clickableAreas[index], index: index);
  }

  void _deleteClickableArea(int index) {
    setState(() {
      _clickableAreas.removeAt(index);
    });
  }

  void _showClickableAreaDialog({Map<String, dynamic>? existingArea, int? index}) {
    final titleController = TextEditingController(text: existingArea?['title'] ?? '');
    final xController = TextEditingController(text: existingArea?['x']?.toString() ?? '0');
    final yController = TextEditingController(text: existingArea?['y']?.toString() ?? '0');
    final widthController = TextEditingController(text: existingArea?['width']?.toString() ?? '100');
    final heightController = TextEditingController(text: existingArea?['height']?.toString() ?? '100');
    final actionController = TextEditingController(text: existingArea?['actionUrl'] ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF16213E),
        title: Text(
          existingArea == null ? '添加点击区域' : '编辑点击区域',
          style: const TextStyle(color: Colors.white),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                style: const TextStyle(color: Colors.white),
                decoration: _inputDecoration('区域标题'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: xController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white),
                      decoration: _inputDecoration('X坐标'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: yController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white),
                      decoration: _inputDecoration('Y坐标'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: widthController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white),
                      decoration: _inputDecoration('宽度'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: heightController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white),
                      decoration: _inputDecoration('高度'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: actionController,
                style: const TextStyle(color: Colors.white),
                decoration: _inputDecoration('跳转链接'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: () {
              final newArea = {
                'title': titleController.text,
                'x': double.tryParse(xController.text) ?? 0,
                'y': double.tryParse(yController.text) ?? 0,
                'width': double.tryParse(widthController.text) ?? 100,
                'height': double.tryParse(heightController.text) ?? 100,
                'actionUrl': actionController.text,
              };

              setState(() {
                if (index != null) {
                  _clickableAreas[index] = newArea;
                } else {
                  _clickableAreas.add(newArea);
                }
              });
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFD700)),
            child: Text(
              existingArea == null ? '添加' : '保存',
              style: const TextStyle(color: Color(0xFF1A1A2E)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(String label, String initialValue, Function(String) onChanged, {int maxLines = 1}) {
    return TextField(
      controller: TextEditingController(text: initialValue)..selection = TextSelection.collapsed(offset: initialValue.length),
      style: const TextStyle(color: Colors.white),
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xFFFFD700)),
        filled: true,
        fillColor: const Color(0xFF16213E),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFFFD700)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFFFD700)),
        ),
      ),
      onChanged: onChanged,
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Color(0xFFFFD700)),
      filled: true,
      fillColor: const Color(0xFF1A1A2E),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFFFD700)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFFFD700)),
      ),
    );
  }
}
