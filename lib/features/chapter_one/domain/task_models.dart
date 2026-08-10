enum EducationalSkill {
  equality,
  numberBonds10,
  decomposition,
  numberStructure,
  grouping,
  subitizing1To10,
}

class TaskAttempt {
  const TaskAttempt({
    required this.taskId,
    required this.taskType,
    required this.skillIds,
    required this.correct,
    required this.responseTimeMs,
    required this.hintsUsed,
    required this.submittedAnswer,
    required this.expectedAnswer,
    required this.rewardCoreBits,
    required this.missionStep,
    required this.timestamp,
  });

  final String taskId;
  final String taskType;
  final List<String> skillIds;
  final bool correct;
  final int responseTimeMs;
  final int hintsUsed;
  final int submittedAnswer;
  final int expectedAnswer;
  final int rewardCoreBits;
  final String missionStep;
  final DateTime timestamp;

  Map<String, Object> toJson() => <String, Object>{
    'taskId': taskId,
    'taskType': taskType,
    'skillIds': skillIds,
    'correct': correct,
    'responseTimeMs': responseTimeMs,
    'hintsUsed': hintsUsed,
    'submittedAnswer': submittedAnswer,
    'expectedAnswer': expectedAnswer,
    'rewardCoreBits': rewardCoreBits,
    'missionStep': missionStep,
    'timestamp': timestamp.toIso8601String(),
  };
}

class EqualityChainTask {
  const EqualityChainTask({
    required this.id,
    required this.groups,
    required this.missingGroupIndex,
    required this.missingOperandIndex,
    required this.options,
    required this.skills,
    required this.reward,
  });

  factory EqualityChainTask.chapterOne() => const EqualityChainTask(
    id: 'chapter1_terminal_equality',
    groups: <List<int?>>[
      <int?>[5, 5],
      <int?>[4, 6],
      <int?>[3, null],
    ],
    missingGroupIndex: 2,
    missingOperandIndex: 1,
    options: <int>[6, 7, 8],
    skills: <EducationalSkill>[
      EducationalSkill.equality,
      EducationalSkill.numberBonds10,
      EducationalSkill.decomposition,
      EducationalSkill.numberStructure,
    ],
    reward: 0,
  );

  final String id;
  final List<List<int?>> groups;
  final int missingGroupIndex;
  final int missingOperandIndex;
  final List<int> options;
  final List<EducationalSkill> skills;
  final int reward;

  int get expectedAnswer {
    final int target = groups.first.whereType<int>().fold(0, (a, b) => a + b);
    final int known = groups[missingGroupIndex].whereType<int>().fold(
      0,
      (a, b) => a + b,
    );
    return target - known;
  }

  bool validate(int answer) => answer == expectedAnswer;
}

class GroupingExample {
  const GroupingExample({
    required this.targetTotal,
    required this.prompt,
    required this.successLine,
    this.guidedGroupSizes,
    this.extraObjects = 3,
  });

  final int targetTotal;
  final List<int>? guidedGroupSizes;
  final String prompt;
  final String successLine;
  final int extraObjects;

  bool get guided => guidedGroupSizes != null;
  int get poolSize => targetTotal + extraObjects;

  bool validateGroups(List<int> candidate) {
    if (candidate.length != 2 || candidate.any((size) => size <= 0)) {
      return false;
    }
    if (candidate.fold(0, (sum, size) => sum + size) != targetTotal) {
      return false;
    }
    final List<int>? expectedGroups = guidedGroupSizes;
    if (expectedGroups == null) {
      return true;
    }
    final List<int> expected = List<int>.of(expectedGroups)..sort();
    final List<int> actual = List<int>.of(candidate)..sort();
    for (int index = 0; index < expected.length; index += 1) {
      if (expected[index] != actual[index]) {
        return false;
      }
    }
    return true;
  }
}

class GroupingTask {
  const GroupingTask({
    required this.id,
    required this.examples,
    required this.reward,
    required this.skills,
  });

  factory GroupingTask.chapterOne() => const GroupingTask(
    id: 'chapter1_first_quantity_task',
    examples: <GroupingExample>[
      GroupingExample(
        targetTotal: 8,
        guidedGroupSizes: <int>[5, 3],
        prompt: 'I see 8 objects. Show me how 8 can be built from 5 and 3.',
        successLine: 'I see it: two smaller parts can describe one quantity.',
      ),
      GroupingExample(
        targetTotal: 7,
        prompt: 'Let me check if I understand. Build 7 from two useful groups.',
        successLine:
            'Yes. I found the whole quantity by looking at its two parts.',
      ),
      GroupingExample(
        targetTotal: 9,
        prompt: 'One more check: build 9 from two useful groups.',
        successLine: 'Confirmed. I can recognize a quantity through its parts.',
      ),
    ],
    reward: 20,
    skills: <EducationalSkill>[
      EducationalSkill.grouping,
      EducationalSkill.subitizing1To10,
      EducationalSkill.numberStructure,
    ],
  );

  final String id;
  final List<GroupingExample> examples;
  final int reward;
  final List<EducationalSkill> skills;

  List<int> get groupSizes => examples.first.guidedGroupSizes!;
  int get total => examples.first.targetTotal;

  bool validateGroups(List<int> candidate) =>
      examples.first.validateGroups(candidate);
}
