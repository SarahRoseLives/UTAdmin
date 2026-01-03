import 'package:flutter/material.dart';
import 'dart:async';
import '../utadmin_client.dart';
import 'status_screen.dart';
import 'players_screen.dart';
import 'broadcast_screen.dart';
import 'maps_screen.dart';
import 'connection_screen.dart';

class DashboardScreen extends StatefulWidget {
  final UTAdminClient client;

  const DashboardScreen({super.key, required this.client});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    // Auto-refresh every 5 seconds
    _refreshTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    widget.client.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      StatusScreen(client: widget.client, key: ValueKey(_selectedIndex)),
      PlayersScreen(client: widget.client, key: ValueKey(_selectedIndex)),
      BroadcastScreen(client: widget.client, key: ValueKey(_selectedIndex)),
      MapsScreen(client: widget.client, key: ValueKey(_selectedIndex)),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('UT2004 Admin'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() {}),
            tooltip: 'Refresh',
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'reconnect') {
                _reconnect();
              } else if (value == 'disconnect') {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => const ConnectionScreen(),
                  ),
                );
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'reconnect',
                child: Row(
                  children: [
                    Icon(Icons.refresh),
                    SizedBox(width: 8),
                    Text('Reconnect'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'disconnect',
                child: Row(
                  children: [
                    Icon(Icons.logout),
                    SizedBox(width: 8),
                    Text('Disconnect'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard),
            label: 'Status',
          ),
          NavigationDestination(
            icon: Icon(Icons.people),
            label: 'Players',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat),
            label: 'Broadcast',
          ),
          NavigationDestination(
            icon: Icon(Icons.map),
            label: 'Maps',
          ),
        ],
      ),
    );
  }

  Future<void> _reconnect() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Reconnecting to server...'),
          ],
        ),
      ),
    );

    try {
      final success = await widget.client.reconnect();
      
      if (mounted) {
        Navigator.of(context).pop(); // Close dialog
        
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Reconnected successfully'),
              backgroundColor: Colors.green,
            ),
          );
          setState(() {}); // Refresh UI
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Reconnection failed'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop(); // Close dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }
}
