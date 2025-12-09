import 'package:flutter/material.dart';
import '../../models/script_model.dart';
import '../../services/database_service.dart';

class AdminScriptsManagementScreen extends StatefulWidget {
  const AdminScriptsManagementScreen({super.key});

  @override
  State<AdminScriptsManagementScreen> createState() => _AdminScriptsManagementScreenState();
}

class _AdminScriptsManagementScreenState extends State<AdminScriptsManagementScreen> {
  List<ScriptModel> _scripts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadScripts();
  }

  Future<void> _loadScripts() async {
    setState(() => _isLoading = true);
    try {
      final scripts = DatabaseService.getAllScripts();
      setState(() {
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
        title: const Text('剧本管理', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF16213E),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadScripts,
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              // TODO: Navigate to script creation screen
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('剧本创建功能即将推出')),
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFFD700)))
          : _scripts.isEmpty
              ? const Center(
                  child: Text(
                    '暂无剧本',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _scripts.length,
                  itemBuilder: (context, index) {
                    final script = _scripts[index];
                    return Card(
                      color: const Color(0xFF16213E),
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: script.imageUrl.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  script.imageUrl,
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : const Icon(Icons.auto_stories, color: Color(0xFFFFD700)),
                        title: Text(
                          script.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          '${script.totalLevels}关 | ${script.difficulty}',
                          style: const TextStyle(color: Colors.white70),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.edit, color: Color(0xFFFFD700)),
                          onPressed: () {
                            // TODO: Navigate to script edit screen
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('编辑 ${script.title} 功能即将推出')),
                            );
                          },
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
