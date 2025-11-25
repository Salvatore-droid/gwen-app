import 'package:flutter/material.dart';
import 'package:gwen_app/services/api_service.dart';

class VoiceAuthWidget extends StatefulWidget {
  final Function(bool) onAuthStateChanged;
  final VoidCallback? onAuthSuccess;
  final bool isConnected;

  const VoiceAuthWidget({
    super.key,
    required this.onAuthStateChanged,
    this.onAuthSuccess,
    required this.isConnected,
  });

  @override
  State<VoiceAuthWidget> createState() => _VoiceAuthWidgetState();
}

class _VoiceAuthWidgetState extends State<VoiceAuthWidget> 
    with SingleTickerProviderStateMixin {
  late AnimationController _visualizerController;
  bool _isListening = false;
  int _authAttempts = 0;
  final int _maxAttempts = 3;
  String _status = 'Tap to authenticate';
  String _feedback = '';
  FeedbackType _feedbackType = FeedbackType.info;

  @override
  void initState() {
    super.initState();
    _visualizerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void dispose() {
    _visualizerController.dispose();
    super.dispose();
  }

  void _toggleVoiceRecognition() {
    if (!widget.isConnected) {
      _updateFeedback('Server offline', FeedbackType.error);
      return;
    }

    if (_authAttempts >= _maxAttempts) {
      _updateFeedback('Max attempts reached', FeedbackType.error);
      return;
    }

    setState(() {
      _isListening = !_isListening;
      widget.onAuthStateChanged(_isListening);
    });

    if (_isListening) {
      _authAttempts++;
      _startListening();
    } else {
      _stopListening();
    }
  }

  void _startListening() {
    _visualizerController.repeat(reverse: true);
    _updateStatus('Listening...');
    _updateFeedback('Speak "access gwen"', FeedbackType.info);
    
    // Simulate voice recognition - in real app, use speech_to_text package
    Future.delayed(const Duration(seconds: 3), () {
      if (_isListening) {
        _processAuthentication('access gwen'); // Simulated voice input
      }
    });
  }

  void _stopListening() {
    _visualizerController.stop();
    _updateStatus('Tap to authenticate');
    _updateFeedback('', FeedbackType.info);
  }

  void _processAuthentication(String password) async {
    _updateStatus('Verifying...');
    _updateFeedback('Checking voiceprint', FeedbackType.info);

    try {
      final response = await ApiService.voiceLogin(password);
      
      if (response['success'] == true) {
        _handleSuccess();
      } else {
        _handleFailure(response['message'] ?? 'Authentication failed');
      }
    } catch (e) {
      _handleFailure('Network error: $e');
    }
  }

  void _handleSuccess() {
    _updateStatus('Success!');
    _updateFeedback('Access granted', FeedbackType.success);
    
    widget.onAuthStateChanged(false);
    _visualizerController.stop();
    
    // Call success callback
    widget.onAuthSuccess?.call();
  }

  void _handleFailure(String message) {
    final remaining = _maxAttempts - _authAttempts;
    
    _updateStatus('Failed');
    _updateFeedback(
      remaining > 0 ? '$message ($remaining attempts left)' : 'Account locked',
      FeedbackType.error,
    );

    if (remaining <= 0) {
      _isListening = false;
      widget.onAuthStateChanged(false);
      _visualizerController.stop();
    }
  }

  void _updateStatus(String status) {
    setState(() {
      _status = status;
    });
  }

  void _updateFeedback(String feedback, FeedbackType type) {
    setState(() {
      _feedback = feedback;
      _feedbackType = type;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0A16).withOpacity(0.7),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF00F3FF).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Status
          Text(
            _status,
            style: const TextStyle(
              fontSize: 18,
              color: Color(0xFF00F3FF),
              fontWeight: FontWeight.w600,
            ),
          ),

          // Voice button with visualizer
          Column(
            children: [
              // Voice visualizer
              SizedBox(
                height: 40,
                child: AnimatedBuilder(
                  animation: _visualizerController,
                  builder: (context, child) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(6, (index) {
                        final delay = index * 0.1;
                        final animationValue = (_visualizerController.value + delay) % 1.0;
                        final height = 8 + 20 * animationValue;
                        
                        return Container(
                          width: 3,
                          height: height,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00F3FF),
                            borderRadius: BorderRadius.circular(1.5),
                          ),
                        );
                      }),
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),

              // Voice button
              GestureDetector(
                onTap: _toggleVoiceRecognition,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    gradient: _isListening
                        ? const LinearGradient(
                            colors: [Color(0xFFFF00C8), Color(0xFF7B00FF)],
                          )
                        : const LinearGradient(
                            colors: [Color(0xFF00F3FF), Color(0xFF7B00FF)],
                          ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: (_isListening 
                            ? const Color(0xFFFF00C8) 
                            : const Color(0xFF00F3FF)
                        ).withOpacity(0.6),
                        blurRadius: _isListening ? 20 : 15,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.mic,
                    color: const Color(0xFF050510),
                    size: 28,
                  ),
                ),
              ),
            ],
          ),

          // Feedback
          if (_feedback.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: _getFeedbackColor().withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _getFeedbackColor()),
              ),
              child: Text(
                _feedback,
                style: TextStyle(
                  color: _getFeedbackColor(),
                  fontSize: 12,
                ),
              ),
            ),

          // Security info (only show when not authenticating)
          if (!_isListening && _feedback.isEmpty)
            Column(
              children: [
                Text(
                  'Voice authentication secure',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.white.withOpacity(0.5),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Password: "access gwen"',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.white.withOpacity(0.3),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Color _getFeedbackColor() {
    switch (_feedbackType) {
      case FeedbackType.success:
        return const Color(0xFF00FF88);
      case FeedbackType.error:
        return const Color(0xFFFF4444);
      case FeedbackType.info:
      default:
        return const Color(0xFF00F3FF);
    }
  }
}

enum FeedbackType {
  success,
  error,
  info,
}