import 'package:flutter/material.dart';
import 'package:gwen_app/services/api_service.dart';

class VoiceChatWidget extends StatefulWidget {
  final String? conversationId;
  final List<Map<String, dynamic>> conversations;
  final VoidCallback onNewConversation;
  final Function(String) onConversationStarted;
  final Function(bool, Map<String, dynamic>?) onMediaStateChanged;
  final VoidCallback onConversationsUpdated;

  const VoiceChatWidget({
    super.key,
    required this.conversationId,
    required this.conversations,
    required this.onNewConversation,
    required this.onConversationStarted,
    required this.onMediaStateChanged,
    required this.onConversationsUpdated,
  });

  @override
  State<VoiceChatWidget> createState() => _VoiceChatWidgetState();
}

class _VoiceChatWidgetState extends State<VoiceChatWidget> {
  final TextEditingController _textController = TextEditingController();
  final List<Map<String, dynamic>> _messages = [];
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _loadConversationHistory();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _loadConversationHistory() async {
    if (widget.conversationId != null) {
      try {
        final response = await ApiService.getConversationMessages(widget.conversationId!);
        if (response['messages'] != null) {
          setState(() {
            _messages.clear();
            _messages.addAll(List<Map<String, dynamic>>.from(response['messages']));
          });
        }
      } catch (e) {
        print('Failed to load conversation: $e');
      }
    }
  }

  void _sendMessage(String message) async {
    if (message.trim().isEmpty || _isProcessing) return;

    setState(() {
      _isProcessing = true;
      _messages.add({
        'type': 'user',
        'content': message,
        'timestamp': DateTime.now().toIso8601String(),
      });
    });

    _textController.clear();

    try {
      final response = await ApiService.sendMessage(
        message,
        conversationId: widget.conversationId,
        generateAudio: true,
      );

      if (response['success'] == true) {
        // Update conversation ID if this is a new conversation
        if (widget.conversationId == null && response['conversation_id'] != null) {
          widget.onConversationStarted(response['conversation_id']!);
        }

        // Add AI response
        setState(() {
          _messages.add({
            'type': 'ai',
            'content': response['ai_response'],
            'timestamp': DateTime.now().toIso8601String(),
            'audio_data': response['audio_data'],
          });
        });

        // Handle media playback
        if (response['video_data'] != null) {
          widget.onMediaStateChanged(true, response['video_data']);
        } else if (response['music_status'] != null && 
                   response['music_status']['is_playing'] == true) {
          widget.onMediaStateChanged(true, {
            'title': response['music_status']['current_track'],
            'type': 'music',
          });
        }

        // Refresh conversations list
        widget.onConversationsUpdated();

      } else {
        _showError('Failed to get response from Gwen');
      }
    } catch (e) {
      _showError('Network error: $e');
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _newChat() {
    setState(() {
      _messages.clear();
    });
    widget.onNewConversation();
  }

  void _loadConversation(String conversationId) async {
    try {
      final response = await ApiService.getConversationMessages(conversationId);
      if (response['messages'] != null) {
        setState(() {
          _messages.clear();
          _messages.addAll(List<Map<String, dynamic>>.from(response['messages']));
        });
        widget.onConversationStarted(conversationId);
      }
    } catch (e) {
      _showError('Failed to load conversation: $e');
    }
  }

  void _deleteConversation(String conversationId) async {
    try {
      final response = await ApiService.deleteConversation(conversationId);
      if (response['success'] == true) {
        widget.onConversationsUpdated();
        if (widget.conversationId == conversationId) {
          _newChat();
        }
        _showError('Conversation deleted');
      }
    } catch (e) {
      _showError('Failed to delete conversation: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header with conversation selector
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: const Color(0xFF00F3FF).withOpacity(0.3),
              ),
            ),
          ),
          child: Row(
            children: [
              const Text(
                'Conversations',
                style: TextStyle(
                  color: Color(0xFF00F3FF),
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.refresh, color: Color(0xFF00F3FF)),
                onPressed: widget.onConversationsUpdated,
                tooltip: 'Refresh',
              ),
              IconButton(
                icon: const Icon(Icons.add, color: Color(0xFF00F3FF)),
                onPressed: _newChat,
                tooltip: 'New Chat',
              ),
            ],
          ),
        ),

        // Conversation list (sidebar style)
        if (widget.conversations.isNotEmpty)
          Container(
            height: 80,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: widget.conversations.length,
              itemBuilder: (context, index) {
                final conversation = widget.conversations[index];
                return _buildConversationChip(conversation);
              },
            ),
          ),

        // Messages area
        Expanded(
          child: _messages.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _messages.length,
                  itemBuilder: (context, index) {
                    return _buildMessageBubble(_messages[index]);
                  },
                ),
        ),

        // Input area
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: const Color(0xFF00F3FF).withOpacity(0.3),
              ),
            ),
          ),
          child: Row(
            children: [
              // Text input
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF050510).withOpacity(0.8),
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(
                      color: const Color(0xFF00F3FF).withOpacity(0.3),
                    ),
                  ),
                  child: TextField(
                    controller: _textController,
                    decoration: const InputDecoration(
                      hintText: 'Type your message...',
                      hintStyle: TextStyle(color: Colors.white54),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    style: const TextStyle(color: Colors.white),
                    onSubmitted: _sendMessage,
                  ),
                ),
              ),

              const SizedBox(width: 8),

              // Send button
              Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00F3FF), Color(0xFF7B00FF)],
                  ),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: IconButton(
                  icon: const Icon(Icons.send, color: Colors.white),
                  onPressed: _isProcessing 
                      ? null 
                      : () => _sendMessage(_textController.text),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildConversationChip(Map<String, dynamic> conversation) {
    final isActive = widget.conversationId == conversation['id'];
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: () => _loadConversation(conversation['id']),
        onLongPress: () => _deleteConversation(conversation['id']),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isActive 
                ? const Color(0xFF00F3FF).withOpacity(0.3)
                : const Color(0xFF0A0A16).withOpacity(0.7),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFF00F3FF).withOpacity(0.3),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                conversation['title'] ?? 'Untitled',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                '${conversation['message_count'] ?? 0} messages',
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_bubble_outline,
            size: 64,
            color: Color(0xFF00F3FF),
          ),
          SizedBox(height: 16),
          Text(
            'Start a conversation with Gwen',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 16,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Type a message to begin',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(Map<String, dynamic> message) {
    final isUser = message['type'] == 'user';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF00F3FF), Color(0xFF7B00FF)],
                ),
                borderRadius: BorderRadius.all(Radius.circular(16)),
              ),
              child: const Icon(
                Icons.smart_toy,
                color: Colors.white,
                size: 16,
              ),
            ),
            const SizedBox(width: 8),
          ],
          
          Expanded(
            child: Column(
              crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isUser 
                        ? const Color(0xFF00F3FF).withOpacity(0.2)
                        : const Color(0xFF7B00FF).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    message['content'] ?? '',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ),
                
                const SizedBox(height: 4),
                
                Text(
                  _formatTime(message['timestamp']),
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          
          if (isUser) ...[
            const SizedBox(width: 8),
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: const Color(0xFF00F3FF).withOpacity(0.3),
                borderRadius: const BorderRadius.all(Radius.circular(16)),
              ),
              child: const Icon(
                Icons.person,
                color: Colors.white,
                size: 16,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatTime(String timestamp) {
    try {
      final date = DateTime.parse(timestamp);
      return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return 'Unknown';
    }
  }
}