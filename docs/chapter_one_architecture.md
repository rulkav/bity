# Chapter 1 architecture

## Existing foundation

- Flutter 3.44.9 / Dart 3.12.2 through FVM.
- Feature-first BLoC architecture with GoRouter, GetIt and Hive.
- Firebase was present only as commented starter code.
- Flame and Rive were not configured.

## Implemented vertical slice

Chapter 1 lives in `lib/features/chapter_one` and separates domain models,
repository interfaces, an explicit mission state machine and touch-first scenes.

The gameplay layer uses `CharacterAnimationController` semantic states. The current
renderer uses `bity_preview.webp`; it can be replaced by a real Rive implementation
without changing chapter or domain code. No fake `.riv` asset is included.

## Persistence

Hive stores schema version, checkpoint, Core Bits, processed event IDs, purchased
modules, installed modules and task attempts. Rewards and purchases use stable event
IDs to prevent duplication on resume or retry.

Firebase remains behind the repository boundary because native configuration files
are absent. A Firestore repository can implement the same interface later.

## Scene and visual rules

- Background, interaction, education, character, effects and HUD remain separate.
- Flutter custom painters are used because Flame was not previously installed.
- Dark navy environments use restrained cyan, blue, mint and amber accents.
- B.I.T.Y. remains the only named Chapter 1 character.
- Reduce Motion shortens transitions while preserving educational feedback.
