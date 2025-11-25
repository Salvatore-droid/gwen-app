import 'package:flutter/material.dart';
import 'package:gwen_app/services/api_service.dart';
import 'package:gwen_app/widgets/hologram_widget.dart';
import 'package:gwen_app/widgets/voice_auth_widget.dart';
import 'package:gwen_app/widgets/background_effects.dart';
import 'package:gwen_app/screens/main_interface.dart'; // Add this import

class VoiceAuthScreen extends StatefulWidget {
  const VoiceAuthScreen({super.key});

  @override
  State<VoiceAuthScreen> createState() => _VoiceAuthScreenState();
}

class _VoiceAuthScreenState extends State<VoiceAuthScreen> 
    with SingleTickerProviderStateMixin {
  late AnimationController _hologramController;
  bool _isAuthenticating = false;
  bool _isConnected = false;

  @override
  void initState() {
    super.initState();
    _hologramController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
    
    _checkConnection();
  }

  @override
  void dispose() {
    _hologramController.dispose();
    super.dispose();
  }

  void _checkConnection() async {
    final connected = await ApiService.healthCheck();
    setState(() {
      _isConnected = connected;
    });
  }

  void _onAuthStateChanged(bool isAuthenticating) {
    setState(() {
      _isAuthenticating = isAuthenticating;
    });
  }

  void _onAuthSuccess() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainInterface()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background effects
          const BackgroundEffects(),

          // Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // Connection status
                  if (!_isConnected)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.wifi_off, size: 16, color: Colors.white),
                          const SizedBox(width: 8),
                          Text(
                            'Server offline',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  
                  const SizedBox(height: 20),
                  
                  // Header
                  _buildHeader(),
                  
                  const SizedBox(height: 20),
                  
                  // Main content
                  Expanded(
                    child: _buildAuthInterface(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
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
            const Text(
              'GWEN',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Color(0xFF00F3FF),
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 8),
        
        Text(
          'Voice Authentication',
          style: TextStyle(
            fontSize: 14,
            color: Colors.white.withOpacity(0.7),
          ),
        ),
        
        const SizedBox(height: 4),
        
        Text(
          'Speak: "access gwen"',
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withOpacity(0.5),
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  Widget _buildAuthInterface() {
    return Column(
      children: [
        // Hologram
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.25,
          child: HologramWidget(
            controller: _hologramController,
            isAuthenticating: _isAuthenticating,
          ),
        ),
        
        const SizedBox(height: 20),
        
        // Voice auth widget
        Expanded(
          child: VoiceAuthWidget(
            onAuthStateChanged: _onAuthStateChanged,
            onAuthSuccess: _onAuthSuccess,
            isConnected: _isConnected,
          ),
        ),
      ],
    );
  }
}