import 'package:flutter/material.dart';
import 'api.dart';

class NotificationsPage extends StatefulWidget {
  final Api api;
  final int userId;
  const NotificationsPage({super.key, required this.api, required this.userId});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  List<dynamic> items = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await widget.api.getNotifications(widget.userId);
    setState(() {
      items = data;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi Aktivitas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all),
            tooltip: 'Tandai semua dibaca',
            onPressed: () async {
              await widget.api.markNotificationsRead(widget.userId);
              _load();
            },
          )
        ],
      ),
      body: widget.userId == 0
          ? const Center(
              child: Text(
                'Belum ada notifikasi aktivitas.\nSilakan login untuk melihat notifikasi pribadi Anda.',
                textAlign: TextAlign.center,
              ),
            )
          : loading
              ? const Center(child: CircularProgressIndicator())
              : items.isEmpty
                  ? const Center(child: Text('Belum ada notifikasi aktivitas.'))
                  : ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (context, i) {
                        final n = items[i];
                        final isRead = n['is_read'].toString() == '1';
                        return ListTile(
                          tileColor: isRead
                              ? null
                              : Colors.blue.withValues(alpha: 0.08),
                          leading: Icon(
                            n['type'] == 'like'
                                ? Icons.favorite
                                : Icons.comment,
                            color: n['type'] == 'like'
                                ? Colors.red
                                : Colors.blue,
                          ),
                          title: Text(
                            '${n['actor_name'] ?? 'Seseorang'} ${n['message'] ?? ''}',
                          ),
                          subtitle: Text('${n['created_at'] ?? ''}'),
                        );
                      },
                    ),
    );
  }
}