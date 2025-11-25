import 'package:flutter/material.dart';
import 'package:gwen_app/services/api_service.dart';

class MediaControlsWidget extends StatefulWidget {
  final Function(bool, Map<String, dynamic>?) onMediaStateChanged;

  const MediaControlsWidget({super.key, required this.onMediaStateChanged});

  @override
  State<MediaControlsWidget> createState() => _MediaControlsWidgetState();
}

class _MediaControlsWidgetState extends State<MediaControlsWidget> {
  final TextEditingController _searchController = TextEditingController();
  bool _isPlaying = false;
  Map<String, dynamic>? _currentMedia;

  void _searchMedia(String query, String type) async {
    if (query.isEmpty) return;

    try {
      final response = type == 'video' 
          ? await ApiService.controlVideo(action: 'play', query: query)
          : await ApiService.controlMusic(action: 'play', query: query);

      if (response['success'] == true) {
        setState(() {
          _isPlaying = true;
          _currentMedia = response[type] ?? {'title': query, 'type': type};
        });
        
        widget.onMediaStateChanged(true, _currentMedia);
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Now playing: ${_currentMedia!['title']}'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to play: ${response['error']}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _controlMedia(String action) async {
    try {
      final response = await ApiService.controlVideo(action: action);
      
      if (response['success'] == true) {
        if (action == 'stop') {
          setState(() {
            _isPlaying = false;
            _currentMedia = null;
          });
          widget.onMediaStateChanged(false, null);
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['message'] ?? 'Action completed'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Control error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildControlButton(IconData icon, String label, VoidCallback onPressed) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF00F3FF), Color(0xFF7B00FF)],
            ),
            borderRadius: BorderRadius.circular(25),
          ),
          child: IconButton(
            icon: Icon(icon, color: Colors.white),
            onPressed: onPressed,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickAction(String label, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF0A0A16).withOpacity(0.7),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFF00F3FF).withOpacity(0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: const Color(0xFF00F3FF), size: 16),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
          ],
        ),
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
            'Media Controls',
            style: TextStyle(
              fontSize: 24,
              color: Color(0xFF00F3FF),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),

          // Current media
          if (_currentMedia != null)
            Card(
              color: const Color(0xFF0A0A16).withOpacity(0.7),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(
                          _currentMedia!['type'] == 'video' 
                              ? Icons.videocam 
                              : Icons.music_note,
                          color: const Color(0xFF00F3FF),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _currentMedia!['title'] ?? 'Unknown',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildControlButton(Icons.pause, 'Pause', () => _controlMedia('pause')),
                        _buildControlButton(Icons.play_arrow, 'Play', () => _controlMedia('play')),
                        _buildControlButton(Icons.stop, 'Stop', () => _controlMedia('stop')),
                      ],
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 20),

          // Search section
          Card(
            color: const Color(0xFF0A0A16).withOpacity(0.7),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Search Media',
                    style: TextStyle(
                      color: Color(0xFF00F3FF),
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Enter song or video name...',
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
                  
                  const SizedBox(height: 12),
                  
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.music_note, size: 18),
                          label: const Text('Search Music'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00F3FF),
                            foregroundColor: Colors.black,
                          ),
                          onPressed: () => _searchMedia(_searchController.text, 'music'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.videocam, size: 18),
                          label: const Text('Search Video'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF7B00FF),
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () => _searchMedia(_searchController.text, 'video'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Quick actions
          Card(
            color: const Color(0xFF0A0A16).withOpacity(0.7),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Quick Actions',
                    style: TextStyle(
                      color: Color(0xFF00F3FF),
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildQuickAction('Lo-fi Music', Icons.music_note, 
                          () => _searchMedia('lo-fi beats', 'music')),
                      _buildQuickAction('Nature Video', Icons.videocam, 
                          () => _searchMedia('nature documentary', 'video')),
                      _buildQuickAction('Stop All', Icons.stop, 
                          () => _controlMedia('stop')),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}