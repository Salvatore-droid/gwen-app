import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000'; // Change to your Django server IP
  static String? csrfToken;
  static String? sessionId;

  // Headers for Django requests
  static Map<String, String> get headers {
    Map<String, String> headers = {
      'Content-Type': 'application/json',
    };
    if (csrfToken != null) {
      headers['X-CSRFToken'] = csrfToken!;
    }
    if (sessionId != null) {
      headers['Cookie'] = 'sessionid=$sessionId';
    }
    return headers;
  }

  // Extract tokens from response
  static void _extractTokens(http.Response response) {
    final cookies = response.headers['set-cookie'];
    if (cookies != null) {
      final csrfMatch = RegExp(r'csrftoken=([^;]+)').firstMatch(cookies);
      if (csrfMatch != null) {
        csrfToken = csrfMatch.group(1);
      }

      final sessionMatch = RegExp(r'sessionid=([^;]+)').firstMatch(cookies);
      if (sessionMatch != null) {
        sessionId = sessionMatch.group(1);
      }
    }
  }

  // Voice authentication
  static Future<Map<String, dynamic>> voiceLogin(String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/process-voice-login/'),
        headers: headers,
        body: jsonEncode({'password': password}),
      );

      _extractTokens(response);
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Login failed: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Send message to Gwen
  static Future<Map<String, dynamic>> sendMessage(
    String message, {
    String? conversationId,
    bool generateAudio = false,
  }) async {
    try {
      final body = {
        'message': message,
        'generate_audio': generateAudio,
      };
      
      if (conversationId != null) {
        body['conversation_id'] = conversationId;
      }

      final response = await http.post(
        Uri.parse('$baseUrl/api/send-message/'),
        headers: headers,
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to send message: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Process voice message
  static Future<Map<String, dynamic>> processVoiceMessage(
    String transcribedText, {
    String? conversationId,
    bool generateAudio = true,
  }) async {
    try {
      final body = {
        'transcribed_text': transcribedText,
        'generate_audio': generateAudio,
      };
      
      if (conversationId != null) {
        body['conversation_id'] = conversationId;
      }

      final response = await http.post(
        Uri.parse('$baseUrl/api/voice-message/'),
        headers: headers,
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to process voice: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Text to speech
  static Future<Map<String, dynamic>> textToSpeech(String text) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/text-to-speech/'),
        headers: headers,
        body: jsonEncode({'text': text}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('TTS failed: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Get user profile
  static Future<Map<String, dynamic>> getUserProfile() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/get-user-profile/'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to get profile: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Control video playback
  static Future<Map<String, dynamic>> controlVideo({
    required String action,
    String? query,
  }) async {
    try {
      final body = {'action': action};
      if (query != null) {
        body['query'] = query;
      }

      final response = await http.post(
        Uri.parse('$baseUrl/api/video/control/'),
        headers: headers,
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Video control failed: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Update the controlMusic method in api_service.dart
// Control music playback
static Future<Map<String, dynamic>> controlMusic({
  required String action,
  String? query,
  int? volume,
}) async {
  try {
    final body = {'action': action};
    if (query != null) body['query'] = query;
    if (volume != null) body['value'] = volume.toString(); // Convert to string

    final response = await http.post(
      Uri.parse('$baseUrl/api/music/control/'),
      headers: headers,
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Music control failed: ${response.statusCode}');
    }
  } catch (e) {
    throw Exception('Network error: $e');
  }
}

  // OS Navigation
  static Future<Map<String, dynamic>> osNavigation({
    required String command,
    String? path,
    String? application,
  }) async {
    try {
      final body = {'command': command};
      if (path != null) body['path'] = path;
      if (application != null) body['application'] = application;

      final response = await http.post(
        Uri.parse('$baseUrl/api/os-navigation/'),
        headers: headers,
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('OS navigation failed: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // File search
  static Future<Map<String, dynamic>> searchFiles(String query, {String? path}) async {
    try {
      final body = {'query': query};
      if (path != null) body['path'] = path;

      final response = await http.post(
        Uri.parse('$baseUrl/api/search-files/'),
        headers: headers,
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('File search failed: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Get conversations
  static Future<Map<String, dynamic>> getConversations() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/conversations/'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to get conversations: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Get conversation messages
  static Future<Map<String, dynamic>> getConversationMessages(String conversationId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/conversations/$conversationId/'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to get messages: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Delete conversation
  static Future<Map<String, dynamic>> deleteConversation(String conversationId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/api/conversations/$conversationId/delete/'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to delete conversation: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Browser control
  static Future<Map<String, dynamic>> controlBrowser({
    required String action,
    String? query,
    String? url,
  }) async {
    try {
      final body = {'action': action};
      if (query != null) body['query'] = query;
      if (url != null) body['url'] = url;

      final response = await http.post(
        Uri.parse('$baseUrl/api/control-browser/'),
        headers: headers,
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Browser control failed: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Health check
  static Future<bool> healthCheck() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/health/'),
        headers: headers,
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}