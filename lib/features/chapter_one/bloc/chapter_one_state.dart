import 'package:equatable/equatable.dart';

import '../domain/chapter_stage.dart';

class ChapterOneState extends Equatable {
  const ChapterOneState({
    required this.stage,
    required this.coreBits,
    required this.processedEvents,
    required this.purchasedModules,
    required this.installedModules,
    required this.reduceMotion,
    required this.loaded,
    required this.hintLevel,
    required this.repairAlignment,
  });

  factory ChapterOneState.initial() => const ChapterOneState(
    stage: ChapterStage.intro,
    coreBits: 0,
    processedEvents: <String>{},
    purchasedModules: <String>{},
    installedModules: <String>{},
    reduceMotion: false,
    loaded: false,
    hintLevel: 0,
    repairAlignment: 0,
  );

  final ChapterStage stage;
  final int coreBits;
  final Set<String> processedEvents;
  final Set<String> purchasedModules;
  final Set<String> installedModules;
  final bool reduceMotion;
  final bool loaded;
  final int hintLevel;
  final double repairAlignment;

  bool get quantitySensorInstalled =>
      installedModules.contains('basic_quantity_sensor');

  ChapterOneState copyWith({
    ChapterStage? stage,
    int? coreBits,
    Set<String>? processedEvents,
    Set<String>? purchasedModules,
    Set<String>? installedModules,
    bool? reduceMotion,
    bool? loaded,
    int? hintLevel,
    double? repairAlignment,
  }) => ChapterOneState(
    stage: stage ?? this.stage,
    coreBits: coreBits ?? this.coreBits,
    processedEvents: processedEvents ?? this.processedEvents,
    purchasedModules: purchasedModules ?? this.purchasedModules,
    installedModules: installedModules ?? this.installedModules,
    reduceMotion: reduceMotion ?? this.reduceMotion,
    loaded: loaded ?? this.loaded,
    hintLevel: hintLevel ?? this.hintLevel,
    repairAlignment: repairAlignment ?? this.repairAlignment,
  );

  @override
  List<Object> get props => <Object>[
    stage,
    coreBits,
    processedEvents,
    purchasedModules,
    installedModules,
    reduceMotion,
    loaded,
    hintLevel,
    repairAlignment,
  ];
}
