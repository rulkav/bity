# PROJECT B.I.T.Y.

Story-driven educational adventure built with Flutter.

Chapter 1 is the first playable vertical slice: restore a terminal, discover B.I.T.Y.,
repair his visual channel, teach quantity grouping, earn Core Bits and install the
Basic Quantity Sensor.

## Requirements

- FVM
- Flutter 3.44.9
- Dart 3.12.2

## Run

```shell
fvm flutter pub get
fvm flutter run
```

## Verify

```shell
fvm dart format lib test
fvm flutter analyze
fvm flutter test
```

See `docs/chapter_one_architecture.md` and `docs/art/` for architecture and art
contracts. The current B.I.T.Y. renderer is a temporary static asset with lightweight
Flutter motion. Production Rive authoring is still required.
