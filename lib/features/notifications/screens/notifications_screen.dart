import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/providers/notifications_provider.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  String _relTime(String iso) {
    final t = DateTime.tryParse(iso);
    if (t == null) return '';
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 1) return 'just now';
    if (d.inMinutes < 60) return '${d.inMinutes} min ago';
    if (d.inHours < 24) return '${d.inHours} hr${d.inHours > 1 ? 's' : ''} ago';
    return '${d.inDays} day${d.inDays > 1 ? 's' : ''} ago';
  }

  ({IconData icon, Color color}) _style(String type) {
    switch (type) {
      case 'success':
        return (icon: Icons.verified, color: AppColors.success);
      case 'payment':
        return (icon: Icons.credit_card, color: AppColors.warning);
      case 'subscription':
        return (icon: Icons.trending_up, color: AppColors.secondary);
      case 'viewing':
        return (icon: Icons.calendar_today, color: AppColors.success);
      case 'message':
      case 'inquiry':
      default:
        return (icon: Icons.chat_bubble_outline, color: AppColors.primary);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<NotificationsProvider>();
    final items = store.items;

    if (items.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.notifications_none, size: 56, color: AppColors.textLight),
            SizedBox(height: 12),
            Text('No notifications yet',
                style: TextStyle(
                    fontWeight: FontWeight.w700, color: AppColors.secondary)),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Text('${store.unreadCount} unread',
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondary)),
            const Spacer(),
            GestureDetector(
              onTap: store.markAllRead,
              child: const Text('Mark all read',
                  style: TextStyle(
                      color: AppColors.primary, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ...items.map((n) {
          final s = _style(n.type);
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GestureDetector(
              onTap: () => store.markRead(n.id),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border(
                    left: BorderSide(
                        color: n.read ? Colors.transparent : AppColors.primary,
                        width: 3),
                  ),
                  boxShadow: const [
                    BoxShadow(
                        color: AppColors.cardShadow,
                        blurRadius: 12,
                        offset: Offset(0, 2)),
                  ],
                ),
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                          color: s.color.withValues(alpha: 0.12),
                          shape: BoxShape.circle),
                      child: Icon(s.icon, color: s.color, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(n.title,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.secondary)),
                              ),
                              Text(_relTime(n.time),
                                  style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary)),
                              if (!n.read) ...[
                                const SizedBox(width: 8),
                                const CircleAvatar(
                                    radius: 4,
                                    backgroundColor: AppColors.primary),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(n.message,
                              style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                  height: 1.3)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
