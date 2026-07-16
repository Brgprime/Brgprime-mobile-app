import 'package:flutter/material.dart';
import '../services/api_client.dart';

class AppNotification {
  final String id;
  final String title;
  final String message;
  final String time; // ISO timestamp from the server
  final String type; // inquiry|success|payment|message|subscription|viewing
  bool read;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    required this.type,
    this.read = false,
  });

  factory AppNotification.fromMap(Map<String, dynamic> m) => AppNotification(
        id: m['id'] as String,
        title: m['title'] as String,
        message: m['message'] as String,
        time: (m['time'] ?? m['createdAt'] ?? '').toString(),
        type: m['type'] as String? ?? 'inquiry',
        read: m['read'] as bool? ?? false,
      );
}

/// Drives the bell badge across the app and the Notifications screen.
class NotificationsProvider with ChangeNotifier {
  final ApiClient _api = ApiClient.instance;

  final List<AppNotification> _items = [];
  int _unread = 0;

  List<AppNotification> get items => _items;
  int get unreadCount => _unread;

  Future<void> fetch() async {
    try {
      final res = await _api.get('/notifications');
      final data = (res.data as List).cast<Map<String, dynamic>>();
      _items
        ..clear()
        ..addAll(data.map(AppNotification.fromMap));
      _unread = res.meta?['unread'] as int? ??
          _items.where((n) => !n.read).length;
      notifyListeners();
    } on ApiException {
      // not logged in
    }
  }

  Future<void> markRead(String id) async {
    final n = _items.firstWhere((e) => e.id == id, orElse: () => _items.first);
    if (n.read) return;
    n.read = true;
    if (_unread > 0) _unread--;
    notifyListeners();
    try {
      await _api.patch('/notifications/$id/read');
    } on ApiException {
      // keep optimistic
    }
  }

  Future<void> markAllRead() async {
    for (final n in _items) {
      n.read = true;
    }
    _unread = 0;
    notifyListeners();
    try {
      await _api.post('/notifications/read-all');
    } on ApiException {
      // keep optimistic
    }
  }
}
