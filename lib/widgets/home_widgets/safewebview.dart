import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class SafeWebView extends StatefulWidget {
  // This is your 'urls' variable from your original code
  final String? url; 

  const SafeWebView({super.key, this.url});

  @override
  State<SafeWebView> createState() => _SafeWebViewState();
}

class _SafeWebViewState extends State<SafeWebView> {
  // 1. Create the controller
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    
    _controller = WebViewController(); // Initialize it

    // 2. Load the URL (using 'widget.urls' to get it)
    if (widget.url != null) {
      _controller.loadRequest(Uri.parse(widget.url!));
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      // 3. Use the new 'WebViewWidget'
      child: WebViewWidget(
        controller: _controller,
      ),
    );
  }
}