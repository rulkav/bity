import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/chapter_one_repository.dart';
import '../domain/chapter_stage.dart';
import '../domain/module_models.dart';
import '../domain/task_models.dart';
import '../domain/wallet.dart';
import 'chapter_one_state.dart';

class ChapterOneCubit extends Cubit<ChapterOneState> {
  ChapterOneCubit(this._repository) : super(ChapterOneState.initial());

  static const String firstTaskRewardEvent =
      'chapter1_first_quantity_task_reward';
  static const String quantitySensorPurchaseEvent =
      'chapter1_basic_quantity_sensor_purchase';

  final ChapterOneRepository _repository;
  DateTime _taskStartedAt = DateTime.now();

  Future<void> load() async {
    final ChapterOneSaveData data = await _repository.load();
    emit(
      state.copyWith(
        stage: data.stage,
        coreBits: data.coreBits,
        processedEvents: data.processedEvents,
        purchasedModules: data.purchasedModules,
        installedModules: data.installedModules,
        reduceMotion: data.reduceMotion,
        loaded: true,
      ),
    );
    _taskStartedAt = DateTime.now();
  }

  Future<void> setReduceMotion(bool value) async {
    emit(state.copyWith(reduceMotion: value));
    await _persist();
  }

  void startTerminal() => _moveTo(ChapterStage.terminalBoot);
  void showTerminalPuzzle() {
    _taskStartedAt = DateTime.now();
    _moveTo(ChapterStage.terminalPuzzle);
  }

  Future<bool> submitEqualityAnswer(int answer) async {
    final EqualityChainTask task = EqualityChainTask.chapterOne();
    final bool correct = task.validate(answer);
    await _repository.recordAttempt(
      TaskAttempt(
        taskId: task.id,
        taskType: 'equality_chain',
        skillIds: task.skills.map((skill) => skill.name).toList(),
        correct: correct,
        responseTimeMs: DateTime.now()
            .difference(_taskStartedAt)
            .inMilliseconds,
        hintsUsed: state.hintLevel,
        submittedAnswer: answer,
        expectedAnswer: task.expectedAnswer,
        rewardCoreBits: 0,
        missionStep: ChapterStage.terminalPuzzle.name,
        timestamp: DateTime.now(),
      ),
    );
    if (correct) {
      await _moveTo(ChapterStage.searchReady);
      return true;
    }
    emit(state.copyWith(hintLevel: (state.hintLevel + 1).clamp(0, 3)));
    return false;
  }

  void startRadar() => _moveTo(ChapterStage.radarScan);
  Future<void> completeRadar() => _moveTo(ChapterStage.signalFound);
  void startConnection() => _moveTo(ChapterStage.connectionStarting);
  void bootBity() => _moveTo(ChapterStage.bityBoot);
  void revealVisualDamage() => _moveTo(ChapterStage.visualDamageDetected);
  void startVisualRepair() => _moveTo(ChapterStage.visualRepair);

  void updateRepairAlignment(double value) {
    emit(state.copyWith(repairAlignment: value.clamp(0, 1)));
  }

  Future<bool> verifyRepairAlignment() async {
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    final bool matched = (state.repairAlignment - 0.72).abs() <= 0.055;
    if (matched) {
      await _moveTo(ChapterStage.visualRestored);
    }
    return matched;
  }

  void startLearningTask() {
    _taskStartedAt = DateTime.now();
    _moveTo(ChapterStage.firstLearningTask);
  }

  Future<void> completeLearningTask() async {
    final GroupingTask task = GroupingTask.chapterOne();
    await _repository.recordAttempt(
      TaskAttempt(
        taskId: task.id,
        taskType: 'grouping',
        skillIds: task.skills.map((skill) => skill.name).toList(),
        correct: true,
        responseTimeMs: DateTime.now()
            .difference(_taskStartedAt)
            .inMilliseconds,
        hintsUsed: 0,
        submittedAnswer: task.total,
        expectedAnswer: task.total,
        rewardCoreBits: task.reward,
        missionStep: ChapterStage.firstLearningTask.name,
        timestamp: DateTime.now(),
      ),
    );
    final Wallet wallet = Wallet(
      balance: state.coreBits,
      processedEvents: Set<String>.of(state.processedEvents),
    );
    wallet.grant(eventId: firstTaskRewardEvent, amount: task.reward);
    emit(
      state.copyWith(
        coreBits: wallet.balance,
        processedEvents: wallet.processedEvents,
      ),
    );
    await _moveTo(ChapterStage.rewardGranted);
  }

  void openUpgradeTree() => _moveTo(ChapterStage.upgradeTreeIntro);
  void showQuantitySensor() => _moveTo(ChapterStage.quantitySensorPurchase);

  Future<bool> purchaseQuantitySensor() async {
    const UpgradeModule module = UpgradeModule.basicQuantitySensor;
    final ModuleInventory inventory = ModuleInventory(
      purchased: Set<String>.of(state.purchasedModules),
      installed: Set<String>.of(state.installedModules),
    );
    final Wallet wallet = Wallet(
      balance: state.coreBits,
      processedEvents: Set<String>.of(state.processedEvents),
    );
    if (!module.prerequisitesMet(inventory.installed) ||
        !wallet.purchase(
          eventId: quantitySensorPurchaseEvent,
          cost: module.cost,
        )) {
      return false;
    }
    inventory.purchase(module, inventory.installed);
    inventory.install(module);
    emit(
      state.copyWith(
        coreBits: wallet.balance,
        processedEvents: wallet.processedEvents,
        purchasedModules: inventory.purchased,
        installedModules: inventory.installed,
      ),
    );
    await _moveTo(ChapterStage.quantitySensorInstall);
    return true;
  }

  void showPerceptionDemo() => _moveTo(ChapterStage.perceptionDemo);
  Future<void> completeChapter() => _moveTo(ChapterStage.chapterComplete);

  Future<void> restart() async {
    await _repository.reset();
    emit(ChapterOneState.initial().copyWith(loaded: true));
  }

  Future<void> _moveTo(ChapterStage next) async {
    if (!_isLegalTransition(state.stage, next)) {
      return;
    }
    emit(state.copyWith(stage: next));
    if (next.isPersistedCheckpoint) {
      await _persist();
    }
  }

  bool _isLegalTransition(ChapterStage current, ChapterStage next) {
    if (next.index == current.index + 1) {
      return true;
    }
    return current == ChapterStage.quantitySensorPurchase &&
        next == ChapterStage.quantitySensorInstall;
  }

  Future<void> _persist() => _repository.save(
    ChapterOneSaveData(
      stage: state.stage,
      coreBits: state.coreBits,
      processedEvents: state.processedEvents,
      purchasedModules: state.purchasedModules,
      installedModules: state.installedModules,
      reduceMotion: state.reduceMotion,
      schemaVersion: 1,
    ),
  );
}
