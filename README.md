<div align="center">

# PROJECT B.I.T.Y.

A story-driven educational adventure built with Flutter.

**Restore a signal. Meet B.I.T.Y. Teach him to see numbers differently.**

**Flutter · Dart · Cubit / BLoC · Hive**

</div>

![Terminal puzzle, restored visual channel, and quantity sensor upgrade](docs/images/chapter-one-preview.png)

## About the Project

PROJECT B.I.T.Y. turns early number concepts into a sequence of interactive missions. The player restores a damaged terminal, discovers a small robot, repairs his visual channel, and helps him understand quantities through grouping.

**Chapter 1 · First Signal** is the first playable vertical slice. Learning tasks are part of the story: solving an equality chain restores the search system, and demonstrating number structure earns the resources needed to install B.I.T.Y.'s first sensor.

## Chapter 1

| Mission | Interaction |
| --- | --- |
| Wake the terminal | Work through the introduction and terminal boot interaction |
| Restore the signal chain | Drag the missing number into `5 + 5 = 4 + 6 = 3 + ?` |
| Find B.I.T.Y. | Complete the radar search and establish a connection |
| Repair the visual channel | Adjust signal alignment until the visual link stabilizes |
| Teach quantity grouping | Build 8 as 5 + 3, then find two-part groupings for 7 and 9 |
| Earn Core Bits | Receive 20 Core Bits for completing the grouping task |
| Install an upgrade | Purchase the Basic Quantity Sensor for 20 Core Bits |
| Test the new perception | See quantities displayed as useful groups and complete the chapter |

The grouping tasks include extra draggable objects, a guided example, and follow-up checks. The equality task provides progressive hints after incorrect answers.

## Progress and Persistence

Chapter progress is stored locally in Hive, including:

- Saved mission checkpoints and the Reduce Motion preference.
- Core Bits balance and processed reward/purchase event IDs.
- Purchased and installed modules.
- Task attempts with answers, response time, hints used, and skill identifiers.

Stable event IDs prevent duplicate rewards and charges when the same wallet event is processed again. Progress resumes from saved checkpoints rather than every intermediate animation or interaction.

## Architecture

The Chapter 1 feature separates gameplay rules, persistence, state transitions, and presentation.

| Layer | Responsibility |
| --- | --- |
| Domain | Educational tasks, wallet rules, module inventory, mission stages, and character animation contracts |
| State | `ChapterOneCubit` controls the mission sequence, rewards, repairs, and upgrades |
| Data | `ChapterOneRepository` with Hive persistence and an in-memory implementation for tests |
| Presentation | Flutter scenes, drag-and-drop controls, custom painters, transitions, and character rendering |

The app uses GoRouter for navigation and opens **`/chapter-one`** by default. GetIt and repository providers supply the shared infrastructure. Starter features for posts, search, and themes remain in the codebase alongside the game.

## Getting Started

### Requirements

The repository pins **Flutter 3.44.9** through FVM and declares **Dart `^3.12.2`**.

```shell
git clone https://github.com/rulkav/bity.git
cd bity
fvm install
fvm flutter pub get
```

### Local Configuration

The shared application bootstrap loads a flavor-specific configuration before opening the chapter. Create `assets/config_dev.json`:

```json
{
  "appName": "PROJECT B.I.T.Y.",
  "apiBaseUrl": "https://YOUR_BACKEND_HOST"
}
```

Chapter 1 uses local persistence; its gameplay repository does not require a remote backend. The API configuration belongs to the shared starter infrastructure. Set `apiBaseUrl` to your own backend if you use the retained network features, and keep credentials out of committed configuration.

For a production flavor, the loader expects `assets/config_production.json` with the same fields.

### Run

On an Android or iOS device/emulator, select the configured development flavor:

```shell
fvm flutter run --flavor dev
```

For Web, the flavor is supplied through a Dart define:

```shell
fvm flutter run -d chrome --dart-define=FLAVOR=dev
```

Firebase initialization is currently disabled. No Firebase configuration is required for the local Chapter 1 repository. Platform builds have not been verified as part of this documentation update.

## Verification

```shell
fvm dart format --output=none --set-exit-if-changed lib test
fvm flutter analyze
fvm flutter test
```

Chapter tests cover equality validation, guided and open grouping tasks, checkpoint saving, duplicate reward prevention, insufficient balance, and module purchase/install rules. Additional tests cover retained starter features.

These commands are provided for development; they were not run as part of this README update.

## Project Structure

```text
lib/
├── main.dart                         # Bootstrap and localization
├── application.dart                  # App theme and router
├── common/                           # Shared services, providers, and routes
├── features/
│   ├── chapter_one/
│   │   ├── domain/                   # Tasks, stages, wallet, modules, animation contracts
│   │   ├── data/                     # Hive and in-memory repositories
│   │   ├── bloc/                     # Chapter state and Cubit
│   │   └── presentation/             # Mission scenes and game widgets
│   ├── theme/
│   ├── posts/
│   └── search/
└── network/                          # Shared Dio networking infrastructure
assets/characters/bity/               # Character exports and visual reference sheets
test/features/chapter_one/            # Gameplay and domain tests
docs/                                # Architecture and art documentation
```

## Character Art and Animation

B.I.T.Y. currently uses the bundled `bity_character_game.png` artwork with lightweight Flutter motion and visual overlays. A semantic animation interface separates the character's states from the renderer.

A production Rive rig is a planned next step. Rive and Flame are not configured in the current application, and no production `.riv` asset is included.

- [Chapter 1 architecture](docs/chapter_one_architecture.md)
- [Character specification](docs/art/bity_character_spec_v3.md)
- [Art and animation next steps](docs/art/bity_next_steps.md)

The application supports English and Ukrainian locale configuration; Chapter 1's mission dialogue and interface strings are currently written in English.
