import 'dart:io';
import 'dart:convert';
import 'dart:async';

/// UTAdmin API Client for Flutter/Dart
/// 
/// Usage:
/// ```dart
/// final client = UTAdminClient('localhost', 7778, 'your_passcode');
/// await client.connect();
/// 
/// final status = await client.getStatus();
/// print('Map: ${status['map']}');
/// 
/// final players = await client.getPlayers();
/// for (var player in players) {
///   print('${player['name']}: ${player['score']}');
/// }
/// 
/// await client.disconnect();
/// ```

class UTAdminClient {
  final String host;
  final int port;
  final String passcode;
  
  Socket? _socket;
  StreamSubscription? _subscription;
  final _responseController = StreamController<String>();
  bool _isAuthenticated = false;
  
  UTAdminClient(this.host, this.port, this.passcode);
  
  /// Connect to the UT2004 server API
  Future<void> connect() async {
    _socket = await Socket.connect(host, port);
    
    _subscription = _socket!.listen(
      (data) {
        final response = utf8.decode(data);
        _responseController.add(response);
      },
      onError: (error) {
        print('Socket error: $error');
      },
      onDone: () {
        print('Connection closed');
      },
    );
    
    // Read welcome message
    await _readLine();
    
    // Authenticate
    await _authenticate();
  }
  
  /// Authenticate with the server
  Future<void> _authenticate() async {
    _sendCommand('AUTH $passcode');
    final response = await _readLine();
    final json = jsonDecode(response);
    
    if (json['status'] == 'authenticated') {
      _isAuthenticated = true;
      print('Authenticated successfully');
    } else {
      throw Exception('Authentication failed: ${json['error']}');
    }
  }
  
  /// Test connectivity
  Future<bool> ping() async {
    _sendCommand('PING');
    final response = await _readLine();
    final json = jsonDecode(response);
    return json['status'] == 'pong';
  }
  
  /// Get server status
  Future<Map<String, dynamic>> getStatus() async {
    _sendCommand('STATUS');
    final response = await _readLine();
    return jsonDecode(response);
  }
  
  /// Get list of players
  Future<List<dynamic>> getPlayers() async {
    _sendCommand('PLAYERS');
    final response = await _readLine();
    final json = jsonDecode(response);
    return json['players'] as List<dynamic>;
  }
  
  /// Kick a player by ID
  Future<void> kickPlayer(int playerId) async {
    _sendCommand('KICK $playerId');
    final response = await _readLine();
    final json = jsonDecode(response);
    
    if (json['error'] != null) {
      throw Exception(json['error']);
    }
  }
  
  /// Broadcast a message to all players
  Future<void> say(String message) async {
    _sendCommand('SAY $message');
    await _readLine();
  }
  
  /// Change the current map
  Future<void> changeMap(String mapName) async {
    _sendCommand('CHANGEMAP $mapName');
    await _readLine();
  }
  
  /// Send a command to the server
  void _sendCommand(String command) {
    if (!_isAuthenticated && !command.startsWith('AUTH')) {
      throw Exception('Not authenticated');
    }
    _socket!.write('$command\n');
  }
  
  /// Read a line from the server
  Future<String> _readLine() async {
    await for (final data in _responseController.stream) {
      final lines = data.split('\n');
      for (final line in lines) {
        if (line.isNotEmpty) {
          return line.trim();
        }
      }
    }
    throw Exception('Connection closed');
  }
  
  /// Disconnect from the server
  Future<void> disconnect() async {
    await _subscription?.cancel();
    await _socket?.close();
    await _responseController.close();
  }
}

/// Example usage
void main() async {
  final client = UTAdminClient('localhost', 7778, 'changeme');
  
  try {
    await client.connect();
    
    // Test ping
    print('Ping: ${await client.ping()}');
    
    // Get server status
    final status = await client.getStatus();
    print('Game: ${status['gametype']}');
    print('Map: ${status['map']}');
    print('Players: ${status['players']}/${status['maxplayers']}');
    
    // Get player list
    final players = await client.getPlayers();
    print('\nPlayers:');
    for (var player in players) {
      print('  ${player['name']} - Score: ${player['score']}, Ping: ${player['ping']}');
    }
    
    // Broadcast a message
    await client.say('Hello from UTAdmin API!');
    
    await client.disconnect();
  } catch (e) {
    print('Error: $e');
  }
}
