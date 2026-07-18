import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/providers/notifications_provider.dart';
import '../../../core/services/api_client.dart';
import '../widgets/user_detail_sheet.dart';

/// Admin console — ports `AdminView.vue` (Overview / Users / Listings /
/// Revenue / Analytics / Reports tabs). Reachable from Profile.
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  int _tab = 0;
  static const _tabs = ['Overview', 'Users', 'Listings', 'Revenue', 'Analytics', 'Reports'];

  final _api = ApiClient.instance;
  final _money = NumberFormat.decimalPattern('en_NG');
  List<Map<String, dynamic>> _users = [];
  List<Map<String, dynamic>> _listings = [];
  Map<String, dynamic>? _overview;
  Map<String, dynamic>? _revenue;
  Map<String, dynamic>? _analytics;
  Map<String, dynamic>? _reports;
  bool _loadingUsers = true;
  bool _loadingListings = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
    _loadListings();
    _loadOverview();
    _loadRevenue();
    _loadAnalytics();
    _loadReports();
  }

  Future<void> _loadAnalytics() async {
    try {
      final res = await _api.get('/admin/analytics');
      setState(() => _analytics = res.data as Map<String, dynamic>);
    } on ApiException {/* keep placeholders */}
  }

  Future<void> _loadReports() async {
    try {
      final res = await _api.get('/admin/reports');
      setState(() => _reports = res.data as Map<String, dynamic>);
    } on ApiException {/* keep placeholders */}
  }

  Future<void> _loadOverview() async {
    try {
      final res = await _api.get('/admin/overview');
      setState(() => _overview = res.data as Map<String, dynamic>);
    } on ApiException {/* keep placeholders */}
  }

  Future<void> _loadRevenue() async {
    try {
      final res = await _api.get('/admin/revenue');
      setState(() => _revenue = res.data as Map<String, dynamic>);
    } on ApiException {/* keep placeholders */}
  }

  String _fmtMoney(num n) {
    if (n >= 1e9) return '₦${(n / 1e9).toStringAsFixed(1)}B';
    if (n >= 1e6) return '₦${(n / 1e6).toStringAsFixed(1)}M';
    if (n >= 1e3) return '₦${(n / 1e3).toStringAsFixed(0)}k';
    return '₦${_money.format(n)}';
  }

  Future<void> _exportTransactionsCsv() async {
    final txns = (_revenue?['transactions'] as List?) ?? [];
    if (txns.isEmpty) {
      _snack('No transactions to export.');
      return;
    }
    String esc(dynamic v) => '"${v.toString().replaceAll('"', '""')}"';
    final rows = <String>[
      ['Reference', 'Customer', 'Plan', 'Amount (NGN)', 'Status', 'Date'].map(esc).join(','),
    ];
    for (final t in txns) {
      final date = DateTime.tryParse(t['date']?.toString() ?? '');
      rows.add([
        t['reference'], t['customer'], t['plan'], t['amount'], t['status'],
        date != null ? DateFormat('yyyy-MM-dd').format(date) : '',
      ].map(esc).join(','));
    }
    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/brg-prime-transactions.csv');
      await file.writeAsString(rows.join('\n'));
      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path)], subject: 'BRG Prime Transactions'),
      );
    } catch (e) {
      _snack('Could not export CSV.');
    }
  }

  Future<void> _showUserDetail(Map<String, dynamic> u) async {
    Map<String, dynamic>? detail;
    try {
      final res = await _api.get('/admin/users/${u['id']}');
      detail = res.data as Map<String, dynamic>;
    } on ApiException {/* show basics */}
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => UserDetailSheet(base: u, detail: detail, money: _money),
    );
  }

  Future<void> _loadUsers() async {
    try {
      final res = await _api.get('/admin/users');
      setState(() {
        _users = (res.data as List).cast<Map<String, dynamic>>();
        _loadingUsers = false;
      });
    } on ApiException {
      setState(() => _loadingUsers = false);
    }
  }

  Future<void> _loadListings() async {
    try {
      final res = await _api.get('/admin/listings');
      setState(() {
        _listings = (res.data as List).cast<Map<String, dynamic>>();
        _loadingListings = false;
      });
    } on ApiException {
      setState(() => _loadingListings = false);
    }
  }

  void _snack(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _setUserStatus(Map<String, dynamic> u) async {
    final next = u['status'] == 'active' ? 'disabled' : 'active';
    try {
      await _api.patch('/admin/users/${u['id']}/status', body: {'status': next});
      setState(() => u['status'] = next);
      _snack('${u['name']} ${next == 'disabled' ? 'disabled' : 'enabled'}.');
    } on ApiException catch (e) {
      _snack(e.message);
    }
  }

  Future<void> _setUserRole(Map<String, dynamic> u) async {
    final makeAdmin = u['role'] != 'admin';
    try {
      await _api.patch('/admin/users/${u['id']}/role',
          body: {'role': makeAdmin ? 'admin' : 'user'});
      setState(() => u['role'] = makeAdmin ? 'admin' : 'user');
      _snack(makeAdmin ? '${u['name']} is now an admin.' : 'Admin access removed.');
    } on ApiException catch (e) {
      _snack(e.message);
    }
  }

  Future<void> _listingAction(Map<String, dynamic> l, String action) async {
    try {
      final res = await _api.patch('/admin/listings/${l['id']}', body: {'action': action});
      final data = res.data as Map<String, dynamic>;
      setState(() {
        l['isVerified'] = data['isVerified'];
        l['adminStatus'] = data['adminStatus'];
      });
      _snack(res.message ?? 'Listing updated.');
    } on ApiException catch (e) {
      _snack(e.message);
    }
  }

  Future<void> _deleteListing(Map<String, dynamic> l) async {
    try {
      await _api.delete('/admin/listings/${l['id']}');
      setState(() => _listings.removeWhere((x) => x['id'] == l['id']));
      _snack('Listing deleted.');
    } on ApiException catch (e) {
      _snack(e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final unread = context.watch<NotificationsProvider>().unreadCount;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.shield_outlined, color: AppColors.error),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Admin Panel',
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.secondary)),
                  Text('Full platform control · BRG Prime',
                      style: TextStyle(
                          fontSize: 12, color: AppColors.textSecondary)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            const CircleAvatar(radius: 4, backgroundColor: AppColors.success),
            const SizedBox(width: 6),
            const Text('System Online',
                style: TextStyle(
                    color: AppColors.success,
                    fontWeight: FontWeight.w600,
                    fontSize: 12)),
            const SizedBox(width: 8),
            const Text('Last sync: just now',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          ],
        ),
        const SizedBox(height: 14),
        // Tab bar
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _tabs.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final active = i == _tab;
              return GestureDetector(
                onTap: () => setState(() => _tab = i),
                child: Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: active ? AppColors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: active ? AppColors.border : Colors.transparent),
                  ),
                  child: Row(
                    children: [
                      Text(_tabs[i],
                          style: TextStyle(
                              color: active
                                  ? AppColors.secondary
                                  : AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                              fontSize: 13)),
                      if (_tabs[i] == 'Listings' && unread > 0) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                              color: AppColors.error,
                              borderRadius: BorderRadius.circular(20)),
                          child: Text('$unread',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        ..._tabContent(),
      ],
    );
  }

  List<Widget> _tabContent() {
    switch (_tab) {
      case 1:
        return _usersTab();
      case 2:
        return _listingsTab();
      case 3:
        return _revenueTab();
      case 4:
        return _analyticsTab();
      case 5:
        return _reportsTab();
      default:
        return _overviewTab();
    }
  }

  // ── Overview ─────────────────────────────────────────────
  List<Widget> _overviewTab() {
    final cards = (_overview?['cards'] as List?) ?? [];
    String ov(int i, {bool money = false}) {
      if (i >= cards.length) return '—';
      final v = cards[i]['value'];
      if (money && v is num) return _fmtMoney(v);
      return v is num ? _money.format(v) : v.toString();
    }
    String delta(int i) => i < cards.length ? (cards[i]['delta']?.toString() ?? '') : '';
    return [
      Row(children: [
        _statCard(Icons.people_outline, AppColors.primary, ov(0), 'Total Users', delta(0), AppColors.primary),
        const SizedBox(width: 12),
        _statCard(Icons.apartment, AppColors.success, ov(1), 'Active Listings', delta(1), AppColors.success),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        _statCard(Icons.trending_up, AppColors.warning, ov(2, money: true), 'Monthly Revenue', delta(2), AppColors.warning),
        const SizedBox(width: 12),
        _statCard(Icons.person_add_alt, AppColors.secondary, ov(3), 'New Today', delta(3), AppColors.textSecondary),
      ]),
      const SizedBox(height: 16),
      _cardBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Revenue Overview',
                          style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              color: AppColors.secondary)),
                      Text('Platform earnings from subscription plans',
                          style: TextStyle(
                              fontSize: 12, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                Text(
                    _revenue != null && (_revenue!['cards'] as List).isNotEmpty
                        ? _fmtMoney(((_revenue!['cards'] as List)[0]['value'] as num?) ?? 0)
                        : '—',
                    style: const TextStyle(
                        color: AppColors.success,
                        fontWeight: FontWeight.w800,
                        fontSize: 18)),
              ],
            ),
            const SizedBox(height: 16),
            _miniBarChart([0.5, 0.65, 0.8, 0.55, 0.7, 0.95]),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun']
                  .map((m) => Text(m,
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textLight)))
                  .toList(),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      _cardBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Recent Activity',
                style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: AppColors.secondary)),
            const SizedBox(height: 12),
            _activity(Icons.person_add_alt, AppColors.primary,
                'New user registered: Funmi Adeleke', '2 min ago'),
            _activity(Icons.flag_outlined, AppColors.warning,
                'Listing flagged for review: Studio Apt, Yaba', '11 min ago'),
            _activity(Icons.credit_card, AppColors.success,
                'Payment of ₦40,000 received (Bronze Plan)', '34 min ago'),
            _activity(Icons.shield_outlined, AppColors.error,
                'User Emeka Johnson disabled by admin', '1 hr ago'),
            _activity(Icons.verified, AppColors.success,
                'Listing "Penthouse, Ikoyi" verified', '2 hrs ago'),
          ],
        ),
      ),
      const SizedBox(height: 16),
      _cardBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Quick Actions',
                style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: AppColors.secondary)),
            const SizedBox(height: 12),
            Row(children: [
              _quickAction(Icons.people_outline, AppColors.primary, 'Manage Users', () => setState(() => _tab = 1)),
              const SizedBox(width: 12),
              _quickAction(Icons.apartment, AppColors.success, 'Review Listings', () => setState(() => _tab = 2)),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              _quickAction(Icons.attach_money, AppColors.warning, 'View Revenue', () => setState(() => _tab = 3)),
              const SizedBox(width: 12),
              _quickAction(Icons.flag_outlined, AppColors.error, 'View Reports', () => setState(() => _tab = 5)),
            ]),
          ],
        ),
      ),
    ];
  }

  // ── Users ────────────────────────────────────────────────
  List<Widget> _usersTab() {
    if (_loadingUsers) {
      return [const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()))];
    }
    final active = _users.where((u) => u['status'] == 'active').length;
    final disabled = _users.length - active;
    return [
      Row(children: [
        _tile3('${_users.length}', 'Total Users', AppColors.secondary),
        const SizedBox(width: 10),
        _tile3('$active', 'Active', AppColors.success),
        const SizedBox(width: 10),
        _tile3('$disabled', 'Disabled', AppColors.error),
      ]),
      const SizedBox(height: 16),
      _cardBox(
        child: Column(
          children: [
            ..._users.map((u) {
              final isActive = u['status'] == 'active';
              final isAdmin = u['role'] == 'admin';
              final name = (u['name'] ?? '?').toString();
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: AppColors.borderLight,
                      child: Text(name.isNotEmpty ? name[0] : '?',
                          style: const TextStyle(
                              color: AppColors.secondary,
                              fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(name,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.secondary)),
                              ),
                              if (isAdmin) ...[
                                const SizedBox(width: 6),
                                _statusPill('Admin', AppColors.primary),
                              ],
                            ],
                          ),
                          Text((u['email'] ?? '').toString(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 12, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                    _statusPill(isActive ? 'Active' : 'Disabled',
                        isActive ? AppColors.success : AppColors.error),
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert, color: AppColors.textSecondary),
                      onSelected: (v) {
                        if (v == 'view') _showUserDetail(u);
                        if (v == 'status') _setUserStatus(u);
                        if (v == 'role') _setUserRole(u);
                      },
                      itemBuilder: (_) => [
                        const PopupMenuItem(value: 'view', child: Text('View details')),
                        PopupMenuItem(value: 'status', child: Text(isActive ? 'Disable' : 'Enable')),
                        PopupMenuItem(value: 'role', child: Text(isAdmin ? 'Remove Admin' : 'Make Admin')),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    ];
  }

  // ── Listings ─────────────────────────────────────────────
  Color _listingStatusColor(String s) => switch (s) {
        'Active' => AppColors.success,
        'Pending' => AppColors.warning,
        'Disabled' => AppColors.error,
        _ => AppColors.textSecondary,
      };

  List<Widget> _listingsTab() {
    if (_loadingListings) {
      return [const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()))];
    }
    final total = _listings.length;
    final activeC = _listings.where((l) => l['adminStatus'] == 'Active').length;
    final pendingC = _listings.where((l) => l['adminStatus'] == 'Pending').length;
    final disabledC = _listings.where((l) => l['adminStatus'] == 'Disabled').length;
    return [
      Row(children: [
        _tile3('$total', 'Total', AppColors.secondary),
        const SizedBox(width: 10),
        _tile3('$activeC', 'Active', AppColors.success),
      ]),
      const SizedBox(height: 10),
      Row(children: [
        _tile3('$pendingC', 'Pending', AppColors.warning),
        const SizedBox(width: 10),
        _tile3('$disabledC', 'Disabled', AppColors.error),
      ]),
      const SizedBox(height: 16),
      _cardBox(
        child: Column(
          children: _listings.map((l) {
            final status = (l['adminStatus'] ?? 'Active').toString();
            final verified = l['isVerified'] == true;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                        color: AppColors.borderLight,
                        borderRadius: BorderRadius.circular(8)),
                    child: Icon(
                        verified ? Icons.verified : Icons.home_work_outlined,
                        color: verified ? AppColors.success : AppColors.textSecondary,
                        size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text((l['title'] ?? '').toString(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.secondary)),
                        Text((l['address'] ?? '').toString(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  _statusPill(status, _listingStatusColor(status)),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: AppColors.textSecondary),
                    onSelected: (v) {
                      if (v == 'delete') {
                        _deleteListing(l);
                      } else {
                        _listingAction(l, v);
                      }
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(value: 'toggleVerified', child: Text(verified ? 'Unverify' : 'Verify')),
                      if (status == 'Pending')
                        const PopupMenuItem(value: 'approve', child: Text('Approve')),
                      PopupMenuItem(
                          value: status == 'Disabled' ? 'enable' : 'disable',
                          child: Text(status == 'Disabled' ? 'Enable' : 'Disable')),
                      const PopupMenuItem(value: 'delete', child: Text('Delete', style: TextStyle(color: AppColors.error))),
                    ],
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    ];
  }

  // ── Revenue ──────────────────────────────────────────────
  List<Widget> _revenueTab() {
    final cards = (_revenue?['cards'] as List?) ?? [];
    final txns = (_revenue?['transactions'] as List?) ?? [];
    num cardVal(int i) =>
        (i < cards.length ? (cards[i]['value'] as num?) : null) ?? 0;
    return [
      Row(children: [
        _statCard(Icons.attach_money, AppColors.success, _fmtMoney(cardVal(0)), 'Total', '', AppColors.success),
        const SizedBox(width: 12),
        _statCard(Icons.calendar_today, AppColors.primary, _fmtMoney(cardVal(1)), 'This Month', '', AppColors.primary),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        _statCard(Icons.calendar_month, AppColors.secondary, _fmtMoney(cardVal(2)), 'This Year', '', AppColors.secondary),
        const SizedBox(width: 12),
        _statCard(Icons.hourglass_bottom, AppColors.warning, _fmtMoney(cardVal(3)), 'Pending', '', AppColors.warning),
      ]),
      const SizedBox(height: 16),
      _cardBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('Transactions',
                    style: TextStyle(
                        fontWeight: FontWeight.w800, color: AppColors.secondary)),
                const Spacer(),
                TextButton(onPressed: _exportTransactionsCsv, child: const Text('Export CSV')),
              ],
            ),
            if (txns.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Text('No transactions yet.',
                    style: TextStyle(color: AppColors.textSecondary)),
              )
            else
              ...txns.map((t) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(t['plan']?.toString() ?? '',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.secondary)),
                              Text('${t['customer'] ?? ''} · ${t['status'] ?? ''}',
                                  style: const TextStyle(
                                      fontSize: 12, color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                        Text('₦${_money.format((t['amount'] as num?) ?? 0)}',
                            style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.secondary)),
                      ],
                    ),
                  )),
          ],
        ),
      ),
    ];
  }

  // ── Analytics ────────────────────────────────────────────
  List<Widget> _analyticsTab() {
    final summary = (_analytics?['summary'] as List?) ?? [];
    String sval(int i) {
      if (i >= summary.length) return '—';
      final v = summary[i]['value'];
      return v is num ? _money.format(v) : v.toString();
    }
    final leadLabel = (_analytics?['leadSourcesLabel'] as String?) ?? 'Listings by Type';
    final leads = (_analytics?['leadSources'] as List?) ?? [];
    const leadColors = {
      'primary': AppColors.primary, 'success': AppColors.success,
      'warning': AppColors.warning, 'secondary': AppColors.secondaryVariant,
    };
    return [
      Row(children: [
        _statCard(Icons.apartment, AppColors.success, sval(0), 'Active Listings', '', AppColors.success),
        const SizedBox(width: 12),
        _statCard(Icons.visibility_outlined, AppColors.primary, sval(1), 'Total Views', '', AppColors.primary),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        _statCard(Icons.chat_bubble_outline, AppColors.warning, sval(2), 'Inquiries', '', AppColors.warning),
        const SizedBox(width: 12),
        _statCard(Icons.percent, AppColors.error, sval(3), 'Conversion Rate', '', AppColors.error),
      ]),
      const SizedBox(height: 16),
      _cardBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(leadLabel,
                style: const TextStyle(
                    fontWeight: FontWeight.w800, color: AppColors.secondary)),
            const SizedBox(height: 14),
            if (leads.isEmpty)
              const Text('No data yet.',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13))
            else
              ...leads.map((s) => _leadBar(
                    s['label']?.toString() ?? '',
                    (s['value'] as num?)?.toInt() ?? 0,
                    leadColors[s['color']] ?? AppColors.primary,
                  )),
          ],
        ),
      ),
    ];
  }

  // ── Reports ──────────────────────────────────────────────
  List<Widget> _reportsTab() {
    final health = (_reports?['systemHealth'] as List?) ?? [];
    final flagged = (_reports?['flaggedContent'] as List?) ?? [];
    final logs = (_reports?['logs'] as List?) ?? [];
    String hval(int i) => i < health.length ? (health[i]['value']?.toString() ?? '—') : '—';
    String hlabel(int i, String fallback) => i < health.length ? (health[i]['label']?.toString() ?? fallback) : fallback;
    Color logColor(String lvl) => switch (lvl) {
          'ERROR' => AppColors.error,
          'WARN' => AppColors.warning,
          _ => AppColors.primary,
        };
    return [
      Row(children: [
        _statCard(Icons.dns_outlined, AppColors.success, hval(0), hlabel(0, 'Uptime'), '', AppColors.success),
        const SizedBox(width: 12),
        _statCard(Icons.wifi, AppColors.primary, hval(1), hlabel(1, 'Latency'), '', AppColors.primary),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        _statCard(Icons.storage, AppColors.warning, hval(2), hlabel(2, 'Records'), '', AppColors.warning),
        const SizedBox(width: 12),
        _statCard(Icons.memory, AppColors.secondary, hval(3), hlabel(3, 'Memory'), '', AppColors.textSecondary),
      ]),
      const SizedBox(height: 16),
      _cardBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Flagged Content',
                style: TextStyle(
                    fontWeight: FontWeight.w800, color: AppColors.secondary)),
            const SizedBox(height: 12),
            if (flagged.isEmpty)
              const Text('No content has been flagged.',
                  style: TextStyle(fontSize: 13, color: AppColors.textSecondary))
            else
              ...flagged.map((f) => _flagged(
                    f['title']?.toString() ?? '',
                    f['severity']?.toString() ?? '',
                    (f['severity'] == 'high') ? AppColors.error : AppColors.warning,
                    f['reason']?.toString() ?? '',
                  )),
          ],
        ),
      ),
      const SizedBox(height: 16),
      _cardBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Recent Activity',
                style: TextStyle(
                    fontWeight: FontWeight.w800, color: AppColors.secondary)),
            const SizedBox(height: 12),
            if (logs.isEmpty)
              const Text('No recent activity.',
                  style: TextStyle(fontSize: 13, color: AppColors.textSecondary))
            else
              ...logs.map((l) => _log(
                    l['level']?.toString() ?? 'INFO',
                    logColor(l['level']?.toString() ?? 'INFO'),
                    l['message']?.toString() ?? '',
                  )),
          ],
        ),
      ),
    ];
  }

  // ── Shared building blocks ───────────────────────────────
  Widget _cardBox({required Widget child}) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(color: AppColors.cardShadow, blurRadius: 16, offset: Offset(0, 2)),
          ],
        ),
        child: child,
      );

  Widget _statCard(IconData icon, Color iconColor, String value, String label,
      String delta, Color deltaColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(color: AppColors.cardShadow, blurRadius: 16, offset: Offset(0, 2)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10)),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                const Spacer(),
                if (delta.isNotEmpty)
                  Text(delta,
                      style: TextStyle(
                          color: deltaColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 12)),
              ],
            ),
            const SizedBox(height: 12),
            Text(value,
                style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.secondary)),
            Text(label,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _tile3(String value, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(color: AppColors.cardShadow, blurRadius: 12, offset: Offset(0, 2)),
          ],
        ),
        child: Column(
          children: [
            Text(value,
                style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w800, color: color)),
            Text(label,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _statusPill(String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20)),
        child: Text(text,
            style: TextStyle(
                color: color, fontSize: 12, fontWeight: FontWeight.w600)),
      );

  Widget _activity(IconData icon, Color color, String text, String time) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(text,
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.secondary)),
                Text(time,
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textLight)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickAction(IconData icon, Color color, String label, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(height: 8),
              Text(label,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.secondary)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _miniBarChart(List<double> values) {
    return SizedBox(
      height: 100,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(values.length, (i) {
          final last = i == values.length - 1;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Container(
                height: 100 * values[i],
                decoration: BoxDecoration(
                  color: last ? AppColors.primary : AppColors.primary.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _leadBar(String label, int pct, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(label,
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.secondary)),
              const Spacer(),
              Text('$pct%',
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.secondary)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: pct / 100,
              minHeight: 8,
              backgroundColor: AppColors.borderLight,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _flagged(String title, String severity, Color color, String body) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10)),
          child: Icon(Icons.warning_amber_rounded, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(title,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.secondary)),
                  ),
                  _statusPill(severity, color),
                ],
              ),
              const SizedBox(height: 4),
              Text(body,
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              Row(children: const [
                Text('Resolve',
                    style: TextStyle(
                        color: AppColors.success, fontWeight: FontWeight.w600)),
                SizedBox(width: 16),
                Text('Remove Content',
                    style: TextStyle(
                        color: AppColors.error, fontWeight: FontWeight.w600)),
                SizedBox(width: 16),
                Text('Dismiss',
                    style: TextStyle(color: AppColors.textSecondary)),
              ]),
            ],
          ),
        ),
      ],
    );
  }

  Widget _log(String level, Color color, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(6)),
            child: Text(level,
                style: TextStyle(
                    color: color, fontSize: 11, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                style: const TextStyle(
                    fontSize: 13, color: AppColors.secondary)),
          ),
        ],
      ),
    );
  }
}
