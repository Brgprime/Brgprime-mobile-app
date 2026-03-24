import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_images.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ForumScreen extends StatefulWidget {
  const ForumScreen({super.key});

  @override
  State<ForumScreen> createState() => _ForumScreenState();
}

class _ForumScreenState extends State<ForumScreen> {
  String _selectedCategory = 'All';
  final _searchController = TextEditingController();
  String _searchQuery = '';

  static const _categories = [
    'All', 'Renting', 'Buying', 'Selling', 'Leasing',
    'Shortlet', 'Land', 'Advice', 'How-To', 'News',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _selectedCategory == 'All'
        ? _mockPosts
        : _mockPosts.where((p) => p.category == _selectedCategory).toList();

    final displayed = _searchQuery.isEmpty
        ? filtered
        : filtered
            .where((p) =>
                p.title.toLowerCase().contains(_searchQuery) ||
                p.author.toLowerCase().contains(_searchQuery) ||
                p.preview.toLowerCase().contains(_searchQuery))
            .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      // ── Compose FAB ────────────────────────────────────────────────────
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showComposeSheet(context),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.edit_outlined, color: AppColors.white),
        label: const Text(
          'Post',
          style: TextStyle(color: AppColors.white, fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ───────────────────────────────────────────────────
            Container(
              color: AppColors.white,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Community Forum',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                            ),
                            Text(
                              'Connect, discuss & share with others',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      // Members online badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.success,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              '1.2k online',
                              style: TextStyle(
                                color: AppColors.success,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // Search bar
                  Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 12),
                        const Icon(Icons.search, color: AppColors.textSecondary, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
                            decoration: const InputDecoration(
                              hintText: 'Search discussions...',
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                              isDense: true,
                            ),
                          ),
                        ),
                        if (_searchQuery.isNotEmpty)
                          GestureDetector(
                            onTap: () => setState(() {
                              _searchQuery = '';
                              _searchController.clear();
                            }),
                            child: const Padding(
                              padding: EdgeInsets.all(10),
                              child: Icon(Icons.close, color: AppColors.textSecondary, size: 18),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Category filter chips ─────────────────────────────────────
            Container(
              color: AppColors.white,
              child: Column(
                children: [
                  const Divider(height: 1, thickness: 1, color: AppColors.borderLight),
                  SizedBox(
                    height: 48,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      itemCount: _categories.length,
                      itemBuilder: (context, i) {
                        final cat = _categories[i];
                        final sel = _selectedCategory == cat;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedCategory = cat),
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                            decoration: BoxDecoration(
                              color: sel ? AppColors.primary : Colors.transparent,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: sel ? AppColors.primary : AppColors.border,
                              ),
                            ),
                            child: Text(
                              cat,
                              style: TextStyle(
                                color: sel ? AppColors.white : AppColors.textSecondary,
                                fontWeight: sel ? FontWeight.w600 : FontWeight.normal,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // ── Post list ────────────────────────────────────────────────
            Expanded(
              child: displayed.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.forum_outlined,
                              size: 56, color: AppColors.textSecondary.withValues(alpha: 0.5)),
                          const SizedBox(height: 12),
                          Text(
                            'No posts found',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: displayed.length,
                      itemBuilder: (context, index) {
                        return _PostCard(
                          post: displayed[index],
                          onTap: () => _openPost(context, displayed[index]),
                          onLike: () => setState(() {
                            displayed[index].likes++;
                          }),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _openPost(BuildContext context, _ForumPost post) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _PostDetailSheet(post: post),
    );
  }

  void _showComposeSheet(BuildContext ctx) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _ComposeSheet(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Data model
// ─────────────────────────────────────────────────────────────────────────────
class _ForumPost {
  final String id;
  final String author;
  final String authorRole;
  final String avatarSeed;
  final String title;
  final String preview;
  final String category;
  final String timeAgo;
  int likes;
  final int comments;
  final int views;
  final bool isPinned;

  _ForumPost({
    required this.id,
    required this.author,
    required this.authorRole,
    required this.avatarSeed,
    required this.title,
    required this.preview,
    required this.category,
    required this.timeAgo,
    required this.likes,
    required this.comments,
    required this.views,
    this.isPinned = false,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// Post card widget
// ─────────────────────────────────────────────────────────────────────────────
class _PostCard extends StatelessWidget {
  final _ForumPost post;
  final VoidCallback onTap;
  final VoidCallback onLike;

  const _PostCard({
    required this.post,
    required this.onTap,
    required this.onLike,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: post.isPinned
              ? Border.all(color: AppColors.primary.withValues(alpha: 0.4), width: 1.5)
              : Border.all(color: AppColors.borderLight),
          boxShadow: [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Author row
              Row(
                children: [
                  _Avatar(seed: post.avatarSeed, radius: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              post.author,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                            ),
                            const SizedBox(width: 6),
                            _RoleBadge(role: post.authorRole),
                          ],
                        ),
                        Text(
                          post.timeAgo,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                        ),
                      ],
                    ),
                  ),
                  // Category tag
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      post.category,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              if (post.isPinned) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.push_pin_outlined, size: 12, color: AppColors.primary),
                    const SizedBox(width: 4),
                    Text(
                      'Pinned',
                      style: TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 10),

              // Title
              Text(
                post.title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                      height: 1.3,
                    ),
              ),
              const SizedBox(height: 6),

              // Preview
              Text(
                post.preview,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
              ),
              const SizedBox(height: 14),

              // Footer actions
              Row(
                children: [
                  _ActionChip(
                    icon: Icons.favorite_border,
                    count: post.likes,
                    color: AppColors.error,
                    onTap: onLike,
                  ),
                  const SizedBox(width: 16),
                  _ActionChip(
                    icon: Icons.chat_bubble_outline,
                    count: post.comments,
                    color: AppColors.primary,
                    onTap: onTap,
                  ),
                  const SizedBox(width: 16),
                  _ActionChip(
                    icon: Icons.remove_red_eye_outlined,
                    count: post.views,
                    color: AppColors.textSecondary,
                    onTap: onTap,
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () {},
                    child: const Icon(Icons.share_outlined, size: 18, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  final IconData icon;
  final int count;
  final Color color;
  final VoidCallback onTap;

  const _ActionChip({
    required this.icon,
    required this.count,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text(
            count > 999 ? '${(count / 1000).toStringAsFixed(1)}k' : count.toString(),
            style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Avatar
// ─────────────────────────────────────────────────────────────────────────────
class _Avatar extends StatelessWidget {
  final String seed;
  final double radius;

  const _Avatar({required this.seed, this.radius = 22});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.background,
      child: ClipOval(
        child: CachedNetworkImage(
          imageUrl: AppImages.avatar(seed),
          width: radius * 2,
          height: radius * 2,
          fit: BoxFit.cover,
          placeholder: (_, __) => Icon(Icons.person, color: AppColors.primary, size: radius),
          errorWidget: (_, __, ___) => Icon(Icons.person, color: AppColors.primary, size: radius),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Role badge
// ─────────────────────────────────────────────────────────────────────────────
class _RoleBadge extends StatelessWidget {
  final String role;
  const _RoleBadge({required this.role});

  @override
  Widget build(BuildContext context) {
    final (color, bg) = _colors();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        role,
        style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600),
      ),
    );
  }

  (Color, Color) _colors() {
    switch (role.toLowerCase()) {
      case 'agent':
        return (AppColors.primary, AppColors.primary.withValues(alpha: 0.12));
      case 'buyer':
        return (AppColors.success, AppColors.success.withValues(alpha: 0.12));
      case 'renter':
        return (const Color(0xFF9C6FDE), const Color(0xFF9C6FDE).withValues(alpha: 0.12));
      default:
        return (AppColors.textSecondary, AppColors.borderLight);
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Post detail bottom sheet
// ─────────────────────────────────────────────────────────────────────────────
class _PostDetailSheet extends StatelessWidget {
  final _ForumPost post;
  const _PostDetailSheet({required this.post});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            // Handle
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 90),
                children: [
                  // Header
                  Row(
                    children: [
                      _Avatar(seed: post.avatarSeed, radius: 22),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(post.author,
                                    style: const TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(width: 6),
                                _RoleBadge(role: post.authorRole),
                              ],
                            ),
                            Text(post.timeAgo,
                                style: const TextStyle(
                                    fontSize: 12, color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(post.category,
                            style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 11,
                                fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(post.title,
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                          height: 1.3)),
                  const SizedBox(height: 12),
                  Text(
                    '${post.preview}\n\nThis is a great opportunity to connect with others who have gone through similar experiences in the Nigerian property market. Feel free to share your thoughts, ask questions, or provide any helpful tips!\n\nWhether you are a first-time buyer, a seasoned investor, or just looking for a place to rent, this community is here to help. Share your knowledge and learn from fellow BRG Prime members.',
                    style: const TextStyle(
                        color: AppColors.textSecondary, height: 1.7, fontSize: 14),
                  ),
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 8),
                  Text(
                    '${post.comments} Comments',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 12),
                  ..._buildComments(),
                ],
              ),
            ),
            // Reply input pinned at bottom
            Container(
              padding: EdgeInsets.only(
                left: 16, right: 16, top: 12,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              decoration: const BoxDecoration(
                color: AppColors.white,
                border: Border(top: BorderSide(color: AppColors.borderLight)),
              ),
              child: Row(
                children: [
                  const _Avatar(seed: 'me', radius: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Write a reply...',
                        filled: true,
                        fillColor: AppColors.background,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(color: AppColors.primary),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {},
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.send_rounded, color: AppColors.white, size: 18),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildComments() {
    return _mockComments.map((c) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Avatar(seed: c['seed']!, radius: 16),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(c['author']!,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: AppColors.textPrimary)),
                        const SizedBox(width: 6),
                        _RoleBadge(role: c['role']!),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(c['text']!,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 13, height: 1.5)),
                    const SizedBox(height: 6),
                    Text(c['time']!,
                        style: const TextStyle(
                            color: AppColors.textLight, fontSize: 11)),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Compose new post sheet
// ─────────────────────────────────────────────────────────────────────────────
class _ComposeSheet extends StatefulWidget {
  const _ComposeSheet();

  @override
  State<_ComposeSheet> createState() => _ComposeSheetState();
}

class _ComposeSheetState extends State<_ComposeSheet> {
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();
  String _category = 'Renting';
  bool _posting = false;

  static const _categories = [
    'Renting', 'Buying', 'Selling', 'Leasing',
    'Shortlet', 'Land', 'Advice', 'How-To', 'News',
  ];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_titleCtrl.text.trim().isEmpty || _bodyCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill in the title and body.')));
      return;
    }
    setState(() => _posting = true);
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Post published to the community!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: DraggableScrollableSheet(
        initialChildSize: 0.88,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        expand: false,
        builder: (_, controller) => Container(
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: AppColors.border, borderRadius: BorderRadius.circular(2)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: Row(
                  children: [
                    Text('New Post',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const Spacer(),
                    TextButton(
                      onPressed: _posting ? null : _submit,
                      style: TextButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                      ),
                      child: _posting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: AppColors.white),
                            )
                          : const Text('Publish',
                              style: TextStyle(
                                  color: AppColors.white, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView(
                  controller: controller,
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Category picker
                    Text('Category',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _categories.map((cat) {
                        final sel = _category == cat;
                        return GestureDetector(
                          onTap: () => setState(() => _category = cat),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                            decoration: BoxDecoration(
                              color: sel ? AppColors.primary : Colors.transparent,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                  color: sel ? AppColors.primary : AppColors.border),
                            ),
                            child: Text(
                              cat,
                              style: TextStyle(
                                color: sel ? AppColors.white : AppColors.textPrimary,
                                fontWeight: sel ? FontWeight.w600 : FontWeight.normal,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                    // Title
                    TextField(
                      controller: _titleCtrl,
                      maxLength: 120,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: AppColors.textPrimary),
                      decoration: InputDecoration(
                        hintText: 'Post title (required)',
                        hintStyle: const TextStyle(color: AppColors.textLight),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppColors.border)),
                        enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppColors.border)),
                        focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: AppColors.primary, width: 1.5)),
                        contentPadding: const EdgeInsets.all(14),
                        filled: true,
                        fillColor: AppColors.background,
                      ),
                    ),
                    const SizedBox(height: 14),
                    // Body
                    TextField(
                      controller: _bodyCtrl,
                      maxLines: 8,
                      decoration: InputDecoration(
                        hintText:
                            'Share what\'s on your mind — tips, questions, experiences...',
                        hintStyle: const TextStyle(color: AppColors.textLight),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppColors.border)),
                        enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppColors.border)),
                        focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: AppColors.primary, width: 1.5)),
                        contentPadding: const EdgeInsets.all(14),
                        filled: true,
                        fillColor: AppColors.background,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Mock data
// ─────────────────────────────────────────────────────────────────────────────
final List<_ForumPost> _mockPosts = [
  _ForumPost(
    id: '1', author: 'Tunde Adeyemi', authorRole: 'Agent',
    avatarSeed: 'tunde', title: 'Tips for First-Time Buyers in Lagos — What You MUST Know',
    preview: 'I\'ve helped over 200 buyers close deals in Lagos. Here are the 7 things I wish every first-time buyer knew before signing anything...',
    category: 'Buying', timeAgo: '2 min ago', likes: 142, comments: 38, views: 1205, isPinned: true,
  ),
  _ForumPost(
    id: '2', author: 'Chioma Nwosu', authorRole: 'Renter',
    avatarSeed: 'chioma', title: 'Lekki vs Ajah for Renting in 2025 — Which is Better?',
    preview: 'I\'ve lived in both areas for over 3 years. There are key differences in price, access, and quality of life that most blogs don\'t talk about...',
    category: 'Renting', timeAgo: '18 min ago', likes: 89, comments: 24, views: 740,
  ),
  _ForumPost(
    id: '3', author: 'Emeka Okafor', authorRole: 'Buyer',
    avatarSeed: 'emeka', title: 'Anyone experienced with Shortlet investments in Abuja?',
    preview: 'I\'m considering converting my 2-bed apartment in Wuse 2 into a shortlet. Want to hear from people who have done this — is it worth it?',
    category: 'Shortlet', timeAgo: '45 min ago', likes: 34, comments: 15, views: 312,
  ),
  _ForumPost(
    id: '4', author: 'Fatima Bello', authorRole: 'Agent',
    avatarSeed: 'fatima', title: 'How to Verify C of O and Title Documents — Step by Step',
    preview: 'Document fraud is rampant. Before you pay a single naira, here is how to verify land documents yourself without a lawyer...',
    category: 'How-To', timeAgo: '1h ago', likes: 256, comments: 61, views: 3400,
  ),
  _ForumPost(
    id: '5', author: 'Kevin Eze', authorRole: 'Buyer',
    avatarSeed: 'kevin', title: 'Land in Ibeju-Lekki: Long-Term Investment or Hype?',
    preview: 'Everyone is pushing Ibeju-Lekki plots. I\'ve done a deep analysis of land appreciation rates in the last 5 years vs other Lagos zones...',
    category: 'Land', timeAgo: '3h ago', likes: 78, comments: 42, views: 1890,
  ),
  _ForumPost(
    id: '6', author: 'Adaeze Obi', authorRole: 'Renter',
    avatarSeed: 'adaeze', title: 'My Landlord Wants to Increase Rent by 60% — Is This Legal?',
    preview: 'My landlord just dropped a letter saying rent goes from ₦1.5M to ₦2.4M this renewal. I''m shocked. Is there anything I can do legally?',
    category: 'Renting', timeAgo: '5h ago', likes: 193, comments: 85, views: 2100,
  ),
  _ForumPost(
    id: '7', author: 'Sanusi Danjuma', authorRole: 'Agent',
    avatarSeed: 'sanusi', title: 'Commercial Lease Tips: What to Check Before Signing',
    preview: 'Commercial leases are very different from residential ones. The terms can destroy your business if you sign without understanding these critical clauses...',
    category: 'Leasing', timeAgo: 'Yesterday', likes: 45, comments: 12, views: 560,
  ),
  _ForumPost(
    id: '8', author: 'Grace Afolabi', authorRole: 'Buyer',
    avatarSeed: 'grace', title: 'New Development Alert: Ribbons Estate Sangotedo — Worth It?',
    preview: 'Just attended their open house. The prices seem reasonable for the location. Sharing my full review and photos for anyone considering...',
    category: 'Buying', timeAgo: 'Yesterday', likes: 67, comments: 29, views: 820,
  ),
];

const _mockComments = [
  {
    'author': 'Ola Martins', 'role': 'Agent', 'seed': 'ola',
    'text': 'Great points! I always advise my clients the same thing. The due diligence process cannot be rushed no matter how good the deal looks.',
    'time': '5 min ago',
  },
  {
    'author': 'Blessing Ikenna', 'role': 'Renter', 'seed': 'blessing',
    'text': 'This was really helpful. I almost made the same mistake with a property in Surulere last year. Thank you for sharing!',
    'time': '22 min ago',
  },
  {
    'author': 'James Ogundele', 'role': 'Buyer', 'seed': 'james',
    'text': 'Can you recommend a reliable property lawyer in Lagos that won\'t overcharge? I\'ve had bad experiences.',
    'time': '1h ago',
  },
  {
    'author': 'Nkechi Abara', 'role': 'Buyer', 'seed': 'nkechi',
    'text': 'Bookmarking this post! Exactly the kind of practical info I needed as a first-time buyer.',
    'time': '2h ago',
  },
];
