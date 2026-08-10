import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/character_animation.dart';

abstract final class BityPalette {
  static const Color voidNavy = Color(0xFF050B1C);
  static const Color panelNavy = Color(0xFF0C1730);
  static const Color cyan = Color(0xFF57E6FF);
  static const Color blue = Color(0xFF368CFF);
  static const Color mint = Color(0xFF80FFD2);
  static const Color amber = Color(0xFFFFD166);
  static const Color text = Color(0xFFEAF8FF);
  static const Color muted = Color(0xFF8EA9C7);
}

class GamePanel extends StatelessWidget {
  const GamePanel({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(20),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: BityPalette.panelNavy.withValues(alpha: 0.92),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: BityPalette.cyan.withValues(alpha: 0.28)),
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: BityPalette.cyan.withValues(alpha: 0.08),
          blurRadius: 28,
        ),
      ],
    ),
    child: child,
  );
}

class MissionButton extends StatefulWidget {
  const MissionButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.icon,
    this.labelWidget,
    this.enabled = true,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final Widget? labelWidget;
  final bool enabled;

  @override
  State<MissionButton> createState() => _MissionButtonState();
}

class _MissionButtonState extends State<MissionButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _attentionController;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _attentionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion != reduceMotion || !_attentionController.isAnimating) {
      _reduceMotion = reduceMotion;
      _syncAttention();
    }
  }

  @override
  void didUpdateWidget(covariant MissionButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled) {
      _syncAttention();
    }
  }

  void _syncAttention() {
    if (widget.enabled && !_reduceMotion) {
      _attentionController.repeat(reverse: true);
    } else {
      _attentionController
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _attentionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _attentionController,
    builder: (context, child) {
      final double intensity = widget.enabled && !_reduceMotion
          ? Curves.easeInOut.transform(_attentionController.value)
          : 0;
      return Transform.scale(
        scale: 1 + intensity * 0.018,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: BityPalette.cyan.withValues(
                  alpha: 0.08 + intensity * 0.18,
                ),
                blurRadius: 12 + intensity * 18,
                spreadRadius: intensity * 2,
              ),
            ],
          ),
          child: SizedBox(
            height: 54,
            child: FilledButton.icon(
              onPressed: widget.enabled ? widget.onPressed : null,
              icon: Icon(widget.icon ?? Icons.bolt_rounded),
              label: widget.labelWidget ?? Text(widget.label),
              style: FilledButton.styleFrom(
                backgroundColor: BityPalette.blue,
                foregroundColor: Colors.white,
                disabledBackgroundColor: BityPalette.muted.withValues(
                  alpha: 0.2,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class BlueprintBackground extends StatelessWidget {
  const BlueprintBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _GridPainter(),
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -0.2),
          radius: 1.15,
          colors: <Color>[Color(0xFF10254A), BityPalette.voidNavy],
        ),
      ),
      child: child,
    ),
  );
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = BityPalette.cyan.withValues(alpha: 0.055)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 32) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += 32) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class BityCharacter extends StatefulWidget {
  const BityCharacter({required this.controller, super.key, this.height = 250});

  final CharacterAnimationController controller;
  final double height;

  @override
  State<BityCharacter> createState() => _BityCharacterState();
}

class _BityCharacterState extends State<BityCharacter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _idleController;

  @override
  void initState() {
    super.initState();
    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _idleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge(<Listenable>[
      _idleController,
      widget.controller.state,
      widget.controller.faceState,
    ]),
    builder: (context, child) {
      final CharacterState state = widget.controller.state.value;
      final CharacterFaceState face = widget.controller.faceState.value;
      final double drift = math.sin(_idleController.value * math.pi) * 3;
      return Transform.translate(
        offset: Offset(0, state == CharacterState.damaged ? 0 : drift),
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Container(
              width: widget.height * 0.86,
              height: widget.height * 0.86,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: BityPalette.cyan.withValues(alpha: 0.08),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: BityPalette.cyan.withValues(alpha: 0.16),
                    blurRadius: 42,
                  ),
                ],
              ),
            ),
            Image.asset(
              'assets/characters/bity/exports/bity_character_game.png',
              height: widget.height,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
              semanticLabel: 'B.I.T.Y. robot',
              errorBuilder: (context, error, stackTrace) => Icon(
                Icons.smart_toy_rounded,
                size: widget.height * 0.6,
                color: BityPalette.cyan,
              ),
            ),
            if (face != CharacterFaceState.eyesRestored)
              Positioned(
                top: widget.height * 0.3,
                right: widget.height * 0.37,
                child: _DamagedEye(face: face, size: widget.height * 0.07),
              ),
          ],
        ),
      );
    },
  );
}

class _DamagedEye extends StatelessWidget {
  const _DamagedEye({required this.face, required this.size});

  final CharacterFaceState face;
  final double size;

  @override
  Widget build(BuildContext context) {
    final bool off = face == CharacterFaceState.rightEyeOff;
    return Container(
      width: size,
      height: size * 0.72,
      decoration: BoxDecoration(
        color: off ? BityPalette.voidNavy : BityPalette.cyan,
        borderRadius: BorderRadius.circular(size),
        border: Border.all(color: BityPalette.cyan.withValues(alpha: 0.7)),
        boxShadow: off
            ? null
            : <BoxShadow>[
                BoxShadow(color: BityPalette.cyan, blurRadius: size * 0.7),
              ],
      ),
      child: face == CharacterFaceState.rightEyeGlitch
          ? const Icon(
              Icons.signal_cellular_connected_no_internet_0_bar,
              size: 14,
            )
          : null,
    );
  }
}

class SignalWavePainter extends CustomPainter {
  const SignalWavePainter({required this.alignment});

  final double alignment;

  @override
  void paint(Canvas canvas, Size size) {
    _drawWave(canvas, size, BityPalette.cyan, 0.72);
    _drawWave(canvas, size, BityPalette.amber, alignment);
  }

  void _drawWave(Canvas canvas, Size size, Color color, double phase) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    final Path path = Path();
    for (double x = 0; x <= size.width; x += 2) {
      final double y =
          size.height / 2 +
          math.sin((x / size.width * math.pi * 4) + phase * math.pi * 2) *
              size.height *
              0.22;
      if (x == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant SignalWavePainter oldDelegate) =>
      oldDelegate.alignment != alignment;
}
