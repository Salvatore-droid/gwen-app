import 'package:flutter/material.dart';
import 'package:gwen_app/services/api_service.dart';

class OSNavigationWidget extends StatefulWidget {
  const OSNavigationWidget({super.key});

  @override
  State<OSNavigationWidget> createState() => _OSNavigationWidgetState();
}

class _OSNavigationWidgetState extends State<OSNavigationWidget> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _pathController = TextEditingController();
  List<Map<String, dynamic>> _files = [];
  String _currentPath = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentDirectory();
  }

  void _loadCurrentDirectory() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await ApiService.osNavigation(
        command: 'list_directory',
        path: _currentPath.isEmpty ? null : _currentPath,
      );

      if (response['success'] == true) {
        setState(() {
          _files = List<Map<String, dynamic>>.from(response['items'] ?? []);
          _currentPath = response['path'] ?? '';
        });
      } else {
        _showError(response['error'] ?? 'Failed to load directory');
      }
    } catch (e) {
      _showError('Network error: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _searchFiles(String query) async {
    if (query.isEmpty) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await ApiService.searchFiles(query, path: _currentPath);

      if (response['success'] == true) {
        setState(() {
          _files = List<Map<String, dynamic>>.from(response['results'] ?? []);
        });
      } else {
        _showError(response['error'] ?? 'Search failed');
      }
    } catch (e) {
      _showError('Search error: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _openFile(String path) async {
    try {
      final response = await ApiService.osNavigation(
        command: 'open_file',
        path: path,
      );

      if (response['success'] == true) {
        _showError('File opened successfully');
      } else {
        _showError(response['error'] ?? 'Failed to open file');
      }
    } catch (e) {
      _showError('Open error: $e');
    }
  }

  void _changeDirectory(String path) async {
    try {
      final response = await ApiService.osNavigation(
        command: 'change_directory',
        path: path,
      );

      if (response['success'] == true) {
        setState(() {
          _currentPath = response['current_path'] ?? path;
        });
        _loadCurrentDirectory();
      } else {
        _showError(response['error'] ?? 'Failed to change directory');
      }
    } catch (e) {
      _showError('Directory change error: $e');
    }
  }

  void _getSystemInfo() async {
    try {
      final response = await ApiService.osNavigation(
        command: 'get_system_info',
      );

      if (response['success'] == true) {
        final systemInfo = response['system_info'];
        _showError('System Info: ${systemInfo['platform']} - CPU: ${systemInfo['cpu_usage']}%');
      } else {
        _showError(response['error'] ?? 'Failed to get system info');
      }
    } catch (e) {
      _showError('System info error: $e');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: message.toLowerCase().contains('error') ? Colors.red : Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'File System',
            style: TextStyle(
              fontSize: 24,
              color: Color(0xFF00F3FF),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),

          // Current path and controls
          Card(
            color: const Color(0xFF0A0A16).withOpacity(0.7),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Current: $_currentPath',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.refresh, color: Color(0xFF00F3FF)),
                        onPressed: _loadCurrentDirectory,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.computer, size: 18),
                          label: const Text('System Info'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00F3FF),
                            foregroundColor: Colors.black,
                          ),
                          onPressed: _getSystemInfo,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.home, size: 18),
                          label: const Text('Home'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF7B00FF),
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () => _changeDirectory('~'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Search
          Card(
            color: const Color(0xFF0A0A16).withOpacity(0.7),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Search Files',
                    style: TextStyle(
                      color: Color(0xFF00F3FF),
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Search files...',
                            hintStyle: const TextStyle(color: Colors.white54),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: const Color(0xFF00F3FF).withOpacity(0.3),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFF00F3FF)),
                            ),
                          ),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF00F3FF), Color(0xFF7B00FF)],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.search, color: Colors.white),
                          onPressed: () => _searchFiles(_searchController.text),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Files list
          Expanded(
            child: Card(
              color: const Color(0xFF0A0A16).withOpacity(0.7),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Files & Folders',
                      style: TextStyle(
                        color: Color(0xFF00F3FF),
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    _isLoading
                        ? const Center(child: CircularProgressIndicator(color: Color(0xFF00F3FF)))
                        : _files.isEmpty
                            ? const Center(
                                child: Text(
                                  'No files found',
                                  style: TextStyle(color: Colors.white54),
                                ),
                              )
                            : Expanded(
                                child: ListView.builder(
                                  itemCount: _files.length,
                                  itemBuilder: (context, index) {
                                    return _buildFileItem(_files[index]);
                                  },
                                ),
                              ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFileItem(Map<String, dynamic> file) {
    final isDirectory = file['is_directory'] == true;
    
    return ListTile(
      leading: Icon(
        isDirectory ? Icons.folder : Icons.insert_drive_file,
        color: isDirectory ? const Color(0xFF00F3FF) : Colors.white70,
      ),
      title: Text(
        file['name'],
        style: const TextStyle(color: Colors.white),
      ),
      subtitle: Text(
        isDirectory ? 'Folder' : '${_formatFileSize(file['size'])} - ${_formatDate(file['modified'])}',
        style: const TextStyle(color: Colors.white54),
      ),
      trailing: isDirectory
          ? IconButton(
              icon: const Icon(Icons.arrow_forward, color: Color(0xFF00F3FF)),
              onPressed: () => _changeDirectory(file['path']),
            )
          : IconButton(
              icon: const Icon(Icons.open_in_new, color: Color(0xFF00F3FF)),
              onPressed: () => _openFile(file['path']),
            ),
    );
  }

  String _formatFileSize(dynamic size) {
    if (size == null) return 'Unknown';
    final bytes = int.tryParse(size.toString()) ?? 0;
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1048576) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / 1048576).toStringAsFixed(1)} MB';
  }

  String _formatDate(dynamic timestamp) {
    if (timestamp == null) return 'Unknown';
    try {
      final date = DateTime.fromMillisecondsSinceEpoch((timestamp * 1000).toInt());
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return 'Unknown';
    }
  }
}