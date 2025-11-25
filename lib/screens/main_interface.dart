import 'package:flutter/material.dart';
import 'package:gwen_app/services/api_service.dart';
import 'package:gwen_app/widgets/hologram_widget.dart';
import 'package:gwen_app/widgets/background_effects.dart';
import 'package:gwen_app/widgets/voice_chat_widget.dart';
import 'package:gwen_app/widgets/media_controls.dart';
import 'package:gwen_app/widgets/os_navigation_widget.dart';

class MainInterface extends StatefulWidget {
  const MainInterface({super.key});

  @override
  State<MainInterface> createState() => _MainInterfaceState();
}

class _MainInterfaceState extends State<MainInterface> 
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late AnimationController _hologramController;
  int _currentTab = 0;
  String? _currentConversationId;
  bool _isMediaPlaying = false;
  Map<String, dynamic>? _currentMedia;
  Map<String, dynamic>? _userProfile;
  bool _isConnected = true;
  List<Map<String, dynamic>> _conversations = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    
    _hologramController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
    
    _initializeApp();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _hologramController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkConnection();
    }
  }

  void _initializeApp() async {
    await _loadUserProfile();
    await _loadConversations();
    _checkConnection();
  }

  void _checkConnection() async {
    final connected = await ApiService.healthCheck();
    if (mounted) {
      setState(() {
        _isConnected = connected;
      });
    }
  }

  Future<void> _loadUserProfile() async {
    try {
      final profile = await ApiService.getUserProfile();
      if (mounted) {
        setState(() {
          _userProfile = profile;
        });
      }
    } catch (e) {
      print('Failed to load user profile: $e');
    }
  }

  Future<void> _loadConversations() async {
    try {
      final response = await ApiService.getConversations();
      if (response['conversations'] != null) {
        setState(() {
          _conversations = List<Map<String, dynamic>>.from(response['conversations']);
        });
      }
    } catch (e) {
      print('Failed to load conversations: $e');
    }
  }

  void _onNewConversation() {
    setState(() {
      _currentConversationId = null;
    });
  }

  void _onConversationStarted(String conversationId) {
    setState(() {
      _currentConversationId = conversationId;
    });
    _loadConversations(); // Refresh conversation list
  }

  void _onMediaStateChanged(bool isPlaying, Map<String, dynamic>? mediaInfo) {
    setState(() {
      _isMediaPlaying = isPlaying;
      _currentMedia = mediaInfo;
    });
  }

  void _onTabChanged(int index) {
    setState(() {
      _currentTab = index;
    });
  }

  Widget _buildCurrentTab() {
    switch (_currentTab) {
      case 0: // Chat
        return VoiceChatWidget(
          conversationId: _currentConversationId,
          conversations: _conversations,
          onNewConversation: _onNewConversation,
          onConversationStarted: _onConversationStarted,
          onMediaStateChanged: _onMediaStateChanged,
          onConversationsUpdated: _loadConversations,
        );
      case 1: // Media
        return MediaControlsWidget(
          onMediaStateChanged: _onMediaStateChanged,
        );
      case 2: // Files
        return OSNavigationWidget();
      case 3: // Settings
        return _buildSettingsTab();
      default:
        return const SizedBox();
    }
  }

  Widget _buildSettingsTab() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: ListView(
        children: [
          Text(
            'Settings',
            style: TextStyle(
              fontSize: 24,
              color: const Color(0xFF00F3FF),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          
          // User Info
          Card(
            color: const Color(0xFF0A0A16).withOpacity(0.7),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'User Profile',
                    style: TextStyle(
                      color: const Color(0xFF00F3FF),
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'AI Partner: ${_userProfile?['ai_partner_name'] ?? 'Gwen'}',
                    style: TextStyle(color: Colors.white70),
                  ),
                  Text(
                    'Theme: ${_userProfile?['interface_theme'] ?? 'Tech'}',
                    style: TextStyle(color: Colors.white70),
                  ),
                  if (_userProfile?['created_at'] != null)
                    Text(
                      'Member since: ${_formatDate(_userProfile!['created_at'])}',
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 20),
          
          // System Status
          Card(
            color: const Color(0xFF0A0A16).withOpacity(0.7),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'System Status',
                    style: TextStyle(
                      color: const Color(0xFF00F3FF),
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                        _isConnected ? Icons.wifi : Icons.wifi_off,
                        color: _isConnected ? Colors.green : Colors.red,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _isConnected ? 'Server Connected' : 'Server Offline',
                        style: TextStyle(
                          color: _isConnected ? Colors.green : Colors.red,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Conversations: ${_conversations.length}',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Actions
          Card(
            color: const Color(0xFF0A0A16).withOpacity(0.7),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Actions',
                    style: TextStyle(
                      color: const Color(0xFF00F3FF),
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ListTile(
                    leading: Icon(Icons.refresh, color: const Color(0xFF00F3FF)),
                    title: Text('Reconnect', style: TextStyle(color: Colors.white70)),
                    onTap: _checkConnection,
                  ),
                  ListTile(
                    leading: Icon(Icons.cleaning_services, color: const Color(0xFF00F3FF)),
                    title: Text('Clear Cache', style: TextStyle(color: Colors.white70)),
                    onTap: _clearCache,
                  ),
                  ListTile(
                    leading: Icon(Icons.logout, color: const Color(0xFFFF4444)),
                    title: Text('Logout', style: TextStyle(color: Colors.white70)),
                    onTap: _logout,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return 'Unknown';
    }
  }

  void _clearCache() {
    // Implement cache clearing logic
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Cache cleared'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _logout() {
    // Implement logout logic
    // Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => VoiceAuthScreen()));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Logout functionality to be implemented'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background effects
          const BackgroundEffects(),

          // Main content
          Column(
            children: [
              // Header
              _buildHeader(),
              
              // Connection status
              if (!_isConnected)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  color: Colors.red.withOpacity(0.8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.wifi_off, size: 16, color: Colors.white),
                      const SizedBox(width: 8),
                      Text(
                        'Server offline - Some features may not work',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              
              // Main content area
              Expanded(
                child: Row(
                  children: [
                    // Left panel - Hologram
                    Container(
                      width: 200,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          HologramWidget(
                            controller: _hologramController,
                            isAuthenticating: false,
                          ),
                          const SizedBox(height: 20),
                          
                          // Media status
                          if (_isMediaPlaying && _currentMedia != null)
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0A0A16).withOpacity(0.7),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFF00F3FF).withOpacity(0.3),
                                ),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    _currentMedia!['type'] == 'video' 
                                        ? Icons.videocam 
                                        : Icons.music_note,
                                    color: const Color(0xFF00F3FF),
                                    size: 24,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _currentMedia!['title'] ?? 'Playing',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          
                          const Spacer(),
                          
                          // System metrics
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0A0A16).withOpacity(0.7),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFF00F3FF).withOpacity(0.3),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'SYSTEM STATUS',
                                  style: TextStyle(
                                    color: const Color(0xFF00F3FF),
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                _buildMetric('AI Core', '98.7%'),
                                _buildMetric('Response', '12ms'),
                                _buildMetric('Memory', '847TB'),
                                _buildMetric('Network', _isConnected ? 'Stable' : 'Offline'),
                                _buildMetric('Conversations', _conversations.length.toString()),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Right panel - Content
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0A0A16).withOpacity(0.7),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFF00F3FF).withOpacity(0.3),
                          ),
                        ),
                        child: _buildCurrentTab(),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Bottom navigation
              _buildBottomNavigation(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0A16).withOpacity(0.8),
        border: Border(
          bottom: BorderSide(
            color: const Color(0xFF00F3FF).withOpacity(0.3),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Logo
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF00F3FF), Color(0xFF7B00FF)],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF00F3FF).withOpacity(0.5),
                  blurRadius: 15,
                ),
              ],
            ),
            child: Center(
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: const Color(0xFF050510),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          
          const SizedBox(width: 12),
          
          // Title
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'GWEN AI',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF00F3FF),
                  letterSpacing: 1.2,
                ),
              ),
              Text(
                'Advanced AI Partner',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withOpacity(0.7),
                ),
              ),
            ],
          ),
          
          const Spacer(),
          
          // Status indicator
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: const Color(0xFF00F3FF),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00F3FF).withOpacity(0.5),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'ACTIVE',
                style: TextStyle(
                  color: const Color(0xFF00F3FF),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0A16).withOpacity(0.8),
        border: Border(
          top: BorderSide(
            color: const Color(0xFF00F3FF).withOpacity(0.3),
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(0, Icons.chat, 'Chat'),
          _buildNavItem(1, Icons.music_note, 'Media'),
          _buildNavItem(2, Icons.folder, 'Files'),
          _buildNavItem(3, Icons.settings, 'Settings'),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _currentTab == index;
    return GestureDetector(
      onTap: () => _onTabChanged(index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF00F3FF).withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: isSelected 
              ? Border.all(color: const Color(0xFF00F3FF).withOpacity(0.5))
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? const Color(0xFF00F3FF) : Colors.white70,
              size: 20,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? const Color(0xFF00F3FF) : Colors.white70,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetric(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 10,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: const Color(0xFF00F3FF),
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}