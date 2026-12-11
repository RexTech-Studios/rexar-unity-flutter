import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_embed_unity/flutter_embed_unity.dart';
import 'package:permission_handler/permission_handler.dart';

import '../models/product.dart';
import 'ar_bridge.dart';
import '../widgets/pressable.dart';

/// Opens the Unity AR screen for [product], after checking that the device can
/// do it. Use this from the "View in Room 3D" button.
Future<void> openRoomView(BuildContext context, Product product) async {
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);

  void say(String text) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  if (!product.hasAr) {
    say('3D view is not available for this product yet.');
    return;
  }
  if (kIsWeb ||
      (defaultTargetPlatform != TargetPlatform.android &&
          defaultTargetPlatform != TargetPlatform.iOS)) {
    say('Room 3D view needs the Android or iOS app.');
    return;
  }

  final camera = await Permission.camera.request();
  if (!camera.isGranted) {
    if (camera.isPermanentlyDenied) {
      say('Camera access is blocked. Enable it in Settings to use AR.');
      await openAppSettings();
    } else {
      say('Camera permission is needed to place the product in your room.');
    }
    return;
  }

  await navigator.push(
    MaterialPageRoute<void>(builder: (_) => ArViewPage(product: product)),
  );
}

/// Full-screen Unity AR view for one product.
class ArViewPage extends StatefulWidget {
  const ArViewPage({super.key, required this.product});

  final Product product;

  @override
  State<ArViewPage> createState() => _ArViewPageState();
}

class _ArViewPageState extends State<ArViewPage> {
  static const _readyTimeout = Duration(seconds: 20);

  Timer? _timeout;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    resumeUnity();
    if (ArBridge.unityReady) {
      _sendProduct();
    } else {
      _startTimeout();
    }
  }

  void _startTimeout() {
    _timeout?.cancel();
    _timeout = Timer(_readyTimeout, () {
      if (_loading && mounted) {
        setState(() {
          _loading = false;
          _error = 'AR did not start. Please try again.';
        });
      }
    });
  }

  void _sendProduct() {
    ArBridge.showProduct(widget.product);
    // Wait for Unity's "loaded" (or "error") before hiding the spinner, but
    // never leave it up forever.
    _startTimeout();
  }

  void _onUnityMessage(String raw) {
    if (!mounted) return;
    final event = ArBridge.parse(raw);
    switch (event.name) {
      case 'ready':
        ArBridge.unityReady = true;
        _sendProduct();
      case 'loaded':
        _timeout?.cancel();
        setState(() => _loading = false);
      case 'closed':
        Navigator.of(context).maybePop();
      case 'error':
        _timeout?.cancel();
        setState(() {
          _loading = false;
          _error = event.message ?? 'Could not show this product in AR.';
        });
    }
  }

  void _retry() {
    setState(() {
      _error = null;
      _loading = true;
    });
    if (ArBridge.unityReady) {
      _sendProduct();
    } else {
      _startTimeout();
    }
  }

  @override
  void dispose() {
    _timeout?.cancel();
    if (ArBridge.unityReady) ArBridge.clear();
    pauseUnity();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          EmbedUnity(onMessageFromUnity: _onUnityMessage),
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Material(
                  color: Colors.black54,
                  shape: const CircleBorder(),
                  child: Pressable(
                    pressedScale: 0.85,
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      tooltip: 'Close',
                      onPressed: () => Navigator.maybePop(context),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (_loading)
            const ColoredBox(
              color: Colors.black54,
              child: Center(child: CircularProgressIndicator()),
            ),
          if (_error != null)
            ColoredBox(
              color: Colors.black87,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Pressable(
                        child: FilledButton(
                          onPressed: _retry,
                          child: const Text('Try again'),
                        ),
                      ),
                      Pressable(
                        child: TextButton(
                          onPressed: () => Navigator.maybePop(context),
                          child: const Text('Close'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
