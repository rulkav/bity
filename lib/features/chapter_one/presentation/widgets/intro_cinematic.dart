import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../chapter_one_strings.dart';
import 'game_widgets.dart';
import 'terminal_prompt_label.dart';

class IntroCinematic extends StatefulWidget {
  const IntroCinematic({
    required this.onContinue,
    required this.reduceMotion,
    super.key,
  });

  final VoidCallback onContinue;
  final bool reduceMotion;

  @override
  State<IntroCinematic> createState() => _IntroCinematicState();
}

class _IntroCinematicState extends State<IntroCinematic>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final AnimationController _signalController;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    );
    _signalController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    if (widget.reduceMotion) {
      _controller.value = 1;
      _signalController.value = 1;
    } else {
      _controller.forward();
      _signalController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant IntroCinematic oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reduceMotion) {
      _controller.value = 1;
      _signalController
        ..stop()
        ..value = 1;
    } else if (oldWidget.reduceMotion) {
      _signalController
        ..value = 0
        ..repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _signalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: (MediaQuery.sizeOf(context).height * 0.59).clamp(490, 560),
    child: GamePanel(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: AnimatedBuilder(
        animation: Listenable.merge(<Listenable>[
          _controller,
          _signalController,
        ]),
        builder: (context, child) {
          final double progress = _controller.value;
          final bool actionReady = progress >= 0.76;
          return Column(
            children: <Widget>[
              Row(
                children: <Widget>[
                  _StatusDot(active: progress < 0.43),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      progress < 0.43
                          ? 'ARCHIVE PLAYBACK  ·  NETWORK ONLINE'
                          : 'ARCHIVE PLAYBACK  ·  SIGNAL LOST',
                      style: TextStyle(
                        color: progress < 0.43
                            ? BityPalette.cyan
                            : BityPalette.amber,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: actionReady
                        ? null
                        : () => _controller.value = 0.78,
                    child: Text(actionReady ? 'PROLOGUE' : 'SKIP'),
                  ),
                ],
              ),

              SizedBox(
                height: 205,
                width: double.infinity,
                child: CustomPaint(
                  painter: _NetworkCollapsePainter(
                    progress: progress,
                    signalPulse: _signalController.value,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 58,
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    child: Text(
                      _lineFor(progress),
                      key: ValueKey<String>(_lineFor(progress)),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: BityPalette.text,
                        fontSize: 20,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 30,
                child: Center(
                  child: AnimatedOpacity(
                    opacity: progress >= 0.62 ? 1 : 0,
                    duration: const Duration(milliseconds: 500),
                    child: const Text(
                      'ONE LOCAL SYSTEM IS STILL RESPONDING',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: BityPalette.cyan,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.3,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              AnimatedSlide(
                offset: actionReady ? Offset.zero : const Offset(0, 0.35),
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeOutCubic,
                child: AnimatedOpacity(
                  opacity: actionReady ? 1 : 0,
                  duration: const Duration(milliseconds: 450),
                  child: MissionButton(
                    label: ChapterOneStrings.begin,
                    labelWidget: TerminalPromptLabel(
                      text: ChapterOneStrings.begin,
                      reduceMotion: widget.reduceMotion,
                    ),
                    onPressed: widget.onContinue,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              AnimatedOpacity(
                opacity: actionReady ? 0.8 : 0,
                duration: const Duration(milliseconds: 500),
                child: const Text(
                  'TAP TO BEGIN THE FIRST INTERACTION',
                  style: TextStyle(
                    color: BityPalette.muted,
                    fontSize: 10,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    ),
  );

  String _lineFor(double progress) {
    if (progress < 0.23) {
      return 'The network once connected everything.';
    }
    if (progress < 0.43) {
      return 'Then, one by one, the signals disappeared.';
    }
    if (progress < 0.62) {
      return 'The network is gone.';
    }
    return 'But not every machine belonged to the network.';
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 350),
    width: 9,
    height: 9,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: active ? BityPalette.mint : BityPalette.amber,
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: active ? BityPalette.mint : BityPalette.amber,
          blurRadius: 10,
        ),
      ],
    ),
  );
}

class _NetworkCollapsePainter extends CustomPainter {
  const _NetworkCollapsePainter({
    required this.progress,
    required this.signalPulse,
  });

  final double progress;
  final double signalPulse;

  static const List<Offset> _nodes = <Offset>[
    Offset(0.5, 0.48),
    Offset(0.18, 0.23),
    Offset(0.49, 0.12),
    Offset(0.82, 0.25),
    Offset(0.22, 0.78),
    Offset(0.55, 0.72),
    Offset(0.84, 0.72),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final double pulse = progress > 0.55
        ? (math.sin(signalPulse * math.pi * 2) + 1) / 2
        : (math.sin(progress * math.pi * 12) + 1) / 2;
    final double collapse = Curves.easeIn.transform(
      ((progress - 0.2) / 0.36).clamp(0, 1),
    );
    final Paint linePaint = Paint()
      ..color = BityPalette.cyan.withValues(alpha: 0.32 * (1 - collapse))
      ..strokeWidth = 1.5;
    final Offset center = _scale(_nodes.first, size);

    for (int index = 1; index < _nodes.length; index += 1) {
      final Offset node = _scale(_nodes[index], size);
      canvas.drawLine(center, node, linePaint);
      if (index < _nodes.length - 1) {
        canvas.drawLine(node, _scale(_nodes[index + 1], size), linePaint);
      }
    }

    for (int index = 0; index < _nodes.length; index += 1) {
      final double nodeDelay = index * 0.045;
      final double nodeFade = ((collapse - nodeDelay) / 0.42).clamp(0, 1);
      final bool survivor = index == 5;
      final double opacity = survivor ? 1 : 1 - nodeFade;
      final Offset node = _scale(_nodes[index], size);
      final Color color = survivor && progress > 0.55
          ? BityPalette.amber
          : BityPalette.cyan;
      final Paint glow = Paint()
        ..color = color.withValues(alpha: opacity * (0.12 + pulse * 0.12));
      final Paint core = Paint()..color = color.withValues(alpha: opacity);
      canvas.drawCircle(node, survivor ? 24 + pulse * 8 : 17, glow);
      canvas.drawCircle(node, survivor ? 7 : 6, core);
      canvas.drawCircle(
        node,
        survivor ? 12 : 10,
        Paint()
          ..color = color.withValues(alpha: opacity * 0.65)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }

    if (progress > 0.56) {
      final Offset survivor = _scale(_nodes[5], size);
      final double reveal = ((progress - 0.56) / 0.2).clamp(0, 1);
      if (signalPulse < 0.98) {
        final double waveOpacity =
            reveal * math.pow(1 - signalPulse, 1.45).toDouble();
        canvas.drawCircle(
          survivor,
          13 + signalPulse * 62,
          Paint()
            ..color = BityPalette.amber.withValues(alpha: waveOpacity * 0.78)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4 - signalPulse * 1.2,
        );
      }
      final TextPainter label = TextPainter(
        text: TextSpan(
          text: 'LOCAL TERMINAL  ·  STANDBY',
          style: TextStyle(
            color: BityPalette.amber.withValues(alpha: reveal),
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(
        canvas,
        Offset(survivor.dx - label.width / 2, survivor.dy + 28),
      );
    }
  }

  Offset _scale(Offset point, Size size) =>
      Offset(point.dx * size.width, point.dy * size.height);

  @override
  bool shouldRepaint(covariant _NetworkCollapsePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.signalPulse != signalPulse;
}
