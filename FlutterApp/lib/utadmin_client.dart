import 'dart:io';
import 'dart:convert';
import 'dart:async';

class UTAdminClient {
  final String host;
  final int port;
  final String passcode;
  
  Socket? _socket;
  StreamController<String>? _responseController;
  bool _isAuthenticated = false;
  bool _isConnected = false;
  
  UTAdminClient(this.host, this.port, this.passcode);
  
  bool get isConnected => _isConnected;
  bool get isAuthenticated => _isAuthenticated;
  
  Future<bool> connect() async {
    try {
      // Close existing connections first
      await _cleanupConnection();
      
      _responseController = StreamController<String>.broadcast();
      _socket = await Socket.connect(host, port, timeout: Duration(seconds: 5));
      _isConnected = true;
      
      _socket!.listen(
        (data) {
          final response = utf8.decode(data);
          final lines = response.split('\n');
          for (final line in lines) {
            if (line.trim().isNotEmpty && _responseController != null) {
              _responseController!.add(line.trim());
            }
          }
        },
        onError: (error) {
          _isConnected = false;
          _isAuthenticated = false;
        },
        onDone: () {
          _isConnected = false;
          _isAuthenticated = false;
        },
      );
      
      // Give socket time to establish
      await Future.delayed(Duration(milliseconds: 200));
      
      // Authenticate immediately
      await authenticate();
      return _isAuthenticated;
    } catch (e) {
      _isConnected = false;
      _isAuthenticated = false;
      await _cleanupConnection();
      return false;
    }
  }
  
  Future<void> _cleanupConnection() async {
    try {
      await _socket?.close();
    } catch (e) {
      // Ignore
    }
    try {
      await _responseController?.close();
    } catch (e) {
      // Ignore
    }
    _socket = null;
    _responseController = null;
  }
  
  Future<void> authenticate() async {
    try {
      _sendCommand('AUTH $passcode');
      final response = await _readResponse(timeout: Duration(seconds: 5));
      final json = jsonDecode(response);
      _isAuthenticated = json['status'] == 'authenticated';
      if (!_isAuthenticated) {
        throw Exception('Authentication failed: Invalid passcode');
      }
    } catch (e) {
      _isAuthenticated = false;
      throw Exception('Authentication failed: $e');
    }
  }
  
  Future<bool> ping() async {
    try {
      _sendCommand('PING');
      final response = await _readResponse();
      final json = jsonDecode(response);
      return json['status'] == 'pong';
    } catch (e) {
      return false;
    }
  }
  
  Future<Map<String, dynamic>> getStatus() async {
    _sendCommand('STATUS');
    final response = await _readResponse();
    return jsonDecode(response);
  }
  
  Future<List<dynamic>> getPlayers() async {
    _sendCommand('PLAYERS');
    final response = await _readResponse();
    final json = jsonDecode(response);
    return json['players'] as List<dynamic>;
  }
  
  Future<void> kickPlayer(int playerId) async {
    _sendCommand('KICK $playerId');
    final response = await _readResponse();
    final json = jsonDecode(response);
    
    if (json['error'] != null) {
      throw Exception(json['error']);
    }
  }
  
  Future<void> say(String message) async {
    _sendCommand('SAY $message');
    await _readResponse();
  }
  
  Future<void> changeMap(String mapName) async {
    _sendCommand('CHANGEMAP $mapName');
    // Don't wait for response as server will disconnect
    await Future.delayed(Duration(milliseconds: 100));
    await disconnect();
  }
  
  Future<bool> reconnect({int maxAttempts = 10, int delaySeconds = 2}) async {
    // Ensure clean disconnect first
    await disconnect();
    
    // Wait before first attempt
    await Future.delayed(Duration(seconds: delaySeconds));
    
    // Try to reconnect multiple times
    for (int i = 0; i < maxAttempts; i++) {
      try {
        final success = await connect();
        if (success && _isAuthenticated) {
          return true;
        }
      } catch (e) {
        // Connection failed, will retry
        print('Reconnect attempt ${i + 1} failed: $e');
      }
      
      if (i < maxAttempts - 1) {
        // Wait before next attempt (increasing delay)
        final waitTime = delaySeconds + (i * 1);
        await Future.delayed(Duration(seconds: waitTime.clamp(2, 5)));
      }
    }
    
    return false;
  }
  
  void _sendCommand(String command) {
    if (!_isConnected) {
      throw Exception('Not connected');
    }
    _socket!.write('$command\n');
  }
  
  Future<String> _readResponse({Duration timeout = const Duration(seconds: 2)}) async {
    if (_responseController == null) {
      throw Exception('Not connected');
    }
    
    try {
      final response = await _responseController!.stream.first.timeout(timeout);
      return response;
    } catch (e) {
      throw Exception('Timeout waiting for response');
    }
  }
  
  Future<void> disconnect() async {
    _isConnected = false;
    _isAuthenticated = false;
    await _cleanupConnection();
  }
}
