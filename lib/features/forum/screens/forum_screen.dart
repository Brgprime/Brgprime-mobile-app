import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/api_client.dart';

class ForumScreen extends StatefulWidget {
  const ForumScreen({super.key});

  @override
  State<ForumScreen> createState() => _ForumScreenState();
}

class _ForumScreenState extends State<ForumScreen> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  final _api = ApiClient.instance;
  List<Map<String, dynamic>> _messages = [];
  bool _typing = false;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await _api.get('/forum/messages');
      final data = (res.data as List).cast<Map<String, dynamic>>();
      setState(() => _messages = data.map(_mapMsg).toList());
    } on ApiException {
      // ignore
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  Map<String, dynamic> _mapMsg(Map<String, dynamic> m) => {
        'id': m['id'],
        'sender': m['sender'],
        'text': m['text'],
        'time': _fmt(m['time'] ?? m['createdAt']),
        'isMe': m['isMe'] == true,
        'avatar': m['avatar'] ?? '',
      };

  String _fmt(dynamic iso) {
    final t = DateTime.tryParse(iso?.toString() ?? '')?.toLocal();
    if (t == null) return _now();
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m ${t.hour < 12 ? 'AM' : 'PM'}';
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scroll.hasClients) {
      _scroll.animateTo(_scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    }
  }

  String _now() {
    final t = TimeOfDay.now();
    final h = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m ${t.period == DayPeriod.am ? 'AM' : 'PM'}';
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;
    _sending = true;
    _controller.clear();
    try {
      final res = await _api.post('/forum/messages', body: {'text': text});
      final data = res.data as Map<String, dynamic>;
      setState(() {
        _messages.add(_mapMsg(data['message'] as Map<String, dynamic>));
        _typing = true;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
      await Future.delayed(const Duration(milliseconds: 1800));
      if (!mounted) return;
      setState(() {
        _typing = false;
        if (data['reply'] != null) {
          _messages.add(_mapMsg(data['reply'] as Map<String, dynamic>));
        }
      });
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    } on ApiException catch (e) {
      _controller.text = text;
      if (mounted) {
        setState(() => _typing = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      _sending = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Sub-header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: const BoxDecoration(
            color: AppColors.white,
            border: Border(bottom: BorderSide(color: AppColors.borderLight)),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                    gradient: AppColors.primaryGradient, shape: BoxShape.circle),
                child: const Icon(Icons.groups, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Forum Group',
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.secondary)),
                  Row(
                    children: [
                      const CircleAvatar(radius: 4, backgroundColor: AppColors.success),
                      const SizedBox(width: 6),
                      Text('${_messages.length} messages · 5 members online',
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textSecondary)),
                    ],
                  ),
                ],
              ),
              const Spacer(),
              const Icon(Icons.info_outline, color: AppColors.textSecondary),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            controller: _scroll,
            padding: const EdgeInsets.all(16),
            itemCount: _messages.length + (_typing ? 1 : 0),
            itemBuilder: (context, i) {
              if (_typing && i == _messages.length) return _typingBubble();
              return _bubble(_messages[i]);
            },
          ),
        ),
        // Input
        Container(
          padding: EdgeInsets.fromLTRB(
              12, 8, 12, 8 + MediaQuery.of(context).padding.bottom),
          decoration: const BoxDecoration(
            color: AppColors.white,
            border: Border(top: BorderSide(color: AppColors.borderLight)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  minLines: 1,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    hintText: 'Type a message...',
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _send,
                child: Container(
                  width: 46,
                  height: 46,
                  decoration: const BoxDecoration(
                      color: AppColors.primary, shape: BoxShape.circle),
                  child: const Icon(Icons.send, color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _bubble(Map<String, dynamic> m) {
    final isMe = m['isMe'] == true;
    if (isMe) {
      return Align(
        alignment: Alignment.centerRight,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              margin: const EdgeInsets.only(bottom: 4, top: 6),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.72),
              decoration: const BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(4),
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: Text(m['text'],
                  style: const TextStyle(color: Colors.white, height: 1.3)),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 8, right: 4),
              child: Text(m['time'],
                  style: const TextStyle(
                      fontSize: 11, color: AppColors.textLight)),
            ),
          ],
        ),
      );
    }
    return Align(
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.borderLight,
            backgroundImage: (m['avatar'] as String).isNotEmpty
                ? CachedNetworkImageProvider(m['avatar'])
                : null,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 6, bottom: 2, left: 4),
                  child: Text(m['sender'],
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary)),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.66),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(4),
                      topRight: Radius.circular(16),
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                    boxShadow: const [
                      BoxShadow(
                          color: AppColors.cardShadow,
                          blurRadius: 8,
                          offset: Offset(0, 1)),
                    ],
                  ),
                  child: Text(m['text'],
                      style: const TextStyle(
                          color: AppColors.secondary, height: 1.3)),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 2, bottom: 8, left: 4),
                  child: Text(m['time'],
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textLight)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _typingBubble() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(top: 6, bottom: 8, left: 40),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: Offset(0, 1)),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(
              3,
              (i) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                        color: AppColors.textLight, shape: BoxShape.circle),
                  )),
        ),
      ),
    );
  }
}
