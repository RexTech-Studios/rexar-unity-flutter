import 'package:flutter/material.dart';

/// Branded splash: the full-screen Rexar artwork fades in and zooms slowly
/// closer, then fades out before [next] fades in.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key, required this.next, this.precache = const []});

  /// Page to show once the splash finishes.
  final Widget next;

  /// Images to decode while the splash is showing, so the next page doesn't
  /// have to do that work during the transition.
  final List<ImageProvider> precache;

  static const imageAsset = 'assets/images/splash/splash.png';

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  // Matches the artwork's cream wall (and the native Android splash) so
  // nothing flashes while the image decodes.
  static const _background = Color(0xFFFBEFDD);

  static const _hold = Duration(milliseconds: 3300);

  static const _fadeOut = Duration(milliseconds: 700);

  // The zoom keeps running while the splash fades out, so it never freezes.
  late final AnimationController _drift = AnimationController(
    vsync: this,
    duration: _hold + _fadeOut,
  );
  late final Animation<double> _scale = Tween<double>(
    begin: 1.0,
    end: 1.1,
  ).animate(CurvedAnimation(parent: _drift, curve: Curves.easeInOutSine));

  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: _fadeOut,
  );
  late final Animation<double> _opacity = Tween<double>(
    begin: 1.0,
    end: 0.0,
  ).animate(CurvedAnimation(parent: _fade, curve: Curves.easeInOutSine));

  @override
  void initState() {
    super.initState();
    _drift.forward();
    _run();
  }

  @override
  void dispose() {
    _drift.dispose();
    _fade.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    // Wait a frame so `context` can resolve images, then warm the cache.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    final warmUp = Future.wait([
      for (final image in widget.precache)
        precacheImage(image, context).catchError((_) {}),
    ]).timeout(const Duration(seconds: 2), onTimeout: () => const []);
    // Show the splash for at least [_hold], and until the photos are ready.
    await Future.wait([Future<void>.delayed(_hold), warmUp]);
    if (!mounted) return;
    // Fade the splash out (to its cream background) once the zoom is done...
    await _fade.forward();
    if (!mounted) return;
    // ...then fade the next page in.
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, _, _) => widget.next,
        // A plain cross-fade is the cheapest transition for a busy page;
        // stacking slide + scale on top of it made the first frames stutter.
        transitionsBuilder: (_, anim, _, child) => FadeTransition(
          opacity: CurvedAnimation(parent: anim, curve: Curves.easeInOut),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SizedBox.expand(
        child: FadeTransition(
          opacity: _opacity,
          child: ScaleTransition(
            scale: _scale,
            child: Image.asset(
              SplashPage.imageAsset,
              key: const Key('splash-image'),
              fit: BoxFit.cover,
              // Keep the logo block (upper-middle of the artwork) on screen
              // when the device aspect ratio crops the sides/top.
              alignment: const Alignment(0, -0.2),
              semanticLabel: 'Rexar — Curate, Decorate, Live Better',
              // Fade in once the first frame is decoded instead of popping in.
              frameBuilder: (context, child, frame, wasSyncLoaded) =>
                  AnimatedOpacity(
                    opacity: frame == null ? 0 : 1,
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeOut,
                    child: child,
                  ),
              errorBuilder: (_, _, _) => const ColoredBox(color: _background),
            ),
          ),
        ),
      ),
    );
  }
}
