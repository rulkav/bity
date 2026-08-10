import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/chapter_one_cubit.dart';
import '../bloc/chapter_one_state.dart';
import '../domain/chapter_stage.dart';
import '../domain/character_animation.dart';
import '../domain/module_models.dart';
import '../domain/task_models.dart';
import 'chapter_one_strings.dart';
import 'widgets/game_widgets.dart';
import 'widgets/intro_cinematic.dart';
import 'widgets/terminal_boot_interaction.dart';

class ChapterOneScreen extends StatefulWidget {
  const ChapterOneScreen({super.key});

  @override
  State<ChapterOneScreen> createState() => _ChapterOneScreenState();
}

class _ChapterOneScreenState extends State<ChapterOneScreen> {
  late final PlaceholderCharacterAnimationController _characterController;

  @override
  void initState() {
    super.initState();
    _characterController = PlaceholderCharacterAnimationController();
  }

  @override
  void dispose() {
    _characterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ChapterOneCubit, ChapterOneState>(
        builder: (context, state) {
          if (!state.loaded) {
            return const Scaffold(
              backgroundColor: BityPalette.voidNavy,
              body: Center(child: CircularProgressIndicator()),
            );
          }
          _syncCharacter(state.stage);
          return Scaffold(
            backgroundColor: BityPalette.voidNavy,
            body: BlueprintBackground(
              child: SafeArea(
                child: Column(
                  children: <Widget>[
                    _ChapterHud(state: state),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: state.reduceMotion
                            ? const Duration(milliseconds: 120)
                            : const Duration(milliseconds: 520),
                        switchInCurve: Curves.easeOutCubic,
                        child: KeyedSubtree(
                          key: ValueKey<ChapterStage>(state.stage),
                          child: _sceneFor(context, state),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );

  void _syncCharacter(ChapterStage stage) {
    switch (stage) {
      case ChapterStage.connectionStarting:
      case ChapterStage.bityBoot:
        _characterController
          ..setState(CharacterState.wakeUp)
          ..setFaceState(CharacterFaceState.rightEyeOff)
          ..setDamageLevel(0.8);
      case ChapterStage.visualDamageDetected:
      case ChapterStage.visualRepair:
        _characterController
          ..setState(CharacterState.damaged)
          ..setFaceState(CharacterFaceState.rightEyeGlitch)
          ..setDamageLevel(0.65);
      case ChapterStage.visualRestored:
        _characterController
          ..setState(CharacterState.connectionEstablished)
          ..setFaceState(CharacterFaceState.eyesRestored)
          ..setDamageLevel(0);
      case ChapterStage.firstLearningTask:
        _characterController.setState(CharacterState.thinking);
      case ChapterStage.quantitySensorInstall:
        _characterController.setState(CharacterState.moduleInstall);
      case ChapterStage.perceptionDemo:
      case ChapterStage.chapterComplete:
        _characterController.setState(CharacterState.moduleActivated);
      default:
        _characterController.setState(CharacterState.idle);
    }
  }

  Widget _sceneFor(BuildContext context, ChapterOneState state) {
    final ChapterOneCubit cubit = context.read<ChapterOneCubit>();
    return switch (state.stage) {
      ChapterStage.intro => _IntroScene(
        onContinue: cubit.startTerminal,
        reduceMotion: state.reduceMotion,
      ),
      ChapterStage.terminalBoot => _TerminalBootScene(
        onContinue: cubit.showTerminalPuzzle,
      ),
      ChapterStage.terminalPuzzle => _EqualityScene(
        hintLevel: state.hintLevel,
        onAnswer: cubit.submitEqualityAnswer,
      ),
      ChapterStage.searchReady => _StatusScene(
        icon: Icons.settings_input_antenna_rounded,
        title: 'SEQUENCE CONSISTENT',
        lines: const <String>[
          'SEARCH MODULE ........ RESTORED',
          'AUTONOMOUS UNITS ..... UNKNOWN',
        ],
        action: ChapterOneStrings.runSearch,
        onContinue: cubit.startRadar,
      ),
      ChapterStage.radarScan => _RadarScene(onComplete: cubit.completeRadar),
      ChapterStage.signalFound => _StatusScene(
        icon: Icons.radar_rounded,
        title: 'AUTONOMOUS SIGNAL DETECTED',
        lines: const <String>[
          'IDENTITY ........ UNKNOWN',
          'SIGNAL .......... 17%',
          'STATUS .......... ACTIVE',
        ],
        action: ChapterOneStrings.connect,
        onContinue: cubit.startConnection,
      ),
      ChapterStage.connectionStarting => _ConnectionScene(
        controller: _characterController,
        onContinue: cubit.bootBity,
      ),
      ChapterStage.bityBoot => _BityDialogueScene(
        controller: _characterController,
        systemLine: 'LEFT OPTIC: OK   ·   RIGHT OPTIC: UNSTABLE',
        dialogue: 'Signal detected... Visual channel unstable...',
        action: ChapterOneStrings.continueLabel,
        onContinue: cubit.revealVisualDamage,
      ),
      ChapterStage.visualDamageDetected => _BityDialogueScene(
        controller: _characterController,
        systemLine: 'RIGHT OPTIC: SIGNAL LOST',
        dialogue: 'I can detect you. Can you help me restore focus?',
        action: ChapterOneStrings.repair,
        onContinue: cubit.startVisualRepair,
      ),
      ChapterStage.visualRepair => _VisualRepairScene(
        controller: _characterController,
        alignment: state.repairAlignment,
        onChanged: cubit.updateRepairAlignment,
        onReleased: cubit.verifyRepairAlignment,
      ),
      ChapterStage.visualRestored => _BityDialogueScene(
        controller: _characterController,
        systemLine: 'VISUAL LINK: STABLE',
        dialogue:
            '${ChapterOneStrings.visualRestored}\n${ChapterOneStrings.canSeeYou}',
        action: ChapterOneStrings.continueLabel,
        onContinue: cubit.startLearningTask,
      ),
      ChapterStage.firstLearningTask => _GroupingScene(
        controller: _characterController,
        onComplete: cubit.completeLearningTask,
      ),
      ChapterStage.rewardGranted => _RewardScene(
        coreBits: state.coreBits,
        onContinue: cubit.openUpgradeTree,
      ),
      ChapterStage.upgradeTreeIntro => _UpgradeTreeScene(
        coreBits: state.coreBits,
        onContinue: cubit.showQuantitySensor,
      ),
      ChapterStage.quantitySensorPurchase => _ModulePurchaseScene(
        coreBits: state.coreBits,
        onPurchase: cubit.purchaseQuantitySensor,
      ),
      ChapterStage.quantitySensorInstall => _InstallScene(
        controller: _characterController,
        onContinue: cubit.showPerceptionDemo,
      ),
      ChapterStage.perceptionDemo => _PerceptionScene(
        controller: _characterController,
        onContinue: cubit.completeChapter,
      ),
      ChapterStage.chapterComplete => _CompletionScene(
        onRestart: cubit.restart,
      ),
    };
  }
}

class _ChapterHud extends StatelessWidget {
  const _ChapterHud({required this.state});

  final ChapterOneState state;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 10, 18, 8),
    child: Row(
      children: <Widget>[
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                ChapterOneStrings.title,
                style: TextStyle(
                  color: BityPalette.text,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
              Text(
                ChapterOneStrings.chapter,
                style: TextStyle(color: BityPalette.muted, fontSize: 11),
              ),
            ],
          ),
        ),
        if (state.coreBits > 0)
          Chip(
            avatar: const Icon(Icons.hexagon_rounded, color: BityPalette.cyan),
            label: Text('${state.coreBits} ${ChapterOneStrings.coreBits}'),
            backgroundColor: BityPalette.panelNavy,
            side: BorderSide(color: BityPalette.cyan.withValues(alpha: 0.3)),
            labelStyle: const TextStyle(
              color: BityPalette.text,
              fontWeight: FontWeight.w700,
            ),
          ),
        IconButton(
          tooltip: 'Reduce motion',
          onPressed: () => context.read<ChapterOneCubit>().setReduceMotion(
            !state.reduceMotion,
          ),
          icon: Icon(
            state.reduceMotion
                ? Icons.motion_photos_off
                : Icons.motion_photos_on,
            color: BityPalette.muted,
          ),
        ),
      ],
    ),
  );
}

class _SceneFrame extends StatelessWidget {
  const _SceneFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: child,
      ),
    ),
  );
}

class _IntroScene extends StatelessWidget {
  const _IntroScene({required this.onContinue, required this.reduceMotion});

