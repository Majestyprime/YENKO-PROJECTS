import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import 'notification_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late Future<List<Map<String, dynamic>>> _notifications;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _notifications =
        context.read<NotificationApiService>().notifications();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _notifications,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }
          final notifications = snapshot.data ?? [];
          if (notifications.isEmpty) {
            return const Center(child: Text('No notifications.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: notifications.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final notification = notifications[index];
              final id = notification['id'] as int;
              final unread = notification['read_at'] == null;
              return Card(
                color: unread ? AppTheme.softOrange : null,
                child: ListTile(
                  title: Text(notification['title'] as String),
                  subtitle: Text(notification['body'] as String),
                  trailing: unread
                      ? TextButton(
                          onPressed: () async {
                            await context
                                .read<NotificationApiService>()
                                .markRead(id);
                            setState(() {
                              _notifications = context
                                  .read<NotificationApiService>()
                                  .notifications();
                            });
                          },
                          child: const Text('Mark read'),
                        )
                      : const Icon(Icons.check),
                ),
              );
            },
          );
        },
      ),
    );
  }
}