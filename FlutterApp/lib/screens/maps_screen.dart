import 'package:flutter/material.dart';
import '../utadmin_client.dart';
import 'connection_screen.dart';

class MapsScreen extends StatefulWidget {
  final UTAdminClient client;

  const MapsScreen({super.key, required this.client});

  @override
  State<MapsScreen> createState() => _MapsScreenState();
}

class _MapsScreenState extends State<MapsScreen> {
  final _mapController = TextEditingController();
  bool _isChanging = false;

  final List<Map<String, String>> _popularMaps = [
    {'name': 'DM-Rankin', 'type': 'Deathmatch'},
    {'name': 'DM-Deck17', 'type': 'Deathmatch'},
    {'name': 'DM-Asbestos', 'type': 'Deathmatch'},
    {'name': 'DM-Antalus', 'type': 'Deathmatch'},
    {'name': 'CTF-FaceClassic', 'type': 'Capture the Flag'},
    {'name': 'CTF-Face3', 'type': 'Capture the Flag'},
    {'name': 'CTF-BridgeOfFate', 'type': 'Capture the Flag'},
    {'name': 'DOM-SepukkuGorge', 'type': 'Domination'},
    {'name': 'DOM-Conduit', 'type': 'Domination'},
    {'name': 'ONS-Torlan', 'type': 'Onslaught'},
    {'name': 'ONS-Primeval', 'type': 'Onslaught'},
    {'name': 'BR-Anubis', 'type': 'Bombing Run'},
  ];

  Future<void> _changeMap(String mapName) async {
    if (mapName.trim().isEmpty) return;

    setState(() => _isChanging = true);

    try {
      // Show loading dialog
      if (!mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => WillPopScope(
          onWillPop: () async => false,
          child: AlertDialog(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text('Changing map to $mapName...'),
                const SizedBox(height: 8),
                const Text(
                  'Server is restarting, this may take 10-20 seconds...',
                  style: TextStyle(fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );

      // Send map change command
      await widget.client.changeMap(mapName);
      
      // Wait longer for server to fully restart (UT2004 takes time)
      await Future.delayed(const Duration(seconds: 8));
      
      // Try to reconnect with more attempts
      final reconnected = await widget.client.reconnect(
        maxAttempts: 12,
        delaySeconds: 3,
      );

      if (mounted) {
        Navigator.of(context).pop(); // Close loading dialog
        
        if (reconnected) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Successfully changed to $mapName and reconnected!'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 3),
            ),
          );
          setState(() {}); // Refresh to show new map
        } else {
          // Show error and go back to connection screen
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Reconnection Failed'),
              content: const Text(
                'Map changed but could not reconnect automatically. '
                'Please reconnect manually from the login screen.',
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // Close dialog
                    // Go back to connection screen
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (context) => const ConnectionScreen(),
                      ),
                      (route) => false,
                    );
                  },
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop(); // Close loading dialog if open
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isChanging = false);
      }
    }
  }

  IconData _getMapIcon(String type) {
    switch (type) {
      case 'Deathmatch':
        return Icons.sports_martial_arts;
      case 'Capture the Flag':
        return Icons.flag;
      case 'Domination':
        return Icons.control_camera;
      case 'Onslaught':
        return Icons.directions_car;
      case 'Bombing Run':
        return Icons.sports_football;
      default:
        return Icons.map;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Change Map',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                const Text('Enter a custom map name or select from popular maps below'),
                const SizedBox(height: 16),
                TextField(
                  controller: _mapController,
                  decoration: const InputDecoration(
                    labelText: 'Map Name',
                    hintText: 'DM-Rankin',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _isChanging
                        ? null
                        : () => _changeMap(_mapController.text.trim()),
                    icon: const Icon(Icons.map),
                    label: const Text('Change Map'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Popular Maps',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        ..._popularMaps.map(
          (map) => Card(
            child: ListTile(
              leading: Icon(
                _getMapIcon(map['type']!),
                color: Theme.of(context).colorScheme.primary,
              ),
              title: Text(map['name']!),
              subtitle: Text(map['type']!),
              trailing: IconButton(
                icon: const Icon(Icons.play_arrow),
                onPressed: _isChanging ? null : () => _changeMap(map['name']!),
              ),
              onTap: () {
                _mapController.text = map['name']!;
              },
            ),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }
}