  final VoidCallback onContinue;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) => _SceneFrame(
    child: IntroCinematic(onContinue: onContinue, reduceMotion: reduceMotion),
  );
}

class _TerminalBootScene extends StatelessWidget {
  const _TerminalBootScene({required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) =>
      _SceneFrame(child: TerminalBootInteraction(onComplete: onContinue));
}

class _QuestHeader extends StatelessWidget {
  const _QuestHeader({
    required this.title,
    required this.helpTitle,
    required this.helpText,
    this.icon,
  });

  final String title;
  final String helpTitle;
  final String helpText;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Row(
    children: <Widget>[
      if (icon != null) ...<Widget>[
        Icon(icon, color: BityPalette.cyan),
        const SizedBox(width: 10),
      ],
      Expanded(
        child: Text(
          title,
          style: const TextStyle(
            color: BityPalette.cyan,
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
          ),
        ),
      ),
      IconButton(
        tooltip: 'How to play',
        onPressed: () => _showQuestHelp(context),
        style: IconButton.styleFrom(
          side: BorderSide(color: BityPalette.cyan.withValues(alpha: 0.6)),
          foregroundColor: BityPalette.cyan,
          minimumSize: const Size(40, 40),
        ),
        icon: const Icon(Icons.question_mark_rounded),
      ),
    ],
  );

