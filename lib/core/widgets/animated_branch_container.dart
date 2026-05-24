import 'package:flutter/material.dart';

/// Slides between bottom-nav branches when [currentIndex] changes.
///
/// Active branch sits at offset zero. Inactive branches are parked off-screen
/// on the side that matches their position relative to the active branch
/// (and the current text direction), so switching tabs slides the new branch
/// in from one edge while the old branch slides out the other.
///
/// State for every branch is preserved — inactive branches stay mounted but
/// their tickers are paused and pointer events are ignored.
class AnimatedBranchContainer extends StatelessWidget {
  const AnimatedBranchContainer({
    super.key,
    required this.currentIndex,
    required this.children,
    this.duration = const Duration(milliseconds: 300),
    this.curve = Curves.easeOutCubic,
  });

  final int currentIndex;
  final List<Widget> children;
  final Duration duration;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Stack(
      children: List.generate(children.length, (index) {
        final isActive = index == currentIndex;
        final delta = index - currentIndex;
        // LTR: branches to the right of active park at +1, to the left at -1.
        // RTL: mirror so motion always flows toward the user's reading order.
        final base = delta == 0 ? 0.0 : (delta > 0 ? 1.0 : -1.0);
        final offsetX = isRtl ? -base : base;
        return AnimatedSlide(
          duration: duration,
          curve: curve,
          offset: Offset(offsetX, 0),
          child: IgnorePointer(
            ignoring: !isActive,
            child: TickerMode(
              enabled: isActive,
              child: children[index],
            ),
          ),
        );
      }),
    );
  }
}
