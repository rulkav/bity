import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'game_widgets.dart';

class TerminalBootInteraction extends StatefulWidget {
  const TerminalBootInteraction({required this.onComplete, super.key});

  final VoidCallback onComplete;

  @override
  State<TerminalBootInteraction> createState() =>
      _TerminalBootInteractionState();
}

class _TerminalCommand {
  const _TerminalCommand({
    required this.corrupted,
    required this.expected,
    required this.result,
  });

  final String corrupted;
  final String expected;
  final String result;
}

class _TerminalBootInteractionState extends State<TerminalBootInteraction> {
  static const List<_TerminalCommand> _commands = <_TerminalCommand>[
    _TerminalCommand(
      corrupted: 'SY_TEM CHECK',
      expected: 'SYSTEM CHECK',
      result: 'CORE SYSTEM ........ ONLINE',
    ),
    _TerminalCommand(
      corrupted: 'MOD_LE SCAN',
      expected: 'MODULE SCAN',
      result: 'SEARCH MODULE ...... FOUND',
    ),
    _TerminalCommand(
      corrupted: 'SEARCH REST_RE',
      expected: 'SEARCH RESTORE',
      result: 'REPAIR SEQUENCE .... READY',
    ),
  ];

  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  int _commandIndex = 0;
  String? _feedback;
  bool _rejected = false;
  bool _processing = false;

