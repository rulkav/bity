import 'package:flutter/material.dart';

class TerminalPromptLabel extends StatefulWidget {
  const TerminalPromptLabel({
    required this.text,
    required this.reduceMotion,
    this.style,
    super.key,
  });

  final String text;
  final bool reduceMotion;
  final TextStyle? style;

  @override
  State<TerminalPromptLabel> createState() => _TerminalPromptLabelState();
}

class _TerminalPromptLabelState extends State<TerminalPromptLabel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 680),
    );
    _opacity = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant TerminalPromptLabel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reduceMotion != widget.reduceMotion) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    if (widget.reduceMotion) {
      _controller
        ..stop()
        ..value = 1;
    } else {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      Text(widget.text, style: widget.style),
      const SizedBox(width: 4),
      FadeTransition(
        opacity: _opacity,
        child: Text('_', style: widget.style),
      ),
    ],
  );
}
