import 'package:flutter/material.dart';

/// Reusable entrance animation that composes fade, slide, and optional scale.
///
/// Defaults match the original "fade + 8% slide from bottom" recipe so existing
/// callers keep their look. Pass [beginScale] (e.g. 0.85) for pop-in effects,
/// or [beginOffset] like `Offset(0, -0.6)` to drop in from the top, etc.
class AnimatedEntrance extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;
  final Offset beginOffset;
  final double beginScale;
  final Curve curve;
  final Curve? scaleCurve;

  const AnimatedEntrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 500),
    this.beginOffset = const Offset(0, 0.08),
    this.beginScale = 1.0,
    this.curve = Curves.easeOutCubic,
    this.scaleCurve,
  });

  @override
  State<AnimatedEntrance> createState() => _AnimatedEntranceState();
}

class _AnimatedEntranceState extends State<AnimatedEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _opacity = CurvedAnimation(parent: _controller, curve: widget.curve);
    _slide = Tween<Offset>(
      begin: widget.beginOffset,
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: widget.curve));
    _scale = Tween<double>(
      begin: widget.beginScale,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: widget.scaleCurve ?? widget.curve,
      ),
    );

    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget content = SlideTransition(
      position: _slide,
      child: widget.child,
    );
    if (widget.beginScale != 1.0) {
      content = ScaleTransition(scale: _scale, child: content);
    }
    return FadeTransition(opacity: _opacity, child: content);
  }
}
