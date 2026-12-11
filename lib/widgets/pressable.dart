import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Gives any tappable (button, card, icon) a polished press animation: it
/// shrinks quickly under the finger and springs back with a gentle overshoot
/// on release, plus a light haptic tick.
///
/// It only listens to raw pointer events, so the wrapped widget keeps its own
/// tap handling, ripple and accessibility behaviour untouched.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.pressedScale = 0.94,
    this.enabled = true,
    this.haptic = true,
  });

  final Widget child;

  /// Scale while the finger is down (1.0 = no change).
  final double pressedScale;

  /// Pass false for disabled buttons so they don't react.
  final bool enabled;

  /// Light haptic tick on touch-down. Turn off for big cards in a scroll view.
  final bool haptic;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable>
    with SingleTickerProviderStateMixin {
  // 0 = resting, 1 = fully pressed. Goes slightly negative on the spring-back.
  late final AnimationController _c = AnimationController(
    vsync: this,
    lowerBound: -0.4,
    upperBound: 1,
    value: 0,
  );
  final Stopwatch _held = Stopwatch();
  int _pointers = 0;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _down(PointerDownEvent _) {
    if (!widget.enabled) return;
    _pointers++;
    if (_pointers > 1) return;
    _held
      ..reset()
      ..start();
    if (widget.haptic) HapticFeedback.lightImpact();
    _c.animateTo(
      1,
      duration: const Duration(milliseconds: 90),
      curve: Curves.easeOut,
    );
  }

  Future<void> _release() async {
    if (_pointers == 0) return;
    _pointers--;
    if (_pointers > 0) return;
    // A very quick tap would otherwise release before the squish is visible.
    final wait = 70 - _held.elapsedMilliseconds;
    if (wait > 0) await Future<void>.delayed(Duration(milliseconds: wait));
    if (!mounted || _pointers > 0) return;
    _c.animateTo(
      0,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutBack,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _down,
      onPointerUp: (_) => _release(),
      onPointerCancel: (_) => _release(),
      child: AnimatedBuilder(
        animation: _c,
        child: widget.child,
        builder: (_, child) => Transform.scale(
          scale: 1 - (1 - widget.pressedScale) * _c.value,
          child: child,
        ),
      ),
    );
  }
}
