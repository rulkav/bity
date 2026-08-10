import 'package:flutter_bloc_project_starter/features/chapter_one/domain/task_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EqualityChainTask', () {
    final EqualityChainTask task = EqualityChainTask.chapterOne();

    test('computes the missing value', () {
      expect(task.expectedAnswer, 7);
    });

    test('accepts only the correct answer', () {
      expect(task.validate(7), isTrue);
      expect(task.validate(6), isFalse);
      expect(task.validate(8), isFalse);
    });
  });

  group('GroupingTask', () {
    final GroupingTask task = GroupingTask.chapterOne();

    test('guided example accepts only the requested structure', () {
      expect(task.validateGroups(<int>[5, 3]), isTrue);
      expect(task.validateGroups(<int>[3, 5]), isTrue);
      expect(task.validateGroups(<int>[4, 4]), isFalse);
    });

    test('check examples accept independently discovered structures', () {
      final GroupingExample checkSeven = task.examples[1];
      expect(checkSeven.validateGroups(<int>[4, 3]), isTrue);
      expect(checkSeven.validateGroups(<int>[5, 2]), isTrue);
      expect(checkSeven.validateGroups(<int>[7, 0]), isFalse);
      expect(checkSeven.validateGroups(<int>[4, 4]), isFalse);
    });

    test('provides extra draggable objects for every example', () {
      expect(task.examples, hasLength(3));
      expect(
        task.examples.every(
          (example) => example.poolSize > example.targetTotal,
        ),
        isTrue,
      );
      expect(task.examples.map((example) => example.targetTotal), <int>[
        8,
        7,
        9,
      ]);
    });
  });
}
