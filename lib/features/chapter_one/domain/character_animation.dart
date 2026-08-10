import 'package:flutter/foundation.dart';

enum CharacterState {
  idle,
  curious,
  thinking,
  scanning,
  confused,
  success,
  excited,
  warning,
  damaged,
  wakeUp,
  connectionEstablished,
  moduleInstall,
  moduleActivated,
}

enum CharacterFaceState {
  rightEyeOff,
  rightEyeGlitch,
  rightEyeBlinkingUnstable,
  signalRestoring,
  eyesRestored,
}

abstract interface class CharacterAnimationController {
  ValueListenable<CharacterState> get state;
  ValueListenable<CharacterFaceState> get faceState;
  ValueListenable<double> get lookX;
  ValueListenable<double> get lookY;
  ValueListenable<double> get damageLevel;

  void setState(CharacterState value);
  void setFaceState(CharacterFaceState value);
  void setLook({required double x, required double y});
  void setDamageLevel(double value);
  void dispose();
}

class PlaceholderCharacterAnimationController
    implements CharacterAnimationController {
  final ValueNotifier<CharacterState> _state = ValueNotifier<CharacterState>(
    CharacterState.idle,
  );
  final ValueNotifier<CharacterFaceState> _faceState =
      ValueNotifier<CharacterFaceState>(CharacterFaceState.eyesRestored);
  final ValueNotifier<double> _lookX = ValueNotifier<double>(0);
  final ValueNotifier<double> _lookY = ValueNotifier<double>(0);
  final ValueNotifier<double> _damageLevel = ValueNotifier<double>(0);

  @override
  ValueListenable<CharacterState> get state => _state;
  @override
  ValueListenable<CharacterFaceState> get faceState => _faceState;
  @override
  ValueListenable<double> get lookX => _lookX;
  @override
  ValueListenable<double> get lookY => _lookY;
  @override
  ValueListenable<double> get damageLevel => _damageLevel;

  @override
  void setState(CharacterState value) => _state.value = value;
  @override
  void setFaceState(CharacterFaceState value) => _faceState.value = value;
  @override
  void setLook({required double x, required double y}) {
    _lookX.value = x.clamp(-1, 1);
    _lookY.value = y.clamp(-1, 1);
  }

  @override
  void setDamageLevel(double value) => _damageLevel.value = value.clamp(0, 1);

  @override
  void dispose() {
    _state.dispose();
    _faceState.dispose();
    _lookX.dispose();
    _lookY.dispose();
    _damageLevel.dispose();
  }
}