  Future<void> _showQuestHelp(BuildContext context) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: BityPalette.panelNavy,
      title: Row(
        children: <Widget>[
          const Icon(Icons.help_outline_rounded, color: BityPalette.cyan),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              helpTitle,
              style: const TextStyle(color: BityPalette.text),
            ),
          ),
        ],
      ),
      content: Text(
        helpText,
        style: const TextStyle(color: BityPalette.text, height: 1.45),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            'GOT IT',
            style: TextStyle(color: BityPalette.cyan),
          ),
        ),
      ],
    ),
  );
}

class _EqualityScene extends StatefulWidget {
  const _EqualityScene({required this.hintLevel, required this.onAnswer});

  final int hintLevel;
  final Future<bool> Function(int answer) onAnswer;

  @override
  State<_EqualityScene> createState() => _EqualitySceneState();
}

class _EqualitySceneState extends State<_EqualityScene> {
  int? _rejectedAnswer;

  @override
  Widget build(BuildContext context) {
    final EqualityChainTask task = EqualityChainTask.chapterOne();
    return _SceneFrame(
      child: GamePanel(
        child: Column(
          children: <Widget>[
            const _QuestHeader(
              title: 'DATA RELATIONSHIP RECOVERY',
              icon: Icons.terminal_rounded,
              helpTitle: 'RESTORE THE EQUALITY CHAIN',
              helpText:
                  'Every expression must have the same total. First compare 5 + 5 and 4 + 6. Then drag the number that makes 3 + ? equal to that same total into the missing slot.',
            ),
            const SizedBox(height: 20),
            const Text(
              'Drag the missing number into the signal chain.',
              style: TextStyle(color: BityPalette.muted),
            ),
            const SizedBox(height: 28),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: <Widget>[
                _MathGroup(values: task.groups[0]),
                const Text('=', style: _mathStyle),
                _MathGroup(values: task.groups[1]),
                const Text('=', style: _mathStyle),
                _MathGroup(
                  values: task.groups[2],
                  missingSlot: DragTarget<int>(
                    onAcceptWithDetails: (details) async {
                      final bool correct = await widget.onAnswer(details.data);
                      if (!correct && mounted) {
                        setState(() => _rejectedAnswer = details.data);
                      }
                    },
                    builder: (context, candidates, rejected) =>
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          width: 56,
                          height: 56,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: candidates.isNotEmpty
                                ? BityPalette.cyan.withValues(alpha: 0.2)
                                : BityPalette.voidNavy,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: candidates.isNotEmpty
                                  ? BityPalette.cyan
                                  : BityPalette.muted,
                              width: 2,
                            ),
                          ),
                          child: const Text('?', style: _mathStyle),
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 16,
              children: task.options
                  .map(
                    (answer) => Draggable<int>(
                      data: answer,
                      feedback: Material(
                        color: Colors.transparent,
                        child: _AnswerChip(answer: answer, lifted: true),
                      ),
                      childWhenDragging: Opacity(
                        opacity: 0.25,
                        child: _AnswerChip(answer: answer),
                      ),
                      child: _AnswerChip(
                        answer: answer,
                        rejected: _rejectedAnswer == answer,
                      ),
                    ),
                  )
                  .toList(),
            ),
            if (widget.hintLevel > 0) ...<Widget>[
              const SizedBox(height: 24),
              Text(
                widget.hintLevel == 1
                    ? 'Hint: first find the total in 5 + 5.'
                    : 'Each pair must keep the same total. Notice how one side goes down while the other goes up.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: BityPalette.amber),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

const TextStyle _mathStyle = TextStyle(
  color: BityPalette.text,
  fontSize: 28,
  fontWeight: FontWeight.w900,
);

class _MathGroup extends StatelessWidget {
  const _MathGroup({required this.values, this.missingSlot});
  final List<int?> values;
  final Widget? missingSlot;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      Text('${values.first}', style: _mathStyle),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 8),
        child: Text('+', style: _mathStyle),
      ),
      missingSlot ?? Text('${values.last}', style: _mathStyle),
    ],
  );
}

class _AnswerChip extends StatelessWidget {
  const _AnswerChip({
    required this.answer,
    this.lifted = false,
    this.rejected = false,
  });
  final int answer;
  final bool lifted;
  final bool rejected;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 180),
    width: lifted ? 68 : 62,
    height: lifted ? 68 : 62,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: rejected
          ? BityPalette.amber.withValues(alpha: 0.18)
          : BityPalette.blue.withValues(alpha: 0.24),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(
        color: rejected ? BityPalette.amber : BityPalette.cyan,
      ),
      boxShadow: lifted
          ? <BoxShadow>[
              const BoxShadow(color: BityPalette.cyan, blurRadius: 18),
            ]
          : null,
    ),
    child: Text('$answer', style: _mathStyle),
  );
}

class _StatusScene extends StatelessWidget {
  const _StatusScene({
    required this.icon,
    required this.title,
    required this.lines,
    required this.action,
    required this.onContinue,
  });
  final IconData icon;
  final String title;
  final List<String> lines;
  final String action;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) => _SceneFrame(
    child: GamePanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Icon(icon, size: 72, color: BityPalette.cyan),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: BityPalette.mint,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 24),
          ...lines.map(
            (line) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(
                line,
                style: const TextStyle(color: BityPalette.text),
              ),
            ),
          ),
          const SizedBox(height: 26),
          MissionButton(label: action, onPressed: onContinue),
        ],
      ),
    ),
  );
}

