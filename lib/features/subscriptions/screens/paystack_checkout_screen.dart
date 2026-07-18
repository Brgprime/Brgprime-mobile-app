import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';

/// In-app Paystack checkout.
///
/// Loads the `authorizationUrl` from `/payments/paystack/initialize` in a
/// WebView and watches for the redirect back to [AppConstants.paystackCallbackUrl].
/// Keeping checkout inside the app means we can detect completion ourselves —
/// launching an external browser gives us no way back, which is why this used
/// to need a manual "Verify" button.
///
/// Pops `true` when Paystack redirected back (payment attempt finished — the
/// caller still verifies with the server, which is the real source of truth)
/// and `false`/`null` when the user backed out.
class PaystackCheckoutScreen extends StatefulWidget {
  final String authorizationUrl;
  final String planName;

  const PaystackCheckoutScreen({
    super.key,
    required this.authorizationUrl,
    required this.planName,
  });

  static Future<bool?> show(
    BuildContext context, {
    required String authorizationUrl,
    required String planName,
  }) {
    return Navigator.of(context).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => PaystackCheckoutScreen(
          authorizationUrl: authorizationUrl,
          planName: planName,
        ),
      ),
    );
  }

  @override
  State<PaystackCheckoutScreen> createState() => _PaystackCheckoutScreenState();
}

class _PaystackCheckoutScreenState extends State<PaystackCheckoutScreen> {
  late final WebViewController _controller;
  bool _loading = true;
  // Paystack can redirect more than once; only pop the first time.
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            if (_isCallback(request.url)) {
              _finish();
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
          onPageStarted: (url) {
            if (mounted) setState(() => _loading = true);
            // Some redirects arrive as a completed navigation rather than a
            // request we can intercept, so check here too.
            if (_isCallback(url)) _finish();
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _loading = false);
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.authorizationUrl));
  }

  bool _isCallback(String url) =>
      url.startsWith(AppConstants.paystackCallbackUrl);

  void _finish() {
    if (_finished || !mounted) return;
    _finished = true;
    Navigator.of(context).pop(true);
  }

  Future<void> _confirmCancel() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel payment?'),
        content: Text(
            'Your ${widget.planName} subscription will not be activated.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep paying'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cancel payment',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.of(context).pop(false);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_finished) _confirmCancel();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Secure Payment'),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: _confirmCancel,
          ),
        ),
        body: Stack(
          children: [
            WebViewWidget(controller: _controller),
            if (_loading)
              const LinearProgressIndicator(minHeight: 3),
          ],
        ),
      ),
    );
  }
}
