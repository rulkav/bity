import 'package:hive_flutter/hive_flutter.dart';

import '../domain/chapter_stage.dart';
import '../domain/task_models.dart';

class ChapterOneSaveData {
  const ChapterOneSaveData({
    required this.stage,
    required this.coreBits,
    required this.processedEvents,
    required this.purchasedModules,
    required this.installedModules,
    required this.reduceMotion,
    required this.schemaVersion,
  });

  factory ChapterOneSaveData.initial() => const ChapterOneSaveData(
    stage: ChapterStage.intro,
    coreBits: 0,
    processedEvents: <String>{},
    purchasedModules: <String>{},
    installedModules: <String>{},
    reduceMotion: false,
    schemaVersion: 1,
  );

  final ChapterStage stage;
  final int coreBits;
  final Set<String> processedEvents;
  final Set<String> purchasedModules;
  final Set<String> installedModules;
  final bool reduceMotion;
  final int schemaVersion;
}

abstract interface class ChapterOneRepository {
  Future<ChapterOneSaveData> load();
  Future<void> save(ChapterOneSaveData data);
  Future<void> recordAttempt(TaskAttempt attempt);
  Future<void> reset();
}

class HiveChapterOneRepository implements ChapterOneRepository {
  HiveChapterOneRepository(this._box);

  static const String boxName = 'chapter_one';
  static const String _saveKey = 'save';
  static const String _attemptsKey = 'attempts';

  final Box<Object?> _box;

  @override
  Future<ChapterOneSaveData> load() async {
    final Object? raw = _box.get(_saveKey);
    if (raw is! Map<dynamic, dynamic>) {
      return ChapterOneSaveData.initial();
    }
    final Map<String, Object?> data = Map<String, Object?>.from(raw);
    final String stageName =
        data['stage'] as String? ?? ChapterStage.intro.name;
    final ChapterStage stage = ChapterStage.values.firstWhere(
      (value) => value.name == stageName,
      orElse: () => ChapterStage.intro,
    );
    return ChapterOneSaveData(
      stage: stage,
      coreBits: data['coreBits'] as int? ?? 0,
      processedEvents: _stringSet(data['processedEvents']),
      purchasedModules: _stringSet(data['purchasedModules']),
      installedModules: _stringSet(data['installedModules']),
      reduceMotion: data['reduceMotion'] as bool? ?? false,
      schemaVersion: data['schemaVersion'] as int? ?? 1,
    );
  }

  Set<String> _stringSet(Object? value) {
    if (value is! List<dynamic>) {
      return <String>{};
    }
    return value.whereType<String>().toSet();
  }

  @override
  Future<void> save(ChapterOneSaveData data) =>
      _box.put(_saveKey, <String, Object>{
        'stage': data.stage.name,
        'coreBits': data.coreBits,
        'processedEvents': data.processedEvents.toList(),
        'purchasedModules': data.purchasedModules.toList(),
        'installedModules': data.installedModules.toList(),
        'reduceMotion': data.reduceMotion,
        'schemaVersion': data.schemaVersion,
      });

  @override
  Future<void> recordAttempt(TaskAttempt attempt) async {
    final List<dynamic> attempts = List<dynamic>.from(
      _box.get(_attemptsKey, defaultValue: <dynamic>[]) as List<dynamic>,
    );
    attempts.add(attempt.toJson());
    await _box.put(_attemptsKey, attempts);
  }

  @override
  Future<void> reset() async {
    await _box.delete(_saveKey);
    await _box.delete(_attemptsKey);
  }
}

class InMemoryChapterOneRepository implements ChapterOneRepository {
  ChapterOneSaveData data = ChapterOneSaveData.initial();
  final List<TaskAttempt> attempts = <TaskAttempt>[];

  @override
  Future<ChapterOneSaveData> load() async => data;

  @override
  Future<void> save(ChapterOneSaveData value) async => data = value;

  @override
  Future<void> recordAttempt(TaskAttempt attempt) async =>
      attempts.add(attempt);

  @override
  Future<void> reset() async {
    data = ChapterOneSaveData.initial();
    attempts.clear();
  }
}