class _RadarScene extends StatefulWidget {
  const _RadarScene({required this.onComplete});
  final Future<void> Function() onComplete;

  @override
  State<_RadarScene> createState() => _RadarSceneState();
}

class _RadarSceneState extends State<_RadarScene> {
  final Set<int> _scanned = <int>{};

  @override
  Widget build(BuildContext context) => _SceneFrame(
    child: GamePanel(
      child: Column(
        children: <Widget>[
          const _QuestHeader(
            title: 'ACTIVATE THREE SCAN SECTORS',
            helpTitle: 'RUN THE AUTONOMOUS SCAN',
            helpText:
                'Tap any three circular sector controls around the radar. Each activated sector expands the search area. The scan starts automatically when 3 sectors are online.',
          ),
          const SizedBox(height: 20),
          AspectRatio(
            aspectRatio: 1,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                CustomPaint(
                  painter: _RadarPainter(scanned: _scanned),
                  size: Size.infinite,
                ),
                ...List<Widget>.generate(4, (index) {
                  final double angle = index * math.pi / 2 - math.pi / 4;
                  return Align(
                    alignment: Alignment(
                      math.cos(angle) * 0.65,
                      math.sin(angle) * 0.65,
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(40),
                      onTap: () async {
                        setState(() => _scanned.add(index));
                        if (_scanned.length >= 3) {
                          await Future<void>.delayed(
                            const Duration(milliseconds: 350),
                          );
                          await widget.onComplete();
                        }
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _scanned.contains(index)
                              ? BityPalette.cyan.withValues(alpha: 0.28)
                              : BityPalette.panelNavy,
                          border: Border.all(
                            color: _scanned.contains(index)
                                ? BityPalette.cyan
                                : BityPalette.muted,
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          _scanned.contains(index)
                              ? Icons.check
                              : Icons.touch_app_outlined,
                          color: BityPalette.text,
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          Text(
            'SECTORS ONLINE  ${_scanned.length}/3',
            style: const TextStyle(color: BityPalette.muted),
          ),
        ],
      ),
    ),
  );
}

class _RadarPainter extends CustomPainter {
  const _RadarPainter({required this.scanned});
  final Set<int> scanned;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double radius = math.min(size.width, size.height) * 0.44;
    final Paint ring = Paint()
      ..color = BityPalette.cyan.withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (int index = 1; index <= 3; index += 1) {
      canvas.drawCircle(center, radius * index / 3, ring);
    }
    canvas.drawLine(
      Offset(center.dx, center.dy - radius),
      Offset(center.dx, center.dy + radius),
      ring,
    );
    canvas.drawLine(
      Offset(center.dx - radius, center.dy),
      Offset(center.dx + radius, center.dy),
      ring,
    );
    if (scanned.isNotEmpty) {
      final Paint sweep = Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            BityPalette.cyan.withValues(alpha: 0.18),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, sweep);
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPainter oldDelegate) =>
      oldDelegate.scanned.length != scanned.length;
}

class _ConnectionScene extends StatelessWidget {
  const _ConnectionScene({required this.controller, required this.onContinue});
  final CharacterAnimationController controller;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) => _SceneFrame(
    child: GamePanel(
      child: Column(
        children: <Widget>[
          const Text(
            'ESTABLISHING LINK...',
            style: TextStyle(color: BityPalette.cyan),
          ),
          BityCharacter(controller: controller, height: 260),
          const LinearProgressIndicator(color: BityPalette.cyan, value: 0.78),
          const SizedBox(height: 22),
          MissionButton(label: 'STABILIZE CONNECTION', onPressed: onContinue),
        ],
      ),
    ),
  );
}

class _BityDialogueScene extends StatelessWidget {
  const _BityDialogueScene({
    required this.controller,
    required this.systemLine,
    required this.dialogue,
    required this.action,
    required this.onContinue,
  });
  final CharacterAnimationController controller;
  final String systemLine;
  final String dialogue;
  final String action;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) => _SceneFrame(
    child: GamePanel(
      child: Column(
        children: <Widget>[
          Text(
            systemLine,
            style: const TextStyle(color: BityPalette.amber, fontSize: 12),
          ),
          BityCharacter(controller: controller, height: 265),
          Text(
            dialogue,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: BityPalette.text,
              fontSize: 20,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 24),
          MissionButton(label: action, onPressed: onContinue),
        ],
      ),
    ),
  );
}

class _VisualRepairScene extends StatefulWidget {
  const _VisualRepairScene({
    required this.controller,
    required this.alignment,
    required this.onChanged,
    required this.onReleased,
  });

  final CharacterAnimationController controller;
  final double alignment;
  final ValueChanged<double> onChanged;
  final Future<bool> Function() onReleased;

  @override
  State<_VisualRepairScene> createState() => _VisualRepairSceneState();
}

class _VisualRepairSceneState extends State<_VisualRepairScene> {
  bool _checking = false;
  bool _mismatch = false;

  bool get _nearLock => (widget.alignment - 0.72).abs() <= 0.1;

  void _onChanged(double value) {
    if (_mismatch) {
      setState(() => _mismatch = false);
    }
    widget.onChanged(value);
  }

  Future<void> _verifyAlignment() async {
    if (_checking) {
      return;
    }
    setState(() {
      _checking = true;
      _mismatch = false;
    });
    final bool matched = await widget.onReleased();
    if (!mounted || matched) {
      return;
    }
    setState(() {
      _checking = false;
      _mismatch = true;
    });
  }

  @override
  Widget build(BuildContext context) => _SceneFrame(
    child: GamePanel(
      child: Column(
        children: <Widget>[
          const _QuestHeader(
            title: 'ALIGN THE TWO VISUAL SIGNALS',
            helpTitle: 'STABILIZE THE VISUAL CHANNEL',
            helpText:
                'Move the slider until the amber wave overlaps the cyan reference wave. Release the slider to verify the signal. If the phases do not match, adjust it and try again.',
          ),
          BityCharacter(controller: widget.controller, height: 190),
          SizedBox(
            height: 120,
            width: double.infinity,
            child: CustomPaint(
              painter: SignalWavePainter(alignment: widget.alignment),
            ),
          ),
          Slider(
            value: widget.alignment,
            onChanged: _checking ? null : _onChanged,
            onChangeEnd: _checking ? null : (_) => _verifyAlignment(),
            activeColor: BityPalette.cyan,
            inactiveColor: BityPalette.muted.withValues(alpha: 0.3),
          ),
          SizedBox(
            height: 42,
            child: _checking
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      const Text(
                        'VERIFYING SIGNAL PHASE...',
                        style: TextStyle(
                          color: BityPalette.cyan,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        minHeight: 2,
                        color: BityPalette.cyan,
                        backgroundColor: BityPalette.cyan.withValues(
                          alpha: 0.12,
                        ),
                      ),
                    ],
                  )
                : Center(
                    child: Text(
                      _mismatch
                          ? 'SIGNAL MISMATCH · ADJUST AND RELEASE AGAIN'
                          : _nearLock
                          ? 'RELEASE TO VERIFY SIGNAL LOCK'
                          : 'MOVE THE CONTROL UNTIL THE WAVES OVERLAP',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _mismatch
                            ? BityPalette.amber
                            : BityPalette.muted,
                        fontSize: 12,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    ),
  );
}

class _GroupingScene extends StatefulWidget {
  const _GroupingScene({required this.controller, required this.onComplete});

  final CharacterAnimationController controller;
  final Future<void> Function() onComplete;

  @override
  State<_GroupingScene> createState() => _GroupingSceneState();
}

class _GroupingSceneState extends State<_GroupingScene> {
  final GroupingTask _task = GroupingTask.chapterOne();
  final Set<int> _leftGroup = <int>{};
  final Set<int> _rightGroup = <int>{};
  int _exampleIndex = 0;
  bool _checking = false;
  bool _complete = false;
  String? _feedback;

  GroupingExample get _example => _task.examples[_exampleIndex];
  int get _selectedCount => _leftGroup.length + _rightGroup.length;

  @override
  Widget build(BuildContext context) {
    final List<int>? guidedSizes = _example.guidedGroupSizes;
    return _SceneFrame(
      child: GamePanel(
        child: Column(
          children: <Widget>[
            _QuestHeader(
              title:
                  'TEACH NUMBER STRUCTURE · ${_exampleIndex + 1}/${_task.examples.length}',
              helpTitle: 'BUILD A QUANTITY FROM TWO PARTS',
              helpText:
                  'The first example shows one structure. In the CHECK rounds, only the target total is given. Choose your own two non-empty groups, leave extra dots unused, then press CHECK. Tap any placed dot in the source row to return it and change your answer.',
            ),
            const SizedBox(height: 2),
            BityCharacter(controller: widget.controller, height: 102),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: Text(
                _example.prompt,
                key: ValueKey<int>(_exampleIndex),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: BityPalette.text,
                  fontSize: 16,
                  height: 1.3,
                ),
              ),
            ),
            const SizedBox(height: 10),
            _GroupingInstruction(
              checking: _checking,
              complete: _complete,
              feedback: _feedback,
              leftCount: _leftGroup.length,
              rightCount: _rightGroup.length,
              targetTotal: _example.targetTotal,
              guidedSizes: guidedSizes,
              successLine: _example.successLine,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 9,
              runSpacing: 9,
              alignment: WrapAlignment.center,
              children: List<Widget>.generate(_example.poolSize, (index) {
                final bool placed =
                    _leftGroup.contains(index) || _rightGroup.contains(index);
                if (placed) {
                  return Tooltip(
                    message: 'Tap to return this dot',
                    child: GestureDetector(
                      onTap: _checking || _complete
                          ? null
                          : () => _returnDot(index),
                      child: const _ObjectDot(returnable: true),
                    ),
                  );
                }
                return Draggable<int>(
                  data: index,
                  maxSimultaneousDrags: _checking || _complete ? 0 : 1,
                  feedback: const Material(
                    color: Colors.transparent,
                    child: _ObjectDot(lifted: true),
                  ),
                  childWhenDragging: const _ObjectDot(ghost: true),
                  child: const _ObjectDot(),
                );
              }),
            ),
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                Expanded(
                  child: _GroupTarget(
                    label: guidedSizes == null
                        ? 'GROUP A'
                        : 'DROP ${guidedSizes[0]} HERE',
                    count: _leftGroup.length,
                    complete: _complete,
                    onAccept: (id) => _accept(id, true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _GroupTarget(
                    label: guidedSizes == null
                        ? 'GROUP B'
                        : 'DROP ${guidedSizes[1]} HERE',
                    count: _rightGroup.length,
                    complete: _complete,
                    onAccept: (id) => _accept(id, false),
                  ),
                ),
              ],
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              child: _selectedCount == 0
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: MissionButton(
                        label: _checking ? 'CHECKING...' : 'CHECK',
                        icon: Icons.fact_check_outlined,
                        enabled: !_checking && !_complete,
                        onPressed: _checkAnswer,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _accept(int id, bool first) {
    if (_checking ||
        _complete ||
        _leftGroup.contains(id) ||
        _rightGroup.contains(id)) {
      return;
    }
    setState(() {
      _feedback = null;
      if (first) {
        _leftGroup.add(id);
      } else {
        _rightGroup.add(id);
      }
    });
  }

  void _returnDot(int id) {
    setState(() {
      _feedback = null;
      _leftGroup.remove(id);
      _rightGroup.remove(id);
    });
  }

  Future<void> _checkAnswer() async {
    if (_checking || _complete) {
      return;
    }
    setState(() {
      _checking = true;
      _feedback = null;
    });
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) {
      return;
    }
    final List<int> candidate = <int>[_leftGroup.length, _rightGroup.length];
    if (!_example.validateGroups(candidate)) {
      final int total = _selectedCount;
      setState(() {
        _checking = false;
        _feedback = _leftGroup.isEmpty || _rightGroup.isEmpty
            ? 'Use both groups. A quantity needs two visible parts.'
            : total == _example.targetTotal && _example.guided
            ? 'The total is correct, but this example asks for a different grouping.'
            : 'I count $total. The target is ${_example.targetTotal}. Add or return dots, then check again.';
      });
      return;
    }

    setState(() {
      _checking = false;
      _complete = true;
    });
    await Future<void>.delayed(const Duration(milliseconds: 1600));
    if (!mounted) {
      return;
    }
    if (_exampleIndex == _task.examples.length - 1) {
      await widget.onComplete();
      return;
    }
    setState(() {
      _exampleIndex += 1;
      _leftGroup.clear();
      _rightGroup.clear();
      _complete = false;
      _feedback = null;
    });
  }
}

class _GroupingInstruction extends StatelessWidget {
  const _GroupingInstruction({
    required this.checking,
    required this.complete,
    required this.feedback,
    required this.leftCount,
    required this.rightCount,
    required this.targetTotal,
    required this.guidedSizes,
    required this.successLine,
  });

  final bool checking;
  final bool complete;
  final String? feedback;
  final int leftCount;
  final int rightCount;
  final int targetTotal;
  final List<int>? guidedSizes;
  final String successLine;

  @override
  Widget build(BuildContext context) {
    final bool rejected = feedback != null;
    final Color accent = complete
        ? BityPalette.mint
        : rejected
        ? BityPalette.amber
        : BityPalette.cyan;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 70),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            complete
                ? Icons.check_circle_rounded
                : checking
                ? Icons.sync_rounded
                : rejected
                ? Icons.info_outline_rounded
                : Icons.touch_app_rounded,
            color: accent,
            size: 24,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  complete
                      ? '$leftCount + $rightCount = $targetTotal · STRUCTURE FOUND'
                      : checking
                      ? 'B.I.T.Y. IS CHECKING...'
                      : guidedSizes == null
                      ? 'BUILD $targetTotal FROM TWO GROUPS'
                      : 'GUIDED EXAMPLE · ${guidedSizes![0]} + ${guidedSizes![1]}',
                  style: TextStyle(
                    color: accent,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.7,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  complete
                      ? successLine
                      : checking
                      ? 'Counting the dots in both groups.'
                      : feedback ??
                            'There are extra dots. Choose how many belong in each group, then press CHECK.',
                  style: const TextStyle(color: BityPalette.text, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ObjectDot extends StatelessWidget {
  const _ObjectDot({
    this.lifted = false,
    this.ghost = false,
    this.returnable = false,
  });

  final bool lifted;
  final bool ghost;
  final bool returnable;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 180),
    width: lifted ? 48 : 42,
    height: lifted ? 48 : 42,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: ghost || returnable
          ? BityPalette.muted.withValues(alpha: returnable ? 0.25 : 0.15)
          : BityPalette.cyan,
      border: returnable
          ? Border.all(color: BityPalette.amber.withValues(alpha: 0.65))
          : null,
      boxShadow: lifted
          ? <BoxShadow>[
              const BoxShadow(color: BityPalette.cyan, blurRadius: 20),
            ]
          : null,
    ),
    child: ghost
        ? null
        : Icon(
            returnable ? Icons.undo_rounded : Icons.drag_indicator_rounded,
            color: returnable ? BityPalette.amber : BityPalette.panelNavy,
            size: 20,
          ),
  );
}

class _GroupTarget extends StatelessWidget {
  const _GroupTarget({
    required this.label,
    required this.count,
    required this.complete,
    required this.onAccept,
  });

  final String label;
  final int count;
  final bool complete;
  final ValueChanged<int> onAccept;

  @override
  Widget build(BuildContext context) => DragTarget<int>(
    onAcceptWithDetails: (details) => onAccept(details.data),
    builder: (context, candidates, rejected) => AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      height: 112,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: candidates.isNotEmpty
            ? BityPalette.cyan.withValues(alpha: 0.16)
            : BityPalette.voidNavy,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: complete ? BityPalette.mint : BityPalette.cyan,
          width: candidates.isNotEmpty ? 3 : 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(
            candidates.isNotEmpty ? 'RELEASE HERE' : label,
            style: TextStyle(
              color: candidates.isNotEmpty
                  ? BityPalette.amber
                  : BityPalette.muted,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          if (count == 0)
            const Icon(
              Icons.move_down_rounded,
              color: BityPalette.cyan,
              size: 25,
            )
          else
            Flexible(
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 4,
                runSpacing: 4,
                children: List<Widget>.generate(
                  count,
                  (_) => Container(
                    width: 13,
                    height: 13,
                    decoration: const BoxDecoration(
                      color: BityPalette.cyan,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class _RewardScene extends StatelessWidget {
  const _RewardScene({required this.coreBits, required this.onContinue});
  final int coreBits;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) => _SceneFrame(
    child: GamePanel(
      child: Column(
        children: <Widget>[
          const Icon(Icons.hexagon_rounded, color: BityPalette.cyan, size: 90),
          const Text('+20 CORE BITS', style: _mathStyle),
          const SizedBox(height: 12),
          Text(
            'COMPUTATIONAL RESERVE ........ $coreBits',
            style: const TextStyle(color: BityPalette.mint),
          ),
          const SizedBox(height: 28),
          MissionButton(label: 'OPEN UPGRADE TREE', onPressed: onContinue),
        ],
      ),
    ),
  );
}

class _UpgradeTreeScene extends StatelessWidget {
  const _UpgradeTreeScene({required this.coreBits, required this.onContinue});
  final int coreBits;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) => _SceneFrame(
    child: GamePanel(
      child: Column(
        children: <Widget>[
          const Text(
            'RECOGNITION SENSORS',
            style: TextStyle(
              color: BityPalette.cyan,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 24),
          Container(
            width: 3,
            height: 55,
            color: BityPalette.cyan.withValues(alpha: 0.5),
          ),
          const Icon(
            Icons.visibility_rounded,
            size: 86,
            color: BityPalette.cyan,
          ),
          const SizedBox(height: 12),
          const Text(
            'BASIC QUANTITY SENSOR',
            style: TextStyle(color: BityPalette.text, fontSize: 20),
          ),
          Text(
            '$coreBits CORE BITS AVAILABLE',
            style: const TextStyle(color: BityPalette.muted),
          ),
          const SizedBox(height: 26),
          MissionButton(label: 'INSPECT MODULE', onPressed: onContinue),
        ],
      ),
    ),
  );
}

class _ModulePurchaseScene extends StatelessWidget {
  const _ModulePurchaseScene({
    required this.coreBits,
    required this.onPurchase,
  });
  final int coreBits;
  final Future<bool> Function() onPurchase;

  @override
  Widget build(BuildContext context) {
    const UpgradeModule module = UpgradeModule.basicQuantitySensor;
    return _SceneFrame(
      child: GamePanel(
        child: Column(
          children: <Widget>[
            const Icon(
              Icons.center_focus_strong_rounded,
              size: 84,
              color: BityPalette.cyan,
            ),
            Text(module.title, style: _mathStyle, textAlign: TextAlign.center),
            const SizedBox(height: 14),
            Text(
              module.description,
              textAlign: TextAlign.center,
              style: TextStyle(color: BityPalette.muted, fontSize: 16),
            ),
            const SizedBox(height: 26),
            MissionButton(
              label: ChapterOneStrings.install,
              enabled: coreBits >= module.cost,
              onPressed: onPurchase,
            ),
          ],
        ),
      ),
    );
  }
}

class _InstallScene extends StatelessWidget {
  const _InstallScene({required this.controller, required this.onContinue});
  final CharacterAnimationController controller;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) => _SceneFrame(
    child: GamePanel(
      child: Column(
        children: <Widget>[
          const Text(
            'MODULE INSTALLATION',
            style: TextStyle(color: BityPalette.cyan),
          ),
          BityCharacter(controller: controller, height: 270),
          const LinearProgressIndicator(value: 1, color: BityPalette.mint),
          const SizedBox(height: 12),
          const Text(
            'BASIC QUANTITY SENSOR ........ ACTIVE',
            style: TextStyle(color: BityPalette.mint),
          ),
          const SizedBox(height: 24),
          MissionButton(label: 'TEST NEW PERCEPTION', onPressed: onContinue),
        ],
      ),
    ),
  );
}

class _PerceptionScene extends StatelessWidget {
  const _PerceptionScene({required this.controller, required this.onContinue});
  final CharacterAnimationController controller;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) => _SceneFrame(
    child: GamePanel(
      child: Column(
        children: <Widget>[
          BityCharacter(controller: controller, height: 175),
          const Text(
            'QUANTITY OVERLAY ACTIVE',
            style: TextStyle(color: BityPalette.mint),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              _PerceptionGroup(count: 5, label: '5'),
              const SizedBox(width: 16),
              const Text('+', style: _mathStyle),
              const SizedBox(width: 16),
              _PerceptionGroup(count: 3, label: '3'),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            ChapterOneStrings.finalLine,
            style: TextStyle(color: BityPalette.text, fontSize: 22),
          ),
          const SizedBox(height: 24),
          MissionButton(
            label: 'FOLLOW THE DISTANT SIGNAL',
            onPressed: onContinue,
          ),
        ],
      ),
    ),
  );
}

class _PerceptionGroup extends StatelessWidget {
  const _PerceptionGroup({required this.count, required this.label});
  final int count;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: BityPalette.cyan, width: 2),
      color: BityPalette.cyan.withValues(alpha: 0.08),
    ),
    child: Column(
      children: <Widget>[
        Wrap(
          spacing: 5,
          runSpacing: 5,
          children: List<Widget>.generate(
            count,
            (_) => const SizedBox(
              width: 14,
              height: 14,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: BityPalette.cyan,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            color: BityPalette.text,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    ),
  );
}

class _CompletionScene extends StatelessWidget {
  const _CompletionScene({required this.onRestart});
  final Future<void> Function() onRestart;

  @override
  Widget build(BuildContext context) => _SceneFrame(
    child: GamePanel(
      child: Column(
        children: <Widget>[
          const Icon(
            Icons.multiple_stop_rounded,
            size: 80,
            color: BityPalette.cyan,
          ),
          const SizedBox(height: 20),
          const Text(
            'DISTANT SIGNALS DETECTED',
            style: _mathStyle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          const Text(
            'IDENTITIES ........ UNKNOWN',
            style: TextStyle(color: BityPalette.amber),
          ),
          const SizedBox(height: 30),
          const Text(
            'CHAPTER 1 · SIGNAL PRESERVED',
            style: TextStyle(color: BityPalette.mint),
          ),
          const SizedBox(height: 28),
          TextButton(onPressed: onRestart, child: const Text('REPLAY CHAPTER')),
        ],
      ),
    ),
  );
}
