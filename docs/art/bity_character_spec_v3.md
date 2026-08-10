# B.I.T.Y. Character Spec v3

This package contains the current approved B.I.T.Y. visual references.

## Canon
Use:
- bity_master_reference_v2.png
- bity_character_reference_sheet_v2.png

as the current design canon.

## Startup damage state
At first connection:
- one visual channel is unstable;
- the right eye can be OFF / glitching / blinking unstable;
- the player helps restore the visual interface;
- after restoration both eyes work normally.

This is a story state, not the permanent base design.

## Runtime target
Final animation runtime asset:
assets/characters/bity/rive/bity.riv

Do not fake an empty `.riv` file. It must be authored in Rive from separated production layers.

## Suggested semantic animation states
- idle
- curious
- thinking
- scanning
- confused
- success
- excited
- warning
- damaged
- wakeUp
- connectionEstablished
- moduleInstall
- moduleActivated

## Startup face states
- rightEyeOff
- rightEyeGlitch
- rightEyeBlinkingUnstable
- signalRestoring
- eyesRestored

## Principle
Generated PNG sheets are design references.
Gameplay code should access B.I.T.Y. through CharacterAnimationController so the placeholder can later be replaced with the final Rive asset without changing gameplay logic.
