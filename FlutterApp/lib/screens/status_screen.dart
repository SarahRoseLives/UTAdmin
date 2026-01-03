import 'package:flutter/material.dart';
import '../utadmin_client.dart';
import '../widgets/info_card.dart';

class StatusScreen extends StatelessWidget {
  final UTAdminClient client;

  const StatusScreen({super.key, required this.client});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: client.getStatus(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text('Error: ${snapshot.error}'),
              ],
            ),
          );
        }

        final status = snapshot.data!;
        return RefreshIndicator(
          onRefresh: () async {
            await Future.delayed(const Duration(milliseconds: 100));
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Server Information',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const Divider(),
                      InfoCard(label: 'Game Type', value: status['gametype']),
                      InfoCard(label: 'Current Map', value: status['map']),
                      InfoCard(
                        label: 'Players',
                        value: '${status['players']}/${status['maxplayers']}',
                      ),
                      InfoCard(
                        label: 'Time Limit',
                        value: '${status['timelimit']} minutes',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.check_circle, color: Colors.green),
                  title: const Text('Connection Status'),
                  subtitle: const Text('Connected'),
                  trailing: Chip(
                    label: Text('${status['players']} online'),
                    avatar: const Icon(Icons.people, size: 18),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