  bool get _complete => _commandIndex >= _commands.length;

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GamePanel(
    padding: MediaQuery.viewInsetsOf(context).bottom > 0
        ? const EdgeInsets.fromLTRB(10, 8, 10, 10)
        : const EdgeInsets.fromLTRB(14, 12, 14, 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            const Icon(Icons.terminal_rounded, color: BityPalette.cyan),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'EMERGENCY SYSTEM ONLINE',
                style: TextStyle(
                  color: BityPalette.cyan,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            _HelpButton(onPressed: () => _showHelp(context)),
          ],
        ),
        const Text(
          'MANUAL INPUT REQUIRED',
          style: TextStyle(
            color: BityPalette.amber,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Repair the damaged commands. Replace each _ with the missing letter, then execute the full command.',
          style: TextStyle(color: BityPalette.text, height: 1.35),
        ),
        const SizedBox(height: 16),
        Container(
          padding: MediaQuery.viewInsetsOf(context).bottom > 0
              ? const EdgeInsets.all(8)
              : const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF020713),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: BityPalette.cyan.withValues(alpha: 0.28)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _buildCommandPrompt(),
              const Divider(height: 16, color: Color(0xFF183555)),
              const Text(
                'DAMAGED COMMAND BUFFER',
                style: TextStyle(
                  color: BityPalette.muted,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 10),
              for (int index = 0; index < _commands.length; index += 1)
                _CommandLine(
                  command: _commands[index],
                  completed: index < _commandIndex,
                  active: index == _commandIndex,
                ),
              const Divider(height: 16, color: Color(0xFF183555)),
              if (_complete)
                const Row(
                  children: <Widget>[
                    Icon(Icons.check_circle, color: BityPalette.mint),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'COMMAND CHANNEL RESTORED',
                        style: TextStyle(
                          color: BityPalette.mint,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 10),
              SizedBox(
                height: 48,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const Text(
                      'SYSTEM LOG',
                      style: TextStyle(
                        color: BityPalette.muted,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                      ),
                    ),
                    if (_processing) ...<Widget>[
                      const SizedBox(height: 6),
                      const Text(
                        'EXECUTING COMMAND...',
                        style: TextStyle(
                          color: BityPalette.cyan,
                          fontSize: 11,
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 7),
                      LinearProgressIndicator(
                        minHeight: 2,
                        color: BityPalette.cyan,
                        backgroundColor: BityPalette.cyan.withValues(
                          alpha: 0.12,
                        ),
                      ),
                    ] else if (_feedback != null) ...<Widget>[
                      const SizedBox(height: 6),
                      Text(
                        _feedback!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: _rejected
                              ? BityPalette.amber
                              : BityPalette.mint,
                          fontSize: 11,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        if (_complete) ...<Widget>[
          const SizedBox(height: 18),
          MissionButton(
            label: 'OPEN REPAIR SEQUENCE',
            icon: Icons.build_circle_outlined,
            onPressed: widget.onComplete,
          ),
        ],
      ],
    ),
  );

  Widget _buildCommandPrompt() {
    if (_complete) {
      return const Row(
        children: <Widget>[
          Text(
            'B.I.T.Y. %',
            style: TextStyle(
              color: BityPalette.mint,
              fontFamily: 'monospace',
              fontSize: 14,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          SizedBox(width: 10),
          Text(
            'READY',
            style: TextStyle(
              color: BityPalette.mint,
              fontFamily: 'monospace',
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      );
    }

    return Row(
      children: <Widget>[
        const Text(
          'B.I.T.Y. %',
          style: TextStyle(
            color: BityPalette.mint,
            fontFamily: 'monospace',
            fontSize: 14,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TextField(
            controller: _textController,
            focusNode: _focusNode,
            autofocus: true,
            enabled: !_processing,
            autocorrect: false,
            enableSuggestions: false,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.done,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.allow(RegExp('[a-zA-Z ]')),
            ],
            onSubmitted: (_) => _execute(),
            onChanged: (_) {
              if (_rejected) {
                setState(() => _rejected = false);
              }
            },
            cursorColor: BityPalette.mint,
            style: const TextStyle(
              color: BityPalette.text,
              fontFamily: 'monospace',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
            ),
            decoration: InputDecoration(
              isDense: true,
              border: InputBorder.none,
              hintText: _commands[_commandIndex].corrupted,
              hintStyle: TextStyle(
                color: BityPalette.muted.withValues(alpha: 0.45),
                fontFamily: 'monospace',
                fontSize: 12,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Execute command',
          onPressed: _processing ? null : _execute,
          style: IconButton.styleFrom(
            foregroundColor: BityPalette.cyan,
            side: BorderSide(color: BityPalette.cyan.withValues(alpha: 0.45)),
            minimumSize: const Size(42, 42),
          ),
          icon: const Icon(Icons.keyboard_return_rounded),
        ),
      ],
    );
  }

  Future<void> _execute() async {
    if (_complete || _processing) {
      return;
    }
    final String submitted = _normalize(_textController.text);
    final _TerminalCommand command = _commands[_commandIndex];
    if (submitted == command.expected) {
      setState(() {
        _processing = true;
        _feedback = null;
        _rejected = false;
      });

      await Future<void>.delayed(const Duration(milliseconds: 1100));
      if (!mounted) {
        return;
      }

      setState(() {
        _processing = false;
        _feedback = command.result;
        _commandIndex += 1;
        _textController.clear();
      });
      if (_complete) {
        _focusNode.unfocus();
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && !_complete) {
            _focusNode.requestFocus();
          }
        });
      }
      return;
    }
    setState(() {
      _rejected = true;
      _feedback = submitted.isEmpty
          ? 'ENTER THE FULL RECOVERED COMMAND'
          : 'COMMAND NOT RECOGNIZED · CHECK THE MISSING LETTER';
    });
  }

  String _normalize(String value) =>
      value.trim().toUpperCase().replaceAll(RegExp(' +'), ' ');

  Future<void> _showHelp(BuildContext context) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: BityPalette.panelNavy,
      title: const Row(
        children: <Widget>[
          Icon(Icons.help_outline_rounded, color: BityPalette.cyan),
          SizedBox(width: 10),
          Text('HOW TO REPAIR', style: TextStyle(color: BityPalette.text)),
        ],
      ),
      content: const Text(
        'Each underscore hides one damaged letter.\n\nExample:\nSY_TEM → SYSTEM\n\nType the complete command into the terminal and press the return button. Commands are not case-sensitive.',
        style: TextStyle(color: BityPalette.text, height: 1.45),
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

class _CommandLine extends StatelessWidget {
  const _CommandLine({
    required this.command,
    required this.completed,
    required this.active,
  });

  final _TerminalCommand command;
  final bool completed;
  final bool active;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: <Widget>[
        Icon(
          completed
              ? Icons.check_rounded
              : active
              ? Icons.chevron_right_rounded
              : Icons.remove_rounded,
          color: completed
              ? BityPalette.mint
              : active
              ? BityPalette.amber
              : BityPalette.muted.withValues(alpha: 0.45),
          size: 17,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            completed ? command.expected : command.corrupted,
            style: TextStyle(
              color: completed
                  ? BityPalette.mint
                  : active
                  ? BityPalette.text
                  : BityPalette.muted.withValues(alpha: 0.5),
              fontFamily: 'monospace',
              fontSize: 14,
              fontWeight: active || completed
                  ? FontWeight.w700
                  : FontWeight.w400,
              letterSpacing: 0.7,
            ),
          ),
        ),
      ],
    ),
  );
}

class _HelpButton extends StatelessWidget {
  const _HelpButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'How to repair commands',
    onPressed: onPressed,
    style: IconButton.styleFrom(
      side: BorderSide(color: BityPalette.cyan.withValues(alpha: 0.6)),
      foregroundColor: BityPalette.cyan,
      minimumSize: const Size(40, 40),
    ),
    icon: const Icon(Icons.question_mark_rounded),
  );
}
