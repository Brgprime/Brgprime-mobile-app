import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/providers/user_provider.dart';
import '../../core/providers/notifications_provider.dart';
import '../../core/providers/property_provider.dart';
import '../../core/providers/favorites_provider.dart';
import '../../core/providers/subscription_provider.dart';
import '../../core/theme/app_colors.dart';
import 'app_drawer.dart';

/// Authenticated app shell: navy off-canvas drawer + sticky white top bar.
/// Ports `AppLayout.vue` + `TopNav.vue`. Loads shared data once on entry.
class MainScaffold extends StatefulWidget {
  final Widget child;

  const MainScaffold({super.key, required this.child});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = context;
      ctx.read<PropertyProvider>().ensureLoaded();
      ctx.read<PropertyProvider>().fetchMine().catchError((_) {});
      ctx.read<FavoritesProvider>().fetch();
      ctx.read<SubscriptionProvider>().fetch();
      ctx.read<SubscriptionProvider>().fetchPaystackConfig();
      ctx.read<NotificationsProvider>().fetch();
    });
  }

  static const Map<String, List<String>> _titleMap = {
    '/dashboard': ['Home', ''],
    '/properties': ['Properties', 'Browse all listings'],
    '/add-listing': ['Post a Listing', 'Listings'],
    '/my-listings': ['My Listings', 'Listings · Your Posts'],
    '/profile/saved': ['Saved Properties', 'Profile · Activity'],
    '/forum': ['Forum', 'Community · Group Chat'],
    '/subscriptions': ['Subscriptions', 'Plans & Pricing'],
    '/notifications': ['Notifications', ''],
    '/profile': ['Profile', ''],
    '/profile/edit': ['Edit Profile', 'Profile · Settings'],
    '/profile/privacy': ['Privacy & Security', 'Profile · Settings'],
    '/profile/payments': ['Payment Methods', 'Profile · Settings'],
    '/admin': ['Admin Panel', 'Platform Control Center'],
    '/payments': ['Payments', ''],
    '/book-viewing': ['Book Viewing', ''],
    '/analytics': ['Analytics', ''],
  };

  List<String> _titleFor(String path) {
    if (_titleMap.containsKey(path)) return _titleMap[path]!;
    if (path.startsWith('/property/')) return ['Property Details', 'Properties · Detail'];
    if (path.startsWith('/generic/')) {
      final decoded = Uri.decodeComponent(path.split('/generic/').last);
      return [decoded, ''];
    }
    return ['BRG Prime', ''];
  }

  @override
  Widget build(BuildContext context) {
    final path = GoRouterState.of(context).uri.path;
    final t = _titleFor(path);
    final unread = context.watch<NotificationsProvider>().unreadCount;
    final user = context.watch<UserProvider>();

    return Scaffold(
      drawer: const AppDrawer(),
      backgroundColor: AppColors.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: Builder(
          builder: (ctx) => Container(
            decoration: const BoxDecoration(
              color: AppColors.white,
              border: Border(bottom: BorderSide(color: AppColors.borderLight)),
            ),
            child: SafeArea(
              bottom: false,
              child: SizedBox(
                height: 64,
                child: Row(
                  children: [
                    const SizedBox(width: 8),
                    // Back arrow when we can pop (a drill-in page); menu otherwise.
                    Builder(builder: (ctx2) {
                      final canPop = GoRouter.of(ctx2).canPop();
                      return IconButton(
                        icon: Icon(canPop ? Icons.arrow_back : Icons.menu,
                            color: AppColors.secondary),
                        onPressed: () => canPop
                            ? ctx2.pop()
                            : Scaffold.of(ctx).openDrawer(),
                      );
                    }),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t[0],
                              style: const TextStyle(
                                  color: AppColors.secondary,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700)),
                          if (t[1].isNotEmpty)
                            Text(t[1],
                                style: const TextStyle(
                                    color: AppColors.textSecondary, fontSize: 12)),
                        ],
                      ),
                    ),
                    // Bell with unread dot
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.notifications_outlined,
                              color: AppColors.secondary),
                          onPressed: () => context.push('/notifications'),
                        ),
                        if (unread > 0)
                          const Positioned(
                            right: 10,
                            top: 10,
                            child: CircleAvatar(
                                radius: 4, backgroundColor: AppColors.error),
                          ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () => context.go('/profile'),
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: AppColors.borderLight,
                        backgroundImage:
                            CachedNetworkImageProvider(user.profileImageUrl),
                      ),
                    ),
                    const SizedBox(width: 16),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      body: widget.child,
    );
  }
}
