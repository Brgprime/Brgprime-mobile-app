import 'package:flutter/material.dart';
import '../data/mock_data.dart';

class AppNotification {
  final String id;
  final String title;
  final String message;
  final String time;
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
        id: m['id'],
        title: m['title'],
        message: m['message'],
        time: m['time'],
        type: m['type'],
        read: m['read'] ?? false,
      );
}

/// Drives the bell badge across the app and the Notifications screen.
class NotificationsProvider with ChangeNotifier {
  final List<AppNotification> _items =
      MockData.notifications.map(AppNotification.fromMap).toList();

  List<AppNotification> get items => _items;

  int get unreadCount => _items.where((n) => !n.read).length;

  void markRead(String id) {
    final n = _items.firstWhere((e) => e.id == id, orElse: () => _items.first);
    if (!n.read) {
      n.read = true;
      notifyListeners();
    }
  }

  void markAllRead() {
    for (final n in _items) {
      n.read = true;
    }
    notifyListeners();
  }
}
