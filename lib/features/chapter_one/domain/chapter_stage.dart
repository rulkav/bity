enum ChapterStage {
  intro,
  terminalBoot,
  terminalPuzzle,
  searchReady,
  radarScan,
  signalFound,
  connectionStarting,
  bityBoot,
  visualDamageDetected,
  visualRepair,
  visualRestored,
  firstLearningTask,
  rewardGranted,
  upgradeTreeIntro,
  quantitySensorPurchase,
  quantitySensorInstall,
  perceptionDemo,
  chapterComplete,
}

extension ChapterStageCheckpoint on ChapterStage {
  bool get isPersistedCheckpoint => switch (this) {
    ChapterStage.searchReady ||
    ChapterStage.signalFound ||
    ChapterStage.visualRestored ||
    ChapterStage.rewardGranted ||
    ChapterStage.quantitySensorInstall ||
    ChapterStage.chapterComplete => true,
    _ => false,
  };
}
