import 'package:flutter/material.dart';

import 'game_widgets.dart';

class AttentionPulse extends StatefulWidget {
  const AttentionPulse({
    required this.active,
    required this.reduceMotion,
    required this.child,
    super.key,
  });

  final bool active;
  final bool reduceMotion;
  final Widget child;

  @override
  State<AttentionPulse> createState() => _AttentionPulseState();
}

class _AttentionPulseState extends State<AttentionPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _scale = Tween<double>(
      begin: 1,
      end: 1.025,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant AttentionPulse oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active ||
        oldWidget.reduceMotion != widget.reduceMotion) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    if (widget.active && !widget.reduceMotion) {
      _controller.repeat(reverse: true);
    } else {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    child: widget.child,
    builder: (context, child) {
      final double intensity = widget.active && !widget.reduceMotion
          ? _controller.value
          : 0;
      return Transform.scale(
        scale: _scale.value,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: BityPalette.cyan.withValues(
                  alpha: 0.12 + intensity * 0.18,
                ),
                blurRadius: 14 + intensity * 18,
                spreadRadius: intensity * 2,
              ),
            ],
          ),
          child: child,
        ),
      );
    },
  );
}
